package com.appdoggaebi.megaliferootback.hr.service;

import com.appdoggaebi.megaliferootback.common.service.OrgFilterService;
import com.appdoggaebi.megaliferootback.hr.domain.dto.*;
import com.appdoggaebi.megaliferootback.hr.domain.entity.*;
import com.appdoggaebi.megaliferootback.hr.domain.response.*;
import com.appdoggaebi.megaliferootback.hr.repository.*;
import jakarta.persistence.EntityManager;
import jakarta.persistence.criteria.Predicate;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.util.*;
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
    private final StoreChangeHistoryRepository storeChangeHistoryRepository;
    private final StoreDPHistoryRepository storeDPHistoryRepository;
    private final StoreJMDDORChRepository storeJMDDORChRepository;
    private final OrganizationSubBranchGSApplicationRepository gsApplicationRepository;
    private final EntityManager em;

    /**
     * {@inheritDoc}
     */
    @Override
    public Set<String> findDescendantStoreCodes(String storeCode) {
        if (!StringUtils.hasText(storeCode)) return Collections.emptySet();

        List<StoreMaster> allStores = storeMasterRepository.findAll();
        Map<String, List<String>> childrenMap = new HashMap<>();
        for (StoreMaster store : allStores) {
            String parentCode = store.getDirectStoreCode();
            if (parentCode != null && !parentCode.equals(store.getStoreCode())) {
                childrenMap.computeIfAbsent(parentCode, k -> new ArrayList<>()).add(store.getStoreCode());
            }
        }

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
     * {@inheritDoc}
     */
    @Override
    public Set<String> resolveEmployeeCodesByStoreCode(String storeCode) {
        if (!StringUtils.hasText(storeCode)) return null;

        Set<String> descendantCodes = findDescendantStoreCodes(storeCode);
        List<Employee> employees = employeeRepository.findByStoreCodeIn(descendantCodes);
        return employees.stream().map(Employee::getEmployeeCode).collect(Collectors.toSet());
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
            List<DtoStoreMaster> dtos = getOrgTree().stream().map(DtoStoreMaster::new).toList();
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
            List<DtoStoreMaster> dtos = findByParentStoreCode(directStoreCode).stream().map(DtoStoreMaster::new).toList();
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
                DtoStoreMaster dto = new DtoStoreMaster(entity);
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
     * 보험사지점코드관리(본사) 조회
     * - storeCode: 조직필터 (하위 점포 BFS 탐색)
     * - closedYn: 폐쇄포함 여부 (T=전체, F/null=사용중만)
     */
    public ResponseInsuranceBranchCodePage findInsuranceBranchCodesResponse(String storeCode, String insuranceCompanyCode, String closedYn) {
        ResponseInsuranceBranchCodePage response = new ResponseInsuranceBranchCodePage();
        try {
            // 1. 하위 점포 코드 BFS 탐색
            Set<String> descendantCodes = findDescendantStoreCodes(storeCode);

            // 2. 점포코드 IN 쿼리 (MSSQL 2100 파라미터 제한 대응)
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
            Map<String, DtoStoreMaster> allStoreMap = storeMasterRepository.findAllById(descendantCodes).stream().map(DtoStoreMaster::new).collect(Collectors.toMap(DtoStoreMaster::getStoreCode, Function.identity(), (a, b) -> a));
            // 사업단/본부 이름 조회를 위해 추가 코드 수집
            Set<String> parentCodes = new HashSet<>();
            for (DtoStoreMaster s : allStoreMap.values()) {
                if (StringUtils.hasText(s.getBusinessUnitCode())) parentCodes.add(s.getBusinessUnitCode());
                if (StringUtils.hasText(s.getHeadquartersCode())) parentCodes.add(s.getHeadquartersCode());
            }
            parentCodes.removeAll(allStoreMap.keySet());
            if (!parentCodes.isEmpty()) {
                storeMasterRepository.findAllById(parentCodes).stream().map(DtoStoreMaster::new).forEach(s -> allStoreMap.put(s.getStoreCode(), s));
            }

            // 4. 점포 필터: useYn='T' (사용중) 점포만 + 폐쇄여부
            boolean includeClosedStores = "T".equals(closedYn);

            // 5. 보험사코드→보험사명 매핑 (증번관리 테이블)
            Map<String, String> insuranceNameMap = buildInsuranceCompanyNameMap();

            // 6. 조직 계층 트리워크 준비: storeCode → 본부/사업단 조상 찾기
            // directStoreCode 체인을 따라 class='02'(본부), class='01'(사업단) 조상 검색
            Map<String, String> storeToHqName = new HashMap<>();
            Map<String, String> storeToBuName = new HashMap<>();
            for (DtoStoreMaster s : allStoreMap.values()) {
                String code = s.getStoreCode();
                String hqName = null;
                String buName = null;
                // 이미 headquartersCode가 있으면 사용
                if (StringUtils.hasText(s.getHeadquartersCode())) {
                    DtoStoreMaster hq = allStoreMap.get(s.getHeadquartersCode());
                    if (hq != null) hqName = hq.getStoreName();
                }
                // 없으면 directStoreCode 체인 워크
                if (hqName == null || buName == null) {
                    String cur = code;
                    Set<String> visited = new HashSet<>();
                    while (cur != null && visited.add(cur)) {
                        DtoStoreMaster parent = allStoreMap.get(cur);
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
            List<DtoInsuranceBranchCode> dtos = new ArrayList<>();
            for (StoreOSSRegistrationBranchCode entity : allResults) {
                DtoStoreMaster store = allStoreMap.get(entity.getStoreCode());
                // 사용여부 필터: useYn='T'인 점포만 표시
                if (store != null && !"T".equals(store.getUseYn())) {
                    continue;
                }
                // 폐쇄 필터: closedYn=T가 아니면 폐점 점포 제외
                if (!includeClosedStores && store != null && "T".equals(store.getClosedStoreYn())) {
                    continue;
                }

                DtoInsuranceBranchCode dto = new DtoInsuranceBranchCode(entity);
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

    /**
     * 점포변경이력 조회 (Response)
     */
    public ResponseStoreChangeHistoryPage findStoreChangeHistoryResponse(String storeCode) {
        ResponseStoreChangeHistoryPage response = new ResponseStoreChangeHistoryPage();
        try {
            List<DtoStoreChangeHistory> dtos = storeChangeHistoryRepository.findByStoreCodeOrderByColUnnamedAsc(storeCode).stream().map(DtoStoreChangeHistory::new).toList();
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
            List<DtoStoreDPHistory> dtos = storeDPHistoryRepository.findByStoreCodeOrderBySerialNumberAsc(storeCode).stream().map(DtoStoreDPHistory::new).toList();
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

                // 조직코드 → 조직명 매핑 (enrichment용)
                Map<String, String> storeNameMap = new HashMap<>();
                for (StoreMaster s : allStores) {
                    storeNameMap.put(s.getStoreCode(), s.getStoreName());
                }

                // BFS 루트(사업단)의 이름 조회
                String businessUnitName = storeNameMap.get(storeCode);

                List<DtoStoreMaster> dtos = allStores.stream()
                        // MegaNet 조직현황 필터: displayYn='T', closedDate='99991231', storeClassification!='01'
                        .filter(s -> "T".equals(s.getDisplayYn())).filter(s -> includeClosed || "99991231".equals(s.getClosedDate())).filter(s -> !"01".equals(s.getStoreClassification())).map(s -> {
                            DtoStoreMaster dto = new DtoStoreMaster(s);
                            dto.setBusinessUnitName(businessUnitName);
                            dto.setHeadquartersName(storeNameMap.get(s.getHeadquartersCode()));
                            dto.setSubBranchName(storeNameMap.get(s.getSubBranchCode()));
                            dto.setTeamName(storeNameMap.get(s.getTeamCode()));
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
                List<DtoStoreMaster> dtos = page.getContent().stream().map(DtoStoreMaster::new).toList();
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
    public ResponseGenericPage<DtoBranchContactNetwork> findBranchContactNetworkResponse(String storeCode) {
        ResponseGenericPage<DtoBranchContactNetwork> response = new ResponseGenericPage<>();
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
            Map<String, DtoStoreMaster> storeMap = buildStoreMap(descendantCodes);

            List<DtoBranchContactNetwork> dtos = new ArrayList<>();
            for (StoreJMDDORCh contact : allContacts) {
                DtoBranchContactNetwork dto = new DtoBranchContactNetwork(contact);
                DtoStoreMaster store = storeMap.get(contact.getStoreCode());
                dto.applyStoreMaster(store);
                if (store != null) {
                    DtoStoreMaster buStore = storeMap.get(store.getBusinessUnitCode());
                    if (buStore != null) dto.setBusinessUnitName(buStore.getStoreName());
                    DtoStoreMaster hqStore = storeMap.get(store.getHeadquartersCode());
                    if (hqStore != null) dto.setHeadquartersName(hqStore.getStoreName());
                    DtoStoreMaster teamStore = storeMap.get(store.getTeamCode());
                    if (teamStore != null) dto.setCenterTeam(teamStore.getStoreName());
                }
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
    public ResponseGenericPage<DtoBusinessUnitContactNetwork> findBusinessUnitContactNetworkResponse(String storeCode) {
        ResponseGenericPage<DtoBusinessUnitContactNetwork> response = new ResponseGenericPage<>();
        response.setResult(false);
        response.setMessage("사업단연락망: 점포_직무담당사업단 테이블에 점포코드 컬럼이 없어 점포 기반 조회 불가. MegaNet 원본 SQL 확보 필요.");
        response.setContent(Collections.emptyList());
        response.setTotalElements(0);
        return response;
    }

    /**
     * 개설/변경/폐점 신청 조회 (insaorg:OrgRequestPgm_s)
     */
    public ResponseGenericPage<DtoBranchGSApplication> findBranchGSApplicationResponse(String headquartersCode, String branchCode, String applicationYear, String applicationMonth) {
        ResponseGenericPage<DtoBranchGSApplication> response = new ResponseGenericPage<>();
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

            List<DtoBranchGSApplication> dtos = entities.stream().map(e -> {
                DtoBranchGSApplication dto = new DtoBranchGSApplication(e);
                dto.applyStoreNames(storeNameMap.get(e.getHeadquartersCode()), storeNameMap.get(e.getBranchCode()));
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
    public ResponseGenericPage<DtoAssociationBranchStatus> findAssociationBranchStatusResponse(String storeCode, String associationRegisteredYn) {
        ResponseGenericPage<DtoAssociationBranchStatus> response = new ResponseGenericPage<>();
        try {
            Set<String> descendantCodes = findDescendantStoreCodes(storeCode);
            Map<String, DtoStoreMaster> storeMap = buildStoreMap(descendantCodes);

            // 소속 설계사수 조회: 각 점포별 Employee 수
            Map<String, Long> employeeCountMap = new HashMap<>();
            List<String> codeList = new ArrayList<>(descendantCodes);
            for (int i = 0; i < codeList.size(); i += 2000) {
                List<String> chunk = codeList.subList(i, Math.min(i + 2000, codeList.size()));
                List<Employee> emps = employeeRepository.findByStoreCodeIn(new HashSet<>(chunk));
                for (Employee emp : emps) {
                    if (StringUtils.hasText(emp.getStoreCode())) {
                        employeeCountMap.merge(emp.getStoreCode(), 1L, Long::sum);
                    }
                }
            }

            // 협회등록지점장 휴대폰 조회
            Set<String> managerCodes = storeMap.values().stream().map(DtoStoreMaster::getAssociationBranchManagerCode).filter(StringUtils::hasText).collect(Collectors.toSet());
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

            List<DtoAssociationBranchStatus> dtos = new ArrayList<>();
            for (DtoStoreMaster store : storeMap.values()) {
                // useYn 필터
                if (!"T".equals(store.getUseYn())) continue;
                // 협회등록유무 필터
                if ("T".equals(associationRegisteredYn) && !"T".equals(store.getAssociationRegistrationYn())) continue;

                DtoAssociationBranchStatus dto = new DtoAssociationBranchStatus(store);
                // org hierarchy enrichment
                DtoStoreMaster buStore = storeMap.get(store.getBusinessUnitCode());
                if (buStore != null) dto.setBusinessUnitName(buStore.getStoreName());
                DtoStoreMaster hqStore = storeMap.get(store.getHeadquartersCode());
                if (hqStore != null) dto.setHeadquartersName(hqStore.getStoreName());
                // region name
                dto.setRegionName(regionNameMap.getOrDefault(store.getRegionCode(), ""));
                // employee count
                dto.setDesignerCount(employeeCountMap.getOrDefault(store.getStoreCode(), 0L).intValue());
                // manager mobile
                if (StringUtils.hasText(store.getAssociationBranchManagerCode())) {
                    dto.setAssociationBranchManagerMobile(managerMobileMap.get(store.getAssociationBranchManagerCode()));
                }

                dtos.add(dto);
            }

            // 순서3으로 정렬
            dtos.sort(Comparator.comparing(d -> d.getSortOrder3() != null ? d.getSortOrder3() : "", Comparator.naturalOrder()));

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
    private Map<String, DtoStoreMaster> buildStoreMap(Set<String> storeCodes) {
        Map<String, DtoStoreMaster> map = new HashMap<>();
        storeMasterRepository.findAllById(storeCodes).stream().map(DtoStoreMaster::new).forEach(s -> map.put(s.getStoreCode(), s));
        // 부모 코드 추가 조회
        Set<String> parentCodes = new HashSet<>();
        for (DtoStoreMaster s : map.values()) {
            if (StringUtils.hasText(s.getBusinessUnitCode())) parentCodes.add(s.getBusinessUnitCode());
            if (StringUtils.hasText(s.getHeadquartersCode())) parentCodes.add(s.getHeadquartersCode());
            if (StringUtils.hasText(s.getTeamCode())) parentCodes.add(s.getTeamCode());
        }
        parentCodes.removeAll(map.keySet());
        if (!parentCodes.isEmpty()) {
            storeMasterRepository.findAllById(parentCodes).stream().map(DtoStoreMaster::new).forEach(s -> map.put(s.getStoreCode(), s));
        }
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
