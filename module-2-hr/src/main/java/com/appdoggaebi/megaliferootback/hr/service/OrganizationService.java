package com.appdoggaebi.megaliferootback.hr.service;

import com.appdoggaebi.megaliferootback.common.service.OrgFilterService;
import com.appdoggaebi.megaliferootback.hr.domain.dto.*;
import com.appdoggaebi.megaliferootback.hr.domain.entity.*;
import com.appdoggaebi.megaliferootback.hr.domain.response.*;
import com.appdoggaebi.megaliferootback.hr.repository.*;
import jakarta.persistence.EntityManager;
import jakarta.persistence.criteria.Predicate;
import jakarta.annotation.PostConstruct;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.util.*;
import java.util.concurrent.ConcurrentHashMap;
import java.util.function.Function;
import java.util.stream.Collectors;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class OrganizationService implements OrgFilterService {

    private final StoreMasterRepository storeMasterRepository;
    private final EmployeeRepository employeeRepository;
    private final StoreOSSRegistrationBranchCodeRepository insuranceBranchCodeRepository;
    private final StoreOSSRegistrationBranchCodeBSManagementRepository insuranceBranchCodeBSRepository;
    private final StoreChangeHistoryRepository storeChangeHistoryRepository;
    private final StoreDPHistoryRepository storeDPHistoryRepository;
    private final StoreJMDDORChRepository storeJMDDORChRepository;
    private final OrganizationSubBranchGSApplicationRepository gsApplicationRepository;
    private final EntityManager em;

    /** 캐시: 부모점포 → 자식점포 목록 (SY_마감_점포마스터 최신 월도 기준) */
    private volatile Map<String, List<String>> cachedChildrenMap = Collections.emptyMap();
    /** 캐시된 최신 마감 월도 */
    private volatile String cachedLatestMonth = null;

    @PostConstruct
    public void initOrgTreeCache() {
        refreshOrgTreeCache();
    }

    /** 조직트리 캐시 갱신 — SY_마감_점포마스터 최신 월도 기준 */
    @SuppressWarnings("unchecked")
    public void refreshOrgTreeCache() {
        // 최신 마감 월도 조회
        List<String> monthResult = em.createNativeQuery(
                "SELECT MAX(업적년월) FROM SY_마감_점포마스터").getResultList();
        String latestMonth = (monthResult != null && !monthResult.isEmpty()) ? (String) monthResult.get(0) : null;

        if (latestMonth == null) {
            // 마감 데이터 없으면 StoreMaster 폴백
            List<StoreMaster> allStores = storeMasterRepository.findAll();
            Map<String, List<String>> map = new HashMap<>();
            for (StoreMaster store : allStores) {
                String parentCode = store.getDirectStoreCode();
                if (parentCode != null && !parentCode.equals(store.getStoreCode())) {
                    map.computeIfAbsent(parentCode, k -> new ArrayList<>()).add(store.getStoreCode());
                }
            }
            cachedChildrenMap = map;
            log.info("조직트리 캐시 초기화 완료 (StoreMaster 폴백): {} 점포", allStores.size());
            return;
        }

        // SY_마감_점포마스터에서 점포코드, 직상점포코드 조회
        List<Object[]> rows = em.createNativeQuery(
                "SELECT 점포코드, 직상점포코드 FROM SY_마감_점포마스터 WHERE 업적년월 = :pm")
                .setParameter("pm", latestMonth)
                .getResultList();
        Map<String, List<String>> map = new HashMap<>();
        for (Object[] row : rows) {
            String sc = (String) row[0];
            String parentCode = (String) row[1];
            if (parentCode != null && !parentCode.isEmpty() && !parentCode.equals(sc)) {
                map.computeIfAbsent(parentCode, k -> new ArrayList<>()).add(sc);
            }
        }
        cachedChildrenMap = map;
        cachedLatestMonth = latestMonth;
        log.info("조직트리 캐시 초기화 완료 (SY_마감 {}): {} 점포", latestMonth, rows.size());
    }

    /**
     * 주어진 점포코드의 하위 조직 점포코드를 BFS로 전부 수집하여 반환.
     * 캐시된 부모→자식 맵 사용 (DB 조회 없음).
     * 자기 자신 포함. 전 모듈에서 조직 필터링 시 사용.
     */
    @Override
    public Set<String> findDescendantStoreCodes(String storeCode) {
        if (!StringUtils.hasText(storeCode)) return Collections.emptySet();

        Map<String, List<String>> childrenMap = cachedChildrenMap;

        Set<String> result = new HashSet<>();
        result.add(storeCode);
        Queue<String> queue = new LinkedList<>();
        queue.add(storeCode);
        while (!queue.isEmpty()) {
            String current = queue.poll();
            List<String> children = childrenMap.getOrDefault(current, Collections.emptyList());
            for (String child : children) {
                if (result.add(child)) {
                    queue.add(child);
                }
            }
        }
        return result;
    }

    /**
     * 주어진 점포코드의 하위 조직 소속 사원코드 Set 반환.
     * SY_마감_사원마스터 최신 월도 기준으로 조회 (퇴직자 제외).
     * 반환값: null=필터 미적용(storeCode 빈값), 빈Set=소속사원 없음, Set=사원코드 목록.
     */
    @SuppressWarnings("unchecked")
    @Override
    public Set<String> resolveEmployeeCodesByStoreCode(String storeCode) {
        if (!StringUtils.hasText(storeCode)) return null;

        Set<String> descendantCodes = findDescendantStoreCodes(storeCode);

        String latestMonth = cachedLatestMonth;
        if (latestMonth == null) {
            List<String> monthResult = em.createNativeQuery(
                    "SELECT MAX(업적년월) FROM SY_마감_사원마스터").getResultList();
            latestMonth = (monthResult != null && !monthResult.isEmpty()) ? (String) monthResult.get(0) : null;
        }
        if (latestMonth == null) {
            // 마감 데이터 없으면 Employee 폴백
            Set<String> result = new HashSet<>();
            List<String> codeList = new ArrayList<>(descendantCodes);
            for (int i = 0; i < codeList.size(); i += 2000) {
                List<String> chunk = codeList.subList(i, Math.min(i + 2000, codeList.size()));
                Set<String> chunkSet = new HashSet<>(chunk);
                employeeRepository.findByStoreCodeIn(chunkSet).forEach(e -> result.add(e.getEmployeeCode()));
                employeeRepository.findByDirectStoreIn(chunkSet).forEach(e -> result.add(e.getEmployeeCode()));
            }
            return result;
        }

        // SY_마감_사원마스터에서 직상점포코드 기준 사원코드 조회 (퇴직자 제외)
        List<String> codeList = new ArrayList<>(descendantCodes);
        Set<String> result = new HashSet<>();
        for (int i = 0; i < codeList.size(); i += 2000) {
            List<String> chunk = codeList.subList(i, Math.min(i + 2000, codeList.size()));
            List<String> empCodes = em.createNativeQuery(
                    "SELECT 사원코드 FROM SY_마감_사원마스터 " +
                    "WHERE 업적년월 = :pm AND 직상점포코드 IN :codes " +
                    "AND ISNULL(퇴직여부,'') NOT IN ('Y','T')")
                    .setParameter("pm", latestMonth)
                    .setParameter("codes", chunk)
                    .getResultList();
            result.addAll(empCodes);
        }
        return result;
    }

    /**
     * 조직 트리 조회 (전체 점포 목록)
     */
    public List<StoreMaster> getOrgTree() {
        return storeMasterRepository.findByUseYn("T");
    }

    /**
     * 상위 점포코드로 하위 조직 조회
     */
    public List<StoreMaster> findByParentStoreCode(String directStoreCode) {
        return storeMasterRepository.findByDirectStoreCode(directStoreCode);
    }

    /**
     * 점포코드로 점포 상세 조회
     */
    public Optional<StoreMaster> findByStoreCode(String storeCode) {
        return storeMasterRepository.findById(storeCode);
    }

    /**
     * 점포 목록 조회 (필터 조건 적용)
     */
    public List<StoreMaster> findStores(String storeCode, String storeName, String storeClassification, String companyCode, String channel, String headquartersCode, String businessUnitCode, String branchCode, String useYn) {

        return storeMasterRepository.findAll(buildStoreSpec(storeCode, storeName, storeClassification, companyCode, channel, headquartersCode, businessUnitCode, branchCode, useYn));
    }

    /**
     * directStoreCode 계층을 따라 올라가며 본부(02)/지점(04)/팀(05) 코드/이름을 DTO에 설정
     */
    private void enrichHierarchy(Dto0_StoreMaster dto, StoreMaster store, Map<String, StoreMaster> storeMap) {
        String hqCode = null, hqName = null;
        String subBranchCode = null, subBranchName = null;
        String teamCode = null, teamName = null;

        // 자기 자신의 classification부터 체크
        String selfClass = store.getStoreClassification();
        if ("02".equals(selfClass)) {
            hqCode = store.getStoreCode();
            hqName = store.getStoreName();
        } else if ("04".equals(selfClass)) {
            subBranchCode = store.getStoreCode();
            subBranchName = store.getStoreName();
        } else if ("05".equals(selfClass)) {
            teamCode = store.getStoreCode();
            teamName = store.getStoreName();
        }

        // directStoreCode를 따라 올라가며 상위 조직 찾기 (최대 10단계)
        String parentCode = store.getDirectStoreCode();
        for (int i = 0; i < 10 && parentCode != null; i++) {
            StoreMaster parent = storeMap.get(parentCode);
            if (parent == null) break;
            String pClass = parent.getStoreClassification();
            if ("02".equals(pClass) && hqCode == null) {
                hqCode = parent.getStoreCode();
                hqName = parent.getStoreName();
            } else if ("04".equals(pClass) && subBranchCode == null) {
                subBranchCode = parent.getStoreCode();
                subBranchName = parent.getStoreName();
            } else if ("05".equals(pClass) && teamCode == null) {
                teamCode = parent.getStoreCode();
                teamName = parent.getStoreName();
            }
            parentCode = parent.getDirectStoreCode();
        }

        dto.setHeadquartersCode(hqCode);
        dto.setHeadquartersName(hqName);
        dto.setSubBranchCode(subBranchCode);
        dto.setSubBranchName(subBranchName);
        dto.setTeamCode(teamCode);
        dto.setTeamName(teamName);
    }

    private Specification<StoreMaster> buildStoreSpec(String storeCode, String storeName, String storeClassification, String companyCode, String channel, String headquartersCode, String businessUnitCode, String branchCode, String useYn) {
        return (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();

            if (storeCode != null && !storeCode.isEmpty()) {
                predicates.add(cb.equal(root.get("storeCode"), storeCode));
            }
            if (storeName != null && !storeName.isEmpty()) {
                predicates.add(cb.like(root.get("storeName"), "%" + storeName + "%"));
            }
            if (storeClassification != null && !storeClassification.isEmpty()) {
                predicates.add(cb.equal(root.get("storeClassification"), storeClassification));
            }
            if (companyCode != null && !companyCode.isEmpty()) {
                predicates.add(cb.equal(root.get("companyCode"), companyCode));
            }
            if (channel != null && !channel.isEmpty()) {
                predicates.add(cb.equal(root.get("channel"), channel));
            }
            if (headquartersCode != null && !headquartersCode.isEmpty()) {
                predicates.add(cb.equal(root.get("headquartersCode"), headquartersCode));
            }
            if (businessUnitCode != null && !businessUnitCode.isEmpty()) {
                predicates.add(cb.equal(root.get("businessUnitCode"), businessUnitCode));
            }
            if (branchCode != null && !branchCode.isEmpty()) {
                predicates.add(cb.equal(root.get("branchCode"), branchCode));
            }
            if (useYn != null && !useYn.isEmpty()) {
                predicates.add(cb.equal(root.get("useYn"), useYn));
            }

            return cb.and(predicates.toArray(new Predicate[0]));
        };
    }

    /**
     * 점포분류로 점포 목록 조회
     */
    public List<StoreMaster> findByStoreClassification(String storeClassification) {
        return storeMasterRepository.findByStoreClassification(storeClassification);
    }

    /**
     * 전체 점포 목록 조회
     */
    public List<StoreMaster> findAll() {
        return storeMasterRepository.findAll();
    }

    /**
     * 조직 트리 조회 (Response)
     */
    public ResponseStoreMasterPage getOrgTreeResponse() {
        ResponseStoreMasterPage response = new ResponseStoreMasterPage();
        try {
            List<Dto0_StoreMaster> dtos = getOrgTree().stream().map(Dto0_StoreMaster::new).toList();
            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos);
            response.setTotalElements(dtos.size());
            response.setTotalPages(1);
            response.setSize(dtos.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("조직 트리 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /**
     * 상위 점포코드로 하위 조직 조회 (Response)
     */
    public ResponseStoreMasterPage findByParentStoreCodeResponse(String directStoreCode) {
        ResponseStoreMasterPage response = new ResponseStoreMasterPage();
        try {
            List<Dto0_StoreMaster> dtos = findByParentStoreCode(directStoreCode).stream().map(Dto0_StoreMaster::new).toList();
            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos);
            response.setTotalElements(dtos.size());
            response.setTotalPages(1);
            response.setSize(dtos.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("하위 조직 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /**
     * 점포코드로 점포 상세 조회 (Response)
     */
    public ResponseStoreMaster findByStoreCodeResponse(String storeCode) {
        ResponseStoreMaster response = new ResponseStoreMaster();
        try {
            StoreMaster entity = findByStoreCode(storeCode).orElse(null);
            if (entity != null) {
                response.setResult(true);
                response.setMessage("조회 성공");
                Dto0_StoreMaster dto = new Dto0_StoreMaster(entity);
                response.setContent(dto);
            } else {
                response.setResult(false);
                response.setMessage("점포를 찾을 수 없습니다.");
            }
        } catch (Exception e) {
            log.error("점포 상세 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /**
     * 보험사지점코드조회
     * - storeCode: 조직필터 (하위 점포 BFS 탐색)
     * - closedYn: 폐쇄포함 여부 (T=전체, F/null=사용중만)
     * - 점포_원수사등록지사코드 테이블 사용 (본사관리 테이블은 관리지점명 등 데이터 없음)
     */
    public ResponseInsuranceBranchCodePage findInsuranceBranchCodesResponse(String storeCode, String insuranceCompanyCode, String closedYn) {
        ResponseInsuranceBranchCodePage response = new ResponseInsuranceBranchCodePage();
        try {
            // 1. 하위 점포 코드 BFS 탐색
            Set<String> descendantCodes = findDescendantStoreCodes(storeCode);

            // 2. 원수사등록지사코드 테이블 점포코드 IN 쿼리 (MSSQL 2100 파라미터 제한 대응)
            List<StoreOSSRegistrationBranchCode> allResults = new ArrayList<>();
            List<String> codeList = new ArrayList<>(descendantCodes);
            for (int i = 0; i < codeList.size(); i += 2000) {
                List<String> chunk = codeList.subList(i, Math.min(i + 2000, codeList.size()));
                List<StoreOSSRegistrationBranchCode> chunkResults;
                if (StringUtils.hasText(insuranceCompanyCode)) {
                    chunkResults = insuranceBranchCodeRepository.findByStoreCodeInAndInsuranceCompanyCode(chunk, insuranceCompanyCode);
                } else {
                    chunkResults = insuranceBranchCodeRepository.findByStoreCodeIn(chunk);
                }
                allResults.addAll(chunkResults);
            }

            // 3. StoreMaster 일괄 조회 (조직 계층 + 폐쇄여부 필터용)
            Set<String> entityStoreCodes = allResults.stream().map(StoreOSSRegistrationBranchCode::getStoreCode).collect(Collectors.toSet());
            // 사업단/본부 코드도 함께 조회하기 위해 전체 StoreMaster 로드
            Map<String, Dto0_StoreMaster> allStoreMap = storeMasterRepository.findAllById(descendantCodes).stream().map(Dto0_StoreMaster::new).collect(Collectors.toMap(Dto0_StoreMaster::getStoreCode, Function.identity(), (a, b) -> a));
            // 사업단/본부 이름 조회를 위해 추가 코드 수집
            Set<String> parentCodes = new HashSet<>();
            for (Dto0_StoreMaster s : allStoreMap.values()) {
                if (StringUtils.hasText(s.getBusinessUnitCode())) parentCodes.add(s.getBusinessUnitCode());
                if (StringUtils.hasText(s.getHeadquartersCode())) parentCodes.add(s.getHeadquartersCode());
            }
            parentCodes.removeAll(allStoreMap.keySet());
            if (!parentCodes.isEmpty()) {
                storeMasterRepository.findAllById(parentCodes).stream().map(Dto0_StoreMaster::new).forEach(s -> allStoreMap.put(s.getStoreCode(), s));
            }

            // 4. 폐쇄여부 필터: useYn 기반 (MegaNet 동일 로직)
            // N=유지지점(useYn='T'), Y=폐쇄지점(useYn!='T'), T=전체

            // 5. 보험사코드→보험사명 매핑 (증번관리 테이블)
            Map<String, String> insuranceNameMap = buildInsuranceCompanyNameMap();

            // 6. 조직 계층 트리워크 준비: storeCode → 본부/사업단 조상 찾기
            // directStoreCode 체인을 따라 class='02'(본부), class='01'(사업단) 조상 검색
            Map<String, String> storeToHqName = new HashMap<>();
            Map<String, String> storeToBuName = new HashMap<>();
            for (Dto0_StoreMaster s : allStoreMap.values()) {
                String code = s.getStoreCode();
                String hqName = null;
                String buName = null;
                // 이미 headquartersCode가 있으면 사용
                if (StringUtils.hasText(s.getHeadquartersCode())) {
                    Dto0_StoreMaster hq = allStoreMap.get(s.getHeadquartersCode());
                    if (hq != null) hqName = hq.getStoreName();
                }
                // 없으면 directStoreCode 체인 워크
                if (hqName == null || buName == null) {
                    String cur = code;
                    Set<String> visited = new HashSet<>();
                    while (cur != null && visited.add(cur)) {
                        Dto0_StoreMaster parent = allStoreMap.get(cur);
                        if (parent == null) break;
                        if ("02".equals(parent.getStoreClassification()) && hqName == null) {
                            hqName = parent.getStoreName();
                        }
                        if ("01".equals(parent.getStoreClassification()) && buName == null) {
                            buName = parent.getStoreName();
                        }
                        if (hqName != null && buName != null) break;
                        cur = parent.getDirectStoreCode();
                    }
                }
                if (hqName != null) storeToHqName.put(code, hqName);
                if (buName != null) storeToBuName.put(code, buName);
            }

            // 7. DTO 변환 + enrichment
            List<Dto0_InsuranceBranchCode> dtos = new ArrayList<>();
            for (StoreOSSRegistrationBranchCode entity : allResults) {
                Dto0_StoreMaster store = allStoreMap.get(entity.getStoreCode());
                // 폐쇄여부 필터: useYn 기반 (MegaNet: T=유지, F=폐쇄)
                // 프론트: N=유지지점(useYn='T'만), Y=폐쇄지점(useYn!='T'만), T=전체
                if (store != null && closedYn != null && !"T".equals(closedYn)) {
                    boolean isActive = "T".equals(store.getUseYn());
                    if ("N".equals(closedYn) && !isActive) continue;   // 유지지점만: 폐쇄 제외
                    if ("Y".equals(closedYn) && isActive) continue;    // 폐쇄지점만: 유지 제외
                }

                Dto0_InsuranceBranchCode dto = new Dto0_InsuranceBranchCode(entity);
                dto.applyStoreMaster(store);

                // 조직 계층 이름 enrichment (트리워크 결과 사용)
                if (store != null) {
                    dto.setBusinessUnitName(storeToBuName.get(store.getStoreCode()));
                    dto.setHeadquartersName(storeToHqName.get(store.getStoreCode()));
                    dto.setBranchName(store.getStoreName());
                }

                // 보험사명 enrichment
                String insName = insuranceNameMap.get(entity.getInsuranceCompanyCode());
                if (insName != null) dto.setInsuranceCompanyName(insName);

                dtos.add(dto);
            }

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos);
            response.setTotalElements(dtos.size());
            response.setTotalPages(1);
            response.setSize(dtos.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("보험사지점코드관리 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    @SuppressWarnings("unchecked")
    private static final Map<String, String> INSURANCE_COMPANY_NAME_MAP = Map.ofEntries(Map.entry("ISR101", "교보생명"), Map.entry("ISR102", "DB생명"), Map.entry("ISR103", "동양생명"), Map.entry("ISR104", "흥국생명"), Map.entry("ISR105", "KDB생명"), Map.entry("ISR106", "미래에셋생명"), Map.entry("ISR107", "한화생명"), Map.entry("ISR108", "삼성생명"), Map.entry("ISR109", "AIA생명"), Map.entry("ISR110", "ABL생명"), Map.entry("ISR112", "메트라이프"), Map.entry("ISR113", "iM라이프"), Map.entry("ISR114", "라이나생명"), Map.entry("ISR115", "PCA생명"), Map.entry("ISR116", "NH생명"), Map.entry("ISR117", "푸본현대생명"), Map.entry("ISR118", "신한라이프"), Map.entry("ISR119", "KB라이프"), Map.entry("ISR120", "처브라이프생명"), Map.entry("ISR121", "푸르덴셜생명"), Map.entry("ISR122", "IBK연금"), Map.entry("ISR124", "카디프생명"), Map.entry("ISR126", "하나생명"), Map.entry("ISR201", "KB손보"), Map.entry("ISR202", "DB손보"), Map.entry("ISR203", "MG손보"), Map.entry("ISR204", "AIG손보"), Map.entry("ISR205", "메리츠화재"), Map.entry("ISR206", "한화손보"), Map.entry("ISR207", "현대해상"), Map.entry("ISR208", "흥국화재"), Map.entry("ISR209", "롯데손보"), Map.entry("ISR210", "삼성화재"), Map.entry("ISR211", "하나손보"), Map.entry("ISR212", "농협손보"), Map.entry("ISR213", "라이나손보"));

    private Map<String, String> buildInsuranceCompanyNameMap() {
        return INSURANCE_COMPANY_NAME_MAP;
    }

    public Map<String, String> getInsuranceCompanyNameMap() {
        return INSURANCE_COMPANY_NAME_MAP;
    }

    /**
     * 점포코드 Set에 대해 사업단명/본부명/지점명(=해당 점포명)을 조회하여 반환.
     * 반환된 Dto0_StoreMaster에 businessUnitName, headquartersName이 세팅되고
     * storeName이 해당 점포의 지점명 역할을 한다.
     */
    public Map<String, Dto0_StoreMaster> findStoreMastersByCodesWithHierarchy(Set<String> storeCodes) {
        if (storeCodes == null || storeCodes.isEmpty()) return Map.of();

        Map<String, Dto0_StoreMaster> storeMap = storeMasterRepository.findAllById(storeCodes).stream()
                .map(Dto0_StoreMaster::new)
                .collect(Collectors.toMap(Dto0_StoreMaster::getStoreCode, Function.identity(), (a, b) -> a));

        // 조상 노드를 반복적으로 로드 (사업단/본부/지점 등 트리워크에 필요한 모든 노드)
        Set<String> loaded = new HashSet<>(storeMap.keySet());
        boolean changed = true;
        while (changed) {
            Set<String> parentCodes = new HashSet<>();
            for (Dto0_StoreMaster s : storeMap.values()) {
                if (StringUtils.hasText(s.getDirectStoreCode()) && !loaded.contains(s.getDirectStoreCode()))
                    parentCodes.add(s.getDirectStoreCode());
                if (StringUtils.hasText(s.getBusinessUnitCode()) && !loaded.contains(s.getBusinessUnitCode()))
                    parentCodes.add(s.getBusinessUnitCode());
                if (StringUtils.hasText(s.getHeadquartersCode()) && !loaded.contains(s.getHeadquartersCode()))
                    parentCodes.add(s.getHeadquartersCode());
            }
            if (parentCodes.isEmpty()) break;
            changed = false;
            for (StoreMaster sm : storeMasterRepository.findAllById(parentCodes)) {
                Dto0_StoreMaster dto = new Dto0_StoreMaster(sm);
                if (loaded.add(dto.getStoreCode())) {
                    storeMap.put(dto.getStoreCode(), dto);
                    changed = true;
                }
            }
        }

        // 트리워크로 사업단/본부/지점 이름 해석
        for (Dto0_StoreMaster s : new ArrayList<>(storeMap.values())) {
            if (!storeCodes.contains(s.getStoreCode())) continue;
            String buName = null, hqName = null, brName = null;
            if (StringUtils.hasText(s.getHeadquartersCode())) {
                Dto0_StoreMaster hq = storeMap.get(s.getHeadquartersCode());
                if (hq != null) hqName = hq.getStoreName();
            }
            String cur = s.getStoreCode();
            Set<String> visited = new HashSet<>();
            while (cur != null && visited.add(cur)) {
                Dto0_StoreMaster p = storeMap.get(cur);
                if (p == null) break;
                String cls = p.getStoreClassification();
                if ("04".equals(cls) && brName == null) brName = p.getStoreName();
                if ("02".equals(cls) && hqName == null) hqName = p.getStoreName();
                if ("01".equals(cls) && buName == null) buName = p.getStoreName();
                if (hqName != null && buName != null && brName != null) break;
                cur = p.getDirectStoreCode();
            }
            s.setBusinessUnitName(buName);
            s.setHeadquartersName(hqName);
            s.setSubBranchName(brName);
        }
        return storeMap;
    }

    /**
     * 점포변경이력 조회 (Response)
     */
    public ResponseStoreChangeHistoryPage findStoreChangeHistoryResponse(String storeCode) {
        ResponseStoreChangeHistoryPage response = new ResponseStoreChangeHistoryPage();
        try {
            List<Dto1_StoreChangeHistory> dtos = storeChangeHistoryRepository.findByStoreCodeOrderByColUnnamedAsc(storeCode).stream().map(Dto1_StoreChangeHistory::new).toList();
            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos);
            response.setTotalElements(dtos.size());
        } catch (Exception e) {
            log.error("점포변경이력 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /**
     * 조직대표이력 조회 (Response)
     */
    public ResponseStoreDPHistoryPage findStoreDPHistoryResponse(String storeCode) {
        ResponseStoreDPHistoryPage response = new ResponseStoreDPHistoryPage();
        try {
            List<Dto1_StoreDPHistory> dtos = storeDPHistoryRepository.findByStoreCodeOrderBySerialNumberAsc(storeCode).stream().map(Dto1_StoreDPHistory::new).toList();
            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos);
            response.setTotalElements(dtos.size());
        } catch (Exception e) {
            log.error("조직대표이력 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /**
     * 점포 목록 조회 (Response + 페이지네이션)
     * - closedYn: 폐쇄조직포함 여부 (T=전체, N/null=폐쇄제외)
     * - 조직현황 페이지에서는 useYn 필터 없이 closedStoreYn만 적용
     */
    public ResponseStoreMasterPage findStoresResponse(String storeCode, String storeName, String storeClassification, String companyCode, String channel, String headquartersCode, String businessUnitCode, String branchCode, String useYn, String closedYn, Pageable pageable) {
        ResponseStoreMasterPage response = new ResponseStoreMasterPage();
        try {
            // storeCode가 조직 최상위(사업단 등)이면 BFS로 하위 조직 전체 조회
            Set<String> descendantCodes = null;
            if (StringUtils.hasText(storeCode)) {
                Set<String> descendants = findDescendantStoreCodes(storeCode);
                if (descendants.size() > 1) {
                    descendantCodes = descendants;
                }
            }

            boolean includeClosed = "T".equals(closedYn);

            if (descendantCodes != null) {
                // 조직계층 조회: BFS 결과로 일괄 조회
                List<StoreMaster> allStores = storeMasterRepository.findAllById(descendantCodes);

                // 조직코드 → StoreMaster 매핑 (계층 탐색용)
                Map<String, StoreMaster> storeMap = new HashMap<>();
                for (StoreMaster s : allStores) {
                    storeMap.put(s.getStoreCode(), s);
                }

                // BFS 루트(사업단)의 이름 조회
                String businessUnitName = storeMap.containsKey(storeCode) ? storeMap.get(storeCode).getStoreName() : null;

                List<Dto0_StoreMaster> dtos = allStores.stream()
                        // MegaNet 조직현황 필터: displayYn='T', closedDate='99991231', storeClassification!='01'
                        .filter(s -> "T".equals(s.getDisplayYn())).filter(s -> includeClosed || "99991231".equals(s.getClosedDate())).filter(s -> !"01".equals(s.getStoreClassification())).map(s -> {
                            Dto0_StoreMaster dto = new Dto0_StoreMaster(s);
                            dto.setBusinessUnitName(businessUnitName);
                            // directStoreCode 계층을 따라 올라가며 본부(02)/지점(04)/팀(05) 파생
                            enrichHierarchy(dto, s, storeMap);
                            return dto;
                        }).toList();
                response.setResult(true);
                response.setMessage("조회 성공");
                response.setContent(dtos);
                response.setTotalElements(dtos.size());
                response.setTotalPages(1);
                response.setSize(dtos.size());
                response.setCurrentPage(0);
            } else {
                Specification<StoreMaster> spec = buildStoreSpec(storeCode, storeName, storeClassification, companyCode, channel, headquartersCode, businessUnitCode, branchCode, useYn);
                Page<StoreMaster> page = storeMasterRepository.findAll(spec, pageable);
                List<Dto0_StoreMaster> dtos = page.getContent().stream().map(Dto0_StoreMaster::new).toList();
                response.setResult(true);
                response.setMessage("조회 성공");
                response.setContent(dtos);
                response.setTotalElements(page.getTotalElements());
                response.setTotalPages(page.getTotalPages());
                response.setSize(page.getSize());
                response.setCurrentPage(page.getNumber());
            }
        } catch (Exception e) {
            log.error("점포 목록 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /**
     * 지점연락망 조회 (insaorg:OrgCmpPgm_s)
     * - storeCode: BFS로 하위 점포 전체 탐색, 각 점포의 연락처 조회
     */
    public ResponseGenericPage<Dto0_ContactNetwork.Branch> findBranchContactNetworkResponse(String storeCode) {
        ResponseGenericPage<Dto0_ContactNetwork.Branch> response = new ResponseGenericPage<>();
        try {
            Set<String> descendantCodes = findDescendantStoreCodes(storeCode);
            if (descendantCodes.isEmpty()) {
                response.setResult(true);
                response.setMessage("조회 성공");
                response.setContent(Collections.emptyList());
                response.setTotalElements(0);
                return response;
            }

            // MSSQL 2100 제한 대응
            List<StoreJMDDORCh> allContacts = new ArrayList<>();
            List<String> codeList = new ArrayList<>(descendantCodes);
            for (int i = 0; i < codeList.size(); i += 2000) {
                List<String> chunk = codeList.subList(i, Math.min(i + 2000, codeList.size()));
                allContacts.addAll(storeJMDDORChRepository.findByStoreCodeIn(chunk));
            }

            // StoreMaster 조회 (조직 계층 enrichment)
            Map<String, Dto0_StoreMaster> storeMap = buildStoreMap(descendantCodes);
            // 전체 점포 맵 (directStoreCode 체인 탐색용)
            Map<String, StoreMaster> allStoreMap = new HashMap<>();
            storeMasterRepository.findAll().forEach(s -> allStoreMap.put(s.getStoreCode(), s));

            List<Dto0_ContactNetwork.Branch> dtos = new ArrayList<>();
            for (StoreJMDDORCh contact : allContacts) {
                Dto0_ContactNetwork.Branch dto = new Dto0_ContactNetwork.Branch(contact);
                Dto0_StoreMaster store = storeMap.get(contact.getStoreCode());
                dto.applyStoreMaster(store);
                if (store != null) {
                    // directStoreCode 체인을 타고 올라가며 사업단(01)/본부(02) 찾기
                    String current = store.getDirectStoreCode();
                    int depth = 0;
                    while (StringUtils.hasText(current) && depth < 10) {
                        StoreMaster ancestor = allStoreMap.get(current);
                        if (ancestor == null) break;
                        String cls = ancestor.getStoreClassification();
                        if ("01".equals(cls)) {
                            dto.setBusinessUnitName(ancestor.getStoreName());
                        } else if ("02".equals(cls)) {
                            dto.setHeadquartersName(ancestor.getStoreName());
                        }
                        current = ancestor.getDirectStoreCode();
                        depth++;
                    }
                }
                dtos.add(dto);
            }

            // 본부명 자연 정렬
            dtos.sort(Comparator.comparing(
                    (Dto0_ContactNetwork.Branch d) -> d.getHeadquartersName() != null ? d.getHeadquartersName() : "",
                    naturalOrderComparator()));

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos);
            response.setTotalElements(dtos.size());
            response.setTotalPages(1);
            response.setSize(dtos.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("지점연락망 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /**
     * 사업단연락망 조회 (insaorg:OrgCmpPgm_s1)
     * - 점포_직무담당사업단(StoreJMDDBusinessD) 테이블에 점포코드 컬럼 없음
     * - 직무담당자연락처(JMDDJORCh) 테이블은 DB에 존재하지 않음
     * - MegaNet 원본 SQL 확보 후 테이블 연결 방식 파악 필요 (GA 문의 필요)
     */
    public ResponseGenericPage<Dto0_ContactNetwork.BusinessUnit> findBusinessUnitContactNetworkResponse(String storeCode) {
        ResponseGenericPage<Dto0_ContactNetwork.BusinessUnit> response = new ResponseGenericPage<>();
        response.setResult(false);
        response.setMessage("사업단연락망: 점포_직무담당사업단 테이블에 점포코드 컬럼이 없어 점포 기반 조회 불가. MegaNet 원본 SQL 확보 필요.");
        response.setContent(Collections.emptyList());
        response.setTotalElements(0);
        return response;
    }

    /**
     * 개설/변경/폐점 신청 조회 (insaorg:OrgRequestPgm_s)
     */
    public ResponseGenericPage<Dto1_BranchGSApplication> findBranchGSApplicationResponse(String headquartersCode, String branchCode, String applicationYear, String applicationMonth, String applicationInstallment) {
        ResponseGenericPage<Dto1_BranchGSApplication> response = new ResponseGenericPage<>();
        try {
            Specification<OrganizationSubBranchGSApplication> spec = (root, query, cb) -> {
                List<Predicate> predicates = new ArrayList<>();
                if (StringUtils.hasText(headquartersCode)) {
                    // headquartersCode가 최상위이면 BFS로 하위 조직 조회
                    Set<String> descendants = findDescendantStoreCodes(headquartersCode);
                    if (descendants.size() > 1) {
                        predicates.add(root.get("headquartersCode").in(descendants));
                    } else {
                        predicates.add(cb.equal(root.get("headquartersCode"), headquartersCode));
                    }
                }
                if (StringUtils.hasText(branchCode)) {
                    predicates.add(cb.equal(root.get("branchCode"), branchCode));
                }
                if (StringUtils.hasText(applicationYear)) {
                    predicates.add(cb.equal(root.get("applicationYear"), applicationYear));
                }
                if (StringUtils.hasText(applicationMonth)) {
                    predicates.add(cb.equal(root.get("application"), applicationMonth));
                }
                if (StringUtils.hasText(applicationInstallment)) {
                    predicates.add(cb.equal(root.get("applicationInstallment"), applicationInstallment));
                }
                return cb.and(predicates.toArray(new Predicate[0]));
            };

            List<OrganizationSubBranchGSApplication> entities = gsApplicationRepository.findAll(spec);

            // StoreMaster enrichment for headquartersName, branchName
            Set<String> storeCodes = new HashSet<>();
            for (OrganizationSubBranchGSApplication e : entities) {
                if (StringUtils.hasText(e.getHeadquartersCode())) storeCodes.add(e.getHeadquartersCode());
                if (StringUtils.hasText(e.getBranchCode())) storeCodes.add(e.getBranchCode());
            }
            Map<String, String> storeNameMap = new HashMap<>();
            if (!storeCodes.isEmpty()) {
                storeMasterRepository.findAllById(storeCodes).forEach(s -> storeNameMap.put(s.getStoreCode(), s.getStoreName()));
            }

            Map<String, String> regionNameMap = buildRegionNameMap();
            Map<String, String> headOfficeStatusMap = buildHeadOfficeStatusMap();
            Map<String, String> registrationStatusMap = buildRegistrationStatusMap();
            Map<String, String> associationStatusMap = buildAssociationStatusMap();
            Map<String, String> processingCategoryMap = buildProcessingCategoryMap();
            Map<String, String> processingDetailMap = buildProcessingDetailMap();

            List<Dto1_BranchGSApplication> dtos = entities.stream().map(e -> {
                Dto1_BranchGSApplication dto = new Dto1_BranchGSApplication(e);
                dto.applyStoreNames(storeNameMap.get(e.getHeadquartersCode()), storeNameMap.get(e.getBranchCode()));
                dto.setRegion(regionNameMap.getOrDefault(dto.getRegion(), dto.getRegion()));
                dto.setHeadOfficeStatus(headOfficeStatusMap.getOrDefault(dto.getHeadOfficeStatus(), dto.getHeadOfficeStatus()));
                dto.setRegistrationStatus(registrationStatusMap.getOrDefault(dto.getRegistrationStatus(), dto.getRegistrationStatus()));
                dto.setAssociationStatus(associationStatusMap.getOrDefault(dto.getAssociationStatus(), dto.getAssociationStatus()));
                dto.setProcessingCategory(processingCategoryMap.getOrDefault(dto.getProcessingCategory(), dto.getProcessingCategory()));
                dto.setProcessingDetail(processingDetailMap.getOrDefault(dto.getProcessingDetail(), dto.getProcessingDetail()));
                return dto;
            }).toList();

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos);
            response.setTotalElements(dtos.size());
            response.setTotalPages(1);
            response.setSize(dtos.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("개설/변경/폐점 신청 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /**
     * 협회 지점현황 조회 (insaorg:OrgCmpPgm_HYList)
     * - storeCode: BFS로 하위 점포 탐색, 협회등록 정보 보유 점포 필터
     */
    public ResponseGenericPage<Dto0_AssociationBranchStatus> findAssociationBranchStatusResponse(String storeCode, String associationRegisteredYn) {
        ResponseGenericPage<Dto0_AssociationBranchStatus> response = new ResponseGenericPage<>();
        try {
            Set<String> descendantCodes = findDescendantStoreCodes(storeCode);
            Map<String, Dto0_StoreMaster> storeMap = buildStoreMap(descendantCodes);

            // 소속 설계사수 + 유자격자수 조회
            Map<String, Long> employeeCountMap = new HashMap<>();
            Map<String, Long> qualifiedCountMap = new HashMap<>();
            List<String> codeList = new ArrayList<>(descendantCodes);
            for (int i = 0; i < codeList.size(); i += 2000) {
                List<String> chunk = codeList.subList(i, Math.min(i + 2000, codeList.size()));
                List<Employee> emps = employeeRepository.findByStoreCodeIn(new HashSet<>(chunk));
                for (Employee emp : emps) {
                    if (StringUtils.hasText(emp.getStoreCode())) {
                        employeeCountMap.merge(emp.getStoreCode(), 1L, Long::sum);
                        // 유자격자: 생보사자격 또는 손보사자격에 값이 있는 사원
                        if (StringUtils.hasText(emp.getLifeInsuranceQualification()) || StringUtils.hasText(emp.getNonLifeInsuranceQualification())) {
                            qualifiedCountMap.merge(emp.getStoreCode(), 1L, Long::sum);
                        }
                    }
                }
            }

            // 협회등록지점장 휴대폰 조회
            Set<String> managerCodes = storeMap.values().stream().map(Dto0_StoreMaster::getAssociationBranchManagerCode).filter(StringUtils::hasText).collect(Collectors.toSet());
            Map<String, String> managerMobileMap = new HashMap<>();
            if (!managerCodes.isEmpty()) {
                employeeRepository.findAllById(managerCodes).forEach(e -> {
                    if (StringUtils.hasText(e.getMobile())) {
                        managerMobileMap.put(e.getEmployeeCode(), e.getMobile());
                    }
                });
            }

            // 지역코드 → 지역명 매핑 (간단한 static map)
            Map<String, String> regionNameMap = buildRegionNameMap();

            // 전체 점포 맵 (directStoreCode 체인 탐색용)
            Map<String, StoreMaster> allStoreMap = new HashMap<>();
            storeMasterRepository.findAll().forEach(s -> allStoreMap.put(s.getStoreCode(), s));

            List<Dto0_AssociationBranchStatus> dtos = new ArrayList<>();
            for (Dto0_StoreMaster store : storeMap.values()) {
                // useYn 필터
                if (!"T".equals(store.getUseYn())) continue;
                // 협회등록유무 필터
                if ("T".equals(associationRegisteredYn) && !"T".equals(store.getAssociationRegistrationYn())) continue;

                Dto0_AssociationBranchStatus dto = new Dto0_AssociationBranchStatus(store);
                // org hierarchy enrichment: directStoreCode 체인을 타고 올라가며 사업단(01)/본부(02) 찾기
                String current = store.getDirectStoreCode();
                int depth = 0;
                while (StringUtils.hasText(current) && depth < 10) {
                    StoreMaster ancestor = allStoreMap.get(current);
                    if (ancestor == null) break;
                    String cls = ancestor.getStoreClassification();
                    if ("01".equals(cls)) {
                        dto.setBusinessUnitName(ancestor.getStoreName());
                    } else if ("02".equals(cls)) {
                        dto.setHeadquartersName(ancestor.getStoreName());
                    }
                    current = ancestor.getDirectStoreCode();
                    depth++;
                }
                // region name
                dto.setRegionName(regionNameMap.getOrDefault(store.getRegionCode(), ""));
                // employee count + qualified count
                dto.setDesignerCount(employeeCountMap.getOrDefault(store.getStoreCode(), 0L).intValue());
                dto.setQualifiedCount(qualifiedCountMap.getOrDefault(store.getStoreCode(), 0L).intValue());
                // manager mobile
                if (StringUtils.hasText(store.getAssociationBranchManagerCode())) {
                    dto.setAssociationBranchManagerMobile(managerMobileMap.get(store.getAssociationBranchManagerCode()));
                }

                dtos.add(dto);
            }

            // 본부명 자연 정렬(숫자 포함) → 순서3 정렬
            dtos.sort(Comparator
                    .comparing((Dto0_AssociationBranchStatus d) -> d.getHeadquartersName() != null ? d.getHeadquartersName() : "", naturalOrderComparator())
                    .thenComparing(d -> d.getSortOrder3() != null ? d.getSortOrder3() : "", Comparator.naturalOrder()));

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos);
            response.setTotalElements(dtos.size());
            response.setTotalPages(1);
            response.setSize(dtos.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("협회 지점현황 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /**
     * StoreMaster 일괄 조회 + 사업단/본부 부모 코드도 함께 조회
     */
    private Map<String, Dto0_StoreMaster> buildStoreMap(Set<String> storeCodes) {
        Map<String, Dto0_StoreMaster> map = new HashMap<>();
        storeMasterRepository.findAllById(storeCodes).stream().map(Dto0_StoreMaster::new).forEach(s -> map.put(s.getStoreCode(), s));
        // 부모 코드 추가 조회
        Set<String> parentCodes = new HashSet<>();
        for (Dto0_StoreMaster s : map.values()) {
            if (StringUtils.hasText(s.getBusinessUnitCode())) parentCodes.add(s.getBusinessUnitCode());
            if (StringUtils.hasText(s.getHeadquartersCode())) parentCodes.add(s.getHeadquartersCode());
            if (StringUtils.hasText(s.getTeamCode())) parentCodes.add(s.getTeamCode());
        }
        parentCodes.removeAll(map.keySet());
        if (!parentCodes.isEmpty()) {
            storeMasterRepository.findAllById(parentCodes).stream().map(Dto0_StoreMaster::new).forEach(s -> map.put(s.getStoreCode(), s));
        }
        return map;
    }

    /**
     * 사업단(전산,비품) 목록에 사원명/본부명/지점명 enrichment 추가
     */
    // SY68 항목코드 → 항목명 매핑
    private static final Map<String, String> ITEM_CODE_MAP = Map.ofEntries(
            Map.entry("A", "PC"), Map.entry("B", "모니터"), Map.entry("C", "노트북"),
            Map.entry("D", "서랍장"), Map.entry("E", "USB"), Map.entry("F", "외장하드"),
            Map.entry("G", "프린터"), Map.entry("H", "스캐너"), Map.entry("I", "회선"),
            Map.entry("J", "기타"), Map.entry("K", "제본기")
    );

    // 보험사코드 → 보험사명 매핑 (IS01)
    private static final Map<String, String> ISR_NAME_MAP = Map.ofEntries(
            Map.entry("ISR101", "교보생명"), Map.entry("ISR102", "DB생명"), Map.entry("ISR103", "동양생명"),
            Map.entry("ISR104", "흥국생명"), Map.entry("ISR105", "KDB생명"), Map.entry("ISR106", "미래에셋생명"),
            Map.entry("ISR107", "한화생명"), Map.entry("ISR108", "삼성생명"), Map.entry("ISR109", "AIA생명"),
            Map.entry("ISR110", "ABL생명"), Map.entry("ISR112", "메트라이프"), Map.entry("ISR113", "iM라이프"),
            Map.entry("ISR114", "라이나생명"), Map.entry("ISR116", "NH생명"), Map.entry("ISR117", "푸본현대생명"),
            Map.entry("ISR118", "신한라이프"), Map.entry("ISR119", "KB라이프"), Map.entry("ISR120", "처브라이프생명"),
            Map.entry("ISR121", "푸르덴셜생명"), Map.entry("ISR122", "IBK연금"), Map.entry("ISR124", "카디프생명"),
            Map.entry("ISR126", "하나생명"),
            Map.entry("ISR201", "KB손보"), Map.entry("ISR202", "DB손보"), Map.entry("ISR203", "MG손보"),
            Map.entry("ISR204", "AIG손보"), Map.entry("ISR205", "메리츠화재"), Map.entry("ISR206", "한화손보"),
            Map.entry("ISR207", "현대해상"), Map.entry("ISR208", "흥국화재"), Map.entry("ISR209", "롯데손보"),
            Map.entry("ISR210", "삼성화재"), Map.entry("ISR211", "하나손보"), Map.entry("ISR212", "농협손보"),
            Map.entry("ISR213", "라이나손보")
    );

    public List<Map<String, Object>> enrichEquipmentList(List<StoreAssetEquipmentManagementBusinessD> list) {
        // 사원코드 수집 → 사원 조회
        Set<String> empCodes = new HashSet<>();
        for (var item : list) {
            if (StringUtils.hasText(item.getUseEmployeeCode())) empCodes.add(item.getUseEmployeeCode());
            if (StringUtils.hasText(item.getManagerEmployeeCode())) empCodes.add(item.getManagerEmployeeCode());
        }
        Map<String, Employee> empMap = new HashMap<>();
        if (!empCodes.isEmpty()) {
            List<String> codeList = new ArrayList<>(empCodes);
            for (int i = 0; i < codeList.size(); i += 2000) {
                List<String> chunk = codeList.subList(i, Math.min(i + 2000, codeList.size()));
                employeeRepository.findByEmployeeCodeIn(chunk).forEach(e -> empMap.put(e.getEmployeeCode(), e));
            }
        }

        // 전체 점포 맵
        Map<String, StoreMaster> allStoreMap = new HashMap<>();
        storeMasterRepository.findAll().forEach(s -> allStoreMap.put(s.getStoreCode(), s));

        List<Map<String, Object>> result = new ArrayList<>();
        for (var item : list) {
            Map<String, Object> map = new LinkedHashMap<>();
            map.put("serialNumber", item.getSerialNumber());
            map.put("category", item.getCategory());
            // 구분상세: 보험사코드→보험사명, 점포코드→점포명 변환
            String detailCode = item.getCategoryDetail();
            if ("보험사".equals(item.getCategory())) {
                map.put("categoryDetail", ISR_NAME_MAP.getOrDefault(detailCode, detailCode));
            } else if ("사업단".equals(item.getCategory())) {
                StoreMaster detailStore = allStoreMap.get(detailCode);
                map.put("categoryDetail", detailStore != null ? detailStore.getStoreName() : detailCode);
            } else {
                map.put("categoryDetail", detailCode);
            }
            map.put("categoryDetailCode", detailCode);
            map.put("categoryDetail2", item.getCategoryDetail2());
            // 항목: 코드→명칭 변환
            map.put("item", ITEM_CODE_MAP.getOrDefault(item.getItem(), item.getItem()));
            map.put("assetNumber", item.getAssetNumber());
            map.put("purchaseYearMonth", item.getPurchaseYearMonth());
            map.put("status", item.getStatus());

            // 사용사원 (자산소속/사용자) enrichment
            map.put("useBusinessUnit", item.getAffiliatedBusinessUnit());
            map.put("useEmployeeCode", item.getUseEmployeeCode());
            Employee useEmp = empMap.get(item.getUseEmployeeCode());
            if (useEmp != null) {
                map.put("useEmployeeName", useEmp.getEmployeeName());
                String sc = useEmp.getStoreCode();
                enrichOrgNames(allStoreMap, sc, "use", map);
            }

            map.put("remarks", item.getRemarks());

            // 비품담당자 enrichment
            map.put("managerEmployeeCode", item.getManagerEmployeeCode());
            Employee mgrEmp = empMap.get(item.getManagerEmployeeCode());
            if (mgrEmp != null) {
                map.put("managerEmployeeName", mgrEmp.getEmployeeName());
                String sc = mgrEmp.getStoreCode();
                enrichOrgNames(allStoreMap, sc, "manager", map);
            }
            map.put("managerBusinessUnit", item.getAffiliatedBusinessUnit());

            // 등록/수정 정보
            map.put("registerEmployeeCode", item.getRegisterEmployeeCode());
            map.put("registerDate", item.getRegisterDate());
            map.put("modifyEmployeeCode", item.getModifyEmployeeCode());
            map.put("modifyDate", item.getModifyDate());

            // 보험사 전산신청
            map.put("requestManager", item.getRequestManager());
            map.put("requestManagerPhone", item.getRequestManagerPhone());
            map.put("requestZipCode", item.getRequestZipCode());
            map.put("requestAddress", item.getRequestAddress());
            map.put("requestAddressDetail", item.getRequestAddressDetail());
            map.put("changedZipCode", item.getChangedZipCode());
            map.put("changedAddress", item.getChangedAddress());
            map.put("changedAddressDetail", item.getChangedAddressDetail());
            map.put("insuranceCompanyRequestDate", item.getInsuranceCompanyRequestDate());


            result.add(map);
        }
        return result;
    }

    /**
     * 지점임대차 목록에 사업단명/본부명/지점명/지점장/소속설계사수 enrichment 추가
     */
    public List<Map<String, Object>> enrichRentList(List<StoreRentMaster> list) {
        Map<String, StoreMaster> allStoreMap = new HashMap<>();
        storeMasterRepository.findAll().forEach(s -> allStoreMap.put(s.getStoreCode(), s));

        // 설계사수 계산용: 점포별 재직 사원수
        Map<String, Long> designerCountMap = new HashMap<>();
        employeeRepository.findAll().stream()
                .filter(e -> "재직".equals(e.getEmploymentType()))
                .forEach(e -> {
                    String sc = e.getStoreCode();
                    if (StringUtils.hasText(sc)) {
                        designerCountMap.merge(sc, 1L, Long::sum);
                    }
                });

        List<Map<String, Object>> result = new ArrayList<>();
        for (var item : list) {
            Map<String, Object> map = new LinkedHashMap<>();
            map.put("serialNumber", item.getSerialNumber());
            map.put("storeCode", item.getStoreCode());
            map.put("buildingName", item.getBuildingName());
            map.put("contractStartDate", item.getContractStartDate());
            map.put("contractEndDate", item.getContractEndDate());
            map.put("deposit", item.getDeposit());
            map.put("leaseFee", item.getLeaseFee());
            map.put("maintenanceFee", item.getMaintenanceFee());
            map.put("bondConservation", item.getBondConservation());
            map.put("contractArea", item.getContractArea());
            map.put("exclusiveArea", item.getExclusiveArea());
            map.put("landlord", item.getLandlord());
            map.put("address", item.getAddress());
            map.put("remarks", item.getRemarks());

            // 조직 enrichment
            StoreMaster store = allStoreMap.get(item.getStoreCode());
            if (store != null) {
                map.put("branchName", store.getStoreName());
                // 지점장명 (대표자명)
                map.put("managerName", store.getRepresentativeName());
                // 설계사수
                map.put("designerCount", designerCountMap.getOrDefault(item.getStoreCode(), 0L));
                // 사업단/본부 enrichment
                String current = store.getDirectStoreCode();
                int depth = 0;
                while (StringUtils.hasText(current) && depth < 10) {
                    StoreMaster ancestor = allStoreMap.get(current);
                    if (ancestor == null) break;
                    String cls = ancestor.getStoreClassification();
                    if ("01".equals(cls)) {
                        map.put("businessUnitName", ancestor.getStoreName());
                    } else if ("02".equals(cls)) {
                        map.put("headquartersName", ancestor.getStoreName());
                    }
                    current = ancestor.getDirectStoreCode();
                    depth++;
                }
            }

            result.add(map);
        }
        return result;
    }

    /** storeCode에서 directStoreCode 체인을 타고 사업단/본부/지점 이름을 map에 추가 */
    private void enrichOrgNames(Map<String, StoreMaster> allStoreMap, String storeCode, String prefix, Map<String, Object> map) {
        if (!StringUtils.hasText(storeCode)) return;
        StoreMaster store = allStoreMap.get(storeCode);
        if (store == null) return;

        String hqName = null, branchName = null, buName = null;

        // 자기 자신의 classification 체크
        String cls = store.getStoreClassification();
        if ("01".equals(cls)) {
            buName = store.getStoreName();
        } else if ("02".equals(cls)) {
            hqName = store.getStoreName();
        } else if ("04".equals(cls) || "05".equals(cls) || "06".equals(cls)) {
            branchName = store.getStoreName();
        }

        // directStoreCode 체인을 타고 올라가며 상위 조직 찾기
        String current = store.getDirectStoreCode();
        for (int depth = 0; depth < 10 && StringUtils.hasText(current); depth++) {
            StoreMaster ancestor = allStoreMap.get(current);
            if (ancestor == null) break;
            String aCls = ancestor.getStoreClassification();
            if ("01".equals(aCls) && buName == null) {
                buName = ancestor.getStoreName();
            } else if ("02".equals(aCls) && hqName == null) {
                hqName = ancestor.getStoreName();
            } else if (("04".equals(aCls) || "05".equals(aCls)) && branchName == null) {
                branchName = ancestor.getStoreName();
            }
            current = ancestor.getDirectStoreCode();
        }

        if (buName != null) map.put(prefix + "BusinessUnitName", buName);
        if (hqName != null) map.put(prefix + "HeadquartersName", hqName);
        if (branchName != null) map.put(prefix + "BranchName", branchName);
    }

    /**
     * 자연 정렬 Comparator: 문자열 내 숫자를 수치로 비교 (씨제이1본부 < 씨제이2본부 < 씨제이11본부)
     */
    private Comparator<String> naturalOrderComparator() {
        return (a, b) -> {
            int i = 0, j = 0;
            while (i < a.length() && j < b.length()) {
                char ca = a.charAt(i), cb = b.charAt(j);
                if (Character.isDigit(ca) && Character.isDigit(cb)) {
                    // 숫자 블록 추출 후 수치 비교
                    int numA = 0, numB = 0;
                    while (i < a.length() && Character.isDigit(a.charAt(i))) {
                        numA = numA * 10 + (a.charAt(i) - '0');
                        i++;
                    }
                    while (j < b.length() && Character.isDigit(b.charAt(j))) {
                        numB = numB * 10 + (b.charAt(j) - '0');
                        j++;
                    }
                    if (numA != numB) return Integer.compare(numA, numB);
                } else {
                    if (ca != cb) return Character.compare(ca, cb);
                    i++;
                    j++;
                }
            }
            return Integer.compare(a.length(), b.length());
        };
    }

    private Map<String, String> buildProcessingCategoryMap() {
        Map<String, String> map = new HashMap<>();
        map.put("01", "개설");
        map.put("02", "변경");
        map.put("03", "폐점");
        return map;
    }

    private Map<String, String> buildProcessingDetailMap() {
        Map<String, String> map = new HashMap<>();
        map.put("01001", "개설(등기신청)");
        map.put("01002", "개설(재신청)");
        map.put("02001", "지점명(등기)");
        map.put("02002", "주소(등기)");
        map.put("02003", "지점장");
        map.put("02004", "지점전화번호");
        map.put("03001", "폐점(등기신청)");
        return map;
    }

    private Map<String, String> buildHeadOfficeStatusMap() {
        Map<String, String> map = new HashMap<>();
        map.put("00", "신청");
        map.put("01", "본사승인");
        map.put("02", "반려");
        return map;
    }

    private Map<String, String> buildRegistrationStatusMap() {
        Map<String, String> map = new HashMap<>();
        map.put("00", "미신청");
        map.put("01", "신청");
        map.put("02", "완료");
        map.put("03", "반려");
        return map;
    }

    private Map<String, String> buildAssociationStatusMap() {
        Map<String, String> map = new HashMap<>();
        map.put("00", "신청");
        map.put("01", "완료");
        map.put("02", "반려");
        return map;
    }

    private Map<String, String> buildRegionNameMap() {
        Map<String, String> map = new HashMap<>();
        map.put("01", "서울");
        map.put("02", "부산");
        map.put("03", "인천");
        map.put("04", "대구");
        map.put("05", "광주");
        map.put("06", "대전");
        map.put("07", "울산");
        map.put("08", "경기");
        map.put("09", "강원");
        map.put("10", "충남");
        map.put("11", "충북");
        map.put("12", "전남");
        map.put("13", "충북");
        map.put("14", "충남");
        map.put("15", "전북");
        map.put("16", "전남");
        map.put("17", "경북");
        map.put("18", "경남");
        map.put("19", "제주");
        map.put("20", "세종");
        return map;
    }
}
