package com.appdoggaebi.megaliferootback.system.service;

import com.appdoggaebi.megaliferootback.common.service.ClosingDataProvider;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingEmployeeMaster;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingStoreMaster;
import com.appdoggaebi.megaliferootback.system.repository.SyClosingEmployeeMasterQdslRepository;
import com.appdoggaebi.megaliferootback.system.repository.SyClosingStoreMasterQdslRepository;
import jakarta.annotation.PostConstruct;
import lombok.Getter;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.*;
import java.util.stream.Collectors;
import java.util.LinkedHashMap;

/**
 * 마감 데이터 인메모리 캐시 서비스
 *
 * 앱 시작 시 SY_마감_점포마스터 / SY_마감_사원마스터 최신 월도를 전부 로드하여
 * 매 API 호출마다 반복되는 DB 조회를 제거한다.
 *
 * - 점포 ~6,000건, 사원 ~38,000건 (총 ~17MB)
 * - BFS 조직탐색 8곳 중복구현 → 이 서비스의 getOrgStoreCodes() 하나로 통합
 * - 갱신: 월 1회 마감 데이터 변경 시 refresh() 호출
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class ClosingDataCacheService implements ClosingDataProvider {

    private final SyClosingStoreMasterQdslRepository closingStoreRepository;
    private final SyClosingEmployeeMasterQdslRepository closingEmployeeRepository;
    private final com.appdoggaebi.megaliferootback.system.repository.SyStoreInfoChangeHistoryNEWQdslRepository storeInfoChangeHistoryRepository;
    private final jakarta.persistence.EntityManager entityManager;

    /** 메가라이프 점포코드 (사업단 최상위) */
    private static final String MEGALIFE_STORE_CODE = "0000000010";
    /**
     * 메가라이프 전용 모드 — 단일 스위치. true 면 조직필터의 blank storeCode 를 메가라이프로 강제하여
     * 전 회사 데이터 노출을 차단한다. 원복: application.yml 의 megalife.only=false.
     */
    @Value("${megalife.only:false}")
    private boolean megalifeOnly;

    /** blank storeCode → 메가라이프 치환 (모드 OFF면 입력 그대로). 조직필터 안전망. */
    @Override
    public String resolveStoreCode(String storeCode) {
        if (megalifeOnly && (storeCode == null || storeCode.isBlank())) return MEGALIFE_STORE_CODE;
        return storeCode;
    }

    // ── 캐시 데이터 ──
    private volatile String latestMonth;
    /**
     * -- GETTER --
     * 점포 Map 전체 (배치 enrichment용)
     */
    @Getter
    private volatile Map<String, SyClosingStoreMaster> storeMap = Collections.emptyMap();           // 점포코드 → 점포정보
    /**
     * -- GETTER --
     * 사원 Map 전체 (배치 enrichment용)
     */
    @Getter
    private volatile Map<String, SyClosingEmployeeMaster> employeeMap = Collections.emptyMap();     // 사원코드 → 사원정보
    private volatile Map<String, List<String>> parentToChildrenMap = Collections.emptyMap();        // 부모점포 → 자식점포 목록
    private volatile Map<String, Set<String>> storeToEmployeesMap = Collections.emptyMap();         // 점포코드 → 소속사원코드 Set

    @PostConstruct
    public void init() {
        long t0 = System.currentTimeMillis();
        int maxRetries = 3;
        for (int attempt = 1; attempt <= maxRetries; attempt++) {
            try {
                refresh();
                log.info("[ClosingDataCache] 초기화 완료: {}ms, 점포={}건, 사원={}건, 월도={} (attempt={})",
                        System.currentTimeMillis() - t0, storeMap.size(), employeeMap.size(), latestMonth, attempt);
                return;
            } catch (Exception e) {
                log.warn("[ClosingDataCache] 초기화 실패 (attempt {}/{}): {}", attempt, maxRetries, e.getMessage());
                if (attempt == maxRetries) {
                    log.error("[ClosingDataCache] 최대 재시도 횟수 초과 — 빈 캐시로 시작합니다", e);
                    // 빈 캐시로 시작 — API 호출 시 lazy refresh 가능
                    this.latestMonth = "202604";
                } else {
                    try { Thread.sleep(2000L * attempt); } catch (InterruptedException ie) { Thread.currentThread().interrupt(); }
                }
            }
        }
    }

    /**
     * 캐시 전체 갱신 — 마감 데이터 변경 시 호출
     */
    @Transactional(readOnly = true)
    public synchronized void refresh() {
        // 1. 최신 월도 조회
        String month = closingStoreRepository.findLatestPerformanceMonth().orElse(null);
        if (month == null) {
            String empMonth = closingEmployeeRepository.findMaxPerformanceMonth();
            month = empMonth != null ? empMonth : "202604";
        }
        this.latestMonth = month;

        // 2. 점포마스터 로드
        List<SyClosingStoreMaster> stores = closingStoreRepository.search(month);
        Map<String, SyClosingStoreMaster> newStoreMap = new HashMap<>(stores.size());
        Map<String, List<String>> newParentToChildren = new HashMap<>();
        for (SyClosingStoreMaster s : stores) {
            // 시작년월이 업적년월 이후인 점포는 해당 시점에 아직 미존재 → BFS에서 제외
            String startMonth = s.getColUnnamed3();
            if (startMonth != null && startMonth.compareTo(month) > 0) continue;

            newStoreMap.put(s.getStoreCode(), s);
            if (s.getDirectStoreCode() != null && !s.getDirectStoreCode().equals(s.getStoreCode())) {
                newParentToChildren.computeIfAbsent(s.getDirectStoreCode(), k -> new ArrayList<>())
                        .add(s.getStoreCode());
            }
        }
        this.storeMap = newStoreMap;
        this.parentToChildrenMap = newParentToChildren;

        // 3. 사원마스터 로드
        List<SyClosingEmployeeMaster> employees = closingEmployeeRepository.search(month, null, null, null);
        Map<String, SyClosingEmployeeMaster> newEmpMap = new HashMap<>(employees.size());
        Map<String, Set<String>> newStoreToEmps = new HashMap<>();
        for (SyClosingEmployeeMaster e : employees) {
            newEmpMap.put(e.getEmployeeCode(), e);
            if (e.getDirectStoreCode() != null) {
                newStoreToEmps.computeIfAbsent(e.getDirectStoreCode(), k -> new HashSet<>())
                        .add(e.getEmployeeCode());
            }
        }
        this.employeeMap = newEmpMap;
        this.storeToEmployeesMap = newStoreToEmps;
    }

    // ── 조회 메서드 ──

    /** 최신 마감 월도 */
    public String getLatestMonth() {
        return latestMonth;
    }

    /** 점포명 조회 */
    public String getStoreName(String storeCode) {
        SyClosingStoreMaster s = storeMap.get(storeCode);
        return s != null ? s.getStoreName() : null;
    }

    /** 점포 정보 조회 */
    public SyClosingStoreMaster getStore(String storeCode) {
        return storeMap.get(storeCode);
    }

    /** 사원 정보 조회 */
    public SyClosingEmployeeMaster getEmployee(String employeeCode) {
        return employeeMap.get(employeeCode);
    }

    /** 사원명 조회 */
    public String getEmployeeName(String employeeCode) {
        SyClosingEmployeeMaster e = employeeMap.get(employeeCode);
        return e != null ? e.getEmployeeName() : null;
    }

    /** 사원의 재직구분명 조회 (위촉/해촉 등) */
    @Override
    public String getEmploymentTypeName(String employeeCode) {
        SyClosingEmployeeMaster e = employeeMap.get(employeeCode);
        return e != null ? e.getEmploymentTypeName() : null;
    }

    /** 사원의 권한명 조회 (FC 등) */
    @Override
    public String getAuthorityName(String employeeCode) {
        SyClosingEmployeeMaster e = employeeMap.get(employeeCode);
        return e != null ? e.getName2() : null;
    }

    /** 사원의 조직 정보 (사업단명, 본부명, 지점명, 센터명, 팀명) */
    public OrgInfo getOrgInfo(String employeeCode) {
        SyClosingEmployeeMaster e = employeeMap.get(employeeCode);
        if (e == null) return null;
        return new OrgInfo(
                e.getBusinessUnitName(),
                e.getHeadquartersName(),
                e.getSubBranchName(),
                e.getName(),  // 센터명
                e.getTeamName()
        );
    }

    /** 사원의 재직 여부 */
    public boolean isActive(String employeeCode) {
        SyClosingEmployeeMaster e = employeeMap.get(employeeCode);
        if (e == null) return false;
        String yn = e.getResignedYn();
        return !"Y".equals(yn) && !"T".equals(yn);
    }

    /** 사원의 직급명 */
    public String getPositionName(String employeeCode) {
        SyClosingEmployeeMaster e = employeeMap.get(employeeCode);
        return e != null ? e.getPositionGradeName() : null;
    }

    // ── 조직 탐색 (인메모리 BFS) ──

    /**
     * 하위 점포코드 전체 (BFS) — 자기 자신 포함
     * 기존 8곳 중복 BFS 구현을 대체
     */
    @Override
    public Set<String> getOrgStoreCodes(String storeCode) {
        storeCode = resolveStoreCode(storeCode);
        Set<String> result = new HashSet<>();
        if (storeCode == null) return result;
        Deque<String> queue = new ArrayDeque<>();
        queue.add(storeCode);
        while (!queue.isEmpty()) {
            String current = queue.poll();
            if (!result.add(current)) continue;
            List<String> children = parentToChildrenMap.getOrDefault(current, Collections.emptyList());
            for (String child : children) {
                if (!result.contains(child)) {
                    queue.add(child);
                }
            }
        }
        return result;
    }

    /**
     * 하위 조직 소속 사원코드 Set
     * @param includeRetired true=퇴직 포함, false=재직만
     */
    @Override
    public Set<String> getOrgEmployeeCodes(String storeCode, boolean includeRetired) {
        // 메가라이프(사업단 최상위)이면 활성 점포 BFS 결과 사용 (비활성 점포 소속 퇴직자는 계약이 수금이관됨)
        Set<String> descendants = getOrgStoreCodes(storeCode);
        Set<String> result = new HashSet<>();
        for (String sc : descendants) {
            Set<String> emps = storeToEmployeesMap.getOrDefault(sc, Collections.emptySet());
            if (includeRetired) {
                result.addAll(emps);
            } else {
                for (String empCode : emps) {
                    if (isActive(empCode)) {
                        result.add(empCode);
                    }
                }
            }
        }
        return result;
    }

    /** 하위 조직 소속 사원코드 (재직만) */
    public Set<String> getOrgEmployeeCodes(String storeCode) {
        return getOrgEmployeeCodes(storeCode, false);
    }

    /** 점포코드 → 점포명 Map (enrichment용) */
    public Map<String, String> getStoreNameMap() {
        return storeMap.entrySet().stream()
                .collect(Collectors.toMap(Map.Entry::getKey, e -> e.getValue().getStoreName(), (a, b) -> a));
    }

    /** 보험사코드 → 보험사명 Map (SY_HRCODE CL_CODE='IS01') */
    public Map<String, String> getInsurerNameMap() {
        try {
            @SuppressWarnings("unchecked")
            List<Object[]> rows = entityManager.createNativeQuery(
                    "SELECT CD_CODE, NM_CODE FROM SY_HRCODE WITH (NOLOCK) WHERE CL_CODE = 'IS01' AND CD_CODE != '*'")
                    .getResultList();
            Map<String, String> map = new java.util.HashMap<>();
            for (Object[] r : rows) {
                map.put((String) r[0], (String) r[1]);
            }
            return map;
        } catch (Exception e) {
            return java.util.Collections.emptyMap();
        }
    }

    // ── 특정 월도 조회 (캐시 월도와 다를 때 DB 조회) ──

    /**
     * 특정 월도의 하위 점포코드 (자기 자신 포함, BFS).
     * 캐시된 월도와 같으면 인메모리 캐시를 그대로 반환 (fast path).
     */
    public Set<String> getOrgStoreCodesForMonth(String storeCode, String performanceMonth) {
        storeCode = resolveStoreCode(storeCode);
        if (storeCode == null) return Collections.emptySet();
        if (performanceMonth == null || performanceMonth.equals(latestMonth)) {
            return getOrgStoreCodes(storeCode);
        }
        // DB 조회 → BFS
        Map<String, List<String>> ptc = buildParentToChildrenMap(performanceMonth);
        return bfsFromMap(storeCode, ptc);
    }

    /**
     * 특정 월도의 하위 조직 소속 재직 사원 엔티티 목록 (DB 조회).
     * 재적인원 계산용 — 사원코드 + 조직정보(사업단명, 본부명 등) 포함.
     */
    public List<SyClosingEmployeeMaster> getOrgEmployeesForMonth(String storeCode, String performanceMonth) {
        return getOrgEmployeesForMonth(storeCode, performanceMonth, null);
    }

    /**
     * 특정 월도의 하위 조직 소속 재직 사원 엔티티 목록 (DB 조회).
     * @param employeeType 사원구분 필터 (예: "영업사원") — null이면 전체
     */
    public List<SyClosingEmployeeMaster> getOrgEmployeesForMonth(String storeCode, String performanceMonth, String employeeType) {
        storeCode = resolveStoreCode(storeCode);
        if (storeCode == null || performanceMonth == null) return Collections.emptyList();
        Set<String> storeCodes = getOrgStoreCodesForMonth(storeCode, performanceMonth);
        if (storeCodes.isEmpty()) return Collections.emptyList();
        List<SyClosingEmployeeMaster> result = closingEmployeeRepository.search(performanceMonth, storeCodes, null, true);
        if (employeeType != null && !employeeType.isEmpty()) {
            result = result.stream()
                    .filter(e -> employeeType.equals(e.getEmployeeType()))
                    .collect(java.util.stream.Collectors.toList());
        }
        return result;
    }

    /**
     * 특정 월도의 하위 조직 소속 사원 엔티티 목록 — 퇴직자 포함 (DB 조회).
     * F_재적기준 퇴직일자 기반 필터용 — 퇴직여부='T'인 사원도 포함하여 반환.
     */
    public List<SyClosingEmployeeMaster> getOrgEmployeesForMonthIncludeRetired(String storeCode, String performanceMonth, String employeeType) {
        storeCode = resolveStoreCode(storeCode);
        if (storeCode == null || performanceMonth == null) return Collections.emptyList();
        Set<String> storeCodes = getOrgStoreCodesForMonth(storeCode, performanceMonth);
        if (storeCodes.isEmpty()) return Collections.emptyList();
        List<SyClosingEmployeeMaster> result = closingEmployeeRepository.search(performanceMonth, storeCodes, null, null); // activeOnly=null → 전체
        if (employeeType != null && !employeeType.isEmpty()) {
            result = result.stream()
                    .filter(e -> employeeType.equals(e.getEmployeeType()))
                    .collect(java.util.stream.Collectors.toList());
        }
        return result;
    }

    /**
     * 월도 범위의 하위 조직 소속 재직 사원 엔티티 목록 (DISTINCT by employeeCode).
     * 복수 월도에 걸친 재적인원 계산용 — 1회 DB 쿼리 후 사원코드 기준 중복 제거.
     * 동일 사원이 여러 월도에 존재하면 마지막 월도의 엔티티(최신 조직정보)를 사용.
     */
    public List<SyClosingEmployeeMaster> getOrgEmployeesForMonthRange(
            String storeCode, String monthFrom, String monthTo) {
        return getOrgEmployeesForMonthRange(storeCode, monthFrom, monthTo, null);
    }

    /**
     * 월도 범위의 하위 조직 소속 재직 사원 엔티티 목록 (DISTINCT by employeeCode).
     * @param employeeType 사원구분 필터 (예: "영업사원") — null이면 전체
     */
    public List<SyClosingEmployeeMaster> getOrgEmployeesForMonthRange(
            String storeCode, String monthFrom, String monthTo, String employeeType) {
        storeCode = resolveStoreCode(storeCode);
        if (storeCode == null || monthFrom == null || monthTo == null) return Collections.emptyList();

        // 전체 월도의 점포 계층 합집합 (조직 변경 반영)
        Set<String> allDescendants = new HashSet<>();
        List<String> months = generateMonthRange(monthFrom, monthTo);
        for (String month : months) {
            allDescendants.addAll(getOrgStoreCodesForMonth(storeCode, month));
        }
        if (allDescendants.isEmpty()) return Collections.emptyList();

        // 1회 DB 쿼리: 월도 범위 + 점포 IN + 사원구분
        List<SyClosingEmployeeMaster> all = closingEmployeeRepository
                .searchByMonthRange(monthFrom, monthTo, allDescendants, true, employeeType);

        // 사원코드 기준 DISTINCT (마지막 월도 = 최신 조직정보 우선)
        Map<String, SyClosingEmployeeMaster> distinct = new LinkedHashMap<>();
        for (SyClosingEmployeeMaster e : all) {
            distinct.merge(e.getEmployeeCode(), e, (old, nw) ->
                    nw.getPerformanceMonth().compareTo(old.getPerformanceMonth()) >= 0 ? nw : old);
        }

        log.info("[ClosingDataCache] getOrgEmployeesForMonthRange: {}-{}, 점포={}개, DB={}건, DISTINCT={}명, 사원구분={}",
                monthFrom, monthTo, allDescendants.size(), all.size(), distinct.size(), employeeType);
        return new ArrayList<>(distinct.values());
    }

    /**
     * 특정 월도의 하위 조직 사원코드 Set (DB 조회).
     * 캐시된 월도와 같으면 인메모리 캐시를 그대로 반환 (fast path).
     */
    public Set<String> getOrgEmployeeCodesForMonth(String storeCode, String performanceMonth, boolean includeRetired) {
        storeCode = resolveStoreCode(storeCode);
        if (storeCode == null) return Collections.emptySet();
        if (performanceMonth == null || performanceMonth.equals(latestMonth)) {
            return getOrgEmployeeCodes(storeCode, includeRetired);
        }
        Set<String> descendants = getOrgStoreCodesForMonth(storeCode, performanceMonth);
        if (descendants.isEmpty()) return Collections.emptySet();
        List<String> empCodeList = closingEmployeeRepository
                .searchEmployeeCodesByDirectStore(performanceMonth, descendants, includeRetired ? null : true);
        Set<String> result = new HashSet<>(empCodeList);
        // directStoreCode가 빈값인 사원 포함 (점포 미배정 상태지만 해당 월도에 존재하는 사원)
        // 메가라이프(0000000010) 조회 시에만 적용 — 하위 조직 조회 시에는 소속 불명이므로 제외
        if ("0000000010".equals(storeCode)) {
            List<String> unassigned = closingEmployeeRepository
                    .searchEmployeeCodesWithEmptyDirectStore(performanceMonth, includeRetired ? null : true);
            result.addAll(unassigned);
        }
        return result;
    }

    /**
     * 월도 범위의 하위 조직 사원코드 합집합 (1회 쿼리).
     * 캐시된 월도가 범위 내에 포함되면 캐시 결과와 DB 결과를 합산.
     */
    public Set<String> getOrgEmployeeCodesForMonthRange(String storeCode, String monthFrom, String monthTo, boolean includeRetired) {
        storeCode = resolveStoreCode(storeCode);
        if (storeCode == null) return Collections.emptySet();

        // 캐시 월도가 범위 내이면 캐시 활용
        Set<String> result = new HashSet<>();
        if (latestMonth != null && latestMonth.compareTo(monthFrom) >= 0 && latestMonth.compareTo(monthTo) <= 0) {
            result.addAll(getOrgEmployeeCodes(storeCode, includeRetired));
        }

        // 전체 월도의 점포 계층 합집합 (조직 변경 반영)
        Set<String> allDescendants = new HashSet<>();
        List<String> months = generateMonthRange(monthFrom, monthTo);
        for (String month : months) {
            allDescendants.addAll(getOrgStoreCodesForMonth(storeCode, month));
        }

        // DB에서 범위 전체 조회 (DISTINCT로 중복 제거됨)
        List<String> dbCodes = closingEmployeeRepository
                .searchEmployeeCodesByDirectStoreRange(monthFrom, monthTo, allDescendants, includeRetired ? null : true);
        result.addAll(dbCodes);

        // 메가라이프(사업단 최상위)이면 점포 미배정 사원도 포함
        if ("0000000010".equals(storeCode)) {
            List<String> unassigned = closingEmployeeRepository
                    .searchEmployeeCodesWithEmptyDirectStoreRange(monthFrom, monthTo, includeRetired ? null : true);
            result.addAll(unassigned);
        }

        log.info("[ClosingDataCache] getOrgEmployeeCodesForMonthRange: {}-{}, 점포={}개, 사원={}명",
                monthFrom, monthTo, allDescendants.size(), result.size());
        return result;
    }

    /** 월도 범위 생성 (YYYYMM) */
    private List<String> generateMonthRange(String from, String to) {
        List<String> months = new ArrayList<>();
        int y = Integer.parseInt(from.substring(0, 4));
        int m = Integer.parseInt(from.substring(4, 6));
        while (true) {
            String month = String.format("%04d%02d", y, m);
            if (month.compareTo(to) > 0) break;
            months.add(month);
            m++;
            if (m > 12) { m = 1; y++; }
        }
        return months;
    }

    /** DB에서 특정 월도의 부모→자식 맵 빌드 (경량 프로젝션) */
    private Map<String, List<String>> buildParentToChildrenMap(String performanceMonth) {
        List<String[]> hierarchy = closingStoreRepository.searchStoreHierarchy(performanceMonth);
        Map<String, List<String>> ptc = new HashMap<>();
        for (String[] s : hierarchy) {
            // s[0]=storeCode, s[1]=directStoreCode, s[2]=useYn
            if (!"F".equals(s[2]) && s[1] != null && !s[1].equals(s[0])) {
                ptc.computeIfAbsent(s[1], k -> new ArrayList<>()).add(s[0]);
            }
        }
        return ptc;
    }

    /** 부모→자식 맵 기반 BFS (인메모리) */
    private Set<String> bfsFromMap(String storeCode, Map<String, List<String>> ptc) {
        Set<String> result = new HashSet<>();
        Deque<String> queue = new ArrayDeque<>();
        queue.add(storeCode);
        while (!queue.isEmpty()) {
            String current = queue.poll();
            if (!result.add(current)) continue;
            List<String> children = ptc.getOrDefault(current, Collections.emptyList());
            for (String child : children) {
                if (!result.contains(child)) queue.add(child);
            }
        }
        return result;
    }

    // ── 정보변경이력 (SY_점포정보변경이력_NEW) ──

    @Override
    public List<Map<String, String>> getStoreInfoChangeHistory(String storeCode) {
        if (storeCode == null) return Collections.emptyList();
        return storeInfoChangeHistoryRepository.findByStoreCode(storeCode).stream().map(e -> {
            Map<String, String> m = new LinkedHashMap<>();
            m.put("changeDate", e.getChangeDateValue());
            // 기본정보
            m.put("storeName", e.getChange_StoreName2());
            m.put("phoneNumber", e.getChange_PhoneNumber2());
            m.put("zipCode", e.getChange_ZipCode2());
            m.put("address", e.getChange_Detail2());
            // 변경후_점포장코드 → 사원명 변환
            String managerCode = e.getChange_StoreCode4();
            String managerName = managerCode != null ? getEmployeeName(managerCode) : null;
            m.put("branchManager", managerName != null ? managerName : managerCode);
            m.put("mobile", e.getChange_Mobile2());
            // 협회등록정보
            m.put("registrationYn", e.getChange_Registration3());              // 변경후_협회등록유무
            m.put("assocNumber", e.getChange_Number2());                       // 변경후_협회번호
            m.put("assocBranchName", e.getChange_SubBranchName2());            // 변경후_협회지점명
            m.put("assocRegDate", e.getChange_Registration4());                // 변경후_협회등록일
            m.put("assocCancelDate", e.getChange6());                          // 변경후_협회말소일
            m.put("assocManager", e.getChange_RegistrationSubBranchCodeName2()); // 변경후_협회등록지점장명
            return m;
        }).collect(Collectors.toList());
    }

    // ── DTO ──

    public record OrgInfo(
            String businessUnitName,
            String headquartersName,
            String subBranchName,
            String centerName,
            String teamName
    ) {}
}
