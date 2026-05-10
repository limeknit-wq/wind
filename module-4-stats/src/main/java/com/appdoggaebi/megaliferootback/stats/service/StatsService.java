package com.appdoggaebi.megaliferootback.stats.service;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionDetailEmployee;
import com.appdoggaebi.megaliferootback.common.service.OrgFilterService;
import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMaster;
import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMasterGa;
import com.appdoggaebi.megaliferootback.stats.domain.dto.*;
import com.appdoggaebi.megaliferootback.stats.domain.response.*;
import com.appdoggaebi.megaliferootback.stats.repository.StatsQueryRepository;
import com.appdoggaebi.megaliferootback.hr.domain.entity.Employee;
import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreMaster;
import com.appdoggaebi.megaliferootback.hr.repository.EmployeeRepository;
import com.appdoggaebi.megaliferootback.hr.repository.StoreMasterRepository;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingEmployeeMaster;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingStoreMaster;
import com.appdoggaebi.megaliferootback.system.repository.SyClosingEmployeeMasterRepository;
import com.appdoggaebi.megaliferootback.system.repository.SyClosingStoreMasterRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.util.*;
import java.util.concurrent.atomic.AtomicInteger;
import java.util.stream.Collectors;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class StatsService {

    private final StatsQueryRepository statsQueryRepository;
    private final EmployeeRepository employeeRepository;
    private final StoreMasterRepository storeMasterRepository;
    private final SyClosingStoreMasterRepository syClosingStoreMasterRepository;
    private final SyClosingEmployeeMasterRepository syClosingEmployeeMasterRepository;
    private final OrgFilterService orgFilterService;

    private static final int CHUNK_SIZE = 2000;

    @SuppressWarnings("unchecked")
    private static final Map<String, String> INSURANCE_COMPANY_NAME_MAP = Map.ofEntries(
            Map.entry("ISR101", "교보생명"), Map.entry("ISR102", "DB생명"),
            Map.entry("ISR103", "동양생명"), Map.entry("ISR104", "흥국생명"),
            Map.entry("ISR105", "KDB생명"), Map.entry("ISR106", "미래에셋생명"),
            Map.entry("ISR107", "한화생명"), Map.entry("ISR108", "삼성생명"),
            Map.entry("ISR109", "AIA생명"), Map.entry("ISR110", "ABL생명"),
            Map.entry("ISR111", "(구)신한생명"),
            Map.entry("ISR112", "메트라이프"), Map.entry("ISR113", "iM라이프"),
            Map.entry("ISR114", "라이나생명"), Map.entry("ISR115", "PCA생명"),
            Map.entry("ISR116", "NH생명"), Map.entry("ISR117", "푸본현대생명"),
            Map.entry("ISR118", "신한라이프"), Map.entry("ISR119", "KB라이프"),
            Map.entry("ISR120", "처브라이프생명"), Map.entry("ISR121", "푸르덴셜생명"),
            Map.entry("ISR122", "IBK연금"), Map.entry("ISR124", "카디프생명"),
            Map.entry("ISR126", "하나생명"),
            Map.entry("ISR201", "KB손보"), Map.entry("ISR202", "DB손보"),
            Map.entry("ISR203", "MG손보"), Map.entry("ISR204", "AIG손보"),
            Map.entry("ISR205", "메리츠화재"), Map.entry("ISR206", "한화손보"),
            Map.entry("ISR207", "현대해상"), Map.entry("ISR208", "흥국화재"),
            Map.entry("ISR209", "롯데손보"), Map.entry("ISR210", "삼성화재"),
            Map.entry("ISR211", "하나손보"), Map.entry("ISR212", "농협손보"),
            Map.entry("ISR213", "라이나손보")
    );

    // ========== Infrastructure Methods ==========

    private String toPerformanceMonth(String dateStr) {
        if (dateStr == null || dateStr.isEmpty()) return null;
        String cleaned = dateStr.replace("-", "");
        return cleaned.length() >= 6 ? cleaned.substring(0, 6) : null;
    }

    private boolean isLifeInsurance(String partnerCompany) {
        return partnerCompany != null && partnerCompany.startsWith("ISR1");
    }

    private boolean isNonLifeInsurance(String partnerCompany) {
        return partnerCompany != null && partnerCompany.startsWith("ISR2");
    }

    /**
     * 마감 스냅샷 테이블을 사용한 조직별 사원코드 조회.
     * ContractClosingService.getSnapshotEmpCodes() 패턴.
     */
    private Set<String> getSnapshotEmpCodes(String storeCode, String performanceMonth) {
        if (!StringUtils.hasText(storeCode) || !StringUtils.hasText(performanceMonth)) return null;

        // 1. 마감 점포 스냅샷으로 BFS
        List<SyClosingStoreMaster> closingStores = syClosingStoreMasterRepository.findByPerformanceMonth(performanceMonth);
        if (closingStores.isEmpty()) {
            log.debug("마감 점포 스냅샷 없음 (월도={}), 현재 사원 기준 폴백", performanceMonth);
            return null;
        }

        Map<String, String> storeToParent = new HashMap<>();
        for (SyClosingStoreMaster s : closingStores) {
            if (!"F".equals(s.getUseYn())) {
                storeToParent.put(s.getStoreCode(), s.getDirectStoreCode());
            }
        }

        // BFS로 하위 점포 코드 조회
        Set<String> descendants = new HashSet<>();
        Deque<String> queue = new ArrayDeque<>();
        queue.add(storeCode);
        while (!queue.isEmpty()) {
            String cur = queue.poll();
            if (!descendants.add(cur)) continue;
            for (Map.Entry<String, String> entry : storeToParent.entrySet()) {
                if (cur.equals(entry.getValue()) && !descendants.contains(entry.getKey())) {
                    queue.add(entry.getKey());
                }
            }
        }

        if (descendants.isEmpty()) return null;

        // 2. 해당 월도의 마감 사원 스냅샷에서 해당 점포 소속 사원 조회
        List<SyClosingEmployeeMaster> employees =
                syClosingEmployeeMasterRepository.findByPerformanceMonthAndDirectStoreCodeIn(performanceMonth, descendants);

        if (employees.isEmpty()) {
            log.debug("마감 사원 스냅샷 없음 (월도={}, 점포수={}), 현재 사원 기준 폴백", performanceMonth, descendants.size());
            return null;
        }

        Set<String> result = employees.stream()
                .map(SyClosingEmployeeMaster::getEmployeeCode)
                .collect(Collectors.toSet());
        log.debug("마감 스냅샷 사원 {} 명 (퇴직포함, 월도={}, 점포수={})", result.size(), performanceMonth, descendants.size());
        return result;
    }

    /**
     * storeCode → 사원코드 Set 조회 (마감 스냅샷 우선, 폴백: orgFilterService)
     */
    private Set<String> resolveEmployeeCodes(String storeCode, String performanceMonth) {
        Set<String> snapshotCodes = getSnapshotEmpCodes(storeCode, performanceMonth);
        if (snapshotCodes != null) return snapshotCodes;

        // 폴백: 현재 사원마스터 기준
        if (StringUtils.hasText(storeCode)) {
            Set<String> codes = orgFilterService.resolveEmployeeCodesByStoreCode(storeCode);
            return codes != null ? codes : Collections.emptySet();
        }
        return null; // storeCode 미지정 → 필터 없음
    }

    /**
     * CommissionDetailEmployee 조회 (QueryDSL 청크 분할)
     */
    private List<CommissionDetailEmployee> fetchCommissionDetails(
            String performanceMonth, Set<String> employeeCodes, String partnerCompany) {
        return statsQueryRepository.findCommissionDetails(performanceMonth, employeeCodes, partnerCompany);
    }

    /**
     * SyClosingEmployeeMaster → 사원코드별 조직계층 매핑 (QueryDSL 청크 분할)
     */
    private Map<String, SyClosingEmployeeMaster> buildClosingEmpMap(String performanceMonth, Set<String> employeeCodes) {
        return statsQueryRepository.findClosingEmployeeMap(performanceMonth, employeeCodes);
    }

    /** 대량 사원 배치 조회 (QueryDSL 청크 분할) */
    private Map<String, Employee> batchFetchEmployees(Set<String> empCodes) {
        return statsQueryRepository.findEmployeesByCode(empCodes);
    }

    /** 대량 계약마스터 배치 조회 (QueryDSL 청크 분할) */
    private Map<String, ContractMaster> batchFetchContracts(Set<String> policyNos) {
        return statsQueryRepository.findContractsByPolicyNumber(policyNos);
    }

    /** 조직계층 정보 (StoreMaster 트리 기반 - 폴백용) */
    private static class OrgInfo {
        String businessUnit;
        String headquarters;
        String branch;
        String center;
        String team;
    }

    private Map<String, OrgInfo> buildStoreOrgMap() {
        List<StoreMaster> allStores = storeMasterRepository.findAll();
        Map<String, StoreMaster> storeMap = new HashMap<>();
        for (StoreMaster s : allStores) {
            if (s.getStoreCode() != null) storeMap.put(s.getStoreCode(), s);
        }

        String rootCode = null;
        for (StoreMaster s : allStores) {
            if (s.getStoreCode() == null || s.getDirectStoreCode() == null) continue;
            if (s.getDirectStoreCode().equals(s.getStoreCode()) ||
                    !storeMap.containsKey(s.getDirectStoreCode())) {
                rootCode = s.getStoreCode();
                break;
            }
        }

        Map<String, OrgInfo> result = new HashMap<>();
        final String finalRoot = rootCode;

        for (StoreMaster s : allStores) {
            if (s.getStoreCode() == null) continue;

            List<StoreMaster> chain = new ArrayList<>();
            String current = s.getStoreCode();
            Set<String> visited = new HashSet<>();
            while (current != null && !current.equals(finalRoot) && visited.add(current)) {
                StoreMaster sm = storeMap.get(current);
                if (sm == null) break;
                chain.add(sm);
                current = sm.getDirectStoreCode();
            }

            Collections.reverse(chain);

            OrgInfo info = new OrgInfo();
            if (chain.size() > 0) info.businessUnit = chain.get(0).getStoreName();
            if (chain.size() > 1) info.headquarters = chain.get(1).getStoreName();
            if (chain.size() > 2) info.branch = chain.get(2).getStoreName();
            if (chain.size() > 3) info.center = chain.get(3).getStoreName();
            if (chain.size() > 4) info.team = chain.get(4).getStoreName();

            result.put(s.getStoreCode(), info);
        }

        return result;
    }

    // ========== Screen 1: 영업일보 ==========

    /**
     * 영업일보(인별) - CommissionDetailEmployee 기반
     */
    public List<DtoDailyReportByPerson> getDailyReportByPerson(String storeCode,
                                                                String contractDateFrom, String contractDateTo,
                                                                String paymentMethod, String orgLevel,
                                                                String contractType, String insurerType,
                                                                String insurerCode, String employeeName,
                                                                String includeSubOrg) {
        return getDailyReportByPerson(storeCode, contractDateFrom, contractDateTo, paymentMethod, orgLevel,
                contractType, insurerType, insurerCode, employeeName, includeSubOrg, null);
    }

    public List<DtoDailyReportByPerson> getDailyReportByPerson(String storeCode,
                                                                String contractDateFrom, String contractDateTo,
                                                                String paymentMethod, String orgLevel,
                                                                String contractType, String insurerType,
                                                                String insurerCode, String employeeName,
                                                                String includeSubOrg, String dataSource) {
        log.debug("getDailyReportByPerson - storeCode: {}, from: {}, to: {}", storeCode, contractDateFrom, contractDateTo);

        String from = contractDateFrom != null ? contractDateFrom.replace("-", "") : null;
        if (from == null) return List.of();
        String performanceMonth = toPerformanceMonth(from);
        if (performanceMonth == null) return List.of();

        // 1. 마감스냅샷으로 사원코드 조회
        Set<String> empCodes = resolveEmployeeCodes(storeCode, performanceMonth);

        // 2. 수수료상세_사원 조회
        String isrFilter = StringUtils.hasText(insurerCode) ? insurerCode : null;
        List<CommissionDetailEmployee> details = fetchCommissionDetails(performanceMonth, empCodes, isrFilter);
        log.info("CommissionDetailEmployee for {} (storeCode={}): {}건 (필터전)", performanceMonth, storeCode, details.size());

        // 2-1. 계약일자 범위 필터 (MegaNet은 계약일자 기준으로 조회)
        String to = contractDateTo != null ? contractDateTo.replace("-", "") : null;
        if (StringUtils.hasText(from)) {
            details = details.stream().filter(d -> {
                String cd = d.getContractDate();
                if (cd == null || cd.isEmpty()) return false;
                String cleanCd = cd.replace("-", "");
                if (cleanCd.compareTo(from) < 0) return false;
                if (StringUtils.hasText(to) && cleanCd.compareTo(to) > 0) return false;
                return true;
            }).collect(Collectors.toList());
            log.info("계약일자 필터 후: {}건 ({}~{})", details.size(), from, to);
        }

        // 2-2. 수수료구분='FC' 필터 (관리자 레코드 제외 → 증권별 1건만 유지)
        details = details.stream()
                .filter(d -> "FC".equals(d.getCommissionType()))
                .collect(Collectors.toList());
        log.info("FC 필터 후: {}건", details.size());

        // 3. 보험사유형 필터 (생보/손보)
        if (StringUtils.hasText(insurerType) && isrFilter == null) {
            details = details.stream().filter(d -> {
                if ("생보".equals(insurerType)) return isLifeInsurance(d.getPartnerCompany());
                if ("손보".equals(insurerType)) return isNonLifeInsurance(d.getPartnerCompany());
                return true;
            }).collect(Collectors.toList());
        }

        // 4. 납입방법 필터
        if (StringUtils.hasText(paymentMethod)) {
            details = details.stream()
                    .filter(d -> paymentMethod.equals(d.getPaymentMethod()))
                    .collect(Collectors.toList());
        }

        // 5. 월납화 계산을 위한 계약마스터 조회
        Set<String> policyNosForMonthly = details.stream()
                .map(CommissionDetailEmployee::getPolicyNumber)
                .filter(p -> p != null && !p.isEmpty())
                .collect(Collectors.toSet());
        Map<String, ContractMaster> contractMapForMonthly = batchFetchContracts(policyNosForMonthly);

        // 5-1. 사원코드별 그룹핑
        Map<String, List<CommissionDetailEmployee>> empToDetails = details.stream()
                .filter(d -> StringUtils.hasText(d.getEmployeeCode()))
                .collect(Collectors.groupingBy(CommissionDetailEmployee::getEmployeeCode));

        // 6. 마감 스냅샷에서 조직계층 조회
        Map<String, SyClosingEmployeeMaster> closingEmpMap = buildClosingEmpMap(performanceMonth, empToDetails.keySet());

        // 폴백: Employee + StoreMaster
        Map<String, Employee> empMap = null;
        Map<String, OrgInfo> storeOrgMap = null;
        if (closingEmpMap.isEmpty()) {
            empMap = batchFetchEmployees(empToDetails.keySet());
            storeOrgMap = buildStoreOrgMap();
        } else {
            empMap = batchFetchEmployees(empToDetails.keySet());
        }

        // 7. 사원명 필터
        if (StringUtils.hasText(employeeName)) {
            Map<String, Employee> finalEmpMap = empMap;
            Map<String, SyClosingEmployeeMaster> finalClosingEmpMap = closingEmpMap;
            empToDetails.entrySet().removeIf(entry -> {
                SyClosingEmployeeMaster ce = finalClosingEmpMap.get(entry.getKey());
                if (ce != null) return ce.getEmployeeName() == null || !ce.getEmployeeName().contains(employeeName);
                Employee emp = finalEmpMap.get(entry.getKey());
                return emp == null || emp.getEmployeeName() == null || !emp.getEmployeeName().contains(employeeName);
            });
        }

        // 8. 사원별 DTO 빌드
        List<DtoDailyReportByPerson> result = new ArrayList<>();
        Map<String, OrgInfo> finalStoreOrgMap = storeOrgMap;
        Map<String, Employee> finalEmpMap = empMap;

        for (Map.Entry<String, List<CommissionDetailEmployee>> entry : empToDetails.entrySet()) {
            String empCode = entry.getKey();
            List<CommissionDetailEmployee> empDetails = entry.getValue();
            SyClosingEmployeeMaster ce = closingEmpMap.get(empCode);
            Employee emp = finalEmpMap.get(empCode);

            DtoDailyReportByPerson dto = new DtoDailyReportByPerson();
            dto.setEmployeeCode(empCode);

            // 조직계층 설정 (마감스냅샷 우선)
            if (ce != null) {
                dto.setBusinessUnit(ce.getBusinessUnitName());
                dto.setHeadquarters(ce.getHeadquartersName());
                dto.setBranch(ce.getSubBranchName());
                dto.setCenter(ce.getName());
                dto.setTeam(ce.getTeamName());
                dto.setEmployeeName(ce.getEmployeeName());
            } else if (emp != null) {
                String sc = emp.getStoreCode();
                if (finalStoreOrgMap != null && sc != null) {
                    OrgInfo orgInfo = finalStoreOrgMap.get(sc);
                    if (orgInfo != null) {
                        dto.setBusinessUnit(orgInfo.businessUnit);
                        dto.setHeadquarters(orgInfo.headquarters);
                        dto.setBranch(orgInfo.branch);
                        dto.setCenter(orgInfo.center);
                        dto.setTeam(orgInfo.team);
                    }
                }
                dto.setEmployeeName(emp.getEmployeeName());
            }

            // 집계
            int totalCount = 0, protCount = 0, savCount = 0, ltCount = 0, genCount = 0, etcCount = 0;
            long totalPremium = 0, totalMonthlyP = 0, totalConverted = 0, totalAdjusted = 0;
            long protMonthlyP = 0, protPremium = 0, savMonthlyP = 0, savPremium = 0;
            long ltMonthlyP = 0, ltPremium = 0, genMonthlyP = 0, genPremium = 0;
            long etcMonthlyP = 0, etcPremium = 0;

            // distinct 증권번호로 건수 카운트
            Set<String> countedPolicies = new HashSet<>();

            for (CommissionDetailEmployee d : empDetails) {
                long premium = d.getPaidPremium() != null ? d.getPaidPremium() : 0L;
                long monthlyP = calcMonthlyNormalized(d, contractMapForMonthly);
                // 본사DATA: 환산보험료=0, 사업단DATA: DB실제값 (SAZ 비교 결과)
                long converted = "bonsa".equals(dataSource) ? 0L :
                        (d.getConvertedPremium() != null ? d.getConvertedPremium() : 0L);
                long adjusted = converted; // 조정환산 = 환산 (adjustmentRate는 계약마스터에만 있음)

                totalPremium += premium;
                totalMonthlyP += monthlyP;
                totalConverted += converted;
                totalAdjusted += adjusted;

                // 건수는 증권번호 기준 distinct
                String policyKey = (d.getPartnerCompany() != null ? d.getPartnerCompany() : "") + "|" +
                        (d.getPolicyNumber() != null ? d.getPolicyNumber() : "");
                boolean newPolicy = countedPolicies.add(policyKey);
                if (newPolicy) totalCount++;

                String prodCat = d.getProductCategory();
                String pc = d.getPartnerCompany();
                boolean isLife = isLifeInsurance(pc);
                boolean isNonLife = isNonLifeInsurance(pc);

                // 보장/저축 분류 (productCategory 기반)
                boolean isProt = prodCat != null && prodCat.contains("보장");
                boolean isSav = prodCat != null && (prodCat.contains("저축") || prodCat.contains("변액"));

                // 장기/일반/자동차 분류
                boolean isAuto = prodCat != null && prodCat.contains("자동차");
                boolean isGen = prodCat != null && prodCat.contains("일반");
                boolean isLt = !isAuto && !isGen;

                if (isProt) { protMonthlyP += monthlyP; protPremium += premium; if (newPolicy) protCount++; }
                if (isSav) { savMonthlyP += monthlyP; savPremium += premium; if (newPolicy) savCount++; }
                if (isLt) { ltMonthlyP += monthlyP; ltPremium += premium; if (newPolicy) ltCount++; }
                if (isGen || isAuto) { genMonthlyP += monthlyP; genPremium += premium; if (newPolicy) genCount++; }
                if (!isProt && !isSav && !isLt && !isGen && !isAuto) {
                    etcMonthlyP += monthlyP; etcPremium += premium; if (newPolicy) etcCount++;
                }
            }

            dto.setTotalCount(totalCount);
            dto.setTotalMonthlyPremium(totalMonthlyP);
            dto.setTotalPremium(totalPremium);
            dto.setTotalConverted(totalConverted);
            dto.setTotalAdjusted(totalAdjusted);

            dto.setProtectionCount(protCount);
            dto.setProtectionMonthlyPremium(protMonthlyP);
            dto.setProtectionPremium(protPremium);

            dto.setSavingsCount(savCount);
            dto.setSavingsMonthlyPremium(savMonthlyP);
            dto.setSavingsPremium(savPremium);

            dto.setLongTermCount(ltCount);
            dto.setLongTermMonthlyPremium(ltMonthlyP);
            dto.setLongTermPremium(ltPremium);

            dto.setGeneralCount(genCount);
            dto.setGeneralMonthlyPremium(genMonthlyP);
            dto.setGeneralPremium(genPremium);

            dto.setEtcCount(etcCount);
            dto.setEtcMonthlyPremium(etcMonthlyP);
            dto.setEtcPremium(etcPremium);

            result.add(dto);
        }

        return result.stream()
                .sorted(Comparator.comparing(DtoDailyReportByPerson::getBusinessUnit,
                        Comparator.nullsLast(Comparator.naturalOrder())))
                .collect(Collectors.toList());
    }

    /**
     * 영업일보(조직) - getDailyReportByPerson 결과를 orgLevel 기준 집계
     */
    public List<DtoDailyReportByOrg> getDailyReportByOrg(String storeCode,
                                                          String contractDateFrom, String contractDateTo,
                                                          String paymentMethod, String orgLevel,
                                                          String contractType, String insurerType,
                                                          String insurerCode, String employeeName,
                                                          String includeSubOrg) {
        return getDailyReportByOrg(storeCode, contractDateFrom, contractDateTo, paymentMethod, orgLevel,
                contractType, insurerType, insurerCode, employeeName, includeSubOrg, null);
    }

    public List<DtoDailyReportByOrg> getDailyReportByOrg(String storeCode,
                                                          String contractDateFrom, String contractDateTo,
                                                          String paymentMethod, String orgLevel,
                                                          String contractType, String insurerType,
                                                          String insurerCode, String employeeName,
                                                          String includeSubOrg, String dataSource) {
        log.debug("getDailyReportByOrg - storeCode: {}, from: {}, to: {}, orgLevel: {}",
                storeCode, contractDateFrom, contractDateTo, orgLevel);

        List<DtoDailyReportByPerson> personData = getDailyReportByPerson(
                storeCode, contractDateFrom, contractDateTo, paymentMethod, orgLevel,
                contractType, insurerType, insurerCode, employeeName, includeSubOrg, dataSource);

        if (personData.isEmpty()) return List.of();

        // 조직 계층 트리 방식: 사업단 → 본부 → 지점 → 센터 각 레벨 합계행 생성
        // 마감 스냅샷 기반 조직계층 정보는 이미 personData에 포함되어 있음
        List<DtoDailyReportByOrg> result = new ArrayList<>();

        // 1. 사업단 합계 (레벨 1)
        DtoDailyReportByOrg buTotal = new DtoDailyReportByOrg();
        buTotal.setStoreLevel(1);
        buTotal.setBusinessUnit(personData.get(0).getBusinessUnit());
        buTotal.setStoreName(buTotal.getBusinessUnit());
        buTotal.setHeadCount(personData.size());
        aggregateOrgDto(buTotal, personData);
        result.add(buTotal);

        // 2. 본부별 그룹핑
        Map<String, List<DtoDailyReportByPerson>> byHq = personData.stream()
                .collect(Collectors.groupingBy(p -> p.getHeadquarters() != null ? p.getHeadquarters() : "",
                        LinkedHashMap::new, Collectors.toList()));

        for (Map.Entry<String, List<DtoDailyReportByPerson>> hqEntry : byHq.entrySet()) {
            String hqName = hqEntry.getKey();
            List<DtoDailyReportByPerson> hqMembers = hqEntry.getValue();
            if (hqName.isEmpty()) continue;

            // 본부 합계 (레벨 2)
            DtoDailyReportByOrg hqRow = new DtoDailyReportByOrg();
            hqRow.setStoreLevel(2);
            hqRow.setBusinessUnit(hqMembers.get(0).getBusinessUnit());
            hqRow.setHeadquarters(hqName);
            hqRow.setStoreName(hqName);
            hqRow.setHeadCount(hqMembers.size());
            aggregateOrgDto(hqRow, hqMembers);
            result.add(hqRow);

            // 3. 지점별 그룹핑 (본부 내)
            Map<String, List<DtoDailyReportByPerson>> byBranch = hqMembers.stream()
                    .collect(Collectors.groupingBy(p -> p.getBranch() != null ? p.getBranch() : "",
                            LinkedHashMap::new, Collectors.toList()));

            for (Map.Entry<String, List<DtoDailyReportByPerson>> brEntry : byBranch.entrySet()) {
                String brName = brEntry.getKey();
                List<DtoDailyReportByPerson> brMembers = brEntry.getValue();
                if (brName.isEmpty() || brName.equals(hqName)) continue;

                // 지점 합계 (레벨 4)
                DtoDailyReportByOrg brRow = new DtoDailyReportByOrg();
                brRow.setStoreLevel(4);
                brRow.setBusinessUnit(brMembers.get(0).getBusinessUnit());
                brRow.setHeadquarters(hqName);
                brRow.setBranch(brName);
                brRow.setStoreName(brName);
                brRow.setHeadCount(brMembers.size());
                aggregateOrgDto(brRow, brMembers);
                result.add(brRow);

                // 4. 센터별 그룹핑 (지점 내)
                Map<String, List<DtoDailyReportByPerson>> byCenter = brMembers.stream()
                        .collect(Collectors.groupingBy(p -> p.getCenter() != null ? p.getCenter() : "",
                                LinkedHashMap::new, Collectors.toList()));

                for (Map.Entry<String, List<DtoDailyReportByPerson>> ctEntry : byCenter.entrySet()) {
                    String ctName = ctEntry.getKey();
                    List<DtoDailyReportByPerson> ctMembers = ctEntry.getValue();
                    if (ctName.isEmpty() || ctName.equals(brName)) continue;

                    // 센터 합계 (레벨 5)
                    DtoDailyReportByOrg ctRow = new DtoDailyReportByOrg();
                    ctRow.setStoreLevel(5);
                    ctRow.setBusinessUnit(ctMembers.get(0).getBusinessUnit());
                    ctRow.setHeadquarters(hqName);
                    ctRow.setBranch(brName);
                    ctRow.setCenter(ctName);
                    ctRow.setStoreName(ctName);
                    ctRow.setHeadCount(ctMembers.size());
                    aggregateOrgDto(ctRow, ctMembers);
                    result.add(ctRow);
                }
            }
        }

        // orgLevel에 따라 해당 레벨만 필터링 (MegaNet 동일 동작)
        Integer targetLevel = null;
        if ("사업단".equals(orgLevel)) targetLevel = 1;
        else if ("본부".equals(orgLevel)) targetLevel = 2;
        else if ("지점".equals(orgLevel)) targetLevel = 4;
        else if ("센터".equals(orgLevel)) targetLevel = 5;

        if (targetLevel != null) {
            int tl = targetLevel;
            result = result.stream().filter(r -> r.getStoreLevel() != null && r.getStoreLevel() == tl)
                    .collect(Collectors.toList());
        }

        // orgLevel=FC → 사원별 (personData → DtoDailyReportByOrg 변환)
        if ("FC".equals(orgLevel)) {
            result = new ArrayList<>();
            for (DtoDailyReportByPerson p : personData) {
                DtoDailyReportByOrg row = new DtoDailyReportByOrg();
                row.setStoreLevel(0);
                row.setStoreName(p.getEmployeeName());
                row.setBusinessUnit(p.getBusinessUnit());
                row.setHeadquarters(p.getHeadquarters());
                row.setBranch(p.getBranch());
                row.setCenter(p.getCenter());
                row.setTeam(p.getTeam());
                row.setHeadCount(1);
                row.setTotalCount(p.getTotalCount());
                row.setTotalMonthlyPremium(p.getTotalMonthlyPremium());
                row.setTotalPremium(p.getTotalPremium());
                row.setTotalConverted(p.getTotalConverted());
                row.setTotalAdjusted(p.getTotalAdjusted());
                row.setProtectionCount(p.getProtectionCount());
                row.setProtectionMonthlyPremium(p.getProtectionMonthlyPremium());
                row.setProtectionPremium(p.getProtectionPremium());
                row.setSavingsCount(p.getSavingsCount());
                row.setSavingsMonthlyPremium(p.getSavingsMonthlyPremium());
                row.setSavingsPremium(p.getSavingsPremium());
                row.setLongTermCount(p.getLongTermCount());
                row.setLongTermMonthlyPremium(p.getLongTermMonthlyPremium());
                row.setLongTermPremium(p.getLongTermPremium());
                row.setGeneralCount(p.getGeneralCount());
                row.setGeneralMonthlyPremium(p.getGeneralMonthlyPremium());
                row.setGeneralPremium(p.getGeneralPremium());
                row.setEtcCount(p.getEtcCount());
                row.setEtcMonthlyPremium(p.getEtcMonthlyPremium());
                row.setEtcPremium(p.getEtcPremium());
                result.add(row);
            }
        }

        return result;
    }

    private void aggregateOrgDto(DtoDailyReportByOrg dto, List<DtoDailyReportByPerson> members) {
        dto.setTotalCount(members.stream().mapToInt(p -> p.getTotalCount() != null ? p.getTotalCount() : 0).sum());
        dto.setTotalMonthlyPremium(members.stream().mapToLong(p -> p.getTotalMonthlyPremium() != null ? p.getTotalMonthlyPremium() : 0L).sum());
        dto.setTotalPremium(members.stream().mapToLong(p -> p.getTotalPremium() != null ? p.getTotalPremium() : 0L).sum());
        dto.setTotalConverted(members.stream().mapToLong(p -> p.getTotalConverted() != null ? p.getTotalConverted() : 0L).sum());
        dto.setTotalAdjusted(members.stream().mapToLong(p -> p.getTotalAdjusted() != null ? p.getTotalAdjusted() : 0L).sum());

        dto.setProtectionCount(members.stream().mapToInt(p -> p.getProtectionCount() != null ? p.getProtectionCount() : 0).sum());
        dto.setProtectionMonthlyPremium(members.stream().mapToLong(p -> p.getProtectionMonthlyPremium() != null ? p.getProtectionMonthlyPremium() : 0L).sum());
        dto.setProtectionPremium(members.stream().mapToLong(p -> p.getProtectionPremium() != null ? p.getProtectionPremium() : 0L).sum());

        dto.setSavingsCount(members.stream().mapToInt(p -> p.getSavingsCount() != null ? p.getSavingsCount() : 0).sum());
        dto.setSavingsMonthlyPremium(members.stream().mapToLong(p -> p.getSavingsMonthlyPremium() != null ? p.getSavingsMonthlyPremium() : 0L).sum());
        dto.setSavingsPremium(members.stream().mapToLong(p -> p.getSavingsPremium() != null ? p.getSavingsPremium() : 0L).sum());

        dto.setLongTermCount(members.stream().mapToInt(p -> p.getLongTermCount() != null ? p.getLongTermCount() : 0).sum());
        dto.setLongTermMonthlyPremium(members.stream().mapToLong(p -> p.getLongTermMonthlyPremium() != null ? p.getLongTermMonthlyPremium() : 0L).sum());
        dto.setLongTermPremium(members.stream().mapToLong(p -> p.getLongTermPremium() != null ? p.getLongTermPremium() : 0L).sum());

        dto.setGeneralCount(members.stream().mapToInt(p -> p.getGeneralCount() != null ? p.getGeneralCount() : 0).sum());
        dto.setGeneralMonthlyPremium(members.stream().mapToLong(p -> p.getGeneralMonthlyPremium() != null ? p.getGeneralMonthlyPremium() : 0L).sum());
        dto.setGeneralPremium(members.stream().mapToLong(p -> p.getGeneralPremium() != null ? p.getGeneralPremium() : 0L).sum());

        dto.setEtcCount(members.stream().mapToInt(p -> p.getEtcCount() != null ? p.getEtcCount() : 0).sum());
        dto.setEtcMonthlyPremium(members.stream().mapToLong(p -> p.getEtcMonthlyPremium() != null ? p.getEtcMonthlyPremium() : 0L).sum());
        dto.setEtcPremium(members.stream().mapToLong(p -> p.getEtcPremium() != null ? p.getEtcPremium() : 0L).sum());
    }

    /**
     * 영업일보 상세 - CommissionDetailEmployee 기반 (마감스냅샷 조직필터 추가)
     */
    public List<DtoDailyReportDetail> getDailyReportDetail(String storeCode,
                                                            String contractDateFrom, String contractDateTo,
                                                            String paymentMethod, String contractType,
                                                            String insurerType, String insurerCode,
                                                            String employeeName, String includeSubOrg) {
        log.debug("getDailyReportDetail - storeCode: {}, from: {}, to: {}", storeCode, contractDateFrom, contractDateTo);

        String perfMonth = toPerformanceMonth(contractDateFrom);
        if (perfMonth == null) return List.of();

        // 마감스냅샷 사원코드 필터
        Set<String> empCodes = resolveEmployeeCodes(storeCode, perfMonth);
        List<CommissionDetailEmployee> details = fetchCommissionDetails(perfMonth, empCodes,
                StringUtils.hasText(insurerCode) ? insurerCode : null);

        // 계약일자 범위 필터 (MegaNet은 계약일자 기준으로 조회)
        String from = contractDateFrom != null ? contractDateFrom.replace("-", "") : null;
        String to = contractDateTo != null ? contractDateTo.replace("-", "") : null;
        if (StringUtils.hasText(from)) {
            details = details.stream().filter(d -> {
                String cd = d.getContractDate();
                if (cd == null || cd.isEmpty()) return false;
                String cleanCd = cd.replace("-", "");
                if (cleanCd.compareTo(from) < 0) return false;
                if (StringUtils.hasText(to) && cleanCd.compareTo(to) > 0) return false;
                return true;
            }).collect(Collectors.toList());
            log.info("getDailyReportDetail 계약일자 필터 후: {}건 ({}~{})", details.size(), from, to);
        }

        // 수수료구분='FC' 필터 (관리자 레코드 제외)
        details = details.stream()
                .filter(d -> "FC".equals(d.getCommissionType()))
                .collect(Collectors.toList());

        // 보험사유형 필터
        if (StringUtils.hasText(insurerType) && !StringUtils.hasText(insurerCode)) {
            details = details.stream().filter(d -> {
                if ("생보".equals(insurerType)) return isLifeInsurance(d.getPartnerCompany());
                if ("손보".equals(insurerType)) return isNonLifeInsurance(d.getPartnerCompany());
                return true;
            }).collect(Collectors.toList());
        }

        // 납입방법 필터
        if (StringUtils.hasText(paymentMethod)) {
            details = details.stream()
                    .filter(d -> paymentMethod.equals(d.getPaymentMethod()))
                    .collect(Collectors.toList());
        }

        // 사원마스터 + 마감스냅샷 배치 조회
        Set<String> allEmpCodes = new HashSet<>();
        details.forEach(d -> {
            if (d.getEmployeeCode() != null) allEmpCodes.add(d.getEmployeeCode());
            if (d.getCollectionEmployeeCode() != null) allEmpCodes.add(d.getCollectionEmployeeCode());
        });
        Map<String, Employee> empMap = batchFetchEmployees(allEmpCodes);
        Map<String, SyClosingEmployeeMaster> closingEmpMap = buildClosingEmpMap(perfMonth, allEmpCodes);

        // 사원명 필터
        if (StringUtils.hasText(employeeName)) {
            details = details.stream().filter(d -> {
                SyClosingEmployeeMaster ce = closingEmpMap.get(d.getEmployeeCode());
                if (ce != null) return ce.getEmployeeName() != null && ce.getEmployeeName().contains(employeeName);
                Employee emp = empMap.get(d.getEmployeeCode());
                return emp != null && emp.getEmployeeName() != null && emp.getEmployeeName().contains(employeeName);
            }).toList();
        }

        // 계약마스터 배치 조회 (만기일자, 조정율)
        Set<String> policyNos = details.stream()
                .map(CommissionDetailEmployee::getPolicyNumber)
                .filter(Objects::nonNull)
                .collect(Collectors.toSet());
        Map<String, ContractMaster> contractMap = batchFetchContracts(policyNos);

        return details.stream()
                .map(d -> {
                    DtoDailyReportDetail dto = new DtoDailyReportDetail();
                    Employee emp = empMap.get(d.getEmployeeCode());
                    Employee collEmp = empMap.get(d.getCollectionEmployeeCode());
                    ContractMaster cm = contractMap.get(d.getPolicyNumber());
                    SyClosingEmployeeMaster ce = closingEmpMap.get(d.getEmployeeCode());

                    dto.setPolicyNo(d.getPolicyNumber());
                    dto.setCollectorName(collEmp != null ? collEmp.getEmployeeName()
                            : (emp != null ? emp.getEmployeeName() : null));
                    dto.setInsurerName(INSURANCE_COMPANY_NAME_MAP.getOrDefault(d.getPartnerCompany(), d.getPartnerCompany()));
                    dto.setProductName(d.getProductName());
                    dto.setProductType(d.getProductInsuranceType());
                    dto.setMonthlyPremium(d.getSettlementMonthPremium());
                    dto.setPaidPremium(d.getPaidPremium());
                    dto.setConvertedPremium(d.getConvertedPremium());

                    long converted = d.getConvertedPremium() != null ? d.getConvertedPremium() : 0L;
                    double rate = (cm != null && cm.getAdjustmentRate() != null) ? cm.getAdjustmentRate() : 1.0;
                    dto.setAdjustedConverted((long) (converted * rate));

                    dto.setPaymentMethod(d.getPaymentMethod());
                    dto.setContractDate(d.getContractDate());
                    dto.setExpiryDate(cm != null ? cm.getMaturityDate() : null);
                    dto.setContractStatus(d.getContractStatus());
                    dto.setContractor(d.getContractor());
                    dto.setDivision(ce != null ? ce.getBusinessUnitName()
                            : (emp != null ? emp.getBusinessUnitCode() : null));
                    dto.setHeadquarters(ce != null ? ce.getHeadquartersName()
                            : (emp != null ? emp.getHeadquartersCode() : null));

                    return dto;
                })
                .collect(Collectors.toList());
    }

    // ========== Screen 2: 보험사별실적순위 ==========

    /**
     * 보험사별 순위 - CommissionDetailEmployee의 partnerCompany별 그룹핑
     */
    /**
     * 보험사별 실적순위 - 계약마스터 기반 (SP P_통계_보험사실적순위 재현)
     *
     * 데이터 소스: 계약마스터 (ContractMaster) — NOT 수수료상세_사원
     * 조직필터: 현재 사원마스터 기준 (SP의 사원마스터V.직상점포코드 JOIN F_ORG_TopDown 재현)
     * 필터: 계약상태='C01'(당월), NOT IN('C02','C04','C09','C11')(전월)
     *        + 납입주기 IN('월납','6월납','연납','년납')
     * 건수: count(*) per ISR (1 계약 = 1 row)
     * 월초보험료: sum(원보험료)
     * 월납화보험료: sum(원보험료/납입주기계수) — 일시납은 0
     */
    /**
     * 보험사별 순위 결과 + 조직/인별 순위를 함께 담는 내부 클래스
     */
    private static class InsuranceRankingResult {
        List<DtoInsuranceRanking> rankings;
        List<DtoOrgRanking> lifeOrgRanking;
        List<DtoPersonRanking> lifePersonRanking;
        List<DtoOrgRanking> nonLifeOrgRanking;
        List<DtoPersonRanking> nonLifePersonRanking;
    }

    public List<DtoInsuranceRanking> getInsuranceRanking(String storeCode, String performanceMonth) {
        return getInsuranceRankingFull(storeCode, performanceMonth).rankings;
    }

    private InsuranceRankingResult getInsuranceRankingFull(String storeCode, String performanceMonth) {
        InsuranceRankingResult result = new InsuranceRankingResult();
        result.rankings = List.of();
        result.lifeOrgRanking = List.of();
        result.lifePersonRanking = List.of();
        result.nonLifeOrgRanking = List.of();
        result.nonLifePersonRanking = List.of();

        log.debug("getInsuranceRanking - storeCode: {}, performanceMonth: {}", storeCode, performanceMonth);

        if (!StringUtils.hasText(performanceMonth)) return result;

        // 1. 조직 필터: 현재 사원마스터 기준 (SP: 사원마스터V.직상점포코드 JOIN F_ORG_TopDown)
        // + 마감 스냅샷 사원 합집합 (전출/퇴직 사원 포함)
        Set<String> empCodes = resolveEmployeeCodesCurrentOrg(storeCode);
        Set<String> snapshotCodes = getSnapshotEmpCodes(storeCode, performanceMonth);
        if (snapshotCodes != null) {
            if (empCodes == null) {
                empCodes = snapshotCodes;
            } else {
                empCodes.addAll(snapshotCodes);
            }
        }
        log.info("getInsuranceRanking empCodes: {} (storeCode={}, month={})",
                empCodes != null ? empCodes.size() : "null(전체)", storeCode, performanceMonth);

        // 2. 당월 날짜 범위
        String from = performanceMonth + "01";
        String to = calcLastDayOfMonth(performanceMonth);

        // 3. 당월: 계약상태='C01' (계약마스터만 사용 — MegaNet SP InsuranceRank_s는 GA 미사용)
        List<ContractMaster> currentContracts = fetchContractsForRanking(empCodes, from, to, true);
        log.info("getInsuranceRanking 당월: 계약마스터 {}건 ({}~{})",
                currentContracts.size(), from, to);

        // 당월 데이터를 ISR별로 집계
        Map<String, List<ContractMaster>> byIsr = currentContracts.stream()
                .filter(c -> StringUtils.hasText(c.getInsuranceCompanyCode()))
                .collect(Collectors.groupingBy(ContractMaster::getInsuranceCompanyCode));

        // 4. 전월 날짜 범위
        String prevMonth = calcPrevMonth(performanceMonth);
        String prevFrom = prevMonth + "01";
        String prevTo = calcLastDayOfMonth(prevMonth);

        // 5. 전월: 계약상태 NOT IN ('C02','C04','C09','C11')
        List<ContractMaster> prevContracts = fetchContractsForRanking(empCodes, prevFrom, prevTo, false);

        Map<String, List<ContractMaster>> prevByIsr = prevContracts.stream()
                .filter(c -> StringUtils.hasText(c.getInsuranceCompanyCode()))
                .collect(Collectors.groupingBy(ContractMaster::getInsuranceCompanyCode));

        // 6. 당월 전체 월초보험료 합계 (점유율 계산용)
        long totalFirstPAll = currentContracts.stream()
                .mapToLong(c -> c.getOriginalPremium() != null ? c.getOriginalPremium() : 0L)
                .sum();

        // 7. ISR별 집계
        Set<String> allIsrs = new HashSet<>();
        allIsrs.addAll(byIsr.keySet());
        allIsrs.addAll(prevByIsr.keySet());

        final long finalTotalFirstPAll = totalFirstPAll;
        List<DtoInsuranceRanking> rankings = allIsrs.stream()
                .map(isr -> {
                    List<ContractMaster> isrContracts = byIsr.getOrDefault(isr, Collections.emptyList());
                    List<ContractMaster> isrPrev = prevByIsr.getOrDefault(isr, Collections.emptyList());

                    DtoInsuranceRanking dto = new DtoInsuranceRanking();
                    dto.setInsuranceCompanyCode(isr);
                    dto.setInsuranceCompanyName(INSURANCE_COMPANY_NAME_MAP.getOrDefault(isr, isr));

                    // 당월: 건수, 월초보험료 = sum(원보험료)
                    int count = isrContracts.size();
                    long firstP = isrContracts.stream()
                            .mapToLong(c -> c.getOriginalPremium() != null ? c.getOriginalPremium() : 0L).sum();
                    long monthlyP = isrContracts.stream()
                            .mapToLong(this::calcMonthlyNormalizedContract).sum();

                    dto.setContractCount(count);
                    dto.setMonthlyPremium(monthlyP);
                    dto.setFirstPremium(firstP);
                    dto.setTotalPremium(firstP);
                    dto.setShareRate(finalTotalFirstPAll > 0
                            ? Math.floor((double) firstP / finalTotalFirstPAll * 1000.0) / 10.0 : 0.0);

                    // 전월
                    int prevCount = isrPrev.size();
                    long prevFirstP = isrPrev.stream()
                            .mapToLong(c -> c.getOriginalPremium() != null ? c.getOriginalPremium() : 0L).sum();
                    long prevMonthlyP = isrPrev.stream()
                            .mapToLong(this::calcMonthlyNormalizedContract).sum();

                    dto.setPrevContractCount(prevCount);
                    dto.setPrevMonthlyPremium(prevMonthlyP);
                    dto.setPrevFirstPremium(prevFirstP);

                    dto.setCountChange(count - prevCount);
                    dto.setMonthlyPremiumChange(monthlyP - prevMonthlyP);
                    dto.setFirstPremiumChange(firstP - prevFirstP);

                    return dto;
                })
                .sorted(Comparator.comparing(DtoInsuranceRanking::getFirstPremium, Comparator.reverseOrder()))
                .collect(Collectors.toList());

        // 8. 생보/손보 분리 후 각각 순위 부여 + 합계행 추가
        List<DtoInsuranceRanking> lifeRankings = rankings.stream()
                .filter(dto -> isLifeInsurance(dto.getInsuranceCompanyCode()))
                .sorted(Comparator.comparing(DtoInsuranceRanking::getFirstPremium, Comparator.reverseOrder()))
                .collect(Collectors.toList());
        List<DtoInsuranceRanking> nonLifeRankings = rankings.stream()
                .filter(dto -> isNonLifeInsurance(dto.getInsuranceCompanyCode()))
                .sorted(Comparator.comparing(DtoInsuranceRanking::getFirstPremium, Comparator.reverseOrder()))
                .collect(Collectors.toList());

        // 순위 부여 (생보/손보 각각)
        AtomicInteger lifeRank = new AtomicInteger(1);
        lifeRankings.forEach(dto -> dto.setRank(lifeRank.getAndIncrement()));
        AtomicInteger nonLifeRank = new AtomicInteger(1);
        nonLifeRankings.forEach(dto -> dto.setRank(nonLifeRank.getAndIncrement()));

        // 생보합계 행
        DtoInsuranceRanking lifeSummary = new DtoInsuranceRanking();
        lifeSummary.setRank(0);
        lifeSummary.setInsuranceCompanyCode("LIFE_TOTAL");
        lifeSummary.setInsuranceCompanyName("생보합계");
        lifeSummary.setContractCount(lifeRankings.stream().mapToInt(d -> d.getContractCount() != null ? d.getContractCount() : 0).sum());
        lifeSummary.setMonthlyPremium(lifeRankings.stream().mapToLong(d -> d.getMonthlyPremium() != null ? d.getMonthlyPremium() : 0L).sum());
        lifeSummary.setFirstPremium(lifeRankings.stream().mapToLong(d -> d.getFirstPremium() != null ? d.getFirstPremium() : 0L).sum());
        lifeSummary.setTotalPremium(lifeSummary.getFirstPremium());
        lifeSummary.setShareRate(totalFirstPAll > 0 ? Math.floor((double) lifeSummary.getFirstPremium() / totalFirstPAll * 1000.0) / 10.0 : 0.0);
        lifeSummary.setPrevContractCount(lifeRankings.stream().mapToInt(d -> d.getPrevContractCount() != null ? d.getPrevContractCount() : 0).sum());
        lifeSummary.setPrevMonthlyPremium(lifeRankings.stream().mapToLong(d -> d.getPrevMonthlyPremium() != null ? d.getPrevMonthlyPremium() : 0L).sum());
        lifeSummary.setPrevFirstPremium(lifeRankings.stream().mapToLong(d -> d.getPrevFirstPremium() != null ? d.getPrevFirstPremium() : 0L).sum());
        lifeSummary.setCountChange(lifeSummary.getContractCount() - lifeSummary.getPrevContractCount());
        lifeSummary.setMonthlyPremiumChange(lifeSummary.getMonthlyPremium() - lifeSummary.getPrevMonthlyPremium());
        lifeSummary.setFirstPremiumChange(lifeSummary.getFirstPremium() - lifeSummary.getPrevFirstPremium());

        // 손보합계 행
        DtoInsuranceRanking nonLifeSummary = new DtoInsuranceRanking();
        nonLifeSummary.setRank(0);
        nonLifeSummary.setInsuranceCompanyCode("NONLIFE_TOTAL");
        nonLifeSummary.setInsuranceCompanyName("손보합계");
        nonLifeSummary.setContractCount(nonLifeRankings.stream().mapToInt(d -> d.getContractCount() != null ? d.getContractCount() : 0).sum());
        nonLifeSummary.setMonthlyPremium(nonLifeRankings.stream().mapToLong(d -> d.getMonthlyPremium() != null ? d.getMonthlyPremium() : 0L).sum());
        nonLifeSummary.setFirstPremium(nonLifeRankings.stream().mapToLong(d -> d.getFirstPremium() != null ? d.getFirstPremium() : 0L).sum());
        nonLifeSummary.setTotalPremium(nonLifeSummary.getFirstPremium());
        nonLifeSummary.setShareRate(totalFirstPAll > 0 ? Math.floor((double) nonLifeSummary.getFirstPremium() / totalFirstPAll * 1000.0) / 10.0 : 0.0);
        nonLifeSummary.setPrevContractCount(nonLifeRankings.stream().mapToInt(d -> d.getPrevContractCount() != null ? d.getPrevContractCount() : 0).sum());
        nonLifeSummary.setPrevMonthlyPremium(nonLifeRankings.stream().mapToLong(d -> d.getPrevMonthlyPremium() != null ? d.getPrevMonthlyPremium() : 0L).sum());
        nonLifeSummary.setPrevFirstPremium(nonLifeRankings.stream().mapToLong(d -> d.getPrevFirstPremium() != null ? d.getPrevFirstPremium() : 0L).sum());
        nonLifeSummary.setCountChange(nonLifeSummary.getContractCount() - nonLifeSummary.getPrevContractCount());
        nonLifeSummary.setMonthlyPremiumChange(nonLifeSummary.getMonthlyPremium() - nonLifeSummary.getPrevMonthlyPremium());
        nonLifeSummary.setFirstPremiumChange(nonLifeSummary.getFirstPremium() - nonLifeSummary.getPrevFirstPremium());

        // 최종 정렬: 생보합계 → 생보 개별 → 손보합계 → 손보 개별
        List<DtoInsuranceRanking> finalRankings = new ArrayList<>();
        finalRankings.add(lifeSummary);
        finalRankings.addAll(lifeRankings);
        finalRankings.add(nonLifeSummary);
        finalRankings.addAll(nonLifeRankings);

        result.rankings = finalRankings;

        // 9. 조직별/인별 순위 계산 (당월 currentContracts 기반)
        buildOrgAndPersonRankings(result, currentContracts, performanceMonth);

        return result;
    }

    /**
     * 당월 계약 데이터를 사원코드→조직 매핑으로 그룹핑하여 조직별/인별 순위 생성
     * 생보(ISR1xx)/손보(ISR2xx) 분리
     */
    private void buildOrgAndPersonRankings(InsuranceRankingResult result,
                                           List<ContractMaster> currentContracts,
                                           String performanceMonth) {
        if (currentContracts.isEmpty()) return;

        // 사원코드→조직명 매핑 (마감 스냅샷 기준)
        Set<String> empCodesInContracts = currentContracts.stream()
                .map(ContractMaster::getCollectionEmployeeCode)
                .filter(StringUtils::hasText)
                .collect(Collectors.toSet());

        Map<String, String> empToOrgName = new HashMap<>();
        Map<String, String> empToEmpName = new HashMap<>();

        // 마감 사원마스터에서 사원→직상점포→조직명 매핑 (QueryDSL)
        if (!empCodesInContracts.isEmpty()) {
            Map<String, SyClosingEmployeeMaster> snapMap = buildClosingEmpMap(performanceMonth, empCodesInContracts);
            for (Map.Entry<String, SyClosingEmployeeMaster> entry : snapMap.entrySet()) {
                SyClosingEmployeeMaster snap = entry.getValue();
                // 조직명: 사업단명 사용 (가장 상위 의미있는 조직 단위)
                String orgName = snap.getBusinessUnitName();
                if (!StringUtils.hasText(orgName)) {
                    orgName = snap.getHeadquartersName();
                }
                if (!StringUtils.hasText(orgName)) {
                    orgName = snap.getSubBranchName();
                }
                if (StringUtils.hasText(orgName)) {
                    empToOrgName.put(snap.getEmployeeCode(), orgName);
                }
                if (StringUtils.hasText(snap.getEmployeeName())) {
                    empToEmpName.put(snap.getEmployeeCode(), snap.getEmployeeName());
                }
            }
        }

        // 스냅샷에 없는 사원은 현재 Employee에서 보충
        Set<String> missingEmps = new HashSet<>(empCodesInContracts);
        missingEmps.removeAll(empToOrgName.keySet());
        if (!missingEmps.isEmpty()) {
            List<String> missingList = new ArrayList<>(missingEmps);
            for (int i = 0; i < missingList.size(); i += CHUNK_SIZE) {
                List<String> chunk = missingList.subList(i, Math.min(i + CHUNK_SIZE, missingList.size()));
                List<Employee> employees = employeeRepository.findByEmployeeCodeIn(chunk);
                // StoreMaster에서 조직명 가져오기
                Set<String> storeCodes = employees.stream()
                        .map(Employee::getDirectStore)
                        .filter(StringUtils::hasText)
                        .collect(Collectors.toSet());
                Map<String, String> storeToName = new HashMap<>();
                if (!storeCodes.isEmpty()) {
                    storeMasterRepository.findAllById(storeCodes)
                            .forEach(sm -> storeToName.put(sm.getStoreCode(), sm.getStoreName()));
                }
                for (Employee emp : employees) {
                    if (!empToOrgName.containsKey(emp.getEmployeeCode()) && StringUtils.hasText(emp.getDirectStore())) {
                        String name = storeToName.getOrDefault(emp.getDirectStore(), emp.getDirectStore());
                        empToOrgName.put(emp.getEmployeeCode(), name);
                    }
                    if (!empToEmpName.containsKey(emp.getEmployeeCode()) && StringUtils.hasText(emp.getEmployeeName())) {
                        empToEmpName.put(emp.getEmployeeCode(), emp.getEmployeeName());
                    }
                }
            }
        }

        // 생보/손보 분리
        List<ContractMaster> lifeContracts = currentContracts.stream()
                .filter(c -> StringUtils.hasText(c.getInsuranceCompanyCode()) && c.getInsuranceCompanyCode().startsWith("ISR1"))
                .collect(Collectors.toList());
        List<ContractMaster> nonLifeContracts = currentContracts.stream()
                .filter(c -> StringUtils.hasText(c.getInsuranceCompanyCode()) && c.getInsuranceCompanyCode().startsWith("ISR2"))
                .collect(Collectors.toList());

        // 조직별 순위
        result.lifeOrgRanking = buildOrgRankingList(lifeContracts, empToOrgName);
        result.nonLifeOrgRanking = buildOrgRankingList(nonLifeContracts, empToOrgName);

        // 인별 순위
        result.lifePersonRanking = buildPersonRankingList(lifeContracts, empToEmpName);
        result.nonLifePersonRanking = buildPersonRankingList(nonLifeContracts, empToEmpName);
    }

    private List<DtoOrgRanking> buildOrgRankingList(List<ContractMaster> contracts, Map<String, String> empToOrgName) {
        // 사원코드→조직명으로 매핑 후 조직별 그룹핑
        Map<String, List<ContractMaster>> byOrg = contracts.stream()
                .filter(c -> StringUtils.hasText(c.getCollectionEmployeeCode()))
                .collect(Collectors.groupingBy(c ->
                        empToOrgName.getOrDefault(c.getCollectionEmployeeCode(), "미분류")));

        long totalFirstP = contracts.stream()
                .mapToLong(c -> c.getOriginalPremium() != null ? c.getOriginalPremium() : 0L).sum();

        List<DtoOrgRanking> list = byOrg.entrySet().stream()
                .map(entry -> {
                    DtoOrgRanking dto = new DtoOrgRanking();
                    dto.setOrgName(entry.getKey());
                    List<ContractMaster> orgContracts = entry.getValue();
                    dto.setContractCount(orgContracts.size());
                    long firstP = orgContracts.stream()
                            .mapToLong(c -> c.getOriginalPremium() != null ? c.getOriginalPremium() : 0L).sum();
                    long monthlyP = orgContracts.stream()
                            .mapToLong(this::calcMonthlyNormalizedContract).sum();
                    dto.setFirstPremium(firstP);
                    dto.setMonthlyPremium(monthlyP);
                    dto.setShareRate(totalFirstP > 0
                            ? Math.floor((double) firstP / totalFirstP * 1000.0) / 10.0 : 0.0);
                    return dto;
                })
                .sorted(Comparator.comparing(DtoOrgRanking::getFirstPremium, Comparator.reverseOrder()))
                .collect(Collectors.toList());

        AtomicInteger rank = new AtomicInteger(1);
        list.forEach(dto -> dto.setRank(rank.getAndIncrement()));
        return list;
    }

    private List<DtoPersonRanking> buildPersonRankingList(List<ContractMaster> contracts, Map<String, String> empToEmpName) {
        Map<String, List<ContractMaster>> byPerson = contracts.stream()
                .filter(c -> StringUtils.hasText(c.getCollectionEmployeeCode()))
                .collect(Collectors.groupingBy(ContractMaster::getCollectionEmployeeCode));

        long totalFirstP = contracts.stream()
                .mapToLong(c -> c.getOriginalPremium() != null ? c.getOriginalPremium() : 0L).sum();

        List<DtoPersonRanking> list = byPerson.entrySet().stream()
                .map(entry -> {
                    DtoPersonRanking dto = new DtoPersonRanking();
                    dto.setEmployeeCode(entry.getKey());
                    dto.setEmployeeName(empToEmpName.getOrDefault(entry.getKey(), entry.getKey()));
                    List<ContractMaster> personContracts = entry.getValue();
                    dto.setContractCount(personContracts.size());
                    long firstP = personContracts.stream()
                            .mapToLong(c -> c.getOriginalPremium() != null ? c.getOriginalPremium() : 0L).sum();
                    long monthlyP = personContracts.stream()
                            .mapToLong(this::calcMonthlyNormalizedContract).sum();
                    dto.setFirstPremium(firstP);
                    dto.setMonthlyPremium(monthlyP);
                    dto.setShareRate(totalFirstP > 0
                            ? Math.floor((double) firstP / totalFirstP * 1000.0) / 10.0 : 0.0);
                    return dto;
                })
                .sorted(Comparator.comparing(DtoPersonRanking::getFirstPremium, Comparator.reverseOrder()))
                .collect(Collectors.toList());

        AtomicInteger rank = new AtomicInteger(1);
        list.forEach(dto -> dto.setRank(rank.getAndIncrement()));
        return list;
    }

    /**
     * 보험사 실적순위용 조직 필터 - 현재 사원마스터 기준 (SP와 동일)
     * SP는 사원마스터V.직상점포코드로 F_ORG_TopDown JOIN하므로,
     * Employee.directStore 기준으로 조직 필터 적용
     */
    private Set<String> resolveEmployeeCodesCurrentOrg(String storeCode) {
        if (!StringUtils.hasText(storeCode)) return null;

        Set<String> descendantStores = orgFilterService.findDescendantStoreCodes(storeCode);
        if (descendantStores == null || descendantStores.isEmpty()) return null;

        // Employee.directStore + Employee.storeCode 양쪽 검색 (CLAUDE.md 규칙)
        Set<String> empCodes = new HashSet<>();
        List<Employee> byDirectStore = employeeRepository.findByDirectStoreIn(descendantStores);
        byDirectStore.forEach(e -> empCodes.add(e.getEmployeeCode()));

        List<Employee> byStoreCode = employeeRepository.findByStoreCodeIn(new ArrayList<>(descendantStores));
        byStoreCode.forEach(e -> empCodes.add(e.getEmployeeCode()));

        log.info("resolveEmployeeCodesCurrentOrg: storeCode={}, descendants={}, directStore={}, storeCode={}, total={}",
                storeCode, descendantStores.size(), byDirectStore.size(), byStoreCode.size(), empCodes.size());

        return empCodes.isEmpty() ? null : empCodes;
    }

    /**
     * 보험사 실적순위용 계약마스터 조회 (QueryDSL 청크 분할)
     * 수금사원코드(collectionEmployeeCode)만 사용 — MegaNet SP P_통계_보험사실적순위와 동일
     * 납입주기 IN('월납','6월납','연납','년납') — 일시납/2월납/3월납 제외 (SP 동일)
     * @param isCurrent true=당월(계약상태='C01'), false=전월(NOT IN 'C02','C04','C09','C11')
     */
    private List<ContractMaster> fetchContractsForRanking(Set<String> empCodes, String from, String to, boolean isCurrent) {
        return statsQueryRepository.findContractsForRanking(empCodes, from, to, isCurrent);
    }

    /**
     * 보험사 실적순위용 GA 계약마스터 조회 (QueryDSL 청크 분할)
     * 수금사원코드 OR 모집사원코드 양쪽 조회 후 합집합
     */
    private List<ContractMasterGa> fetchGaContractsForRanking(Set<String> empCodes, String from, String to, boolean isCurrent) {
        return statsQueryRepository.findGaContractsForRanking(empCodes, from, to, isCurrent);
    }

    /**
     * 계약마스터 기반 월납화보험료 계산 (SP VIEW 계산식 재현)
     * 월납:÷1, 2월납:÷2, 6월납:÷6, 연납/년납:÷12, 일시납:0
     */
    private long calcMonthlyNormalizedContract(ContractMaster c) {
        Long premium = c.getOriginalPremium();
        if (premium == null || premium == 0L) return 0L;
        String cycle = c.getPaymentCycle();
        if (cycle == null || "일시납".equals(cycle)) return 0L;
        int divisor;
        switch (cycle) {
            case "월납": divisor = 1; break;
            case "2월납": divisor = 2; break;
            case "3월납": divisor = 3; break;
            case "6월납": divisor = 6; break;
            case "연납": case "년납": divisor = 12; break;
            default: return 0L;
        }
        return premium / divisor;
    }

    private String calcPrevMonth(String performanceMonth) {
        if (performanceMonth == null || performanceMonth.length() < 6) return null;
        int year = Integer.parseInt(performanceMonth.substring(0, 4));
        int month = Integer.parseInt(performanceMonth.substring(4, 6));
        month--;
        if (month < 1) { month = 12; year--; }
        return String.format("%04d%02d", year, month);
    }

    private String calcLastDayOfMonth(String performanceMonth) {
        int year = Integer.parseInt(performanceMonth.substring(0, 4));
        int month = Integer.parseInt(performanceMonth.substring(4, 6));
        java.time.YearMonth ym = java.time.YearMonth.of(year, month);
        return String.format("%04d%02d%02d", year, month, ym.lengthOfMonth());
    }

    private List<CommissionDetailEmployee> filterByContractDateRange(List<CommissionDetailEmployee> details, String from, String to) {
        return details.stream().filter(d -> {
            String cd = d.getContractDate();
            if (cd == null || cd.isEmpty()) return false;
            String cleanCd = cd.replace("-", "");
            if (cleanCd.compareTo(from) < 0) return false;
            if (StringUtils.hasText(to) && cleanCd.compareTo(to) > 0) return false;
            return true;
        }).collect(Collectors.toList());
    }

    private int countDistinctPolicies(List<CommissionDetailEmployee> details) {
        return (int) details.stream()
                .map(d -> (d.getPartnerCompany() != null ? d.getPartnerCompany() : "") + "|" +
                        (d.getPolicyNumber() != null ? d.getPolicyNumber() : ""))
                .distinct()
                .count();
    }

    // ========== Screen 3: 업적총괄 ==========

    /**
     * 업적총괄 - CommissionDetailEmployee 기반, 조직 계층 트리 구조
     * MegaNet TX: Achievement_s
     * 파라미터: contractDateFrom, contractDateTo, storeCode, insurerCode, insurerType,
     *          contractStatus, paymentMethod, productType, employeeCode, employmentType
     */
    public List<DtoPerformanceOverview> getPerformanceSummary(String storeCode,
                                                               String contractDateFrom, String contractDateTo,
                                                               String insurerCode, String insurerType,
                                                               String contractStatus, String paymentMethod,
                                                               String productType, String employeeCode,
                                                               String employeeName, String employmentType) {
        log.debug("getPerformanceSummary - storeCode: {}, from: {}, to: {}, insurer: {}, insurerType: {}, " +
                        "contractStatus: {}, paymentMethod: {}, productType: {}, employeeCode: {}, employeeName: {}, employmentType: {}",
                storeCode, contractDateFrom, contractDateTo, insurerCode, insurerType,
                contractStatus, paymentMethod, productType, employeeCode, employeeName, employmentType);

        String perfMonth = toPerformanceMonth(contractDateFrom);
        if (perfMonth == null) return List.of();

        String from = contractDateFrom != null ? contractDateFrom.replace("-", "") : null;
        String to = contractDateTo != null ? contractDateTo.replace("-", "") : null;

        Set<String> empCodes = resolveEmployeeCodes(storeCode, perfMonth);

        // 당월 데이터: FC + 계약일자 범위
        List<CommissionDetailEmployee> details = fetchCommissionDetails(perfMonth, empCodes, null)
                .stream()
                .filter(d -> "FC".equals(d.getCommissionType()))
                .collect(Collectors.toList());
        details = filterByContractDateRange(details, from, to);

        // 보험사코드 필터 (특정 보험사)
        if (StringUtils.hasText(insurerCode)) {
            details = details.stream()
                    .filter(d -> insurerCode.equals(d.getPartnerCompany()))
                    .collect(Collectors.toList());
        }
        // 보험사 유형 필터 (생보/손보)
        if (StringUtils.hasText(insurerType)) {
            if ("생보".equals(insurerType)) {
                details = details.stream().filter(d -> isLifeInsurance(d.getPartnerCompany())).collect(Collectors.toList());
            } else if ("손보".equals(insurerType)) {
                details = details.stream().filter(d -> isNonLifeInsurance(d.getPartnerCompany())).collect(Collectors.toList());
            }
        }
        // 계약상태 필터
        if (StringUtils.hasText(contractStatus)) {
            details = details.stream()
                    .filter(d -> contractStatus.equals(d.getContractStatus()))
                    .collect(Collectors.toList());
        }
        // 납입방법 필터
        if (StringUtils.hasText(paymentMethod)) {
            details = details.stream()
                    .filter(d -> paymentMethod.equals(d.getPaymentMethod()))
                    .collect(Collectors.toList());
        }
        // 상품구분 필터
        if (StringUtils.hasText(productType)) {
            details = details.stream()
                    .filter(d -> productType.equals(d.getProductCategory()))
                    .collect(Collectors.toList());
        }
        // 사번 필터
        if (StringUtils.hasText(employeeCode)) {
            details = details.stream()
                    .filter(d -> employeeCode.equals(d.getEmployeeCode()))
                    .collect(Collectors.toList());
        }
        log.info("getPerformanceSummary 당월: 전체 필터 후 {}건", details.size());

        // 전월 데이터: 동일 필터
        String prevMonth = calcPrevMonth(perfMonth);
        String prevFrom = prevMonth.substring(0, 4) + prevMonth.substring(4, 6) + "01";
        String prevTo = calcLastDayOfMonth(prevMonth);
        List<CommissionDetailEmployee> prevDetails = filterByContractDateRange(
                fetchCommissionDetails(prevMonth, empCodes, null)
                        .stream()
                        .filter(d -> "FC".equals(d.getCommissionType()))
                        .collect(Collectors.toList()),
                prevFrom, prevTo);
        if (StringUtils.hasText(insurerCode)) {
            prevDetails = prevDetails.stream()
                    .filter(d -> insurerCode.equals(d.getPartnerCompany()))
                    .collect(Collectors.toList());
        }
        if (StringUtils.hasText(insurerType)) {
            if ("생보".equals(insurerType)) {
                prevDetails = prevDetails.stream().filter(d -> isLifeInsurance(d.getPartnerCompany())).collect(Collectors.toList());
            } else if ("손보".equals(insurerType)) {
                prevDetails = prevDetails.stream().filter(d -> isNonLifeInsurance(d.getPartnerCompany())).collect(Collectors.toList());
            }
        }
        if (StringUtils.hasText(contractStatus)) {
            prevDetails = prevDetails.stream().filter(d -> contractStatus.equals(d.getContractStatus())).collect(Collectors.toList());
        }
        if (StringUtils.hasText(paymentMethod)) {
            prevDetails = prevDetails.stream().filter(d -> paymentMethod.equals(d.getPaymentMethod())).collect(Collectors.toList());
        }
        if (StringUtils.hasText(productType)) {
            prevDetails = prevDetails.stream().filter(d -> productType.equals(d.getProductCategory())).collect(Collectors.toList());
        }
        if (StringUtils.hasText(employeeCode)) {
            prevDetails = prevDetails.stream().filter(d -> employeeCode.equals(d.getEmployeeCode())).collect(Collectors.toList());
        }

        // 마감스냅샷 조직 매핑
        Set<String> allEmpCodes = details.stream()
                .map(CommissionDetailEmployee::getEmployeeCode)
                .filter(Objects::nonNull)
                .collect(Collectors.toSet());
        Map<String, SyClosingEmployeeMaster> closingEmpMap = buildClosingEmpMap(perfMonth, allEmpCodes);

        // 전체 재적 사원 (마감스냅샷 기준)
        Set<String> snapshotEmpCodes = resolveEmployeeCodes(storeCode, perfMonth);
        Map<String, SyClosingEmployeeMaster> allClosingMap = buildClosingEmpMap(perfMonth, snapshotEmpCodes);

        // 재적구분 필터 (재직/퇴직/휴직 — 마감 스냅샷 기반)
        if (StringUtils.hasText(employmentType)) {
            Set<String> filteredEmpCodes = new HashSet<>();
            for (Map.Entry<String, SyClosingEmployeeMaster> entry : allClosingMap.entrySet()) {
                SyClosingEmployeeMaster ce = entry.getValue();
                String resigned = ce.getResignedYn();
                boolean isResigned = "Y".equals(resigned) || "T".equals(resigned);
                if ("퇴직".equals(employmentType) && isResigned) {
                    filteredEmpCodes.add(entry.getKey());
                } else if ("재직".equals(employmentType) && !isResigned) {
                    filteredEmpCodes.add(entry.getKey());
                } else if ("휴직".equals(employmentType)) {
                    // 휴직은 별도 필드가 없으므로, 재직도 퇴직도 아닌 경우 포함
                    // 또는 employeeType 필드에 '휴직' 값이 있는 경우
                    String empType = ce.getEmploymentTypeName();
                    if (empType != null && empType.contains("휴직")) {
                        filteredEmpCodes.add(entry.getKey());
                    }
                }
            }
            // 해당 재적구분에 속하는 사원의 데이터만 남김
            details = details.stream()
                    .filter(d -> filteredEmpCodes.contains(d.getEmployeeCode()))
                    .collect(Collectors.toList());
            prevDetails = prevDetails.stream()
                    .filter(d -> filteredEmpCodes.contains(d.getEmployeeCode()))
                    .collect(Collectors.toList());
        }

        // 사원명 필터 (마감 스냅샷 기반 이름 매칭)
        if (StringUtils.hasText(employeeName)) {
            Set<String> nameMatchedEmpCodes = new HashSet<>();
            for (Map.Entry<String, SyClosingEmployeeMaster> entry : closingEmpMap.entrySet()) {
                SyClosingEmployeeMaster ce = entry.getValue();
                if (ce != null && ce.getEmployeeName() != null && ce.getEmployeeName().contains(employeeName)) {
                    nameMatchedEmpCodes.add(entry.getKey());
                }
            }
            details = details.stream()
                    .filter(d -> nameMatchedEmpCodes.contains(d.getEmployeeCode()))
                    .collect(Collectors.toList());
            prevDetails = prevDetails.stream()
                    .filter(d -> nameMatchedEmpCodes.contains(d.getEmployeeCode()))
                    .collect(Collectors.toList());
        }

        // 월납화 계산을 위한 계약마스터 조회
        Set<String> allPolicyNos = new HashSet<>();
        details.forEach(d -> { if (d.getPolicyNumber() != null) allPolicyNos.add(d.getPolicyNumber()); });
        prevDetails.forEach(d -> { if (d.getPolicyNumber() != null) allPolicyNos.add(d.getPolicyNumber()); });
        Map<String, ContractMaster> contractMap = batchFetchContracts(allPolicyNos);

        // 사원코드별 수수료상세 그룹핑
        Map<String, List<CommissionDetailEmployee>> empToDetails = details.stream()
                .filter(d -> StringUtils.hasText(d.getEmployeeCode()))
                .collect(Collectors.groupingBy(CommissionDetailEmployee::getEmployeeCode));
        Map<String, List<CommissionDetailEmployee>> prevEmpToDetails = prevDetails.stream()
                .filter(d -> StringUtils.hasText(d.getEmployeeCode()))
                .collect(Collectors.groupingBy(CommissionDetailEmployee::getEmployeeCode));

        // 조직 계층 트리 구성
        return buildOrgTree(empToDetails, prevEmpToDetails, closingEmpMap, allClosingMap, storeCode, contractMap);
    }

    /**
     * 조직 계층 트리 빌드: 사업단 → 본부 → 지점 → 센터 → 사원
     */
    private List<DtoPerformanceOverview> buildOrgTree(
            Map<String, List<CommissionDetailEmployee>> empToDetails,
            Map<String, List<CommissionDetailEmployee>> prevEmpToDetails,
            Map<String, SyClosingEmployeeMaster> closingEmpMap,
            Map<String, SyClosingEmployeeMaster> allClosingMap,
            String storeCode,
            Map<String, ContractMaster> contractMap) {

        // 1. 모든 실적 있는 사원의 조직 경로 수집
        // OrgPath: 사업단코드/명, 본부코드/명, 지점코드/명, 센터코드/명
        // 각 레벨별로 소속 사원 분류
        Map<String, Set<String>> buEmps = new LinkedHashMap<>();       // 본부 → 사원Set
        Map<String, Set<String>> branchEmps = new LinkedHashMap<>();   // 지점 → 사원Set
        Map<String, Set<String>> centerEmps = new LinkedHashMap<>();   // 센터 → 사원Set

        // 사원의 최하위 점포코드 결정
        Map<String, String> empToLowestStore = new LinkedHashMap<>();
        for (String ec : empToDetails.keySet()) {
            SyClosingEmployeeMaster ce = closingEmpMap.get(ec);
            if (ce == null) continue;
            String centerCd = ce.getColUnnamed2(); // 센터코드
            String branchCd = ce.getSubBranchCode(); // 지점코드
            String hqCd = ce.getHeadquartersCode(); // 본부코드

            if (StringUtils.hasText(centerCd) && !centerCd.equals(branchCd)) {
                centerEmps.computeIfAbsent(centerCd, k -> new LinkedHashSet<>()).add(ec);
                empToLowestStore.put(ec, centerCd);
            } else if (StringUtils.hasText(branchCd) && !branchCd.equals(hqCd)) {
                branchEmps.computeIfAbsent(branchCd, k -> new LinkedHashSet<>()).add(ec);
                empToLowestStore.put(ec, branchCd);
            } else if (StringUtils.hasText(hqCd)) {
                buEmps.computeIfAbsent(hqCd, k -> new LinkedHashSet<>()).add(ec);
                empToLowestStore.put(ec, hqCd);
            }
        }

        List<DtoPerformanceOverview> result = new ArrayList<>();

        // 2. 사업단 합계 (레벨 1)
        List<CommissionDetailEmployee> allDetails = empToDetails.values().stream()
                .flatMap(Collection::stream).collect(Collectors.toList());
        List<CommissionDetailEmployee> allPrevDetails = prevEmpToDetails.values().stream()
                .flatMap(Collection::stream).collect(Collectors.toList());

        int totalHeadCount = (int) allClosingMap.values().stream()
                .filter(ce -> !"Y".equals(ce.getResignedYn()) && !"T".equals(ce.getResignedYn()))
                .count();
        int totalActive = (int) empToDetails.keySet().stream()
                .filter(ec -> !empToDetails.get(ec).isEmpty()).count();
        int prevActive = (int) prevEmpToDetails.keySet().stream()
                .filter(ec -> !prevEmpToDetails.get(ec).isEmpty()).count();

        DtoPerformanceOverview buTotal = new DtoPerformanceOverview();
        buTotal.setStoreLevel(1);
        buTotal.setSortOrder4(1);
        buTotal.setBusinessUnitCode(storeCode);
        buTotal.setBusinessUnit(getStoreNameFromClosing(allClosingMap, storeCode));
        buTotal.setStoreCode(storeCode);
        buTotal.setHeadCountTotal(totalHeadCount);
        buTotal.setHeadCountActive(totalActive);
        buTotal.setPrevHeadCountActive(prevActive);
        buTotal.setActiveRate(totalHeadCount > 0 ? Math.round((double) totalActive / totalHeadCount * 1000.0) / 10.0 : 0.0);
        aggregatePerformanceOverview(buTotal, allDetails, contractMap);
        aggregatePrevPerformanceOverview(buTotal, allPrevDetails);
        result.add(buTotal);

        // 3. 본부별 → 지점별 → 센터별 → 사원별 트리 전개
        // 본부 목록 수집 (실적 있는 사원의 본부)
        Map<String, String> hqNames = new LinkedHashMap<>();
        for (SyClosingEmployeeMaster ce : closingEmpMap.values()) {
            if (StringUtils.hasText(ce.getHeadquartersCode())) {
                hqNames.putIfAbsent(ce.getHeadquartersCode(), ce.getHeadquartersName());
            }
        }

        for (Map.Entry<String, String> hqEntry : hqNames.entrySet()) {
            String hqCode = hqEntry.getKey();
            String hqName = hqEntry.getValue();

            // 이 본부에 속한 사원 전체 (모든 하위 포함)
            Set<String> hqAllEmps = new LinkedHashSet<>();
            for (Map.Entry<String, SyClosingEmployeeMaster> ceEntry : closingEmpMap.entrySet()) {
                if (hqCode.equals(ceEntry.getValue().getHeadquartersCode())) {
                    hqAllEmps.add(ceEntry.getKey());
                }
            }

            List<CommissionDetailEmployee> hqDetails = hqAllEmps.stream()
                    .flatMap(ec -> empToDetails.getOrDefault(ec, Collections.emptyList()).stream())
                    .collect(Collectors.toList());
            if (hqDetails.isEmpty()) continue;

            List<CommissionDetailEmployee> hqPrevDetails = hqAllEmps.stream()
                    .flatMap(ec -> prevEmpToDetails.getOrDefault(ec, Collections.emptyList()).stream())
                    .collect(Collectors.toList());

            // 본부 직할 사원 (본부에 직접 소속, 지점 없음) → 레벨 99
            Set<String> hqDirectEmps = buEmps.getOrDefault(hqCode, Collections.emptySet());
            for (String ec : hqDirectEmps) {
                DtoPerformanceOverview empDto = buildEmployeeRow(ec, empToDetails, prevEmpToDetails,
                        closingEmpMap, storeCode, hqCode, hqName, null, null, null, null, contractMap);
                if (empDto != null) result.add(empDto);
            }

            // 본부 합계 (레벨 2)
            int hqHeadTotal = (int) allClosingMap.values().stream()
                    .filter(ce -> hqCode.equals(ce.getHeadquartersCode()))
                    .filter(ce -> !"Y".equals(ce.getResignedYn()) && !"T".equals(ce.getResignedYn()))
                    .count();
            int hqActive = (int) hqAllEmps.stream()
                    .filter(ec -> empToDetails.containsKey(ec) && !empToDetails.get(ec).isEmpty())
                    .count();
            int hqPrevActive = (int) hqAllEmps.stream()
                    .filter(ec -> prevEmpToDetails.containsKey(ec) && !prevEmpToDetails.get(ec).isEmpty())
                    .count();

            DtoPerformanceOverview hqTotal = new DtoPerformanceOverview();
            hqTotal.setStoreLevel(2);
            hqTotal.setSortOrder4(2);
            hqTotal.setBusinessUnitCode(storeCode);
            hqTotal.setBusinessUnit(getStoreNameFromClosing(allClosingMap, storeCode));
            hqTotal.setHeadquartersCode(hqCode);
            hqTotal.setHeadquartersName(hqName);
            hqTotal.setStoreCode(hqCode);
            hqTotal.setHeadCountTotal(hqHeadTotal);
            hqTotal.setHeadCountActive(hqActive);
            hqTotal.setPrevHeadCountActive(hqPrevActive);
            hqTotal.setActiveRate(hqHeadTotal > 0 ? Math.round((double) hqActive / hqHeadTotal * 1000.0) / 10.0 : 0.0);
            aggregatePerformanceOverview(hqTotal, hqDetails, contractMap);
            aggregatePrevPerformanceOverview(hqTotal, hqPrevDetails);
            result.add(hqTotal);

            // 지점 목록 (이 본부 하위)
            Map<String, String> branchNames = new LinkedHashMap<>();
            for (SyClosingEmployeeMaster ce : closingEmpMap.values()) {
                if (hqCode.equals(ce.getHeadquartersCode()) && StringUtils.hasText(ce.getSubBranchCode())
                        && !ce.getSubBranchCode().equals(hqCode)) {
                    branchNames.putIfAbsent(ce.getSubBranchCode(), ce.getSubBranchName());
                }
            }

            for (Map.Entry<String, String> brEntry : branchNames.entrySet()) {
                String brCode = brEntry.getKey();
                String brName = brEntry.getValue();

                Set<String> brAllEmps = new LinkedHashSet<>();
                for (Map.Entry<String, SyClosingEmployeeMaster> ceEntry : closingEmpMap.entrySet()) {
                    SyClosingEmployeeMaster ce = ceEntry.getValue();
                    if (hqCode.equals(ce.getHeadquartersCode()) && brCode.equals(ce.getSubBranchCode())) {
                        brAllEmps.add(ceEntry.getKey());
                    }
                }

                List<CommissionDetailEmployee> brDetails = brAllEmps.stream()
                        .flatMap(ec -> empToDetails.getOrDefault(ec, Collections.emptyList()).stream())
                        .collect(Collectors.toList());
                if (brDetails.isEmpty()) continue;

                List<CommissionDetailEmployee> brPrevDetails = brAllEmps.stream()
                        .flatMap(ec -> prevEmpToDetails.getOrDefault(ec, Collections.emptyList()).stream())
                        .collect(Collectors.toList());

                // 지점 합계 (레벨 4)
                int brHeadTotal = (int) allClosingMap.values().stream()
                        .filter(ce -> hqCode.equals(ce.getHeadquartersCode()) && brCode.equals(ce.getSubBranchCode()))
                        .filter(ce -> !"Y".equals(ce.getResignedYn()) && !"T".equals(ce.getResignedYn()))
                        .count();
                int brActive = (int) brAllEmps.stream()
                        .filter(ec -> empToDetails.containsKey(ec) && !empToDetails.get(ec).isEmpty())
                        .count();

                DtoPerformanceOverview brTotal = new DtoPerformanceOverview();
                brTotal.setStoreLevel(4);
                brTotal.setSortOrder4(3);
                brTotal.setBusinessUnitCode(storeCode);
                brTotal.setBusinessUnit(getStoreNameFromClosing(allClosingMap, storeCode));
                brTotal.setHeadquartersCode(hqCode);
                brTotal.setHeadquartersName(hqName);
                brTotal.setBranchCode(brCode);
                brTotal.setBranchName(brName);
                brTotal.setStoreCode(brCode);
                brTotal.setHeadCountTotal(brHeadTotal);
                brTotal.setHeadCountActive(brActive);
                brTotal.setActiveRate(brHeadTotal > 0 ? Math.round((double) brActive / brHeadTotal * 1000.0) / 10.0 : 0.0);
                aggregatePerformanceOverview(brTotal, brDetails, contractMap);
                aggregatePrevPerformanceOverview(brTotal, brPrevDetails);
                result.add(brTotal);

                // 센터 목록 (이 지점 하위)
                Map<String, String> centerNames = new LinkedHashMap<>();
                for (SyClosingEmployeeMaster ce : closingEmpMap.values()) {
                    if (hqCode.equals(ce.getHeadquartersCode()) && brCode.equals(ce.getSubBranchCode())
                            && StringUtils.hasText(ce.getColUnnamed2()) && !ce.getColUnnamed2().equals(brCode)) {
                        centerNames.putIfAbsent(ce.getColUnnamed2(), ce.getName());
                    }
                }

                for (Map.Entry<String, String> ctEntry : centerNames.entrySet()) {
                    String ctCode = ctEntry.getKey();
                    String ctName = ctEntry.getValue();

                    Set<String> ctAllEmps = new LinkedHashSet<>();
                    for (Map.Entry<String, SyClosingEmployeeMaster> ceEntry : closingEmpMap.entrySet()) {
                        SyClosingEmployeeMaster ce = ceEntry.getValue();
                        if (hqCode.equals(ce.getHeadquartersCode()) && brCode.equals(ce.getSubBranchCode())
                                && ctCode.equals(ce.getColUnnamed2())) {
                            ctAllEmps.add(ceEntry.getKey());
                        }
                    }

                    List<CommissionDetailEmployee> ctDetails = ctAllEmps.stream()
                            .flatMap(ec -> empToDetails.getOrDefault(ec, Collections.emptyList()).stream())
                            .collect(Collectors.toList());
                    if (ctDetails.isEmpty()) continue;

                    List<CommissionDetailEmployee> ctPrevDetails = ctAllEmps.stream()
                            .flatMap(ec -> prevEmpToDetails.getOrDefault(ec, Collections.emptyList()).stream())
                            .collect(Collectors.toList());

                    // 센터 합계 (레벨 5)
                    int ctHeadTotal = (int) allClosingMap.values().stream()
                            .filter(ce -> hqCode.equals(ce.getHeadquartersCode()) && brCode.equals(ce.getSubBranchCode())
                                    && ctCode.equals(ce.getColUnnamed2()))
                            .filter(ce -> !"Y".equals(ce.getResignedYn()) && !"T".equals(ce.getResignedYn()))
                            .count();
                    int ctActive = (int) ctAllEmps.stream()
                            .filter(ec -> empToDetails.containsKey(ec) && !empToDetails.get(ec).isEmpty())
                            .count();

                    DtoPerformanceOverview ctTotal = new DtoPerformanceOverview();
                    ctTotal.setStoreLevel(5);
                    ctTotal.setSortOrder4(4);
                    ctTotal.setBusinessUnitCode(storeCode);
                    ctTotal.setBusinessUnit(getStoreNameFromClosing(allClosingMap, storeCode));
                    ctTotal.setHeadquartersCode(hqCode);
                    ctTotal.setHeadquartersName(hqName);
                    ctTotal.setBranchCode(brCode);
                    ctTotal.setBranchName(brName);
                    ctTotal.setCenterCode(ctCode);
                    ctTotal.setCenterName(ctName);
                    ctTotal.setStoreCode(ctCode);
                    ctTotal.setHeadCountTotal(ctHeadTotal);
                    ctTotal.setHeadCountActive(ctActive);
                    ctTotal.setActiveRate(ctHeadTotal > 0 ? Math.round((double) ctActive / ctHeadTotal * 1000.0) / 10.0 : 0.0);
                    aggregatePerformanceOverview(ctTotal, ctDetails, contractMap);
                    aggregatePrevPerformanceOverview(ctTotal, ctPrevDetails);
                    result.add(ctTotal);

                    // 센터 소속 사원 (레벨 99)
                    Set<String> ctDirectEmps = centerEmps.getOrDefault(ctCode, Collections.emptySet());
                    for (String ec : ctDirectEmps) {
                        DtoPerformanceOverview empDto = buildEmployeeRow(ec, empToDetails, prevEmpToDetails,
                                closingEmpMap, storeCode,
                                hqCode, hqName, brCode, brName, ctCode, ctName, contractMap);
                        if (empDto != null) result.add(empDto);
                    }
                }

                // 지점 직할 사원 (센터 없이 지점에 직접 소속)
                Set<String> brDirectEmps = branchEmps.getOrDefault(brCode, Collections.emptySet());
                for (String ec : brDirectEmps) {
                    DtoPerformanceOverview empDto = buildEmployeeRow(ec, empToDetails, prevEmpToDetails,
                            closingEmpMap, storeCode, hqCode, hqName, brCode, brName, null, null, contractMap);
                    if (empDto != null) result.add(empDto);
                }
            }
        }

        return result;
    }

    private DtoPerformanceOverview buildEmployeeRow(String empCode,
                                                     Map<String, List<CommissionDetailEmployee>> empToDetails,
                                                     Map<String, List<CommissionDetailEmployee>> prevEmpToDetails,
                                                     Map<String, SyClosingEmployeeMaster> closingEmpMap,
                                                     String buCode,
                                                     String hqCode, String hqName,
                                                     String brCode, String brName,
                                                     String ctCode, String ctName,
                                                     Map<String, ContractMaster> contractMap) {
        List<CommissionDetailEmployee> empDetails = empToDetails.getOrDefault(empCode, Collections.emptyList());
        if (empDetails.isEmpty()) return null;

        SyClosingEmployeeMaster ce = closingEmpMap.get(empCode);
        DtoPerformanceOverview dto = new DtoPerformanceOverview();
        dto.setStoreLevel(99);
        dto.setSortOrder4(10);
        dto.setBusinessUnitCode(buCode);
        dto.setBusinessUnit(ce != null ? ce.getBusinessUnitName() : null);
        dto.setHeadquartersCode(hqCode);
        dto.setHeadquartersName(hqName);
        dto.setBranchCode(brCode);
        dto.setBranchName(brName);
        dto.setCenterCode(ctCode);
        dto.setCenterName(ctName);
        dto.setStoreCode(ce != null ? ce.getDirectStoreCode() : null);
        dto.setEmployeeCode(empCode);
        dto.setEmployeeName(ce != null ? ce.getEmployeeName() + "[" + empCode + "]" : empCode);
        dto.setHeadCountTotal(0);
        dto.setHeadCountActive(1);
        dto.setPrevHeadCountActive(prevEmpToDetails.containsKey(empCode) && !prevEmpToDetails.get(empCode).isEmpty() ? 1 : 0);
        dto.setActiveRate(0.0);

        aggregatePerformanceOverview(dto, empDetails, contractMap);
        List<CommissionDetailEmployee> prevEmpDetails = prevEmpToDetails.getOrDefault(empCode, Collections.emptyList());
        aggregatePrevPerformanceOverview(dto, prevEmpDetails);
        return dto;
    }

    private String getStoreNameFromClosing(Map<String, SyClosingEmployeeMaster> closingMap, String storeCode) {
        return closingMap.values().stream()
                .filter(ce -> storeCode.equals(ce.getBusinessUnitCode()))
                .map(SyClosingEmployeeMaster::getBusinessUnitName)
                .filter(Objects::nonNull)
                .findFirst()
                .orElse(storeCode);
    }

    private void aggregatePerformanceOverview(DtoPerformanceOverview dto, List<CommissionDetailEmployee> details,
                                               Map<String, ContractMaster> contractMap) {
        int lifeCount = 0, nonLifeCount = 0, autoCount = 0, generalCount = 0;
        long lifeMonthlyP = 0, lifeFirstP = 0, lifeMonthlyIns = 0;
        long nonLifeMonthlyP = 0, nonLifeFirstP = 0, nonLifeMonthlyIns = 0;
        long autoPremium = 0, generalPremium = 0;

        // 보종별 (생보)
        long wholeLife = 0, protection = 0, ci = 0, executive = 0, term = 0;
        long annuity = 0, annuitySavings = 0, variableWholeLife = 0, vul = 0, va = 0;
        // 보종별 (손보)
        long nlProtection = 0, nlAnnuity = 0, nlProperty = 0, nlSavings = 0;

        Set<String> lifePolices = new HashSet<>();
        Set<String> nonLifePolicies = new HashSet<>();
        Set<String> autoPolicies = new HashSet<>();
        Set<String> generalPolicies = new HashSet<>();

        for (CommissionDetailEmployee d : details) {
            String pc = d.getPartnerCompany();
            String prodCat = d.getProductCategory();
            String prodType = d.getProductInsuranceType();
            long monthlyP = calcMonthlyNormalized(d, contractMap);
            long paidP = d.getPaidPremium() != null ? d.getPaidPremium() : 0L;
            long convertedP = d.getConvertedPremium() != null ? d.getConvertedPremium() : 0L;

            String policyKey = (pc != null ? pc : "") + "|" + (d.getPolicyNumber() != null ? d.getPolicyNumber() : "");

            boolean isAuto = prodCat != null && prodCat.contains("자동차");
            boolean isGen = prodCat != null && prodCat.contains("일반");

            if (isAuto) {
                autoPremium += paidP;
                autoPolicies.add(policyKey);
            } else if (isGen) {
                generalPremium += paidP;
                generalPolicies.add(policyKey);
            } else if (isLifeInsurance(pc)) {
                lifeMonthlyP += monthlyP;
                lifeFirstP += paidP;
                lifeMonthlyIns += convertedP;
                lifePolices.add(policyKey);

                // 보종 분류
                if (prodType != null) {
                    if (prodType.contains("종신") && !prodType.contains("변액")) wholeLife += monthlyP;
                    else if (prodType.contains("보장")) protection += monthlyP;
                    else if (prodType.contains("CI") || prodType.contains("ci")) ci += monthlyP;
                    else if (prodType.contains("경영인") || prodType.contains("정기")) {
                        if (prodType.contains("경영인")) executive += monthlyP;
                        else term += monthlyP;
                    }
                    else if (prodType.contains("연금저축")) annuitySavings += monthlyP;
                    else if (prodType.contains("연금")) annuity += monthlyP;
                    else if (prodType.contains("변액종신")) variableWholeLife += monthlyP;
                    else if (prodType.contains("VUL") || prodType.contains("vul")) vul += monthlyP;
                    else if (prodType.contains("VA") || prodType.contains("va")) va += monthlyP;
                }
            } else if (isNonLifeInsurance(pc)) {
                nonLifeMonthlyP += monthlyP;
                nonLifeFirstP += paidP;
                nonLifeMonthlyIns += convertedP;
                nonLifePolicies.add(policyKey);

                if (prodType != null) {
                    if (prodType.contains("보장")) nlProtection += monthlyP;
                    else if (prodType.contains("연금")) nlAnnuity += monthlyP;
                    else if (prodType.contains("재물") || prodType.contains("화재")) nlProperty += monthlyP;
                    else if (prodType.contains("저축")) nlSavings += monthlyP;
                }
            }
        }

        dto.setLifeCount(lifePolices.size());
        dto.setLifeMonthlyPremium(lifeMonthlyP);
        dto.setLifeFirstPremium(lifeFirstP);
        dto.setLifeMonthlyInsurance(lifeMonthlyIns);

        dto.setLifeWholeLife(wholeLife);
        dto.setLifeProtection(protection);
        dto.setLifeCi(ci);
        dto.setLifeExecutive(executive);
        dto.setLifeTerm(term);
        dto.setLifeAnnuity(annuity);
        dto.setLifeAnnuitySavings(annuitySavings);
        dto.setLifeVariableWholeLife(variableWholeLife);
        dto.setLifeVul(vul);
        dto.setLifeVa(va);

        dto.setNonLifeCount(nonLifePolicies.size());
        dto.setNonLifeMonthlyPremium(nonLifeMonthlyP);
        dto.setNonLifeFirstPremium(nonLifeFirstP);
        dto.setNonLifeMonthlyInsurance(nonLifeMonthlyIns);

        dto.setNonLifeProtection(nlProtection);
        dto.setNonLifeAnnuity(nlAnnuity);
        dto.setNonLifeProperty(nlProperty);
        dto.setNonLifeSavings(nlSavings);

        dto.setAutoCount(autoPolicies.size());
        dto.setAutoPremium(autoPremium);

        dto.setGeneralCount(generalPolicies.size());
        dto.setGeneralPremium(generalPremium);
    }

    private void aggregatePrevPerformanceOverview(DtoPerformanceOverview dto, List<CommissionDetailEmployee> details) {
        Set<String> lifePolicies = new HashSet<>();
        Set<String> nonLifePolicies = new HashSet<>();
        Set<String> autoPolicies = new HashSet<>();
        Set<String> generalPolicies = new HashSet<>();
        long lifeFirstP = 0, nonLifeFirstP = 0, autoPremium = 0, generalPremium = 0;

        for (CommissionDetailEmployee d : details) {
            String pc = d.getPartnerCompany();
            String prodCat = d.getProductCategory();
            long paidP = d.getPaidPremium() != null ? d.getPaidPremium() : 0L;
            String policyKey = (pc != null ? pc : "") + "|" + (d.getPolicyNumber() != null ? d.getPolicyNumber() : "");

            boolean isAuto = prodCat != null && prodCat.contains("자동차");
            boolean isGen = prodCat != null && prodCat.contains("일반");

            if (isAuto) {
                autoPremium += paidP;
                autoPolicies.add(policyKey);
            } else if (isGen) {
                generalPremium += paidP;
                generalPolicies.add(policyKey);
            } else if (isLifeInsurance(pc)) {
                lifeFirstP += paidP;
                lifePolicies.add(policyKey);
            } else if (isNonLifeInsurance(pc)) {
                nonLifeFirstP += paidP;
                nonLifePolicies.add(policyKey);
            }
        }

        dto.setPrevLifeCount(lifePolicies.size());
        dto.setPrevLifeFirstPremium(lifeFirstP);
        dto.setPrevNonLifeCount(nonLifePolicies.size());
        dto.setPrevNonLifeFirstPremium(nonLifeFirstP);
        dto.setPrevAutoCount(autoPolicies.size());
        dto.setPrevAutoPremium(autoPremium);
        dto.setPrevGeneralCount(generalPolicies.size());
        dto.setPrevGeneralPremium(generalPremium);
    }

    // ========== Screen 4: 보험사별현황 ==========

    /**
     * 보험사별 현황 - CommissionDetailEmployee 기반, 조직계층×ISR 피벗
     * MegaNet TX: SalesInsuSiljukF_s
     * 파라미터: contractDateFrom, contractDateTo, storeCode, insurerCode
     */
    public List<DtoInsuranceStatus> getInsuranceStatus(String storeCode,
                                                        String contractDateFrom, String contractDateTo,
                                                        String insurerCode, String insurerType,
                                                        String contractStatus, String paymentMethod,
                                                        String productType, String employeeCode,
                                                        String employmentType) {
        log.debug("getInsuranceStatus - storeCode: {}, from: {}, to: {}, insurer: {}, insurerType: {}, " +
                        "contractStatus: {}, paymentMethod: {}, productType: {}, employeeCode: {}, employmentType: {}",
                storeCode, contractDateFrom, contractDateTo, insurerCode, insurerType,
                contractStatus, paymentMethod, productType, employeeCode, employmentType);

        String perfMonth = toPerformanceMonth(contractDateFrom);
        if (perfMonth == null) return List.of();

        String from = contractDateFrom != null ? contractDateFrom.replace("-", "") : null;
        String to = contractDateTo != null ? contractDateTo.replace("-", "") : null;

        Set<String> empCodes = resolveEmployeeCodes(storeCode, perfMonth);

        // FC + 계약일자 범위 + ISR 필터
        List<CommissionDetailEmployee> details = fetchCommissionDetails(perfMonth, empCodes, null)
                .stream()
                .filter(d -> "FC".equals(d.getCommissionType()))
                .collect(Collectors.toList());
        details = filterByContractDateRange(details, from, to);
        if (StringUtils.hasText(insurerCode)) {
            details = details.stream()
                    .filter(d -> insurerCode.equals(d.getPartnerCompany()))
                    .collect(Collectors.toList());
        }
        // 보험사 유형 필터 (생보/손보)
        if (StringUtils.hasText(insurerType)) {
            if ("생보".equals(insurerType)) {
                details = details.stream().filter(d -> isLifeInsurance(d.getPartnerCompany())).collect(Collectors.toList());
            } else if ("손보".equals(insurerType)) {
                details = details.stream().filter(d -> isNonLifeInsurance(d.getPartnerCompany())).collect(Collectors.toList());
            }
        }
        // 계약상태 필터
        if (StringUtils.hasText(contractStatus)) {
            details = details.stream()
                    .filter(d -> contractStatus.equals(d.getContractStatus()))
                    .collect(Collectors.toList());
        }
        // 납입방법 필터
        if (StringUtils.hasText(paymentMethod)) {
            details = details.stream()
                    .filter(d -> paymentMethod.equals(d.getPaymentMethod()))
                    .collect(Collectors.toList());
        }
        // 상품구분 필터
        if (StringUtils.hasText(productType)) {
            details = details.stream()
                    .filter(d -> productType.equals(d.getProductCategory()))
                    .collect(Collectors.toList());
        }
        // 사번 필터
        if (StringUtils.hasText(employeeCode)) {
            details = details.stream()
                    .filter(d -> employeeCode.equals(d.getEmployeeCode()))
                    .collect(Collectors.toList());
        }
        log.info("getInsuranceStatus FC+계약일자+전체필터 후: {}건", details.size());

        // 마감스냅샷 조직 매핑
        Set<String> allEmpCodes = details.stream()
                .map(CommissionDetailEmployee::getEmployeeCode)
                .filter(Objects::nonNull)
                .collect(Collectors.toSet());
        Map<String, SyClosingEmployeeMaster> closingEmpMap = buildClosingEmpMap(perfMonth, allEmpCodes);
        Set<String> snapshotEmpCodes = resolveEmployeeCodes(storeCode, perfMonth);
        Map<String, SyClosingEmployeeMaster> allClosingMap = buildClosingEmpMap(perfMonth, snapshotEmpCodes);

        // 재적구분 필터 (재직/퇴직/휴직 — 마감 스냅샷 기반)
        if (StringUtils.hasText(employmentType)) {
            Set<String> filteredEmpCodes = new HashSet<>();
            for (Map.Entry<String, SyClosingEmployeeMaster> entry : allClosingMap.entrySet()) {
                SyClosingEmployeeMaster ce = entry.getValue();
                String resigned = ce.getResignedYn();
                boolean isResigned = "Y".equals(resigned) || "T".equals(resigned);
                if ("퇴직".equals(employmentType) && isResigned) {
                    filteredEmpCodes.add(entry.getKey());
                } else if ("재직".equals(employmentType) && !isResigned) {
                    filteredEmpCodes.add(entry.getKey());
                } else if ("휴직".equals(employmentType)) {
                    String empType = ce.getEmploymentTypeName();
                    if (empType != null && empType.contains("휴직")) {
                        filteredEmpCodes.add(entry.getKey());
                    }
                }
            }
            details = details.stream()
                    .filter(d -> filteredEmpCodes.contains(d.getEmployeeCode()))
                    .collect(Collectors.toList());
        }

        // 월납화 계산을 위한 계약마스터 조회
        Set<String> policyNos = details.stream()
                .map(CommissionDetailEmployee::getPolicyNumber)
                .filter(p -> p != null && !p.isEmpty())
                .collect(Collectors.toSet());
        Map<String, ContractMaster> contractMap = batchFetchContracts(policyNos);

        // 사원코드별 수수료상세 그룹핑
        Map<String, List<CommissionDetailEmployee>> empToDetails = details.stream()
                .filter(d -> StringUtils.hasText(d.getEmployeeCode()))
                .collect(Collectors.groupingBy(CommissionDetailEmployee::getEmployeeCode));

        // 조직 계층 트리 구성 (보험사별현황용)
        return buildInsuranceStatusTree(empToDetails, closingEmpMap, allClosingMap, storeCode, contractMap);
    }

    /**
     * 보험사별현황용 조직 계층 트리 빌드
     */
    private List<DtoInsuranceStatus> buildInsuranceStatusTree(
            Map<String, List<CommissionDetailEmployee>> empToDetails,
            Map<String, SyClosingEmployeeMaster> closingEmpMap,
            Map<String, SyClosingEmployeeMaster> allClosingMap,
            String storeCode,
            Map<String, ContractMaster> contractMap) {

        List<DtoInsuranceStatus> result = new ArrayList<>();

        // 전체 데이터
        List<CommissionDetailEmployee> allDetails = empToDetails.values().stream()
                .flatMap(Collection::stream).collect(Collectors.toList());

        // 1. 사업단 합계 (레벨 1)
        DtoInsuranceStatus buTotal = buildInsuranceStatusRow(allDetails, 1, storeCode, contractMap);
        buTotal.setBusinessUnitCode(storeCode);
        buTotal.setBusinessUnit(getStoreNameFromClosing(allClosingMap, storeCode));
        result.add(buTotal);

        // 2. 본부별 트리 전개
        Map<String, String> hqNames = new LinkedHashMap<>();
        for (SyClosingEmployeeMaster ce : closingEmpMap.values()) {
            if (StringUtils.hasText(ce.getHeadquartersCode())) {
                hqNames.putIfAbsent(ce.getHeadquartersCode(), ce.getHeadquartersName());
            }
        }

        for (Map.Entry<String, String> hqEntry : hqNames.entrySet()) {
            String hqCode = hqEntry.getKey();
            String hqName = hqEntry.getValue();

            Set<String> hqEmps = closingEmpMap.entrySet().stream()
                    .filter(e -> hqCode.equals(e.getValue().getHeadquartersCode()))
                    .map(Map.Entry::getKey).collect(Collectors.toSet());

            List<CommissionDetailEmployee> hqDetails = hqEmps.stream()
                    .flatMap(ec -> empToDetails.getOrDefault(ec, Collections.emptyList()).stream())
                    .collect(Collectors.toList());
            if (hqDetails.isEmpty()) continue;

            // 본부 합계 (레벨 2)
            DtoInsuranceStatus hqTotal = buildInsuranceStatusRow(hqDetails, 2, hqCode, contractMap);
            hqTotal.setBusinessUnitCode(storeCode);
            hqTotal.setBusinessUnit(getStoreNameFromClosing(allClosingMap, storeCode));
            hqTotal.setHeadquartersCode(hqCode);
            hqTotal.setHeadquartersName(hqName);
            result.add(hqTotal);

            // 본부 직할 사원 (레벨 7)
            for (String ec : hqEmps) {
                SyClosingEmployeeMaster ce = closingEmpMap.get(ec);
                if (ce == null) continue;
                String brCode = ce.getSubBranchCode();
                // 본부 직할 = 지점코드 없거나 본부코드와 동일
                if (!StringUtils.hasText(brCode) || brCode.equals(hqCode)) {
                    List<CommissionDetailEmployee> empDetails = empToDetails.getOrDefault(ec, Collections.emptyList());
                    if (!empDetails.isEmpty()) {
                        DtoInsuranceStatus empRow = buildInsuranceStatusRow(empDetails, 7, ce.getDirectStoreCode(), contractMap);
                        empRow.setBusinessUnitCode(storeCode);
                        empRow.setHeadquartersCode(hqCode);
                        empRow.setHeadquartersName(hqName);
                        empRow.setEmployeeCode(ec);
                        empRow.setEmployeeName(ce.getEmployeeName());
                        result.add(empRow);
                    }
                }
            }

            // 지점별
            Map<String, String> branchNames = new LinkedHashMap<>();
            for (SyClosingEmployeeMaster ce : closingEmpMap.values()) {
                if (hqCode.equals(ce.getHeadquartersCode()) && StringUtils.hasText(ce.getSubBranchCode())
                        && !ce.getSubBranchCode().equals(hqCode)) {
                    branchNames.putIfAbsent(ce.getSubBranchCode(), ce.getSubBranchName());
                }
            }

            for (Map.Entry<String, String> brEntry : branchNames.entrySet()) {
                String brCode = brEntry.getKey();
                String brName = brEntry.getValue();

                Set<String> brEmps = closingEmpMap.entrySet().stream()
                        .filter(e -> hqCode.equals(e.getValue().getHeadquartersCode())
                                && brCode.equals(e.getValue().getSubBranchCode()))
                        .map(Map.Entry::getKey).collect(Collectors.toSet());

                List<CommissionDetailEmployee> brDetails = brEmps.stream()
                        .flatMap(ec -> empToDetails.getOrDefault(ec, Collections.emptyList()).stream())
                        .collect(Collectors.toList());
                if (brDetails.isEmpty()) continue;

                // 지점 합계 (레벨 4)
                DtoInsuranceStatus brTotal = buildInsuranceStatusRow(brDetails, 4, brCode, contractMap);
                brTotal.setBusinessUnitCode(storeCode);
                brTotal.setHeadquartersCode(hqCode);
                brTotal.setHeadquartersName(hqName);
                brTotal.setBranchCode(brCode);
                brTotal.setBranchName(brName);
                result.add(brTotal);

                // 센터별
                Map<String, String> centerNames = new LinkedHashMap<>();
                for (SyClosingEmployeeMaster ce : closingEmpMap.values()) {
                    if (hqCode.equals(ce.getHeadquartersCode()) && brCode.equals(ce.getSubBranchCode())
                            && StringUtils.hasText(ce.getColUnnamed2()) && !ce.getColUnnamed2().equals(brCode)) {
                        centerNames.putIfAbsent(ce.getColUnnamed2(), ce.getName());
                    }
                }

                for (Map.Entry<String, String> ctEntry : centerNames.entrySet()) {
                    String ctCode = ctEntry.getKey();
                    String ctName = ctEntry.getValue();

                    Set<String> ctEmps = closingEmpMap.entrySet().stream()
                            .filter(e -> hqCode.equals(e.getValue().getHeadquartersCode())
                                    && brCode.equals(e.getValue().getSubBranchCode())
                                    && ctCode.equals(e.getValue().getColUnnamed2()))
                            .map(Map.Entry::getKey).collect(Collectors.toSet());

                    List<CommissionDetailEmployee> ctDetails = ctEmps.stream()
                            .flatMap(ec -> empToDetails.getOrDefault(ec, Collections.emptyList()).stream())
                            .collect(Collectors.toList());
                    if (ctDetails.isEmpty()) continue;

                    // 센터 합계 (레벨 5)
                    DtoInsuranceStatus ctTotal = buildInsuranceStatusRow(ctDetails, 5, ctCode, contractMap);
                    ctTotal.setBusinessUnitCode(storeCode);
                    ctTotal.setHeadquartersCode(hqCode);
                    ctTotal.setHeadquartersName(hqName);
                    ctTotal.setBranchCode(brCode);
                    ctTotal.setBranchName(brName);
                    ctTotal.setCenterCode(ctCode);
                    ctTotal.setCenterName(ctName);
                    result.add(ctTotal);

                    // 센터 소속 사원 (레벨 7)
                    for (String ec : ctEmps) {
                        List<CommissionDetailEmployee> empDetails = empToDetails.getOrDefault(ec, Collections.emptyList());
                        if (empDetails.isEmpty()) continue;
                        SyClosingEmployeeMaster ce = closingEmpMap.get(ec);
                        DtoInsuranceStatus empRow = buildInsuranceStatusRow(empDetails, 7,
                                ce != null ? ce.getDirectStoreCode() : null, contractMap);
                        empRow.setBusinessUnitCode(storeCode);
                        empRow.setHeadquartersCode(hqCode);
                        empRow.setHeadquartersName(hqName);
                        empRow.setBranchCode(brCode);
                        empRow.setBranchName(brName);
                        empRow.setCenterCode(ctCode);
                        empRow.setCenterName(ctName);
                        empRow.setEmployeeCode(ec);
                        empRow.setEmployeeName(ce != null ? ce.getEmployeeName() : ec);
                        result.add(empRow);
                    }
                }

                // 지점 직할 사원 (센터 없이 지점에 직접 소속)
                for (String ec : brEmps) {
                    SyClosingEmployeeMaster ce = closingEmpMap.get(ec);
                    if (ce == null) continue;
                    String ctCode = ce.getColUnnamed2();
                    if (StringUtils.hasText(ctCode) && !ctCode.equals(brCode)) continue; // 센터 소속 → 스킵
                    List<CommissionDetailEmployee> empDetails = empToDetails.getOrDefault(ec, Collections.emptyList());
                    if (empDetails.isEmpty()) continue;
                    DtoInsuranceStatus empRow = buildInsuranceStatusRow(empDetails, 7, ce.getDirectStoreCode(), contractMap);
                    empRow.setBusinessUnitCode(storeCode);
                    empRow.setHeadquartersCode(hqCode);
                    empRow.setHeadquartersName(hqName);
                    empRow.setBranchCode(brCode);
                    empRow.setBranchName(brName);
                    empRow.setEmployeeCode(ec);
                    empRow.setEmployeeName(ce.getEmployeeName());
                    result.add(empRow);
                }
            }
        }

        return result;
    }

    private DtoInsuranceStatus buildInsuranceStatusRow(List<CommissionDetailEmployee> details, int level, String storeCode,
                                                        Map<String, ContractMaster> contractMap) {
        DtoInsuranceStatus dto = new DtoInsuranceStatus();
        dto.setStoreLevel(level);
        dto.setStoreCode(storeCode);

        // 전체/생보/손보 합계
        int totalCount = countDistinctPolicies(details);
        long totalFirstP = details.stream().mapToLong(d -> d.getPaidPremium() != null ? d.getPaidPremium() : 0L).sum();
        long totalMonthlyP = details.stream().mapToLong(d -> calcMonthlyNormalized(d, contractMap)).sum();
        long totalConverted = details.stream().mapToLong(d -> d.getConvertedPremium() != null ? d.getConvertedPremium() : 0L).sum();

        dto.setTotalCount(totalCount);
        dto.setTotalMonthlyPremium(totalMonthlyP);
        dto.setTotalFirstPremium(totalFirstP);
        dto.setTotalConverted(totalConverted);

        // 생보/손보 분류
        List<CommissionDetailEmployee> lifeDetails = details.stream().filter(d -> isLifeInsurance(d.getPartnerCompany())).collect(Collectors.toList());
        List<CommissionDetailEmployee> nonLifeDetails = details.stream().filter(d -> isNonLifeInsurance(d.getPartnerCompany())).collect(Collectors.toList());

        dto.setLifeCount(countDistinctPolicies(lifeDetails));
        dto.setLifeMonthlyPremium(lifeDetails.stream().mapToLong(d -> calcMonthlyNormalized(d, contractMap)).sum());
        dto.setLifeFirstPremium(lifeDetails.stream().mapToLong(d -> d.getPaidPremium() != null ? d.getPaidPremium() : 0L).sum());
        dto.setLifeConverted(lifeDetails.stream().mapToLong(d -> d.getConvertedPremium() != null ? d.getConvertedPremium() : 0L).sum());

        dto.setNonLifeCount(countDistinctPolicies(nonLifeDetails));
        dto.setNonLifeMonthlyPremium(nonLifeDetails.stream().mapToLong(d -> calcMonthlyNormalized(d, contractMap)).sum());
        dto.setNonLifeFirstPremium(nonLifeDetails.stream().mapToLong(d -> d.getPaidPremium() != null ? d.getPaidPremium() : 0L).sum());
        dto.setNonLifeConverted(nonLifeDetails.stream().mapToLong(d -> d.getConvertedPremium() != null ? d.getConvertedPremium() : 0L).sum());

        // ISR별 집계
        Map<String, DtoInsuranceStatus.InsuranceMetrics> isrMap = new LinkedHashMap<>();
        Map<String, List<CommissionDetailEmployee>> byIsr = details.stream()
                .filter(d -> StringUtils.hasText(d.getPartnerCompany()))
                .collect(Collectors.groupingBy(CommissionDetailEmployee::getPartnerCompany));

        for (Map.Entry<String, List<CommissionDetailEmployee>> isrEntry : byIsr.entrySet()) {
            DtoInsuranceStatus.InsuranceMetrics metrics = new DtoInsuranceStatus.InsuranceMetrics();
            List<CommissionDetailEmployee> isrDetails = isrEntry.getValue();
            metrics.setCount(countDistinctPolicies(isrDetails));
            metrics.setMonthlyPremium(isrDetails.stream().mapToLong(d -> calcMonthlyNormalized(d, contractMap)).sum());
            metrics.setFirstPremium(isrDetails.stream().mapToLong(d -> d.getPaidPremium() != null ? d.getPaidPremium() : 0L).sum());
            metrics.setConverted(isrDetails.stream().mapToLong(d -> d.getConvertedPremium() != null ? d.getConvertedPremium() : 0L).sum());
            isrMap.put(isrEntry.getKey(), metrics);
        }
        dto.setInsuranceData(isrMap);

        return dto;
    }

    // ========== Screen 5: 월별업적현황 ==========

    /**
     * 월별 실적 - CommissionDetailEmployee 기반, 월별×ISR 피벗
     * MegaNet TX: SalesmonthSiljukF_s
     * 파라미터: contractDateFrom, contractDateTo, storeCode, insurerCode
     */
    public List<DtoMonthlyPerformance> getMonthlyPerformance(String storeCode,
                                                              String contractDateFrom, String contractDateTo,
                                                              String insurerCode, String insurerType,
                                                              String productType, String contractStatus,
                                                              String employmentType, String paymentMethod,
                                                              String employeeCode) {
        log.debug("getMonthlyPerformance - storeCode: {}, from: {}, to: {}, insurer: {}, insurerType: {}, " +
                        "productType: {}, contractStatus: {}, employmentType: {}, paymentMethod: {}, employeeCode: {}",
                storeCode, contractDateFrom, contractDateTo, insurerCode, insurerType,
                productType, contractStatus, employmentType, paymentMethod, employeeCode);

        if (!StringUtils.hasText(contractDateFrom)) return List.of();
        String from = contractDateFrom.replace("-", "");
        String to = StringUtils.hasText(contractDateTo) ? contractDateTo.replace("-", "") : from;

        // 날짜 범위에서 월도 범위 도출
        String monthFrom = from.substring(0, 6);
        String monthTo = to.length() >= 6 ? to.substring(0, 6) : monthFrom;
        List<String> months = generateMonthRange(monthFrom, monthTo);

        List<DtoMonthlyPerformance> result = new ArrayList<>();
        for (String month : months) {
            Set<String> empCodes = resolveEmployeeCodes(storeCode, month);

            // 재적구분 필터 (재직/퇴직/휴직 — 마감 스냅샷 기반)
            if (StringUtils.hasText(employmentType)) {
                Map<String, SyClosingEmployeeMaster> monthClosingMap = buildClosingEmpMap(month, empCodes);
                Set<String> filteredEmpCodes = new HashSet<>();
                for (Map.Entry<String, SyClosingEmployeeMaster> entry : monthClosingMap.entrySet()) {
                    SyClosingEmployeeMaster ce = entry.getValue();
                    String resigned = ce.getResignedYn();
                    boolean isResigned = "Y".equals(resigned) || "T".equals(resigned);
                    if ("퇴직".equals(employmentType) && isResigned) {
                        filteredEmpCodes.add(entry.getKey());
                    } else if ("재직".equals(employmentType) && !isResigned) {
                        filteredEmpCodes.add(entry.getKey());
                    } else if ("휴직".equals(employmentType)) {
                        String empType = ce.getEmploymentTypeName();
                        if (empType != null && empType.contains("휴직")) {
                            filteredEmpCodes.add(entry.getKey());
                        }
                    }
                }
                empCodes = filteredEmpCodes;
            }

            // 월도별 날짜 범위 계산
            String mFrom = month + "01";
            String mTo = calcLastDayOfMonth(month);
            // contractDateFrom/To 범위와 교차
            String effectiveFrom = mFrom.compareTo(from) >= 0 ? mFrom : from;
            String effectiveTo = mTo.compareTo(to) <= 0 ? mTo : to;

            // FC + 계약일자 범위 + ISR 필터
            List<CommissionDetailEmployee> details = fetchCommissionDetails(month, empCodes, null)
                    .stream()
                    .filter(d -> "FC".equals(d.getCommissionType()))
                    .collect(Collectors.toList());
            details = filterByContractDateRange(details, effectiveFrom, effectiveTo);
            if (StringUtils.hasText(insurerCode)) {
                details = details.stream()
                        .filter(d -> insurerCode.equals(d.getPartnerCompany()))
                        .collect(Collectors.toList());
            }
            // 보험사 유형 필터 (생보/손보)
            if (StringUtils.hasText(insurerType)) {
                if ("생보".equals(insurerType)) {
                    details = details.stream().filter(d -> isLifeInsurance(d.getPartnerCompany())).collect(Collectors.toList());
                } else if ("손보".equals(insurerType)) {
                    details = details.stream().filter(d -> isNonLifeInsurance(d.getPartnerCompany())).collect(Collectors.toList());
                }
            }
            // 계약상태 필터
            if (StringUtils.hasText(contractStatus)) {
                details = details.stream()
                        .filter(d -> contractStatus.equals(d.getContractStatus()))
                        .collect(Collectors.toList());
            }
            // 납입방법 필터
            if (StringUtils.hasText(paymentMethod)) {
                details = details.stream()
                        .filter(d -> paymentMethod.equals(d.getPaymentMethod()))
                        .collect(Collectors.toList());
            }
            // 상품구분 필터
            if (StringUtils.hasText(productType)) {
                details = details.stream()
                        .filter(d -> productType.equals(d.getProductCategory()))
                        .collect(Collectors.toList());
            }
            // 사번 필터
            if (StringUtils.hasText(employeeCode)) {
                details = details.stream()
                        .filter(d -> employeeCode.equals(d.getEmployeeCode()))
                        .collect(Collectors.toList());
            }

            // 계약마스터에서 납입주기 조회 (월납화 계산용)
            Set<String> policyNos = details.stream()
                    .map(CommissionDetailEmployee::getPolicyNumber)
                    .filter(StringUtils::hasText)
                    .collect(Collectors.toSet());
            Map<String, ContractMaster> contractMap = batchFetchContracts(policyNos);

            DtoMonthlyPerformance dto = new DtoMonthlyPerformance();
            dto.setPerformanceMonth(month);

            // 전체 합계
            int totalCount = countDistinctPolicies(details);
            long totalFirstP = details.stream().mapToLong(d -> d.getPaidPremium() != null ? d.getPaidPremium() : 0L).sum();
            long totalMonthlyP = details.stream().mapToLong(d -> calcMonthlyNormalized(d, contractMap)).sum();
            long totalConverted = details.stream().mapToLong(d -> d.getConvertedPremium() != null ? d.getConvertedPremium() : 0L).sum();

            dto.setTotalCount(totalCount);
            dto.setTotalFirstPremium(totalFirstP);
            dto.setTotalMonthlyPremium(totalMonthlyP);
            dto.setTotalConverted(totalConverted);

            // 생보/손보 분류
            List<CommissionDetailEmployee> lifeDetails = details.stream().filter(d -> isLifeInsurance(d.getPartnerCompany())).collect(Collectors.toList());
            List<CommissionDetailEmployee> nonLifeDetails = details.stream().filter(d -> isNonLifeInsurance(d.getPartnerCompany())).collect(Collectors.toList());

            dto.setLifeCount(countDistinctPolicies(lifeDetails));
            dto.setLifeFirstPremium(lifeDetails.stream().mapToLong(d -> d.getPaidPremium() != null ? d.getPaidPremium() : 0L).sum());
            dto.setLifeMonthlyPremium(lifeDetails.stream().mapToLong(d -> calcMonthlyNormalized(d, contractMap)).sum());
            dto.setLifeConverted(lifeDetails.stream().mapToLong(d -> d.getConvertedPremium() != null ? d.getConvertedPremium() : 0L).sum());

            dto.setNonLifeCount(countDistinctPolicies(nonLifeDetails));
            dto.setNonLifeFirstPremium(nonLifeDetails.stream().mapToLong(d -> d.getPaidPremium() != null ? d.getPaidPremium() : 0L).sum());
            dto.setNonLifeMonthlyPremium(nonLifeDetails.stream().mapToLong(d -> calcMonthlyNormalized(d, contractMap)).sum());
            dto.setNonLifeConverted(nonLifeDetails.stream().mapToLong(d -> d.getConvertedPremium() != null ? d.getConvertedPremium() : 0L).sum());

            // ISR별 집계
            Map<String, DtoInsuranceStatus.InsuranceMetrics> isrMap = new LinkedHashMap<>();
            Map<String, List<CommissionDetailEmployee>> byIsr = details.stream()
                    .filter(d -> StringUtils.hasText(d.getPartnerCompany()))
                    .collect(Collectors.groupingBy(CommissionDetailEmployee::getPartnerCompany));

            for (Map.Entry<String, List<CommissionDetailEmployee>> isrEntry : byIsr.entrySet()) {
                DtoInsuranceStatus.InsuranceMetrics metrics = new DtoInsuranceStatus.InsuranceMetrics();
                List<CommissionDetailEmployee> isrDetails = isrEntry.getValue();
                metrics.setCount(countDistinctPolicies(isrDetails));
                metrics.setMonthlyPremium(isrDetails.stream().mapToLong(d -> calcMonthlyNormalized(d, contractMap)).sum());
                metrics.setFirstPremium(isrDetails.stream().mapToLong(d -> d.getPaidPremium() != null ? d.getPaidPremium() : 0L).sum());
                metrics.setConverted(isrDetails.stream().mapToLong(d -> d.getConvertedPremium() != null ? d.getConvertedPremium() : 0L).sum());
                isrMap.put(isrEntry.getKey(), metrics);
            }
            dto.setInsuranceData(isrMap);

            result.add(dto);
        }

        return result;
    }

    /**
     * 납입주기별 월납화보험료 계산.
     * 월납=납입보험료, 연납=납입보험료/12, 일시납=0 등.
     */
    private long calcMonthlyNormalized(CommissionDetailEmployee d, Map<String, ContractMaster> contractMap) {
        long paid = d.getPaidPremium() != null ? d.getPaidPremium() : 0L;
        if (paid == 0) return 0;
        String policyNo = d.getPolicyNumber();
        ContractMaster cm = (policyNo != null) ? contractMap.get(policyNo) : null;
        String cycle = (cm != null) ? cm.getPaymentCycle() : null;
        int divisor = getPaymentCycleDivisor(cycle);
        if (divisor == 0) return 0; // 일시납 → 월납화=0
        return paid / divisor;
    }

    private int getPaymentCycleDivisor(String paymentCycle) {
        if (paymentCycle == null) return 1;
        switch (paymentCycle) {
            case "월납": return 1;
            case "2월납": return 2;
            case "3월납": return 3;
            case "6월납": return 6;
            case "연납": return 12;
            case "일시납": return 0;
            default: return 1;
        }
    }

    private List<String> generateMonthRange(String from, String to) {
        List<String> months = new ArrayList<>();
        int yearFrom = Integer.parseInt(from.substring(0, 4));
        int monthFrom = Integer.parseInt(from.substring(4, 6));
        int yearTo = Integer.parseInt(to.substring(0, 4));
        int monthTo = Integer.parseInt(to.substring(4, 6));

        int y = yearFrom, m = monthFrom;
        while (y < yearTo || (y == yearTo && m <= monthTo)) {
            months.add(String.format("%04d%02d", y, m));
            m++;
            if (m > 12) { m = 1; y++; }
        }
        return months;
    }

    // ========== Screen 6: 부문별업적순위 ==========

    /**
     * 부서별 순위 - CommissionDetailEmployee 기반, 사원별 집계 후 순위.
     * MegaNet TX_NAME: PartialAchievementRank_s
     */
    public List<DtoDeptRanking> getDeptRanking(String storeCode, String contractDateFrom,
                                                String contractDateTo, String insurerCode,
                                                String insurerType, String contractStatus,
                                                String paymentMethod, String productType) {
        log.debug("getDeptRanking - storeCode: {}, from: {}, to: {}, insurer: {}, insurerType: {}, " +
                        "contractStatus: {}, paymentMethod: {}, productType: {}",
                storeCode, contractDateFrom, contractDateTo, insurerCode, insurerType,
                contractStatus, paymentMethod, productType);

        if (!StringUtils.hasText(contractDateFrom)) return List.of();
        String from = contractDateFrom.replace("-", "");
        String to = StringUtils.hasText(contractDateTo) ? contractDateTo.replace("-", "") : from;

        String perfMonth = toPerformanceMonth(from);
        if (perfMonth == null) return List.of();

        // 마감 스냅샷 기반 사원코드 resolve + FC + 계약일자 + ISR 필터
        Set<String> empCodes = resolveEmployeeCodes(storeCode, perfMonth);
        List<CommissionDetailEmployee> details = fetchCommissionDetails(perfMonth, empCodes, null)
                .stream()
                .filter(d -> "FC".equals(d.getCommissionType()))
                .collect(Collectors.toList());
        details = filterByContractDateRange(details, from, to);
        if (StringUtils.hasText(insurerCode)) {
            details = details.stream()
                    .filter(d -> insurerCode.equals(d.getPartnerCompany()))
                    .collect(Collectors.toList());
        }
        // 보험사 유형 필터 (생보/손보)
        if (StringUtils.hasText(insurerType)) {
            if ("생보".equals(insurerType)) {
                details = details.stream().filter(d -> isLifeInsurance(d.getPartnerCompany())).collect(Collectors.toList());
            } else if ("손보".equals(insurerType)) {
                details = details.stream().filter(d -> isNonLifeInsurance(d.getPartnerCompany())).collect(Collectors.toList());
            }
        }
        // 계약상태 필터
        if (StringUtils.hasText(contractStatus)) {
            details = details.stream()
                    .filter(d -> contractStatus.equals(d.getContractStatus()))
                    .collect(Collectors.toList());
        }
        // 납입방법 필터
        if (StringUtils.hasText(paymentMethod)) {
            details = details.stream()
                    .filter(d -> paymentMethod.equals(d.getPaymentMethod()))
                    .collect(Collectors.toList());
        }
        // 상품구분 필터
        if (StringUtils.hasText(productType)) {
            details = details.stream()
                    .filter(d -> productType.equals(d.getProductCategory()))
                    .collect(Collectors.toList());
        }

        // 계약마스터에서 납입주기 조회 (월납화 계산용)
        Set<String> policyNos = details.stream()
                .map(CommissionDetailEmployee::getPolicyNumber)
                .filter(StringUtils::hasText)
                .collect(Collectors.toSet());
        Map<String, ContractMaster> contractMap = batchFetchContracts(policyNos);

        // 마감스냅샷 조직 매핑
        Set<String> allEmpCodes = details.stream()
                .map(CommissionDetailEmployee::getEmployeeCode)
                .filter(Objects::nonNull)
                .collect(Collectors.toSet());
        Map<String, SyClosingEmployeeMaster> closingEmpMap = buildClosingEmpMap(perfMonth, allEmpCodes);
        Map<String, Employee> empMap = batchFetchEmployees(allEmpCodes);

        // 사원별 그룹핑
        Map<String, List<CommissionDetailEmployee>> empToDetails = details.stream()
                .filter(d -> StringUtils.hasText(d.getEmployeeCode()))
                .collect(Collectors.groupingBy(CommissionDetailEmployee::getEmployeeCode));

        List<DtoDeptRanking> rankings = empToDetails.entrySet().stream()
                .map(entry -> {
                    String empCode = entry.getKey();
                    List<CommissionDetailEmployee> empDetails = entry.getValue();
                    SyClosingEmployeeMaster ce = closingEmpMap.get(empCode);
                    Employee emp = empMap.get(empCode);

                    DtoDeptRanking dto = new DtoDeptRanking();
                    dto.setEmployeeCode(empCode);

                    if (ce != null) {
                        dto.setBusinessUnitCode(ce.getBusinessUnitCode());
                        dto.setBusinessUnit(ce.getBusinessUnitName());
                        dto.setHeadquartersCode(ce.getHeadquartersCode());
                        dto.setHeadquarters(ce.getHeadquartersName());
                        dto.setBranchCode(ce.getSubBranchCode());
                        dto.setBranch(ce.getSubBranchName());
                        dto.setCenter(ce.getName());
                        dto.setEmployeeName(ce.getEmployeeName());
                    } else if (emp != null) {
                        dto.setEmployeeName(emp.getEmployeeName());
                    }

                    // 생보/손보/자동차/일반 분류 집계
                    long lifeMonthlyP = 0, lifeFirstP = 0, lifeMonthlyIns = 0, lifeConv = 0;
                    long nlMonthlyP = 0, nlFirstP = 0, nlMonthlyIns = 0, nlConv = 0;
                    long autoMonthlyP = 0, autoFirstP = 0;
                    long genMonthlyP = 0, genFirstP = 0;
                    long totalConv = 0;
                    Set<String> lifePolicies = new HashSet<>(), nlPolicies = new HashSet<>();
                    Set<String> autoPolicies = new HashSet<>(), genPolicies = new HashSet<>();

                    for (CommissionDetailEmployee d : empDetails) {
                        String pc = d.getPartnerCompany();
                        String prodCat = d.getProductCategory();
                        long paidP = d.getPaidPremium() != null ? d.getPaidPremium() : 0L;
                        long convP = d.getConvertedPremium() != null ? d.getConvertedPremium() : 0L;
                        long monthlyNorm = calcMonthlyNormalized(d, contractMap);
                        String policyKey = (pc != null ? pc : "") + "|" + (d.getPolicyNumber() != null ? d.getPolicyNumber() : "");
                        totalConv += convP;

                        boolean isAuto = prodCat != null && prodCat.contains("자동차");
                        boolean isGen = prodCat != null && prodCat.contains("일반");

                        if (isAuto) {
                            autoMonthlyP += monthlyNorm; autoFirstP += paidP; autoPolicies.add(policyKey);
                        } else if (isGen) {
                            genMonthlyP += monthlyNorm; genFirstP += paidP; genPolicies.add(policyKey);
                        } else if (isLifeInsurance(pc)) {
                            lifeMonthlyP += monthlyNorm; lifeFirstP += paidP; lifeMonthlyIns += paidP; lifeConv += convP;
                            lifePolicies.add(policyKey);
                        } else if (isNonLifeInsurance(pc)) {
                            nlMonthlyP += monthlyNorm; nlFirstP += paidP; nlMonthlyIns += paidP; nlConv += convP;
                            nlPolicies.add(policyKey);
                        }
                    }

                    int totalCnt = countDistinctPolicies(empDetails);
                    long totalMonthlyP = lifeMonthlyP + nlMonthlyP + autoMonthlyP + genMonthlyP;
                    long totalFirstP = lifeFirstP + nlFirstP + autoFirstP + genFirstP;

                    dto.setTotalCount(totalCnt);
                    dto.setTotalMonthlyPremium(totalMonthlyP);
                    dto.setTotalFirstPremium(totalFirstP);
                    dto.setTotalPremium(totalFirstP);
                    dto.setTotalConverted(totalConv);

                    dto.setLifeCount(lifePolicies.size());
                    dto.setLifeMonthlyPremium(lifeMonthlyP);
                    dto.setLifeFirstPremium(lifeFirstP);
                    dto.setLifeMonthlyInsurance(lifeMonthlyIns);
                    dto.setLifeConverted(lifeConv);

                    dto.setNonLifeCount(nlPolicies.size());
                    dto.setNonLifeMonthlyPremium(nlMonthlyP);
                    dto.setNonLifeFirstPremium(nlFirstP);
                    dto.setNonLifeMonthlyInsurance(nlMonthlyIns);
                    dto.setNonLifeConverted(nlConv);

                    dto.setAutoCount(autoPolicies.size());
                    dto.setAutoMonthlyPremium(autoMonthlyP);
                    dto.setAutoFirstPremium(autoFirstP);

                    dto.setGeneralCount(genPolicies.size());
                    dto.setGeneralMonthlyPremium(genMonthlyP);
                    dto.setGeneralFirstPremium(genFirstP);

                    return dto;
                })
                .sorted(Comparator.comparing(DtoDeptRanking::getTotalCount,
                        Comparator.nullsLast(Comparator.reverseOrder())))
                .collect(Collectors.toList());

        // 순위 부여
        AtomicInteger rankCounter = new AtomicInteger(1);
        rankings.forEach(dto -> dto.setRank(rankCounter.getAndIncrement()));

        return rankings;
    }

    // ========== Legacy: 영업일보 (본사/사업단) ==========

    public List<Map<String, Object>> getDailyReport(String storeCode, String contractDateFrom, String contractDateTo,
                                                     String insuranceType, String insuranceCompanyCode,
                                                     String orgLevel) {
        log.debug("getDailyReport - storeCode: {}, from: {}, to: {}", storeCode, contractDateFrom, contractDateTo);

        String from = contractDateFrom != null ? contractDateFrom.replace("-", "") : null;
        String to = contractDateTo != null ? contractDateTo.replace("-", "") : null;
        if (from == null || to == null) return List.of();

        String perfMonth = toPerformanceMonth(from);
        if (perfMonth == null) return List.of();

        Set<String> empCodes = resolveEmployeeCodes(storeCode, perfMonth);
        List<CommissionDetailEmployee> details = fetchCommissionDetails(perfMonth, empCodes,
                StringUtils.hasText(insuranceCompanyCode) ? insuranceCompanyCode : null);

        // 계약일자 범위 필터 (MegaNet은 계약일자 기준으로 조회)
        if (StringUtils.hasText(from)) {
            details = details.stream().filter(d -> {
                String cd = d.getContractDate();
                if (cd == null || cd.isEmpty()) return false;
                String cleanCd = cd.replace("-", "");
                if (cleanCd.compareTo(from) < 0) return false;
                if (StringUtils.hasText(to) && cleanCd.compareTo(to) > 0) return false;
                return true;
            }).collect(Collectors.toList());
            log.info("getDailyReport 계약일자 필터 후: {}건 ({}~{})", details.size(), from, to);
        }

        // 수수료구분='FC' 필터 (관리자 레코드 제외)
        details = details.stream()
                .filter(d -> "FC".equals(d.getCommissionType()))
                .collect(Collectors.toList());

        // 보험사유형 필터
        if (StringUtils.hasText(insuranceType) && !StringUtils.hasText(insuranceCompanyCode)) {
            details = details.stream().filter(d -> {
                if ("생보".equals(insuranceType)) return isLifeInsurance(d.getPartnerCompany());
                if ("손보".equals(insuranceType)) return isNonLifeInsurance(d.getPartnerCompany());
                return true;
            }).collect(Collectors.toList());
        }

        // contractDate별 그룹핑
        return details.stream()
                .collect(Collectors.groupingBy(d -> d.getContractDate() != null ? d.getContractDate() : ""))
                .entrySet().stream()
                .sorted(Map.Entry.comparingByKey())
                .map(entry -> {
                    Map<String, Object> map = new HashMap<>();
                    map.put("reportDate", entry.getKey());
                    map.put("totalContracts", countDistinctPolicies(entry.getValue()));
                    map.put("totalPremium", entry.getValue().stream()
                            .mapToLong(d -> d.getPaidPremium() != null ? d.getPaidPremium() : 0L)
                            .sum());
                    return map;
                })
                .toList();
    }

    // ========== Response Methods ==========

    public ResponseDailyReportPage getDailyReportResponse(String storeCode, String contractDateFrom, String contractDateTo,
                                                          String insuranceType, String insuranceCompanyCode,
                                                          String orgLevel) {
        ResponseDailyReportPage response = new ResponseDailyReportPage();
        try {
            List<Map<String, Object>> reports = getDailyReport(storeCode, contractDateFrom, contractDateTo,
                    insuranceType, insuranceCompanyCode, orgLevel);
            List<DtoDailyReport> dtoList = reports.stream()
                    .map(map -> {
                        DtoDailyReport dto = new DtoDailyReport();
                        dto.setReportDate((String) map.getOrDefault("reportDate", null));
                        dto.setTotalContracts((Integer) map.getOrDefault("totalContracts", null));
                        dto.setTotalPremium((Long) map.getOrDefault("totalPremium", null));
                        return dto;
                    })
                    .toList();
            response.setResult(true);
            response.setMessage("영업일보 조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(dtoList.size());
            response.setTotalPages(1);
            response.setSize(dtoList.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("영업일보 조회 실패", e);
            response.setResult(false);
            response.setMessage("영업일보 조회 실패: " + e.getMessage());
            response.setContent(List.of());
        }
        return response;
    }

    public ResponseInsuranceStatusPage getInsuranceStatusResponse(String storeCode,
                                                                  String contractDateFrom, String contractDateTo,
                                                                  String insurerCode, String insurerType,
                                                                  String orgLevel, String contractStatus,
                                                                  String employmentType, String paymentMethod,
                                                                  String productType, String employeeCode,
                                                                  String includeSubOrg, String dataSource) {
        ResponseInsuranceStatusPage response = new ResponseInsuranceStatusPage();
        try {
            List<DtoInsuranceStatus> list = getInsuranceStatus(storeCode, contractDateFrom, contractDateTo, insurerCode,
                    insurerType, contractStatus, paymentMethod, productType, employeeCode, employmentType);
            response.setResult(true);
            response.setMessage("보험사별 현황 조회 성공");
            response.setContent(list);
            response.setTotalElements(list.size());
            response.setTotalPages(1);
            response.setSize(list.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("보험사별 현황 조회 실패", e);
            response.setResult(false);
            response.setMessage("보험사별 현황 조회 실패: " + e.getMessage());
            response.setContent(List.of());
        }
        return response;
    }

    public ResponseDeptRankingPage getDeptRankingResponse(String storeCode, String contractDateFrom,
                                                          String contractDateTo, String insurerCode,
                                                          String insurerType, String rankingType,
                                                          String queryType, String contractStatus,
                                                          String paymentMethod, String productType,
                                                          String dataSource) {
        ResponseDeptRankingPage response = new ResponseDeptRankingPage();
        try {
            List<DtoDeptRanking> list = getDeptRanking(storeCode, contractDateFrom, contractDateTo, insurerCode,
                    insurerType, contractStatus, paymentMethod, productType);
            response.setResult(true);
            response.setMessage("부서별 순위 조회 성공");
            response.setContent(list);
            response.setTotalElements(list.size());
            response.setTotalPages(1);
            response.setSize(list.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("부서별 순위 조회 실패", e);
            response.setResult(false);
            response.setMessage("부서별 순위 조회 실패: " + e.getMessage());
            response.setContent(List.of());
        }
        return response;
    }

    public ResponseInsuranceRankingPage getInsuranceRankingResponse(String storeCode, String performanceMonth,
                                                                      String rankingType, String registrationType,
                                                                      String insurerCode, String viewType,
                                                                      String dataSource) {
        ResponseInsuranceRankingPage response = new ResponseInsuranceRankingPage();
        try {
            InsuranceRankingResult full = getInsuranceRankingFull(storeCode, performanceMonth);
            response.setResult(true);
            response.setMessage("보험사별 순위 조회 성공");
            response.setContent(full.rankings);
            response.setTotalElements(full.rankings.size());
            response.setTotalPages(1);
            response.setSize(full.rankings.size());
            response.setCurrentPage(0);
            response.setLifeOrgRanking(full.lifeOrgRanking);
            response.setLifePersonRanking(full.lifePersonRanking);
            response.setNonLifeOrgRanking(full.nonLifeOrgRanking);
            response.setNonLifePersonRanking(full.nonLifePersonRanking);
        } catch (Exception e) {
            log.error("보험사별 순위 조회 실패", e);
            response.setResult(false);
            response.setMessage("보험사별 순위 조회 실패: " + e.getMessage());
            response.setContent(List.of());
        }
        return response;
    }

    public ResponseMonthlyPerformancePage getMonthlyPerformanceResponse(String storeCode,
                                                                       String contractDateFrom, String contractDateTo,
                                                                       String insurerCode, String insurerType,
                                                                       String productType, String contractStatus,
                                                                       String employmentType, String paymentMethod,
                                                                       String employeeCode, String dataSource) {
        ResponseMonthlyPerformancePage response = new ResponseMonthlyPerformancePage();
        try {
            List<DtoMonthlyPerformance> list = getMonthlyPerformance(storeCode, contractDateFrom, contractDateTo, insurerCode,
                    insurerType, productType, contractStatus, employmentType, paymentMethod, employeeCode);
            response.setResult(true);
            response.setMessage("월별 실적 조회 성공");
            response.setContent(list);
            response.setTotalElements(list.size());
            response.setTotalPages(1);
            response.setSize(list.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("월별 실적 조회 실패", e);
            response.setResult(false);
            response.setMessage("월별 실적 조회 실패: " + e.getMessage());
            response.setContent(List.of());
        }
        return response;
    }

    public ResponseDailyReportByPersonPage getDailyReportByPersonResponse(String storeCode,
                                                                          String contractDateFrom, String contractDateTo,
                                                                          String paymentMethod, String orgLevel,
                                                                          String contractType, String insurerType,
                                                                          String insurerCode, String employeeName,
                                                                          String employeeCode, String includeSubOrg,
                                                                          String dataSource) {
        ResponseDailyReportByPersonPage response = new ResponseDailyReportByPersonPage();
        try {
            List<DtoDailyReportByPerson> list = getDailyReportByPerson(
                    storeCode, contractDateFrom, contractDateTo, paymentMethod, orgLevel,
                    contractType, insurerType, insurerCode, employeeName, includeSubOrg, dataSource);
            response.setResult(true);
            response.setMessage("영업일보(인별) 조회 성공");
            response.setContent(list);
            response.setTotalElements(list.size());
            response.setTotalPages(1);
            response.setSize(list.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("영업일보(인별) 조회 실패", e);
            response.setResult(false);
            response.setMessage("영업일보(인별) 조회 실패: " + e.getMessage());
            response.setContent(List.of());
        }
        return response;
    }

    public ResponseDailyReportByOrgPage getDailyReportByOrgResponse(String storeCode,
                                                                     String contractDateFrom, String contractDateTo,
                                                                     String paymentMethod, String orgLevel,
                                                                     String contractType, String insurerType,
                                                                     String insurerCode, String employeeName,
                                                                     String employeeCode, String includeSubOrg,
                                                                     String dataSource) {
        ResponseDailyReportByOrgPage response = new ResponseDailyReportByOrgPage();
        try {
            List<DtoDailyReportByOrg> list = getDailyReportByOrg(
                    storeCode, contractDateFrom, contractDateTo, paymentMethod, orgLevel,
                    contractType, insurerType, insurerCode, employeeName, includeSubOrg, dataSource);
            response.setResult(true);
            response.setMessage("영업일보(조직) 조회 성공");
            response.setContent(list);
            response.setTotalElements(list.size());
            response.setTotalPages(1);
            response.setSize(list.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("영업일보(조직) 조회 실패", e);
            response.setResult(false);
            response.setMessage("영업일보(조직) 조회 실패: " + e.getMessage());
            response.setContent(List.of());
        }
        return response;
    }

    public ResponseDailyReportDetailPage getDailyReportDetailResponse(String storeCode,
                                                                      String contractDateFrom, String contractDateTo,
                                                                      String paymentMethod, String contractType,
                                                                      String insurerType, String insurerCode,
                                                                      String employeeName, String includeSubOrg) {
        ResponseDailyReportDetailPage response = new ResponseDailyReportDetailPage();
        try {
            List<DtoDailyReportDetail> list = getDailyReportDetail(
                    storeCode, contractDateFrom, contractDateTo, paymentMethod,
                    contractType, insurerType, insurerCode, employeeName, includeSubOrg);
            response.setResult(true);
            response.setMessage("영업일보 상세 조회 성공");
            response.setContent(list);
            response.setTotalElements(list.size());
            response.setTotalPages(1);
            response.setSize(list.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("영업일보 상세 조회 실패", e);
            response.setResult(false);
            response.setMessage("영업일보 상세 조회 실패: " + e.getMessage());
            response.setContent(List.of());
        }
        return response;
    }

    public ResponsePerformanceOverviewPage getPerformanceSummaryResponse(String storeCode,
                                                                         String contractDateFrom, String contractDateTo,
                                                                         String insurerCode, String insurerType,
                                                                         String contractStatus, String paymentMethod,
                                                                         String productType, String employeeCode,
                                                                         String employeeName, String employmentType,
                                                                         String orgLevel, String includeSubOrg,
                                                                         String dataSource) {
        ResponsePerformanceOverviewPage response = new ResponsePerformanceOverviewPage();
        try {
            List<DtoPerformanceOverview> list = getPerformanceSummary(storeCode, contractDateFrom, contractDateTo,
                    insurerCode, insurerType, contractStatus, paymentMethod, productType, employeeCode, employeeName, employmentType);
            response.setResult(true);
            response.setMessage("업적총괄 조회 성공");
            response.setContent(list);
            response.setTotalElements(list.size());
            response.setTotalPages(1);
            response.setSize(list.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("업적총괄 조회 실패", e);
            response.setResult(false);
            response.setMessage("업적총괄 조회 실패: " + e.getMessage());
            response.setContent(List.of());
        }
        return response;
    }
}
