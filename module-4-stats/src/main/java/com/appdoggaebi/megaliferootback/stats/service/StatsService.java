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

    /** 본사DATA 여부 판별. null이나 빈값이면 기본값(bonsa) */
    private boolean isBonsa(String dataSource) {
        return !"saeobdan".equals(dataSource);
    }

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
        List<SyClosingEmployeeMaster> emps = getSnapshotEmployees(storeCode, performanceMonth);
        if (emps == null) return null;
        return emps.stream().map(SyClosingEmployeeMaster::getEmployeeCode).collect(Collectors.toSet());
    }

    /**
     * 마감 스냅샷 전체 객체 반환 (업적총괄 등에서 조직계층 재사용용)
     */
    private List<SyClosingEmployeeMaster> getSnapshotEmployees(String storeCode, String performanceMonth) {
        if (!StringUtils.hasText(storeCode) || !StringUtils.hasText(performanceMonth)) return null;

        // 1. 마감 점포 스냅샷으로 BFS (QueryDSL)
        List<SyClosingStoreMaster> closingStores = statsQueryRepository.findClosingStores(performanceMonth);
        if (closingStores.isEmpty()) {
            log.debug("마감 점포 스냅샷 없음 (월도={}), 현재 사원 기준 폴백", performanceMonth);
            return null;
        }

        Map<String, String> storeToParent = new HashMap<>();
        for (SyClosingStoreMaster s : closingStores) {
            // useYn='F' 포함: 폐쇄 점포 소속 사원도 마감 스냅샷 재적에 포함 (MegaNet SP 동일)
            storeToParent.put(s.getStoreCode(), s.getDirectStoreCode());
        }
        int allStoreCount = storeToParent.size();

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

        // 2. 해당 월도의 마감 사원 스냅샷에서 해당 점포 소속 사원 조회 (QueryDSL)
        //    allStoreCount 전달: 루트 조직이면 IN절 없이 전체 조회 최적화
        List<SyClosingEmployeeMaster> employees =
                statsQueryRepository.findClosingEmployeesByStoreCode(performanceMonth, descendants, allStoreCount);

        if (employees.isEmpty()) {
            log.debug("마감 사원 스냅샷 없음 (월도={}, 점포수={}), 현재 사원 기준 폴백", performanceMonth, descendants.size());
            return null;
        }

        log.debug("마감 스냅샷 사원 {} 명 (퇴직포함, 월도={}, 점포수={})", employees.size(), performanceMonth, descendants.size());
        return employees;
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
     * DB 레벨에서 commissionType='FC' 필터만 적용 (계약일자 필터 없음 = 한 달 전체)
     */
    private List<CommissionDetailEmployee> fetchCommissionDetails(
            String performanceMonth, Set<String> employeeCodes, String partnerCompany) {
        return statsQueryRepository.findCommissionDetails(performanceMonth, employeeCodes, partnerCompany,
                null, null);
    }

    /**
     * CommissionDetailEmployee 조회 (QueryDSL 청크 분할)
     * DB 레벨에서 commissionType='FC' + contractDate BETWEEN 필터 적용
     */
    private List<CommissionDetailEmployee> fetchCommissionDetails(
            String performanceMonth, Set<String> employeeCodes, String partnerCompany,
            String contractDateFrom, String contractDateTo) {
        return statsQueryRepository.findCommissionDetails(performanceMonth, employeeCodes, partnerCompany,
                contractDateFrom, contractDateTo);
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
    public List<Dto0_DailyReport> getDailyReportByPerson(String storeCode,
                                                                String contractDateFrom, String contractDateTo,
                                                                String paymentMethod, String orgLevel,
                                                                String contractType, String insurerType,
                                                                String insurerCode, String employeeName,
                                                                String includeSubOrg) {
        return getDailyReportByPerson(storeCode, contractDateFrom, contractDateTo, paymentMethod, orgLevel,
                contractType, insurerType, insurerCode, employeeName, includeSubOrg, null);
    }

    public List<Dto0_DailyReport> getDailyReportByPerson(String storeCode,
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

        // 1. 사원코드 조회 (보험사별실적순위와 동일: 현재 org + 마감스냅샷 합집합)
        Set<String> empCodes = resolveEmployeeCodesCurrentOrg(storeCode);
        Set<String> snapshotCodes = getSnapshotEmpCodes(storeCode, performanceMonth);
        if (snapshotCodes != null) {
            if (empCodes == null) {
                empCodes = new HashSet<>(snapshotCodes);
            } else {
                empCodes.addAll(snapshotCodes);
            }
        }

        // 2. 보험사별실적순위와 동일한 계약마스터 조회 → 유효 증권번호 set 확보
        String to = contractDateTo != null ? contractDateTo.replace("-", "") : null;
        String toForContracts = StringUtils.hasText(to) ? to : calcLastDayOfMonth(performanceMonth);
        List<ContractMaster> validContracts = fetchContractsForRanking(empCodes, from, toForContracts, true);
        // 보험사 필터
        String isrFilter = StringUtils.hasText(insurerCode) ? insurerCode : null;
        if (isrFilter != null) {
            validContracts = validContracts.stream()
                    .filter(c -> isrFilter.equals(c.getInsuranceCompanyCode()))
                    .collect(Collectors.toList());
        }
        if (StringUtils.hasText(insurerType) && isrFilter == null) {
            validContracts = validContracts.stream().filter(c -> {
                if ("생보".equals(insurerType)) return isLifeInsurance(c.getInsuranceCompanyCode());
                if ("손보".equals(insurerType)) return isNonLifeInsurance(c.getInsuranceCompanyCode());
                return true;
            }).collect(Collectors.toList());
        }
        log.info("유효 계약마스터: {}건 (보험사별실적순위 동일 로직)", validContracts.size());

        // 3. 사원별 그룹핑: 본사DATA=수금사원 우선, 사업단DATA=모집사원 우선
        boolean collFirst = isBonsa(dataSource);
        Map<String, List<ContractMaster>> empToContracts = groupContractsByEmployee(validContracts, empCodes, collFirst);
        log.info("계약마스터 기반 사원 그룹핑: {}명, 총 {}건 (dataSource={})", empToContracts.size(), validContracts.size(), dataSource);

        // 4. (수수료상세 조회 제거 — 계약마스터만으로 건수/보험료 계산, 성능 최적화)

        // 5. 마감 스냅샷에서 조직계층 조회
        Map<String, SyClosingEmployeeMaster> closingEmpMap = buildClosingEmpMap(performanceMonth, empToContracts.keySet());

        // 폴백: Employee + StoreMaster
        Map<String, Employee> empMap = batchFetchEmployees(empToContracts.keySet());
        Map<String, OrgInfo> storeOrgMap = closingEmpMap.isEmpty() ? buildStoreOrgMap() : null;

        // 6. 사원명 필터
        if (StringUtils.hasText(employeeName)) {
            empToContracts.entrySet().removeIf(entry -> {
                SyClosingEmployeeMaster ce = closingEmpMap.get(entry.getKey());
                if (ce != null) return ce.getEmployeeName() == null || !ce.getEmployeeName().contains(employeeName);
                Employee emp = empMap.get(entry.getKey());
                return emp == null || emp.getEmployeeName() == null || !emp.getEmployeeName().contains(employeeName);
            });
        }

        // 7. 사원별 DTO 빌드 (계약마스터 기반 — 건수/보험료 모두 계약마스터에서)
        List<Dto0_DailyReport> result = new ArrayList<>();

        for (Map.Entry<String, List<ContractMaster>> entry : empToContracts.entrySet()) {
            String empCode = entry.getKey();
            List<ContractMaster> empContracts = entry.getValue();
            SyClosingEmployeeMaster ce = closingEmpMap.get(empCode);
            Employee emp = empMap.get(empCode);

            Dto0_DailyReport dto = new Dto0_DailyReport();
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
                if (storeOrgMap != null && sc != null) {
                    OrgInfo orgInfo = storeOrgMap.get(sc);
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

            // 집계 (계약마스터 기반)
            int totalCount = 0, protCount = 0, savCount = 0, ltCount = 0, genCount = 0, etcCount = 0;
            long totalPremium = 0, totalMonthlyP = 0, totalConverted = 0, totalAdjusted = 0;
            long protMonthlyP = 0, protPremium = 0, savMonthlyP = 0, savPremium = 0;
            long ltMonthlyP = 0, ltPremium = 0, genMonthlyP = 0, genPremium = 0;
            long etcMonthlyP = 0, etcPremium = 0;

            for (ContractMaster c : empContracts) {
                // 월초보험료 = 계약마스터 originalPremium
                long premium = c.getOriginalPremium() != null ? c.getOriginalPremium() : 0L;
                long monthlyP = calcMonthlyNormalizedContract(c);
                // 환산보험료: 본사DATA=0, 사업단DATA=totalConvertedPremium 실제값
                long converted = isBonsa(dataSource) ? 0L :
                        (c.getTotalConvertedPremium() != null ? c.getTotalConvertedPremium() : 0L);
                long adjusted = 0L;

                totalCount++;
                totalPremium += premium;
                totalMonthlyP += monthlyP;
                totalConverted += converted;
                totalAdjusted += adjusted;

                // 상품분류: 계약마스터.contractType(계약구분)으로 장기/일반/자동차 분류
                // + productGroup(상품군)으로 보장/저축 세분류
                String cType = c.getContractType(); // 장기, 일반, 자동차
                String pGroup = c.getProductGroup(); // 보장성, 저축성, 변액 등

                boolean isProt = pGroup != null && pGroup.contains("보장");
                boolean isSav = pGroup != null && (pGroup.contains("저축") || pGroup.contains("변액"));

                boolean isAuto = "자동차".equals(cType);
                boolean isGen = "일반".equals(cType);
                boolean isLt = !isAuto && !isGen; // 장기 (기본)

                if (isProt) { protMonthlyP += monthlyP; protPremium += premium; protCount++; }
                if (isSav) { savMonthlyP += monthlyP; savPremium += premium; savCount++; }
                if (isLt) { ltMonthlyP += monthlyP; ltPremium += premium; ltCount++; }
                if (isGen || isAuto) { genMonthlyP += monthlyP; genPremium += premium; genCount++; }
                if (!isProt && !isSav && !isLt && !isGen && !isAuto) {
                    etcMonthlyP += monthlyP; etcPremium += premium; etcCount++;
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
                .sorted(Comparator.comparing(Dto0_DailyReport::getBusinessUnit,
                        Comparator.nullsLast(Comparator.naturalOrder())))
                .collect(Collectors.toList());
    }

    /**
     * 영업일보(조직) - getDailyReportByPerson 결과를 orgLevel 기준 집계
     */
    public List<Dto0_DailyReport> getDailyReportByOrg(String storeCode,
                                                          String contractDateFrom, String contractDateTo,
                                                          String paymentMethod, String orgLevel,
                                                          String contractType, String insurerType,
                                                          String insurerCode, String employeeName,
                                                          String includeSubOrg) {
        return getDailyReportByOrg(storeCode, contractDateFrom, contractDateTo, paymentMethod, orgLevel,
                contractType, insurerType, insurerCode, employeeName, includeSubOrg, null);
    }

    public List<Dto0_DailyReport> getDailyReportByOrg(String storeCode,
                                                          String contractDateFrom, String contractDateTo,
                                                          String paymentMethod, String orgLevel,
                                                          String contractType, String insurerType,
                                                          String insurerCode, String employeeName,
                                                          String includeSubOrg, String dataSource) {
        log.debug("getDailyReportByOrg - storeCode: {}, from: {}, to: {}, orgLevel: {}",
                storeCode, contractDateFrom, contractDateTo, orgLevel);

        List<Dto0_DailyReport> personData = getDailyReportByPerson(
                storeCode, contractDateFrom, contractDateTo, paymentMethod, orgLevel,
                contractType, insurerType, insurerCode, employeeName, includeSubOrg, dataSource);

        if (personData.isEmpty()) return List.of();

        // orgLevel=FC → 사원별 (personData → Dto0_DailyReport 변환)
        if ("FC".equals(orgLevel)) {
            List<Dto0_DailyReport> result = new ArrayList<>();
            for (Dto0_DailyReport p : personData) {
                result.add(personToOrgRow(p));
            }
            return result;
        }

        // 조직 계층 트리 방식 (MegaNet SAZ 동일):
        // 사업단합계 → 본부합계 → [본부직속FC] → 지점합계 → 센터합계 → [센터소속FC]
        // 각 레벨 합계행 + 하위 FC 사원행을 트리 순서대로 배치
        List<Dto0_DailyReport> result = new ArrayList<>();

        // 1. 사업단 합계 (레벨 1)
        Dto0_DailyReport buTotal = new Dto0_DailyReport();
        buTotal.setStoreLevel(1);
        buTotal.setBusinessUnit(personData.get(0).getBusinessUnit());
        buTotal.setStoreName(buTotal.getBusinessUnit());
        buTotal.setHeadCount(personData.size());
        aggregateOrgDto(buTotal, personData);
        result.add(buTotal);

        // 2. 본부별 그룹핑
        Map<String, List<Dto0_DailyReport>> byHq = personData.stream()
                .collect(Collectors.groupingBy(p -> p.getHeadquarters() != null ? p.getHeadquarters() : "",
                        LinkedHashMap::new, Collectors.toList()));

        for (Map.Entry<String, List<Dto0_DailyReport>> hqEntry : byHq.entrySet()) {
            String hqName = hqEntry.getKey();
            List<Dto0_DailyReport> hqMembers = hqEntry.getValue();
            if (hqName.isEmpty()) continue;

            // 본부 합계 (레벨 2)
            Dto0_DailyReport hqRow = new Dto0_DailyReport();
            hqRow.setStoreLevel(2);
            hqRow.setBusinessUnit(hqMembers.get(0).getBusinessUnit());
            hqRow.setHeadquarters(hqName);
            hqRow.setStoreName(hqName);
            hqRow.setHeadCount(hqMembers.size());
            aggregateOrgDto(hqRow, hqMembers);
            result.add(hqRow);

            // 본부 직속 FC (지점 없는 사원) — SAZ에서 본부 바로 아래 사원행
            List<Dto0_DailyReport> hqDirectFc = hqMembers.stream()
                    .filter(p -> {
                        String br = p.getBranch();
                        return br == null || br.isEmpty() || br.equals(hqName);
                    })
                    .collect(Collectors.toList());
            for (Dto0_DailyReport fc : hqDirectFc) {
                result.add(personToOrgRow(fc));
            }

            // 3. 지점별 그룹핑 (본부 내)
            Map<String, List<Dto0_DailyReport>> byBranch = hqMembers.stream()
                    .filter(p -> {
                        String br = p.getBranch();
                        return br != null && !br.isEmpty() && !br.equals(hqName);
                    })
                    .collect(Collectors.groupingBy(Dto0_DailyReport::getBranch,
                            LinkedHashMap::new, Collectors.toList()));

            for (Map.Entry<String, List<Dto0_DailyReport>> brEntry : byBranch.entrySet()) {
                String brName = brEntry.getKey();
                List<Dto0_DailyReport> brMembers = brEntry.getValue();

                // 지점 합계 (레벨 3)
                Dto0_DailyReport brRow = new Dto0_DailyReport();
                brRow.setStoreLevel(3);
                brRow.setBusinessUnit(brMembers.get(0).getBusinessUnit());
                brRow.setHeadquarters(hqName);
                brRow.setBranch(brName);
                brRow.setStoreName(brName);
                brRow.setHeadCount(brMembers.size());
                aggregateOrgDto(brRow, brMembers);
                result.add(brRow);

                // 4. 센터별 그룹핑 (지점 내)
                Map<String, List<Dto0_DailyReport>> byCenter = brMembers.stream()
                        .collect(Collectors.groupingBy(p -> p.getCenter() != null ? p.getCenter() : "",
                                LinkedHashMap::new, Collectors.toList()));

                for (Map.Entry<String, List<Dto0_DailyReport>> ctEntry : byCenter.entrySet()) {
                    String ctName = ctEntry.getKey();
                    List<Dto0_DailyReport> ctMembers = ctEntry.getValue();

                    if (ctName.isEmpty() || ctName.equals(brName)) {
                        // 지점 직속 FC (센터 없는 사원)
                        for (Dto0_DailyReport fc : ctMembers) {
                            result.add(personToOrgRow(fc));
                        }
                    } else {
                        // 센터 합계 (레벨 4)
                        Dto0_DailyReport ctRow = new Dto0_DailyReport();
                        ctRow.setStoreLevel(4);
                        ctRow.setBusinessUnit(ctMembers.get(0).getBusinessUnit());
                        ctRow.setHeadquarters(hqName);
                        ctRow.setBranch(brName);
                        ctRow.setCenter(ctName);
                        ctRow.setStoreName(ctName);
                        ctRow.setHeadCount(ctMembers.size());
                        aggregateOrgDto(ctRow, ctMembers);
                        result.add(ctRow);

                        // 센터 소속 FC
                        for (Dto0_DailyReport fc : ctMembers) {
                            result.add(personToOrgRow(fc));
                        }
                    }
                }
            }
        }

        // orgLevel에 따라 해당 레벨만 필터링 (org summary rows만 남기기)
        if (StringUtils.hasText(orgLevel)) {
            Integer targetLevel = null;
            if ("사업단".equals(orgLevel)) targetLevel = 1;
            else if ("본부".equals(orgLevel)) targetLevel = 2;
            else if ("지점".equals(orgLevel)) targetLevel = 3;
            else if ("센터".equals(orgLevel)) targetLevel = 4;

            if (targetLevel != null) {
                int tl = targetLevel;
                result = result.stream().filter(r -> r.getStoreLevel() != null && r.getStoreLevel() == tl)
                        .collect(Collectors.toList());
            }
        }

        return result;
    }

    /**
     * Dto0_DailyReport → Dto0_DailyReport (FC 사원행) 변환
     */
    private Dto0_DailyReport personToOrgRow(Dto0_DailyReport p) {
        Dto0_DailyReport row = new Dto0_DailyReport();
        row.setStoreLevel(10);
        row.setStoreName(p.getEmployeeName());
        row.setEmployeeCode(p.getEmployeeCode());
        row.setEmployeeName(p.getEmployeeName());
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
        return row;
    }

    private void aggregateOrgDto(Dto0_DailyReport dto, List<Dto0_DailyReport> members) {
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
    public List<Dto0_DailyReport.Detail> getDailyReportDetail(String storeCode,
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
                    Dto0_DailyReport.Detail dto = new Dto0_DailyReport.Detail();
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
        List<Dto1_InsuranceRanking> rankings;
        List<Dto1_InsuranceRanking.OrgRanking> lifeOrgRanking;
        List<Dto1_InsuranceRanking.PersonRanking> lifePersonRanking;
        List<Dto1_InsuranceRanking.OrgRanking> nonLifeOrgRanking;
        List<Dto1_InsuranceRanking.PersonRanking> nonLifePersonRanking;
    }

    public List<Dto1_InsuranceRanking> getInsuranceRanking(String storeCode, String performanceMonth) {
        return getInsuranceRankingFull(storeCode, performanceMonth, null).rankings;
    }

    private InsuranceRankingResult getInsuranceRankingFull(String storeCode, String performanceMonth, String dataSource) {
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
        List<Dto1_InsuranceRanking> rankings = allIsrs.stream()
                .map(isr -> {
                    List<ContractMaster> isrContracts = byIsr.getOrDefault(isr, Collections.emptyList());
                    List<ContractMaster> isrPrev = prevByIsr.getOrDefault(isr, Collections.emptyList());

                    Dto1_InsuranceRanking dto = new Dto1_InsuranceRanking();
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
                .sorted(Comparator.comparing(Dto1_InsuranceRanking::getFirstPremium, Comparator.reverseOrder()))
                .collect(Collectors.toList());

        // 8. 생보/손보 분리 후 각각 순위 부여 + 합계행 추가
        List<Dto1_InsuranceRanking> lifeRankings = rankings.stream()
                .filter(dto -> isLifeInsurance(dto.getInsuranceCompanyCode()))
                .sorted(Comparator.comparing(Dto1_InsuranceRanking::getFirstPremium, Comparator.reverseOrder()))
                .collect(Collectors.toList());
        List<Dto1_InsuranceRanking> nonLifeRankings = rankings.stream()
                .filter(dto -> isNonLifeInsurance(dto.getInsuranceCompanyCode()))
                .sorted(Comparator.comparing(Dto1_InsuranceRanking::getFirstPremium, Comparator.reverseOrder()))
                .collect(Collectors.toList());

        // 순위 부여 (생보/손보 각각)
        AtomicInteger lifeRank = new AtomicInteger(1);
        lifeRankings.forEach(dto -> dto.setRank(lifeRank.getAndIncrement()));
        AtomicInteger nonLifeRank = new AtomicInteger(1);
        nonLifeRankings.forEach(dto -> dto.setRank(nonLifeRank.getAndIncrement()));

        // 생보합계 행
        Dto1_InsuranceRanking lifeSummary = new Dto1_InsuranceRanking();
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
        Dto1_InsuranceRanking nonLifeSummary = new Dto1_InsuranceRanking();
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
        List<Dto1_InsuranceRanking> finalRankings = new ArrayList<>();
        finalRankings.add(lifeSummary);
        finalRankings.addAll(lifeRankings);
        finalRankings.add(nonLifeSummary);
        finalRankings.addAll(nonLifeRankings);

        result.rankings = finalRankings;

        // 9. 조직별/인별 순위 계산 (당월 currentContracts 기반)
        buildOrgAndPersonRankings(result, currentContracts, performanceMonth, dataSource);

        return result;
    }

    /**
     * 당월 계약 데이터를 사원코드→조직 매핑으로 그룹핑하여 조직별/인별 순위 생성
     * 생보(ISR1xx)/손보(ISR2xx) 분리
     */
    private void buildOrgAndPersonRankings(InsuranceRankingResult result,
                                           List<ContractMaster> currentContracts,
                                           String performanceMonth, String dataSource) {
        if (currentContracts.isEmpty()) return;
        boolean bonsa = isBonsa(dataSource);

        // 사원코드→조직명 매핑 (마감 스냅샷 기준)
        // 본사DATA=수금사원, 사업단DATA=모집사원
        Set<String> empCodesInContracts = currentContracts.stream()
                .map(c -> bonsa ? c.getCollectionEmployeeCode() : c.getRecruitEmployeeCode())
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
        result.lifeOrgRanking = buildOrgRankingList(lifeContracts, empToOrgName, bonsa);
        result.nonLifeOrgRanking = buildOrgRankingList(nonLifeContracts, empToOrgName, bonsa);

        // 인별 순위
        result.lifePersonRanking = buildPersonRankingList(lifeContracts, empToEmpName, bonsa);
        result.nonLifePersonRanking = buildPersonRankingList(nonLifeContracts, empToEmpName, bonsa);
    }

    private List<Dto1_InsuranceRanking.OrgRanking> buildOrgRankingList(List<ContractMaster> contracts, Map<String, String> empToOrgName, boolean bonsa) {
        // 사원코드→조직명으로 매핑 후 조직별 그룹핑 (본사=수금사원, 사업단=모집사원)
        Map<String, List<ContractMaster>> byOrg = contracts.stream()
                .filter(c -> StringUtils.hasText(bonsa ? c.getCollectionEmployeeCode() : c.getRecruitEmployeeCode()))
                .collect(Collectors.groupingBy(c -> {
                    String empCode = bonsa ? c.getCollectionEmployeeCode() : c.getRecruitEmployeeCode();
                    return empToOrgName.getOrDefault(empCode, "미분류");
                }));

        long totalFirstP = contracts.stream()
                .mapToLong(c -> c.getOriginalPremium() != null ? c.getOriginalPremium() : 0L).sum();

        List<Dto1_InsuranceRanking.OrgRanking> list = byOrg.entrySet().stream()
                .map(entry -> {
                    Dto1_InsuranceRanking.OrgRanking dto = new Dto1_InsuranceRanking.OrgRanking();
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
                .sorted(Comparator.comparing(Dto1_InsuranceRanking.OrgRanking::getFirstPremium, Comparator.reverseOrder()))
                .collect(Collectors.toList());

        AtomicInteger rank = new AtomicInteger(1);
        list.forEach(dto -> dto.setRank(rank.getAndIncrement()));
        return list;
    }

    private List<Dto1_InsuranceRanking.PersonRanking> buildPersonRankingList(List<ContractMaster> contracts, Map<String, String> empToEmpName, boolean bonsa) {
        Map<String, List<ContractMaster>> byPerson = contracts.stream()
                .filter(c -> StringUtils.hasText(bonsa ? c.getCollectionEmployeeCode() : c.getRecruitEmployeeCode()))
                .collect(Collectors.groupingBy(c -> bonsa ? c.getCollectionEmployeeCode() : c.getRecruitEmployeeCode()));

        long totalFirstP = contracts.stream()
                .mapToLong(c -> c.getOriginalPremium() != null ? c.getOriginalPremium() : 0L).sum();

        List<Dto1_InsuranceRanking.PersonRanking> list = byPerson.entrySet().stream()
                .map(entry -> {
                    Dto1_InsuranceRanking.PersonRanking dto = new Dto1_InsuranceRanking.PersonRanking();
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
                .sorted(Comparator.comparing(Dto1_InsuranceRanking.PersonRanking::getFirstPremium, Comparator.reverseOrder()))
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
        return statsQueryRepository.findContractsForRanking(empCodes, from, to, isCurrent, null);
    }

    private List<ContractMaster> fetchContractsForRanking(Set<String> empCodes, String from, String to, boolean isCurrent, String insurerCode) {
        return statsQueryRepository.findContractsForRanking(empCodes, from, to, isCurrent, insurerCode);
    }

    /**
     * 계약을 사원별로 그룹핑 (기존 호환: 수금사원 우선 = 본사DATA)
     */
    private Map<String, List<ContractMaster>> groupContractsByEmployee(
            List<ContractMaster> contracts, Set<String> orgEmpCodes) {
        return groupContractsByEmployee(contracts, orgEmpCodes, true);
    }

    /**
     * 계약을 사원별로 그룹핑
     * @param collectionFirst true=수금사원 우선(본사DATA), false=모집사원 우선(사업단DATA)
     */
    private Map<String, List<ContractMaster>> groupContractsByEmployee(
            List<ContractMaster> contracts, Set<String> orgEmpCodes, boolean collectionFirst) {
        Map<String, List<ContractMaster>> result = new HashMap<>();
        for (ContractMaster c : contracts) {
            String collEmp = c.getCollectionEmployeeCode();
            String recEmp = c.getRecruitEmployeeCode();
            // 우선순위: collectionFirst면 수금→모집, 아니면 모집→수금
            String primary = collectionFirst ? collEmp : recEmp;
            String secondary = collectionFirst ? recEmp : collEmp;
            if (StringUtils.hasText(primary) && (orgEmpCodes == null || orgEmpCodes.contains(primary))) {
                result.computeIfAbsent(primary, k -> new ArrayList<>()).add(c);
            } else if (StringUtils.hasText(secondary) && (orgEmpCodes == null || orgEmpCodes.contains(secondary))) {
                result.computeIfAbsent(secondary, k -> new ArrayList<>()).add(c);
            }
        }
        return result;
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
     * 업적총괄 - CommissionDetailEmployee(수수료상세_사원) 기반, 조직 계층 트리 구조
     * MegaNet TX: Achievement_s
     * 데이터소스: CommissionDetailEmployee (FC + 계약일자 범위)
     * 조직필터: resolveEmployeeCodesCurrentOrg + getSnapshotEmpCodes 합집합
     * 그룹핑: employeeCode
     */
    public List<Dto2_PerformanceOverview> getPerformanceSummary(String storeCode,
                                                               String contractDateFrom, String contractDateTo,
                                                               String insurerCode, String insurerType,
                                                               String contractStatus, String paymentMethod,
                                                               String productType, String employeeCode,
                                                               String employeeName, String employmentType,
                                                               String dataSource) {
        log.debug("getPerformanceSummary - storeCode: {}, from: {}, to: {}, insurer: {}, insurerType: {}, " +
                        "contractStatus: {}, paymentMethod: {}, productType: {}, employeeCode: {}, employeeName: {}, employmentType: {}",
                storeCode, contractDateFrom, contractDateTo, insurerCode, insurerType,
                contractStatus, paymentMethod, productType, employeeCode, employeeName, employmentType);

        long t0 = System.currentTimeMillis();
        String perfMonth = toPerformanceMonth(contractDateFrom);
        if (perfMonth == null) return List.of();

        String from = contractDateFrom != null ? contractDateFrom.replace("-", "") : null;
        String to = contractDateTo != null ? contractDateTo.replace("-", "") : null;
        // YYYYMM → YYYYMMDD 변환 (6자리면 01 / 말일 붙이기)
        if (from != null && from.length() == 6) from = from + "01";
        String toMonth = StringUtils.hasText(to) ? (to.length() == 6 ? to : to.substring(0, 6)) : perfMonth;
        String toForContracts = calcLastDayOfMonth(toMonth);

        // 1. 사원코드 조회 (현재 org + 마감스냅샷 합집합)
        Set<String> empCodes = resolveEmployeeCodesCurrentOrg(storeCode);
        long t1 = System.currentTimeMillis();
        log.info("[PERF] resolveEmployeeCodesCurrentOrg: {}ms", t1 - t0);
        List<SyClosingEmployeeMaster> snapshotEmployees = getSnapshotEmployees(storeCode, perfMonth);
        Map<String, SyClosingEmployeeMaster> allClosingMap = new HashMap<>();
        if (snapshotEmployees != null) {
            Set<String> snapshotCodes = new HashSet<>();
            for (SyClosingEmployeeMaster se : snapshotEmployees) {
                snapshotCodes.add(se.getEmployeeCode());
                allClosingMap.put(se.getEmployeeCode(), se);
            }
            if (empCodes == null) {
                empCodes = snapshotCodes;
            } else {
                empCodes.addAll(snapshotCodes);
            }
        }
        long t2 = System.currentTimeMillis();
        log.info("[PERF] getSnapshotEmployees + map build: {}ms", t2 - t1);
        List<SyClosingStoreMaster> closingStores = statsQueryRepository.findClosingStores(perfMonth);
        log.info("getPerformanceSummary empCodes: {}, snapshotMap: {}, closingStores: {} (storeCode={}, month={})",
                empCodes != null ? empCodes.size() : "null(전체)", allClosingMap.size(), closingStores.size(), storeCode, perfMonth);

        // 2. 당월: ContractMaster 기반 조회 (MegaNet SP와 동일하게 계약마스터 사용)
        // 수금사원코드 OR 모집사원코드 합집합으로 조회 후 CDE 호환 형태로 변환
        List<ContractMaster> currentCM = statsQueryRepository.findContractsForPerformance(
                empCodes, from, toForContracts,
                StringUtils.hasText(insurerCode) ? insurerCode : null);
        List<CommissionDetailEmployee> currentDetails = convertCMtoCDE(currentCM, empCodes, dataSource);
        long t3 = System.currentTimeMillis();
        log.info("[PERF] findContractsForPerformance 당월: CM={}건→CDE={}건, {}ms (dataSource={})", currentCM.size(), currentDetails.size(), t3 - t2, dataSource);
        // 보험사 유형 필터 (생보/손보)
        if (StringUtils.hasText(insurerType)) {
            if ("생보".equals(insurerType)) {
                currentDetails = currentDetails.stream().filter(d -> isLifeInsurance(d.getPartnerCompany())).collect(Collectors.toList());
            } else if ("손보".equals(insurerType)) {
                currentDetails = currentDetails.stream().filter(d -> isNonLifeInsurance(d.getPartnerCompany())).collect(Collectors.toList());
            }
        }
        // 계약상태 필터
        if (StringUtils.hasText(contractStatus)) {
            currentDetails = currentDetails.stream()
                    .filter(d -> contractStatus.equals(d.getContractStatus()))
                    .collect(Collectors.toList());
        }
        // 납입방법 필터: CDE의 paymentMethod가 아닌 ContractMaster.paymentCycle 기준
        // "월납" 체크 시 → 월납화보험료 계산에만 영향 (calcMonthlyNormalized에서 일시납=0 처리)
        // CDE.paymentMethod는 DB 값이 다르므로 직접 필터링하지 않음
        // 상품구분 필터
        if (StringUtils.hasText(productType)) {
            currentDetails = currentDetails.stream()
                    .filter(d -> productType.equals(d.getProductCategory()))
                    .collect(Collectors.toList());
        }
        // 사번 필터
        if (StringUtils.hasText(employeeCode)) {
            currentDetails = currentDetails.stream()
                    .filter(d -> employeeCode.equals(d.getEmployeeCode()))
                    .collect(Collectors.toList());
        }
        log.info("getPerformanceSummary 당월: 전체 필터 후 {}건", currentDetails.size());

        // 3. 전월: 보험사코드 필터 시 전월 데이터 미표시 (MegaNet SP 동일)
        List<CommissionDetailEmployee> prevDetails;
        boolean skipPrev = StringUtils.hasText(insurerCode);
        if (skipPrev) {
            prevDetails = Collections.emptyList();
        } else {
            String prevMonth = calcPrevMonth(perfMonth);
            String prevFrom = prevMonth + "01";
            String prevTo = calcLastDayOfMonth(prevMonth);
            List<ContractMaster> prevCM = statsQueryRepository.findContractsForPerformance(empCodes, prevFrom, prevTo, null);
            prevDetails = convertCMtoCDE(prevCM, empCodes, dataSource);
            if (StringUtils.hasText(insurerType)) {
                if ("생보".equals(insurerType)) {
                    prevDetails = prevDetails.stream().filter(d -> isLifeInsurance(d.getPartnerCompany())).collect(Collectors.toList());
                } else if ("손보".equals(insurerType)) {
                    prevDetails = prevDetails.stream().filter(d -> isNonLifeInsurance(d.getPartnerCompany())).collect(Collectors.toList());
                }
            }
            if (StringUtils.hasText(employeeCode)) {
                prevDetails = prevDetails.stream()
                        .filter(d -> employeeCode.equals(d.getEmployeeCode()))
                        .collect(Collectors.toList());
            }
        }

        // 4. 사원별 그룹핑
        Map<String, List<CommissionDetailEmployee>> empToDetails = currentDetails.stream()
                .filter(d -> StringUtils.hasText(d.getEmployeeCode()))
                .collect(Collectors.groupingBy(CommissionDetailEmployee::getEmployeeCode));
        Map<String, List<CommissionDetailEmployee>> prevEmpToDetails = prevDetails.stream()
                .filter(d -> StringUtils.hasText(d.getEmployeeCode()))
                .collect(Collectors.groupingBy(CommissionDetailEmployee::getEmployeeCode));

        // 5. 월납화 계산용 contractMap — CM 기반이므로 currentCM에서 직접 생성
        Map<String, ContractMaster> contractMap = new HashMap<>();
        for (ContractMaster cm : currentCM) {
            if (cm.getPolicyNumber() != null && !cm.getPolicyNumber().isEmpty()) {
                contractMap.putIfAbsent(cm.getPolicyNumber(), cm);
            }
        }
        // 전월 CM의 contractMap 보충 (전월 데이터의 월납화 계산용)
        // prevDetails는 convertCMtoCDE로 생성했으므로, 원본 CM 정보가 필요하면 별도 조회
        // 단, CM 기반이므로 paymentCycle 정보는 contractMap에 있는 CM에서 직접 사용 가능
        // 전월 증권번호 중 contractMap에 없는 것만 추가 조회
        if (!skipPrev) {
            Set<String> missingPolicyNos = new HashSet<>();
            for (CommissionDetailEmployee d : prevDetails) {
                if (d.getPolicyNumber() != null && !d.getPolicyNumber().isEmpty()
                        && !contractMap.containsKey(d.getPolicyNumber())) {
                    missingPolicyNos.add(d.getPolicyNumber());
                }
            }
            if (!missingPolicyNos.isEmpty()) {
                Map<String, ContractMaster> prevCMMap = batchFetchContracts(missingPolicyNos);
                contractMap.putAll(prevCMMap);
            }
        }

        // 6. closingEmpMap = allClosingMap에서 실적 있는 사원만 서브셋
        Map<String, SyClosingEmployeeMaster> closingEmpMap;
        if (!allClosingMap.isEmpty()) {
            closingEmpMap = new HashMap<>();
            Set<String> dataEmpCodes = new HashSet<>(empToDetails.keySet());
            dataEmpCodes.addAll(prevEmpToDetails.keySet());
            for (String ec : dataEmpCodes) {
                SyClosingEmployeeMaster ce = allClosingMap.get(ec);
                if (ce != null) closingEmpMap.put(ec, ce);
            }
        } else {
            Set<String> dataEmpCodes = new HashSet<>(empToDetails.keySet());
            dataEmpCodes.addAll(prevEmpToDetails.keySet());
            closingEmpMap = buildClosingEmpMap(perfMonth, dataEmpCodes);
        }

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
            empToDetails.entrySet().removeIf(e -> !filteredEmpCodes.contains(e.getKey()));
            prevEmpToDetails.entrySet().removeIf(e -> !filteredEmpCodes.contains(e.getKey()));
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
            empToDetails.entrySet().removeIf(e -> !nameMatchedEmpCodes.contains(e.getKey()));
            prevEmpToDetails.entrySet().removeIf(e -> !nameMatchedEmpCodes.contains(e.getKey()));
        }

        // 7. 조직 계층 트리 구성 (CDE 버전)
        long t4 = System.currentTimeMillis();
        log.info("[PERF] 필터/그룹핑: {}ms", t4 - t3);
        List<Dto2_PerformanceOverview> result = buildOrgTreeCDE(empToDetails, prevEmpToDetails, closingEmpMap, allClosingMap, storeCode, closingStores, contractMap);
        long t5 = System.currentTimeMillis();
        log.info("[PERF] buildOrgTreeCDE: {}ms, result: {}행", t5 - t4, result.size());
        log.info("[PERF] getPerformanceSummary 총: {}ms", t5 - t0);
        return result;
    }

    /**
     * 조직 계층 트리 빌드: 사업단 → 본부 → 지점 → 센터 → 사원 (ContractMaster 기반)
     * 성능 최적화: allClosingMap을 한 번 순회하여 조직별 인원수를 미리 집계
     */
    private List<Dto2_PerformanceOverview> buildOrgTree(
            Map<String, List<ContractMaster>> empToContracts,
            Map<String, List<ContractMaster>> prevEmpToContracts,
            Map<String, SyClosingEmployeeMaster> closingEmpMap,
            Map<String, SyClosingEmployeeMaster> allClosingMap,
            String storeCode,
            List<SyClosingStoreMaster> closingStores) {

        // === F_ORG_TopDown: 직상점포코드 트리 탐색으로 본부/지점/센터 결정 ===
        // 1) Store map + child→parent + parent→children 빌드
        Map<String, SyClosingStoreMaster> storeMap = new HashMap<>();
        Map<String, String> childToParent = new HashMap<>();
        Map<String, Set<String>> parentToChildren = new HashMap<>();
        for (SyClosingStoreMaster s : closingStores) {
            storeMap.put(s.getStoreCode(), s);
            // useYn='F' 포함: 폐쇄 점포도 계층 트리에 포함 (MegaNet F_ORG_TopDown 동일)
            childToParent.put(s.getStoreCode(), s.getDirectStoreCode());
            parentToChildren.computeIfAbsent(s.getDirectStoreCode(), k -> new HashSet<>())
                    .add(s.getStoreCode());
        }

        // 2) BFS from root storeCode → depth assignment (0=사업단, 1=본부, 2=지점, 3=센터, 4=팀)
        Map<String, Integer> storeDepth = new HashMap<>();
        Deque<String> bfsQ = new ArrayDeque<>();
        bfsQ.add(storeCode);
        storeDepth.put(storeCode, 0);
        while (!bfsQ.isEmpty()) {
            String cur = bfsQ.poll();
            int depth = storeDepth.get(cur);
            for (String child : parentToChildren.getOrDefault(cur, Collections.emptySet())) {
                if (!storeDepth.containsKey(child)) {
                    storeDepth.put(child, depth + 1);
                    bfsQ.add(child);
                }
            }
        }

        // 3) 각 store의 ancestor path: walk up → [본부(depth1), 지점(depth2), 센터(depth3)]
        Map<String, String[]> storeAncestors = new HashMap<>();
        for (String sc : storeDepth.keySet()) {
            String hq = null, br = null, ct = null;
            String cur = sc;
            Set<String> visited = new HashSet<>();
            while (cur != null && visited.add(cur)) {
                Integer depth = storeDepth.get(cur);
                if (depth != null) {
                    if (depth == 1) { hq = cur; break; }
                    else if (depth == 2) br = cur;
                    else if (depth == 3) ct = cur;
                    else if (depth == 0) break;
                }
                cur = childToParent.get(cur);
            }
            storeAncestors.put(sc, new String[]{hq, br, ct});
        }
        // 4) 사원별 org path: directStoreCode → storeAncestors lookup (fallback: employee denormalized fields)
        Set<String> allEmpCodes = new HashSet<>(allClosingMap.keySet());
        allEmpCodes.addAll(closingEmpMap.keySet());
        Map<String, String[]> empOrgPath = new HashMap<>(); // empCode → [hqCode, brCode, ctCode]
        for (String empCode : allEmpCodes) {
            SyClosingEmployeeMaster ce = allClosingMap.get(empCode);
            if (ce == null) ce = closingEmpMap.get(empCode);
            if (ce == null) continue;
            String directStore = ce.getDirectStoreCode();
            String[] ancestors = StringUtils.hasText(directStore) ? storeAncestors.get(directStore) : null;
            if (ancestors != null) {
                empOrgPath.put(empCode, ancestors);
            } else {
                // Fallback: employee denormalized fields (directStoreCode가 점포마스터에 없는 경우)
                empOrgPath.put(empCode, new String[]{
                    ce.getHeadquartersCode(), ce.getSubBranchCode(), ce.getColUnnamed2()
                });
            }
        }

        // === 사전 인덱싱: allClosingMap을 한 번만 순회하여 조직별 인원수 미리 집계 ===
        // 조직키 = "hqCode" / "hqCode|brCode" / "hqCode|brCode|ctCode"
        int totalHeadCount = 0;
        Map<String, Integer> hqHeadCounts = new HashMap<>();
        Map<String, Integer> brHeadCounts = new HashMap<>();
        Map<String, Integer> ctHeadCounts = new HashMap<>();

        for (Map.Entry<String, SyClosingEmployeeMaster> entry : allClosingMap.entrySet()) {
            SyClosingEmployeeMaster ce = entry.getValue();
            boolean isResigned = "Y".equals(ce.getResignedYn()) || "T".equals(ce.getResignedYn());
            if (isResigned) continue;
            // 재적 인원은 영업사원만 카운트 (임직원 제외 — MegaNet SP 동일)
            if (!"영업사원".equals(ce.getEmployeeType())) continue;
            totalHeadCount++;

            String[] org = empOrgPath.get(entry.getKey());
            if (org == null) continue;
            String hqCd = org[0];
            String brCd = org[1];
            String ctCd = org[2];

            if (StringUtils.hasText(hqCd)) {
                hqHeadCounts.merge(hqCd, 1, Integer::sum);
                if (StringUtils.hasText(brCd)) {
                    brHeadCounts.merge(hqCd + "|" + brCd, 1, Integer::sum);
                    if (StringUtils.hasText(ctCd)) {
                        ctHeadCounts.merge(hqCd + "|" + brCd + "|" + ctCd, 1, Integer::sum);
                    }
                }
            }
        }
        log.debug("재적 인원 집계: total={}, 본부수={}", totalHeadCount, hqHeadCounts.size());

        // === 사전 인덱싱: closingEmpMap을 조직코드별로 미리 그룹핑 ===
        Map<String, Set<String>> empsByHq = new HashMap<>();      // hqCode → empCodes
        Map<String, Set<String>> empsByBranch = new HashMap<>();   // hqCode|brCode → empCodes
        Map<String, Set<String>> empsByCenter = new HashMap<>();   // hqCode|brCode|ctCode → empCodes

        for (Map.Entry<String, SyClosingEmployeeMaster> ceEntry : closingEmpMap.entrySet()) {
            String ec = ceEntry.getKey();
            String[] org = empOrgPath.get(ec);
            if (org == null) continue;
            String hqCd = org[0];
            if (!StringUtils.hasText(hqCd)) continue;
            empsByHq.computeIfAbsent(hqCd, k -> new LinkedHashSet<>()).add(ec);
            String brCd = org[1];
            if (StringUtils.hasText(brCd)) {
                empsByBranch.computeIfAbsent(hqCd + "|" + brCd, k -> new LinkedHashSet<>()).add(ec);
                String ctCd = org[2];
                if (StringUtils.hasText(ctCd)) {
                    empsByCenter.computeIfAbsent(hqCd + "|" + brCd + "|" + ctCd, k -> new LinkedHashSet<>()).add(ec);
                }
            }
        }

        // 1. 실적 있는 사원의 최하위 소속 분류 (사원행 배치용)
        Map<String, Set<String>> buEmps = new LinkedHashMap<>();       // 본부 직할 사원
        Map<String, Set<String>> branchEmps = new LinkedHashMap<>();   // 지점 직할 사원
        Map<String, Set<String>> centerEmps = new LinkedHashMap<>();   // 센터 소속 사원

        for (String ec : empToContracts.keySet()) {
            String[] org = empOrgPath.get(ec);
            if (org == null) continue;
            String hqCd = org[0];
            String brCd = org[1];
            String ctCd = org[2];

            if (StringUtils.hasText(ctCd) && !ctCd.equals(brCd)) {
                centerEmps.computeIfAbsent(ctCd, k -> new LinkedHashSet<>()).add(ec);
            } else if (StringUtils.hasText(brCd) && !brCd.equals(hqCd)) {
                branchEmps.computeIfAbsent(brCd, k -> new LinkedHashSet<>()).add(ec);
            } else if (StringUtils.hasText(hqCd)) {
                buEmps.computeIfAbsent(hqCd, k -> new LinkedHashSet<>()).add(ec);
            }
        }

        List<Dto2_PerformanceOverview> result = new ArrayList<>();

        // 2. 사업단 합계 (레벨 1)
        List<ContractMaster> allContracts = empToContracts.values().stream()
                .flatMap(Collection::stream).collect(Collectors.toList());
        List<ContractMaster> allPrevContracts = prevEmpToContracts.values().stream()
                .flatMap(Collection::stream).collect(Collectors.toList());

        int totalActive = (int) empToContracts.keySet().stream()
                .filter(ec -> !empToContracts.get(ec).isEmpty()).count();
        int prevActive = (int) prevEmpToContracts.keySet().stream()
                .filter(ec -> !prevEmpToContracts.get(ec).isEmpty()).count();

        String buName = allClosingMap.values().stream()
                .filter(ce -> storeCode.equals(ce.getBusinessUnitCode()))
                .map(SyClosingEmployeeMaster::getBusinessUnitName)
                .filter(Objects::nonNull).findFirst().orElse(storeCode);

        Dto2_PerformanceOverview buTotal = new Dto2_PerformanceOverview();
        buTotal.setStoreLevel(1);
        buTotal.setSortOrder4(1);
        buTotal.setBusinessUnitCode(storeCode);
        buTotal.setBusinessUnit(buName);
        buTotal.setStoreCode(storeCode);
        buTotal.setHeadCountTotal(totalHeadCount);
        buTotal.setHeadCountActive(totalActive);
        buTotal.setPrevHeadCountActive(prevActive);
        buTotal.setActiveRate(totalHeadCount > 0 ? Math.round((double) totalActive / totalHeadCount * 1000.0) / 10.0 : 0.0);
        aggregatePerformanceOverviewCM(buTotal, allContracts);
        aggregatePrevPerformanceOverviewCM(buTotal, allPrevContracts);
        result.add(buTotal);

        // 3. 본부별 → 지점별 → 센터별 → 사원별 트리 전개 (사전 인덱스 사용)
        Map<String, String> hqNames = new LinkedHashMap<>();
        for (Map.Entry<String, SyClosingEmployeeMaster> ceEntry : closingEmpMap.entrySet()) {
            String[] org = empOrgPath.get(ceEntry.getKey());
            if (org != null && StringUtils.hasText(org[0])) {
                if (!hqNames.containsKey(org[0])) {
                    SyClosingStoreMaster hqStore = storeMap.get(org[0]);
                    String name = hqStore != null ? hqStore.getStoreName() : ceEntry.getValue().getHeadquartersName();
                    hqNames.put(org[0], name);
                }
            }
        }

        for (Map.Entry<String, String> hqEntry : hqNames.entrySet()) {
            String hqCode = hqEntry.getKey();
            String hqName = hqEntry.getValue();

            Set<String> hqAllEmps = empsByHq.getOrDefault(hqCode, Collections.emptySet());

            List<ContractMaster> hqContracts = hqAllEmps.stream()
                    .flatMap(ec -> empToContracts.getOrDefault(ec, Collections.emptyList()).stream())
                    .collect(Collectors.toList());
            if (hqContracts.isEmpty()) continue;

            List<ContractMaster> hqPrevContracts = hqAllEmps.stream()
                    .flatMap(ec -> prevEmpToContracts.getOrDefault(ec, Collections.emptyList()).stream())
                    .collect(Collectors.toList());

            // 본부 직할 사원
            Set<String> hqDirectEmps = buEmps.getOrDefault(hqCode, Collections.emptySet());
            for (String ec : hqDirectEmps) {
                Dto2_PerformanceOverview empDto = buildEmployeeRowCM(ec, empToContracts, prevEmpToContracts,
                        closingEmpMap, storeCode, hqCode, hqName, null, null, null, null);
                if (empDto != null) result.add(empDto);
            }

            // 본부 합계 (레벨 2)
            int hqHeadTotal = hqHeadCounts.getOrDefault(hqCode, 0);
            int hqActive = (int) hqAllEmps.stream()
                    .filter(ec -> empToContracts.containsKey(ec) && !empToContracts.get(ec).isEmpty()).count();
            int hqPrevActive = (int) hqAllEmps.stream()
                    .filter(ec -> prevEmpToContracts.containsKey(ec) && !prevEmpToContracts.get(ec).isEmpty()).count();

            Dto2_PerformanceOverview hqTotal = new Dto2_PerformanceOverview();
            hqTotal.setStoreLevel(2);
            hqTotal.setSortOrder4(2);
            hqTotal.setBusinessUnitCode(storeCode);
            hqTotal.setBusinessUnit(buName);
            hqTotal.setHeadquartersCode(hqCode);
            hqTotal.setHeadquartersName(hqName);
            hqTotal.setStoreCode(hqCode);
            hqTotal.setHeadCountTotal(hqHeadTotal);
            hqTotal.setHeadCountActive(hqActive);
            hqTotal.setPrevHeadCountActive(hqPrevActive);
            hqTotal.setActiveRate(hqHeadTotal > 0 ? Math.round((double) hqActive / hqHeadTotal * 1000.0) / 10.0 : 0.0);
            aggregatePerformanceOverviewCM(hqTotal, hqContracts);
            aggregatePrevPerformanceOverviewCM(hqTotal, hqPrevContracts);
            result.add(hqTotal);

            // 지점 목록 (이 본부 하위 — store-based org path 사용)
            Map<String, String> branchNames = new LinkedHashMap<>();
            for (Map.Entry<String, SyClosingEmployeeMaster> ceEntry : closingEmpMap.entrySet()) {
                String[] org = empOrgPath.get(ceEntry.getKey());
                if (org != null && hqCode.equals(org[0]) && StringUtils.hasText(org[1])
                        && !org[1].equals(hqCode)) {
                    if (!branchNames.containsKey(org[1])) {
                        SyClosingStoreMaster brStore = storeMap.get(org[1]);
                        String name = brStore != null ? brStore.getStoreName() : ceEntry.getValue().getSubBranchName();
                        branchNames.put(org[1], name);
                    }
                }
            }

            for (Map.Entry<String, String> brEntry : branchNames.entrySet()) {
                String brCode = brEntry.getKey();
                String brName = brEntry.getValue();
                String brKey = hqCode + "|" + brCode;

                Set<String> brAllEmps = empsByBranch.getOrDefault(brKey, Collections.emptySet());

                List<ContractMaster> brContracts = brAllEmps.stream()
                        .flatMap(ec -> empToContracts.getOrDefault(ec, Collections.emptyList()).stream())
                        .collect(Collectors.toList());
                if (brContracts.isEmpty()) continue;

                List<ContractMaster> brPrevContracts = brAllEmps.stream()
                        .flatMap(ec -> prevEmpToContracts.getOrDefault(ec, Collections.emptyList()).stream())
                        .collect(Collectors.toList());

                // 지점 합계 (레벨 4)
                int brHeadTotal = brHeadCounts.getOrDefault(brKey, 0);
                int brActive = (int) brAllEmps.stream()
                        .filter(ec -> empToContracts.containsKey(ec) && !empToContracts.get(ec).isEmpty()).count();

                Dto2_PerformanceOverview brTotal = new Dto2_PerformanceOverview();
                brTotal.setStoreLevel(4);
                brTotal.setSortOrder4(3);
                brTotal.setBusinessUnitCode(storeCode);
                brTotal.setBusinessUnit(buName);
                brTotal.setHeadquartersCode(hqCode);
                brTotal.setHeadquartersName(hqName);
                brTotal.setBranchCode(brCode);
                brTotal.setBranchName(brName);
                brTotal.setStoreCode(brCode);
                int brPrevActive = (int) brAllEmps.stream()
                        .filter(ec -> prevEmpToContracts.containsKey(ec) && !prevEmpToContracts.get(ec).isEmpty()).count();
                brTotal.setHeadCountTotal(brHeadTotal);
                brTotal.setHeadCountActive(brActive);
                brTotal.setPrevHeadCountActive(brPrevActive);
                brTotal.setActiveRate(brHeadTotal > 0 ? Math.round((double) brActive / brHeadTotal * 1000.0) / 10.0 : 0.0);
                aggregatePerformanceOverviewCM(brTotal, brContracts);
                aggregatePrevPerformanceOverviewCM(brTotal, brPrevContracts);
                result.add(brTotal);

                // 센터 목록 (이 지점 하위 — store-based org path 사용)
                Map<String, String> centerNames = new LinkedHashMap<>();
                for (Map.Entry<String, SyClosingEmployeeMaster> ceEntry : closingEmpMap.entrySet()) {
                    String[] org = empOrgPath.get(ceEntry.getKey());
                    if (org != null && hqCode.equals(org[0]) && brCode.equals(org[1])
                            && StringUtils.hasText(org[2]) && !org[2].equals(brCode)) {
                        if (!centerNames.containsKey(org[2])) {
                            SyClosingStoreMaster ctStore = storeMap.get(org[2]);
                            String name = ctStore != null ? ctStore.getStoreName() : ceEntry.getValue().getName();
                            centerNames.put(org[2], name);
                        }
                    }
                }

                for (Map.Entry<String, String> ctEntry : centerNames.entrySet()) {
                    String ctCode = ctEntry.getKey();
                    String ctName = ctEntry.getValue();
                    String ctKey = hqCode + "|" + brCode + "|" + ctCode;

                    Set<String> ctAllEmps = empsByCenter.getOrDefault(ctKey, Collections.emptySet());

                    List<ContractMaster> ctContracts = ctAllEmps.stream()
                            .flatMap(ec -> empToContracts.getOrDefault(ec, Collections.emptyList()).stream())
                            .collect(Collectors.toList());
                    if (ctContracts.isEmpty()) continue;

                    List<ContractMaster> ctPrevContracts = ctAllEmps.stream()
                            .flatMap(ec -> prevEmpToContracts.getOrDefault(ec, Collections.emptyList()).stream())
                            .collect(Collectors.toList());

                    // 센터 합계 (레벨 5)
                    int ctHeadTotal = ctHeadCounts.getOrDefault(ctKey, 0);
                    int ctActive = (int) ctAllEmps.stream()
                            .filter(ec -> empToContracts.containsKey(ec) && !empToContracts.get(ec).isEmpty()).count();

                    Dto2_PerformanceOverview ctTotal = new Dto2_PerformanceOverview();
                    ctTotal.setStoreLevel(5);
                    ctTotal.setSortOrder4(4);
                    ctTotal.setBusinessUnitCode(storeCode);
                    ctTotal.setBusinessUnit(buName);
                    ctTotal.setHeadquartersCode(hqCode);
                    ctTotal.setHeadquartersName(hqName);
                    ctTotal.setBranchCode(brCode);
                    ctTotal.setBranchName(brName);
                    ctTotal.setCenterCode(ctCode);
                    ctTotal.setCenterName(ctName);
                    ctTotal.setStoreCode(ctCode);
                    int ctPrevActive = (int) ctAllEmps.stream()
                            .filter(ec -> prevEmpToContracts.containsKey(ec) && !prevEmpToContracts.get(ec).isEmpty()).count();
                    ctTotal.setHeadCountTotal(ctHeadTotal);
                    ctTotal.setHeadCountActive(ctActive);
                    ctTotal.setPrevHeadCountActive(ctPrevActive);
                    ctTotal.setActiveRate(ctHeadTotal > 0 ? Math.round((double) ctActive / ctHeadTotal * 1000.0) / 10.0 : 0.0);
                    aggregatePerformanceOverviewCM(ctTotal, ctContracts);
                    aggregatePrevPerformanceOverviewCM(ctTotal, ctPrevContracts);
                    result.add(ctTotal);

                    // 센터 소속 사원 (레벨 99)
                    Set<String> ctDirectEmps = centerEmps.getOrDefault(ctCode, Collections.emptySet());
                    for (String ec : ctDirectEmps) {
                        Dto2_PerformanceOverview empDto = buildEmployeeRowCM(ec, empToContracts, prevEmpToContracts,
                                closingEmpMap, storeCode,
                                hqCode, hqName, brCode, brName, ctCode, ctName);
                        if (empDto != null) result.add(empDto);
                    }
                }

                // 지점 직할 사원
                Set<String> brDirectEmps = branchEmps.getOrDefault(brCode, Collections.emptySet());
                for (String ec : brDirectEmps) {
                    Dto2_PerformanceOverview empDto = buildEmployeeRowCM(ec, empToContracts, prevEmpToContracts,
                            closingEmpMap, storeCode, hqCode, hqName, brCode, brName, null, null);
                    if (empDto != null) result.add(empDto);
                }
            }
        }

        return result;
    }

    private Dto2_PerformanceOverview buildEmployeeRowCM(String empCode,
                                                     Map<String, List<ContractMaster>> empToContracts,
                                                     Map<String, List<ContractMaster>> prevEmpToContracts,
                                                     Map<String, SyClosingEmployeeMaster> closingEmpMap,
                                                     String buCode,
                                                     String hqCode, String hqName,
                                                     String brCode, String brName,
                                                     String ctCode, String ctName) {
        List<ContractMaster> empContracts = empToContracts.getOrDefault(empCode, Collections.emptyList());
        if (empContracts.isEmpty()) return null;

        SyClosingEmployeeMaster ce = closingEmpMap.get(empCode);
        Dto2_PerformanceOverview dto = new Dto2_PerformanceOverview();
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
        dto.setPrevHeadCountActive(prevEmpToContracts.containsKey(empCode) && !prevEmpToContracts.get(empCode).isEmpty() ? 1 : 0);
        dto.setActiveRate(0.0);

        aggregatePerformanceOverviewCM(dto, empContracts);
        List<ContractMaster> prevEmpContracts = prevEmpToContracts.getOrDefault(empCode, Collections.emptyList());
        aggregatePrevPerformanceOverviewCM(dto, prevEmpContracts);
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

    /**
     * 업적총괄 집계: ContractMaster 기반 (영업일보와 동일 데이터 소스)
     * 각 ContractMaster = 1 계약 = 1 건 (중복 없음)
     */
    private void aggregatePerformanceOverviewCM(Dto2_PerformanceOverview dto, List<ContractMaster> contracts) {
        int lifeCount = 0, nonLifeCount = 0, autoCount = 0, generalCount = 0;
        long lifeMonthlyP = 0, lifeFirstP = 0, lifeMonthlyIns = 0;
        long nonLifeMonthlyP = 0, nonLifeFirstP = 0, nonLifeMonthlyIns = 0;
        long autoPremium = 0, generalPremium = 0;

        // 보종별 (생보)
        long wholeLife = 0, protection = 0, ci = 0, executive = 0, term = 0;
        long annuity = 0, annuitySavings = 0, variableWholeLife = 0, vul = 0, va = 0;
        // 보종별 (손보)
        long nlProtection = 0, nlAnnuity = 0, nlProperty = 0, nlSavings = 0;

        for (ContractMaster c : contracts) {
            String isr = c.getInsuranceCompanyCode();
            String cType = c.getContractType(); // 장기, 일반, 자동차
            String insTypeCode = c.getInsuranceTypeCode(); // 보종코드 (생종, 생보장, 손보장 등)
            long monthlyP = calcMonthlyNormalizedContract(c);
            long firstP = c.getOriginalPremium() != null ? c.getOriginalPremium() : 0L;

            boolean isAuto = "자동차".equals(cType);
            boolean isGen = "일반".equals(cType);

            if (isAuto) {
                autoPremium += firstP;
                autoCount++;
            } else if (isGen) {
                generalPremium += firstP;
                generalCount++;
            } else if (isLifeInsurance(isr)) {
                lifeMonthlyP += monthlyP;
                lifeFirstP += firstP;
                lifeCount++;

                // 보종 분류 (insuranceTypeCode 기반)
                if (insTypeCode != null) {
                    switch (insTypeCode) {
                        case "생변종": variableWholeLife += monthlyP; break;
                        case "생종": wholeLife += monthlyP; break;
                        case "생CI": ci += monthlyP; break;
                        case "생보장": protection += monthlyP; break;
                        case "생경정": executive += monthlyP; break;
                        case "생정": term += monthlyP; break;
                        case "생연저": annuitySavings += monthlyP; break;
                        case "생연": annuity += monthlyP; break;
                        case "생VUL": case "생변종신": vul += monthlyP; break;
                        case "생변연": case "생VA": va += monthlyP; break;
                        default: break;
                    }
                }
            } else if (isNonLifeInsurance(isr)) {
                nonLifeMonthlyP += monthlyP;
                nonLifeFirstP += firstP;
                nonLifeCount++;

                if (insTypeCode != null) {
                    switch (insTypeCode) {
                        case "손보장": nlProtection += monthlyP; break;
                        case "손연": nlAnnuity += monthlyP; break;
                        case "손재": nlProperty += monthlyP; break;
                        case "손저": nlSavings += monthlyP; break;
                        default: break;
                    }
                }
            }
        }

        dto.setLifeCount(lifeCount);
        dto.setLifeMonthlyPremium(lifeMonthlyP);
        dto.setLifeFirstPremium(lifeFirstP);
        dto.setLifeMonthlyInsurance(lifeMonthlyP); // 월납보험료 = 월납화보험료 (MegaNet 동일)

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

        dto.setNonLifeCount(nonLifeCount);
        dto.setNonLifeMonthlyPremium(nonLifeMonthlyP);
        dto.setNonLifeFirstPremium(nonLifeFirstP);
        dto.setNonLifeMonthlyInsurance(nonLifeMonthlyP); // 월납보험료 = 월납화보험료

        dto.setNonLifeProtection(nlProtection);
        dto.setNonLifeAnnuity(nlAnnuity);
        dto.setNonLifeProperty(nlProperty);
        dto.setNonLifeSavings(nlSavings);

        dto.setAutoCount(autoCount);
        dto.setAutoPremium(autoPremium);

        dto.setGeneralCount(generalCount);
        dto.setGeneralPremium(generalPremium);
    }

    private void aggregatePrevPerformanceOverviewCM(Dto2_PerformanceOverview dto, List<ContractMaster> contracts) {
        int lifeCount = 0, nonLifeCount = 0, autoCount = 0, generalCount = 0;
        long lifeFirstP = 0, nonLifeFirstP = 0, autoPremium = 0, generalPremium = 0;

        for (ContractMaster c : contracts) {
            String isr = c.getInsuranceCompanyCode();
            String cType = c.getContractType();
            long firstP = c.getOriginalPremium() != null ? c.getOriginalPremium() : 0L;

            boolean isAuto = "자동차".equals(cType);
            boolean isGen = "일반".equals(cType);

            if (isAuto) {
                autoPremium += firstP;
                autoCount++;
            } else if (isGen) {
                generalPremium += firstP;
                generalCount++;
            } else if (isLifeInsurance(isr)) {
                lifeFirstP += firstP;
                lifeCount++;
            } else if (isNonLifeInsurance(isr)) {
                nonLifeFirstP += firstP;
                nonLifeCount++;
            }
        }

        dto.setPrevLifeCount(lifeCount);
        dto.setPrevLifeFirstPremium(lifeFirstP);
        dto.setPrevNonLifeCount(nonLifeCount);
        dto.setPrevNonLifeFirstPremium(nonLifeFirstP);
        dto.setPrevAutoCount(autoCount);
        dto.setPrevAutoPremium(autoPremium);
        dto.setPrevGeneralCount(generalCount);
        dto.setPrevGeneralPremium(generalPremium);
    }

    // ========== CDE-based aggregation for 업적총괄 ==========

    /**
     * 업적총괄 집계: CommissionDetailEmployee 기반
     * CDE 레코드별로 보험사/보종 분류 후 건수(distinct policy)/보험료 집계
     */
    private void aggregatePerformanceOverviewCDE(Dto2_PerformanceOverview dto,
            List<CommissionDetailEmployee> details, Map<String, ContractMaster> contractMap) {
        long lifeMonthlyP = 0, lifeFirstP = 0;
        long nonLifeMonthlyP = 0, nonLifeFirstP = 0;
        long autoPremium = 0, generalPremium = 0;
        // 보종별 (생보)
        long wholeLife = 0, protection = 0, ci = 0, executive = 0, term = 0;
        long annuity = 0, annuitySavings = 0, variableWholeLife = 0, vul = 0, va = 0;
        // 보종별 (손보)
        long nlProtection = 0, nlAnnuity = 0, nlProperty = 0, nlSavings = 0;

        for (CommissionDetailEmployee d : details) {
            String isr = d.getPartnerCompany();
            String pType = d.getProductCategory();
            String insTypeCode = d.getProductInsuranceType();
            long monthlyP = calcMonthlyNormalized(d, contractMap);
            long firstP = d.getPaidPremium() != null ? d.getPaidPremium() : 0L;

            boolean isAuto = "자동차".equals(pType);
            boolean isGen = "일반".equals(pType);

            if (isAuto) {
                autoPremium += firstP;
            } else if (isGen) {
                generalPremium += firstP;
            } else if (isLifeInsurance(isr)) {
                lifeMonthlyP += monthlyP;
                lifeFirstP += firstP;
                if (insTypeCode != null) {
                    switch (insTypeCode) {
                        case "생변종": variableWholeLife += monthlyP; break;
                        case "생종": wholeLife += monthlyP; break;
                        case "생CI": ci += monthlyP; break;
                        case "생보장": protection += monthlyP; break;
                        case "생경정": executive += monthlyP; break;
                        case "생정": term += monthlyP; break;
                        case "생연저": annuitySavings += monthlyP; break;
                        case "생연": annuity += monthlyP; break;
                        case "생VUL": case "생변종신": vul += monthlyP; break;
                        case "생변연": case "생VA": va += monthlyP; break;
                        default: break;
                    }
                }
            } else if (isNonLifeInsurance(isr)) {
                nonLifeMonthlyP += monthlyP;
                nonLifeFirstP += firstP;
                if (insTypeCode != null) {
                    switch (insTypeCode) {
                        case "손보장": nlProtection += monthlyP; break;
                        case "손연": nlAnnuity += monthlyP; break;
                        case "손재": nlProperty += monthlyP; break;
                        case "손저": nlSavings += monthlyP; break;
                        default: break;
                    }
                }
            }
        }

        // 건수: distinct(partnerCompany + policyNumber) per category
        List<CommissionDetailEmployee> autoList = details.stream().filter(d -> "자동차".equals(d.getProductCategory())).collect(Collectors.toList());
        List<CommissionDetailEmployee> genList = details.stream().filter(d -> "일반".equals(d.getProductCategory())).collect(Collectors.toList());
        List<CommissionDetailEmployee> lifeList = details.stream()
                .filter(d -> !"자동차".equals(d.getProductCategory()) && !"일반".equals(d.getProductCategory()) && isLifeInsurance(d.getPartnerCompany()))
                .collect(Collectors.toList());
        List<CommissionDetailEmployee> nlList = details.stream()
                .filter(d -> !"자동차".equals(d.getProductCategory()) && !"일반".equals(d.getProductCategory()) && isNonLifeInsurance(d.getPartnerCompany()))
                .collect(Collectors.toList());

        dto.setLifeCount(countDistinctPolicies(lifeList));
        dto.setLifeMonthlyPremium(lifeMonthlyP);
        dto.setLifeFirstPremium(lifeFirstP);
        dto.setLifeMonthlyInsurance(lifeMonthlyP);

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

        dto.setNonLifeCount(countDistinctPolicies(nlList));
        dto.setNonLifeMonthlyPremium(nonLifeMonthlyP);
        dto.setNonLifeFirstPremium(nonLifeFirstP);
        dto.setNonLifeMonthlyInsurance(nonLifeMonthlyP);

        dto.setNonLifeProtection(nlProtection);
        dto.setNonLifeAnnuity(nlAnnuity);
        dto.setNonLifeProperty(nlProperty);
        dto.setNonLifeSavings(nlSavings);

        dto.setAutoCount(countDistinctPolicies(autoList));
        dto.setAutoPremium(autoPremium);

        dto.setGeneralCount(countDistinctPolicies(genList));
        dto.setGeneralPremium(generalPremium);
    }

    private void aggregatePrevPerformanceOverviewCDE(Dto2_PerformanceOverview dto,
            List<CommissionDetailEmployee> details, Map<String, ContractMaster> contractMap) {
        long lifeFirstP = 0, nonLifeFirstP = 0, autoPremium = 0, generalPremium = 0;

        for (CommissionDetailEmployee d : details) {
            String isr = d.getPartnerCompany();
            String pType = d.getProductCategory();
            long firstP = d.getPaidPremium() != null ? d.getPaidPremium() : 0L;

            boolean isAuto = "자동차".equals(pType);
            boolean isGen = "일반".equals(pType);

            if (isAuto) { autoPremium += firstP; }
            else if (isGen) { generalPremium += firstP; }
            else if (isLifeInsurance(isr)) { lifeFirstP += firstP; }
            else if (isNonLifeInsurance(isr)) { nonLifeFirstP += firstP; }
        }

        List<CommissionDetailEmployee> autoList = details.stream().filter(d -> "자동차".equals(d.getProductCategory())).collect(Collectors.toList());
        List<CommissionDetailEmployee> genList = details.stream().filter(d -> "일반".equals(d.getProductCategory())).collect(Collectors.toList());
        List<CommissionDetailEmployee> lifeList = details.stream()
                .filter(d -> !"자동차".equals(d.getProductCategory()) && !"일반".equals(d.getProductCategory()) && isLifeInsurance(d.getPartnerCompany()))
                .collect(Collectors.toList());
        List<CommissionDetailEmployee> nlList = details.stream()
                .filter(d -> !"자동차".equals(d.getProductCategory()) && !"일반".equals(d.getProductCategory()) && isNonLifeInsurance(d.getPartnerCompany()))
                .collect(Collectors.toList());

        dto.setPrevLifeCount(countDistinctPolicies(lifeList));
        dto.setPrevLifeFirstPremium(lifeFirstP);
        dto.setPrevNonLifeCount(countDistinctPolicies(nlList));
        dto.setPrevNonLifeFirstPremium(nonLifeFirstP);
        dto.setPrevAutoCount(countDistinctPolicies(autoList));
        dto.setPrevAutoPremium(autoPremium);
        dto.setPrevGeneralCount(countDistinctPolicies(genList));
        dto.setPrevGeneralPremium(generalPremium);
    }

    /**
     * CDE 기반 조직 계층 트리 빌드: 사업단 → 본부 → 지점 → 센터 → 사원
     * buildOrgTree()의 CDE 버전 (CommissionDetailEmployee + contractMap 사용)
     */
    private List<Dto2_PerformanceOverview> buildOrgTreeCDE(
            Map<String, List<CommissionDetailEmployee>> empToDetails,
            Map<String, List<CommissionDetailEmployee>> prevEmpToDetails,
            Map<String, SyClosingEmployeeMaster> closingEmpMap,
            Map<String, SyClosingEmployeeMaster> allClosingMap,
            String storeCode,
            List<SyClosingStoreMaster> closingStores,
            Map<String, ContractMaster> contractMap) {

        // === F_ORG_TopDown: 직상점포코드 트리 탐색으로 본부/지점/센터 결정 ===
        Map<String, SyClosingStoreMaster> storeMap = new HashMap<>();
        Map<String, String> childToParent = new HashMap<>();
        Map<String, Set<String>> parentToChildren = new HashMap<>();
        for (SyClosingStoreMaster s : closingStores) {
            storeMap.put(s.getStoreCode(), s);
            childToParent.put(s.getStoreCode(), s.getDirectStoreCode());
            parentToChildren.computeIfAbsent(s.getDirectStoreCode(), k -> new HashSet<>())
                    .add(s.getStoreCode());
        }

        // BFS depth assignment
        Map<String, Integer> storeDepth = new HashMap<>();
        Deque<String> bfsQ = new ArrayDeque<>();
        bfsQ.add(storeCode);
        storeDepth.put(storeCode, 0);
        while (!bfsQ.isEmpty()) {
            String cur = bfsQ.poll();
            int depth = storeDepth.get(cur);
            for (String child : parentToChildren.getOrDefault(cur, Collections.emptySet())) {
                if (!storeDepth.containsKey(child)) {
                    storeDepth.put(child, depth + 1);
                    bfsQ.add(child);
                }
            }
        }

        // Ancestor paths
        Map<String, String[]> storeAncestors = new HashMap<>();
        for (String sc : storeDepth.keySet()) {
            String hq = null, br = null, ct = null;
            String cur = sc;
            Set<String> visited = new HashSet<>();
            while (cur != null && visited.add(cur)) {
                Integer depth = storeDepth.get(cur);
                if (depth != null) {
                    if (depth == 1) { hq = cur; break; }
                    else if (depth == 2) br = cur;
                    else if (depth == 3) ct = cur;
                    else if (depth == 0) break;
                }
                cur = childToParent.get(cur);
            }
            storeAncestors.put(sc, new String[]{hq, br, ct});
        }

        // Employee org paths
        Set<String> allEmpCodes = new HashSet<>(allClosingMap.keySet());
        allEmpCodes.addAll(closingEmpMap.keySet());
        Map<String, String[]> empOrgPath = new HashMap<>();
        for (String empCode : allEmpCodes) {
            SyClosingEmployeeMaster ce = allClosingMap.get(empCode);
            if (ce == null) ce = closingEmpMap.get(empCode);
            if (ce == null) continue;
            String directStore = ce.getDirectStoreCode();
            String[] ancestors = StringUtils.hasText(directStore) ? storeAncestors.get(directStore) : null;
            if (ancestors != null) {
                empOrgPath.put(empCode, ancestors);
            } else {
                empOrgPath.put(empCode, new String[]{
                    ce.getHeadquartersCode(), ce.getSubBranchCode(), ce.getColUnnamed2()
                });
            }
        }

        // === 사전 인덱싱: 조직별 인원수 집계 ===
        int totalHeadCount = 0;
        Map<String, Integer> hqHeadCounts = new HashMap<>();
        Map<String, Integer> brHeadCounts = new HashMap<>();
        Map<String, Integer> ctHeadCounts = new HashMap<>();

        for (Map.Entry<String, SyClosingEmployeeMaster> entry : allClosingMap.entrySet()) {
            SyClosingEmployeeMaster ce = entry.getValue();
            boolean isResigned = "Y".equals(ce.getResignedYn()) || "T".equals(ce.getResignedYn());
            if (isResigned) continue;
            if (!"영업사원".equals(ce.getEmployeeType())) continue;
            totalHeadCount++;
            String[] org = empOrgPath.get(entry.getKey());
            if (org == null) continue;
            String hqCd = org[0]; String brCd = org[1]; String ctCd = org[2];
            if (StringUtils.hasText(hqCd)) {
                hqHeadCounts.merge(hqCd, 1, Integer::sum);
                if (StringUtils.hasText(brCd)) {
                    brHeadCounts.merge(hqCd + "|" + brCd, 1, Integer::sum);
                    if (StringUtils.hasText(ctCd)) {
                        ctHeadCounts.merge(hqCd + "|" + brCd + "|" + ctCd, 1, Integer::sum);
                    }
                }
            }
        }

        // 조직코드별 사원 인덱싱
        Map<String, Set<String>> empsByHq = new HashMap<>();
        Map<String, Set<String>> empsByBranch = new HashMap<>();
        Map<String, Set<String>> empsByCenter = new HashMap<>();
        for (Map.Entry<String, SyClosingEmployeeMaster> ceEntry : closingEmpMap.entrySet()) {
            String ec = ceEntry.getKey();
            String[] org = empOrgPath.get(ec);
            if (org == null) continue;
            String hqCd = org[0];
            if (!StringUtils.hasText(hqCd)) continue;
            empsByHq.computeIfAbsent(hqCd, k -> new LinkedHashSet<>()).add(ec);
            String brCd = org[1];
            if (StringUtils.hasText(brCd)) {
                empsByBranch.computeIfAbsent(hqCd + "|" + brCd, k -> new LinkedHashSet<>()).add(ec);
                String ctCd = org[2];
                if (StringUtils.hasText(ctCd)) {
                    empsByCenter.computeIfAbsent(hqCd + "|" + brCd + "|" + ctCd, k -> new LinkedHashSet<>()).add(ec);
                }
            }
        }

        // 실적 있는 사원의 최하위 소속 분류
        Map<String, Set<String>> buEmps = new LinkedHashMap<>();
        Map<String, Set<String>> branchEmps = new LinkedHashMap<>();
        Map<String, Set<String>> centerEmps = new LinkedHashMap<>();
        for (String ec : empToDetails.keySet()) {
            String[] org = empOrgPath.get(ec);
            if (org == null) continue;
            String hqCd = org[0]; String brCd = org[1]; String ctCd = org[2];
            if (StringUtils.hasText(ctCd) && !ctCd.equals(brCd)) {
                centerEmps.computeIfAbsent(ctCd, k -> new LinkedHashSet<>()).add(ec);
            } else if (StringUtils.hasText(brCd) && !brCd.equals(hqCd)) {
                branchEmps.computeIfAbsent(brCd, k -> new LinkedHashSet<>()).add(ec);
            } else if (StringUtils.hasText(hqCd)) {
                buEmps.computeIfAbsent(hqCd, k -> new LinkedHashSet<>()).add(ec);
            }
        }

        List<Dto2_PerformanceOverview> result = new ArrayList<>();

        // 사업단 합계 (레벨 1)
        List<CommissionDetailEmployee> allDetails = empToDetails.values().stream()
                .flatMap(Collection::stream).collect(Collectors.toList());
        List<CommissionDetailEmployee> allPrevDetails = prevEmpToDetails.values().stream()
                .flatMap(Collection::stream).collect(Collectors.toList());
        int totalActive = (int) empToDetails.keySet().stream()
                .filter(ec -> !empToDetails.get(ec).isEmpty()).count();
        int prevActive = (int) prevEmpToDetails.keySet().stream()
                .filter(ec -> !prevEmpToDetails.get(ec).isEmpty()).count();
        String buName = allClosingMap.values().stream()
                .filter(ce -> storeCode.equals(ce.getBusinessUnitCode()))
                .map(SyClosingEmployeeMaster::getBusinessUnitName)
                .filter(Objects::nonNull).findFirst().orElse(storeCode);

        Dto2_PerformanceOverview buTotal = new Dto2_PerformanceOverview();
        buTotal.setStoreLevel(1);
        buTotal.setSortOrder4(1);
        buTotal.setBusinessUnitCode(storeCode);
        buTotal.setBusinessUnit(buName);
        buTotal.setStoreCode(storeCode);
        buTotal.setHeadCountTotal(totalHeadCount);
        buTotal.setHeadCountActive(totalActive);
        buTotal.setPrevHeadCountActive(prevActive);
        buTotal.setActiveRate(totalHeadCount > 0 ? Math.round((double) totalActive / totalHeadCount * 1000.0) / 10.0 : 0.0);
        aggregatePerformanceOverviewCDE(buTotal, allDetails, contractMap);
        aggregatePrevPerformanceOverviewCDE(buTotal, allPrevDetails, contractMap);
        result.add(buTotal);

        // 본부별 → 지점별 → 센터별 → 사원별 트리
        Map<String, String> hqNames = new LinkedHashMap<>();
        for (Map.Entry<String, SyClosingEmployeeMaster> ceEntry : closingEmpMap.entrySet()) {
            String[] org = empOrgPath.get(ceEntry.getKey());
            if (org != null && StringUtils.hasText(org[0])) {
                if (!hqNames.containsKey(org[0])) {
                    SyClosingStoreMaster hqStore = storeMap.get(org[0]);
                    String name = hqStore != null ? hqStore.getStoreName() : ceEntry.getValue().getHeadquartersName();
                    hqNames.put(org[0], name);
                }
            }
        }

        for (Map.Entry<String, String> hqEntry : hqNames.entrySet()) {
            String hqCode = hqEntry.getKey();
            String hqName = hqEntry.getValue();
            Set<String> hqAllEmps = empsByHq.getOrDefault(hqCode, Collections.emptySet());

            List<CommissionDetailEmployee> hqDetails = hqAllEmps.stream()
                    .flatMap(ec -> empToDetails.getOrDefault(ec, Collections.emptyList()).stream())
                    .collect(Collectors.toList());
            if (hqDetails.isEmpty()) continue;
            List<CommissionDetailEmployee> hqPrevDetails = hqAllEmps.stream()
                    .flatMap(ec -> prevEmpToDetails.getOrDefault(ec, Collections.emptyList()).stream())
                    .collect(Collectors.toList());

            // 본부 직할 사원
            for (String ec : buEmps.getOrDefault(hqCode, Collections.emptySet())) {
                Dto2_PerformanceOverview empDto = buildEmployeeRowCDE(ec, empToDetails, prevEmpToDetails,
                        closingEmpMap, storeCode, hqCode, hqName, null, null, null, null, contractMap);
                if (empDto != null) result.add(empDto);
            }

            // 본부 합계 (레벨 2)
            int hqHeadTotal = hqHeadCounts.getOrDefault(hqCode, 0);
            int hqActive = (int) hqAllEmps.stream()
                    .filter(ec -> empToDetails.containsKey(ec) && !empToDetails.get(ec).isEmpty()).count();
            int hqPrevActive = (int) hqAllEmps.stream()
                    .filter(ec -> prevEmpToDetails.containsKey(ec) && !prevEmpToDetails.get(ec).isEmpty()).count();

            Dto2_PerformanceOverview hqTotal = new Dto2_PerformanceOverview();
            hqTotal.setStoreLevel(2); hqTotal.setSortOrder4(2);
            hqTotal.setBusinessUnitCode(storeCode); hqTotal.setBusinessUnit(buName);
            hqTotal.setHeadquartersCode(hqCode); hqTotal.setHeadquartersName(hqName);
            hqTotal.setStoreCode(hqCode);
            hqTotal.setHeadCountTotal(hqHeadTotal); hqTotal.setHeadCountActive(hqActive);
            hqTotal.setPrevHeadCountActive(hqPrevActive);
            hqTotal.setActiveRate(hqHeadTotal > 0 ? Math.round((double) hqActive / hqHeadTotal * 1000.0) / 10.0 : 0.0);
            aggregatePerformanceOverviewCDE(hqTotal, hqDetails, contractMap);
            aggregatePrevPerformanceOverviewCDE(hqTotal, hqPrevDetails, contractMap);
            result.add(hqTotal);

            // 지점 목록
            Map<String, String> branchNames = new LinkedHashMap<>();
            for (Map.Entry<String, SyClosingEmployeeMaster> ceEntry : closingEmpMap.entrySet()) {
                String[] org = empOrgPath.get(ceEntry.getKey());
                if (org != null && hqCode.equals(org[0]) && StringUtils.hasText(org[1]) && !org[1].equals(hqCode)) {
                    if (!branchNames.containsKey(org[1])) {
                        SyClosingStoreMaster brStore = storeMap.get(org[1]);
                        String name = brStore != null ? brStore.getStoreName() : ceEntry.getValue().getSubBranchName();
                        branchNames.put(org[1], name);
                    }
                }
            }

            for (Map.Entry<String, String> brEntry : branchNames.entrySet()) {
                String brCode = brEntry.getKey();
                String brName = brEntry.getValue();
                String brKey = hqCode + "|" + brCode;
                Set<String> brAllEmps = empsByBranch.getOrDefault(brKey, Collections.emptySet());

                List<CommissionDetailEmployee> brDetails = brAllEmps.stream()
                        .flatMap(ec -> empToDetails.getOrDefault(ec, Collections.emptyList()).stream())
                        .collect(Collectors.toList());
                if (brDetails.isEmpty()) continue;
                List<CommissionDetailEmployee> brPrevDetails = brAllEmps.stream()
                        .flatMap(ec -> prevEmpToDetails.getOrDefault(ec, Collections.emptyList()).stream())
                        .collect(Collectors.toList());

                // 지점 합계 (레벨 4)
                int brHeadTotal = brHeadCounts.getOrDefault(brKey, 0);
                int brActive = (int) brAllEmps.stream()
                        .filter(ec -> empToDetails.containsKey(ec) && !empToDetails.get(ec).isEmpty()).count();
                int brPrevActive = (int) brAllEmps.stream()
                        .filter(ec -> prevEmpToDetails.containsKey(ec) && !prevEmpToDetails.get(ec).isEmpty()).count();

                Dto2_PerformanceOverview brTotal = new Dto2_PerformanceOverview();
                brTotal.setStoreLevel(4); brTotal.setSortOrder4(3);
                brTotal.setBusinessUnitCode(storeCode); brTotal.setBusinessUnit(buName);
                brTotal.setHeadquartersCode(hqCode); brTotal.setHeadquartersName(hqName);
                brTotal.setBranchCode(brCode); brTotal.setBranchName(brName);
                brTotal.setStoreCode(brCode);
                brTotal.setHeadCountTotal(brHeadTotal); brTotal.setHeadCountActive(brActive);
                brTotal.setPrevHeadCountActive(brPrevActive);
                brTotal.setActiveRate(brHeadTotal > 0 ? Math.round((double) brActive / brHeadTotal * 1000.0) / 10.0 : 0.0);
                aggregatePerformanceOverviewCDE(brTotal, brDetails, contractMap);
                aggregatePrevPerformanceOverviewCDE(brTotal, brPrevDetails, contractMap);
                result.add(brTotal);

                // 센터 목록
                Map<String, String> centerNames = new LinkedHashMap<>();
                for (Map.Entry<String, SyClosingEmployeeMaster> ceEntry : closingEmpMap.entrySet()) {
                    String[] org = empOrgPath.get(ceEntry.getKey());
                    if (org != null && hqCode.equals(org[0]) && brCode.equals(org[1])
                            && StringUtils.hasText(org[2]) && !org[2].equals(brCode)) {
                        if (!centerNames.containsKey(org[2])) {
                            SyClosingStoreMaster ctStore = storeMap.get(org[2]);
                            String name = ctStore != null ? ctStore.getStoreName() : ceEntry.getValue().getName();
                            centerNames.put(org[2], name);
                        }
                    }
                }

                for (Map.Entry<String, String> ctEntry : centerNames.entrySet()) {
                    String ctCode = ctEntry.getKey();
                    String ctName = ctEntry.getValue();
                    String ctKey = hqCode + "|" + brCode + "|" + ctCode;
                    Set<String> ctAllEmps = empsByCenter.getOrDefault(ctKey, Collections.emptySet());

                    List<CommissionDetailEmployee> ctDetails = ctAllEmps.stream()
                            .flatMap(ec -> empToDetails.getOrDefault(ec, Collections.emptyList()).stream())
                            .collect(Collectors.toList());
                    if (ctDetails.isEmpty()) continue;
                    List<CommissionDetailEmployee> ctPrevDetails = ctAllEmps.stream()
                            .flatMap(ec -> prevEmpToDetails.getOrDefault(ec, Collections.emptyList()).stream())
                            .collect(Collectors.toList());

                    // 센터 합계 (레벨 5)
                    int ctHeadTotal = ctHeadCounts.getOrDefault(ctKey, 0);
                    int ctActive = (int) ctAllEmps.stream()
                            .filter(ec -> empToDetails.containsKey(ec) && !empToDetails.get(ec).isEmpty()).count();
                    int ctPrevActive = (int) ctAllEmps.stream()
                            .filter(ec -> prevEmpToDetails.containsKey(ec) && !prevEmpToDetails.get(ec).isEmpty()).count();

                    Dto2_PerformanceOverview ctTotal = new Dto2_PerformanceOverview();
                    ctTotal.setStoreLevel(5); ctTotal.setSortOrder4(4);
                    ctTotal.setBusinessUnitCode(storeCode); ctTotal.setBusinessUnit(buName);
                    ctTotal.setHeadquartersCode(hqCode); ctTotal.setHeadquartersName(hqName);
                    ctTotal.setBranchCode(brCode); ctTotal.setBranchName(brName);
                    ctTotal.setCenterCode(ctCode); ctTotal.setCenterName(ctName);
                    ctTotal.setStoreCode(ctCode);
                    ctTotal.setHeadCountTotal(ctHeadTotal); ctTotal.setHeadCountActive(ctActive);
                    ctTotal.setPrevHeadCountActive(ctPrevActive);
                    ctTotal.setActiveRate(ctHeadTotal > 0 ? Math.round((double) ctActive / ctHeadTotal * 1000.0) / 10.0 : 0.0);
                    aggregatePerformanceOverviewCDE(ctTotal, ctDetails, contractMap);
                    aggregatePrevPerformanceOverviewCDE(ctTotal, ctPrevDetails, contractMap);
                    result.add(ctTotal);

                    // 센터 소속 사원 (레벨 99)
                    for (String ec : centerEmps.getOrDefault(ctCode, Collections.emptySet())) {
                        Dto2_PerformanceOverview empDto = buildEmployeeRowCDE(ec, empToDetails, prevEmpToDetails,
                                closingEmpMap, storeCode, hqCode, hqName, brCode, brName, ctCode, ctName, contractMap);
                        if (empDto != null) result.add(empDto);
                    }
                }

                // 지점 직할 사원
                for (String ec : branchEmps.getOrDefault(brCode, Collections.emptySet())) {
                    Dto2_PerformanceOverview empDto = buildEmployeeRowCDE(ec, empToDetails, prevEmpToDetails,
                            closingEmpMap, storeCode, hqCode, hqName, brCode, brName, null, null, contractMap);
                    if (empDto != null) result.add(empDto);
                }
            }
        }

        return result;
    }

    private Dto2_PerformanceOverview buildEmployeeRowCDE(String empCode,
            Map<String, List<CommissionDetailEmployee>> empToDetails,
            Map<String, List<CommissionDetailEmployee>> prevEmpToDetails,
            Map<String, SyClosingEmployeeMaster> closingEmpMap,
            String buCode, String hqCode, String hqName,
            String brCode, String brName, String ctCode, String ctName,
            Map<String, ContractMaster> contractMap) {
        List<CommissionDetailEmployee> empDetails = empToDetails.getOrDefault(empCode, Collections.emptyList());
        if (empDetails.isEmpty()) return null;

        SyClosingEmployeeMaster ce = closingEmpMap.get(empCode);
        Dto2_PerformanceOverview dto = new Dto2_PerformanceOverview();
        dto.setStoreLevel(99); dto.setSortOrder4(10);
        dto.setBusinessUnitCode(buCode);
        dto.setBusinessUnit(ce != null ? ce.getBusinessUnitName() : null);
        dto.setHeadquartersCode(hqCode); dto.setHeadquartersName(hqName);
        dto.setBranchCode(brCode); dto.setBranchName(brName);
        dto.setCenterCode(ctCode); dto.setCenterName(ctName);
        dto.setStoreCode(ce != null ? ce.getDirectStoreCode() : null);
        dto.setEmployeeCode(empCode);
        dto.setEmployeeName(ce != null ? ce.getEmployeeName() + "[" + empCode + "]" : empCode);
        dto.setHeadCountTotal(0); dto.setHeadCountActive(1);
        dto.setPrevHeadCountActive(prevEmpToDetails.containsKey(empCode) && !prevEmpToDetails.get(empCode).isEmpty() ? 1 : 0);
        dto.setActiveRate(0.0);

        aggregatePerformanceOverviewCDE(dto, empDetails, contractMap);
        List<CommissionDetailEmployee> prevEmpDetails = prevEmpToDetails.getOrDefault(empCode, Collections.emptyList());
        aggregatePrevPerformanceOverviewCDE(dto, prevEmpDetails, contractMap);
        return dto;
    }

    // ========== Screen 4: 보험사별현황 ==========

    /**
     * 보험사별 현황 - CommissionDetailEmployee 기반, 조직계층×ISR 피벗
     * MegaNet TX: SalesInsuSiljukF_s
     * 파라미터: contractDateFrom, contractDateTo, storeCode, insurerCode
     */
    public List<Dto3_InsuranceStatus> getInsuranceStatus(String storeCode,
                                                        String contractDateFrom, String contractDateTo,
                                                        String insurerCode, String insurerType,
                                                        String contractStatus, String paymentMethod,
                                                        String productType, String employeeCode,
                                                        String employmentType, String dataSource) {
        log.debug("getInsuranceStatus - storeCode: {}, from: {}, to: {}, insurer: {}, insurerType: {}, " +
                        "contractStatus: {}, paymentMethod: {}, productType: {}, employeeCode: {}, employmentType: {}",
                storeCode, contractDateFrom, contractDateTo, insurerCode, insurerType,
                contractStatus, paymentMethod, productType, employeeCode, employmentType);

        String perfMonth = toPerformanceMonth(contractDateFrom);
        if (perfMonth == null) return List.of();

        String from = contractDateFrom != null ? contractDateFrom.replace("-", "") : null;
        String to = contractDateTo != null ? contractDateTo.replace("-", "") : null;

        // 사원코드: 현재 org + 마감스냅샷 합집합 (업적총괄과 동일)
        Set<String> empCodes = resolveEmployeeCodesCurrentOrg(storeCode);
        List<SyClosingEmployeeMaster> snapshotEmployees = getSnapshotEmployees(storeCode, perfMonth);
        if (snapshotEmployees != null) {
            Set<String> snapshotCodes = new HashSet<>();
            for (SyClosingEmployeeMaster se : snapshotEmployees) {
                snapshotCodes.add(se.getEmployeeCode());
            }
            if (empCodes == null) {
                empCodes = snapshotCodes;
            } else {
                empCodes.addAll(snapshotCodes);
            }
        }

        // ContractMaster 기반 조회 (업적총괄과 동일 — MegaNet SP 계약마스터 사용)
        List<ContractMaster> currentCM = statsQueryRepository.findContractsForPerformance(
                empCodes, from, to,
                StringUtils.hasText(insurerCode) ? insurerCode : null);
        List<CommissionDetailEmployee> details = convertCMtoCDE(currentCM, empCodes, dataSource);
        log.info("getInsuranceStatus CM→CDE: CM={}건→CDE={}건 (dataSource={})", currentCM.size(), details.size(), dataSource);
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
        log.info("getInsuranceStatus 전체필터 후: {}건", details.size());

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

        // contractMap: CM에서 직접 생성 (별도 batchFetch 불필요)
        Map<String, ContractMaster> contractMap = new HashMap<>();
        for (ContractMaster cm : currentCM) {
            if (cm.getPolicyNumber() != null && !cm.getPolicyNumber().isEmpty()) {
                contractMap.putIfAbsent(cm.getPolicyNumber(), cm);
            }
        }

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
    private List<Dto3_InsuranceStatus> buildInsuranceStatusTree(
            Map<String, List<CommissionDetailEmployee>> empToDetails,
            Map<String, SyClosingEmployeeMaster> closingEmpMap,
            Map<String, SyClosingEmployeeMaster> allClosingMap,
            String storeCode,
            Map<String, ContractMaster> contractMap) {

        List<Dto3_InsuranceStatus> result = new ArrayList<>();

        // 전체 데이터
        List<CommissionDetailEmployee> allDetails = empToDetails.values().stream()
                .flatMap(Collection::stream).collect(Collectors.toList());

        // 1. 사업단 합계 (레벨 1)
        Dto3_InsuranceStatus buTotal = buildInsuranceStatusRow(allDetails, 1, storeCode, contractMap);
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
            Dto3_InsuranceStatus hqTotal = buildInsuranceStatusRow(hqDetails, 2, hqCode, contractMap);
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
                        Dto3_InsuranceStatus empRow = buildInsuranceStatusRow(empDetails, 7, ce.getDirectStoreCode(), contractMap);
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
                Dto3_InsuranceStatus brTotal = buildInsuranceStatusRow(brDetails, 4, brCode, contractMap);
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
                    Dto3_InsuranceStatus ctTotal = buildInsuranceStatusRow(ctDetails, 5, ctCode, contractMap);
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
                        Dto3_InsuranceStatus empRow = buildInsuranceStatusRow(empDetails, 7,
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
                    Dto3_InsuranceStatus empRow = buildInsuranceStatusRow(empDetails, 7, ce.getDirectStoreCode(), contractMap);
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

    private Dto3_InsuranceStatus buildInsuranceStatusRow(List<CommissionDetailEmployee> details, int level, String storeCode,
                                                        Map<String, ContractMaster> contractMap) {
        Dto3_InsuranceStatus dto = new Dto3_InsuranceStatus();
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
        Map<String, Dto3_InsuranceStatus.InsuranceMetrics> isrMap = new LinkedHashMap<>();
        Map<String, List<CommissionDetailEmployee>> byIsr = details.stream()
                .filter(d -> StringUtils.hasText(d.getPartnerCompany()))
                .collect(Collectors.groupingBy(CommissionDetailEmployee::getPartnerCompany));

        for (Map.Entry<String, List<CommissionDetailEmployee>> isrEntry : byIsr.entrySet()) {
            Dto3_InsuranceStatus.InsuranceMetrics metrics = new Dto3_InsuranceStatus.InsuranceMetrics();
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
    public List<Dto4_MonthlyPerformance> getMonthlyPerformance(String storeCode,
                                                              String contractDateFrom, String contractDateTo,
                                                              String insurerCode, String insurerType,
                                                              String productType, String contractStatus,
                                                              String employmentType, String paymentMethod,
                                                              String employeeCode, String dataSource) {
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

        // 현재 조직 사원코드 (루프 밖에서 1회만 조회)
        Set<String> currentOrgCodes = resolveEmployeeCodesCurrentOrg(storeCode);

        List<Dto4_MonthlyPerformance> result = new ArrayList<>();
        for (String month : months) {
            // empCodes = 현재org + 월도별 스냅샷 합집합
            Set<String> empCodes = new HashSet<>(currentOrgCodes != null ? currentOrgCodes : Collections.emptySet());
            Set<String> snapshotCodes = getSnapshotEmpCodes(storeCode, month);
            if (snapshotCodes != null) empCodes.addAll(snapshotCodes);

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

            // ContractMaster에서 직접 조회 (업적총괄/보험사별현황과 동일 데이터소스)
            List<ContractMaster> currentCM = statsQueryRepository.findContractsForPerformance(
                    empCodes, effectiveFrom, effectiveTo,
                    StringUtils.hasText(insurerCode) ? insurerCode : null);

            // CM 레벨 필터
            if (StringUtils.hasText(insurerType)) {
                if ("생보".equals(insurerType)) {
                    currentCM = currentCM.stream().filter(cm -> isLifeInsurance(cm.getInsuranceCompanyCode())).collect(Collectors.toList());
                } else if ("손보".equals(insurerType)) {
                    currentCM = currentCM.stream().filter(cm -> isNonLifeInsurance(cm.getInsuranceCompanyCode())).collect(Collectors.toList());
                }
            }
            if (StringUtils.hasText(contractStatus)) {
                currentCM = currentCM.stream().filter(cm -> contractStatus.equals(cm.getContractStatus())).collect(Collectors.toList());
            }
            if (StringUtils.hasText(paymentMethod)) {
                currentCM = currentCM.stream().filter(cm -> paymentMethod.equals(cm.getPaymentCycle())).collect(Collectors.toList());
            }
            if (StringUtils.hasText(productType)) {
                currentCM = currentCM.stream().filter(cm -> productType.equals(cm.getContractType())).collect(Collectors.toList());
            }
            if (StringUtils.hasText(employeeCode)) {
                currentCM = currentCM.stream().filter(cm ->
                        employeeCode.equals(cm.getCollectionEmployeeCode()) || employeeCode.equals(cm.getRecruitEmployeeCode())
                ).collect(Collectors.toList());
            }

            // contractMap 직접 생성 (월납화 계산용)
            Map<String, ContractMaster> contractMap = new HashMap<>();
            for (ContractMaster cm : currentCM) {
                if (cm.getPolicyNumber() != null && !cm.getPolicyNumber().isEmpty()) {
                    contractMap.putIfAbsent(cm.getPolicyNumber(), cm);
                }
            }

            // CDE로 변환 (기존 집계 로직 재사용, dataSource 분기)
            List<CommissionDetailEmployee> details = convertCMtoCDE(currentCM, empCodes, dataSource);

            Dto4_MonthlyPerformance dto = new Dto4_MonthlyPerformance();
            dto.setPerformanceMonth(month);
            // label: YYYY-MM 형식 (프론트 구분 컬럼용)
            dto.setLabel(month.substring(0, 4) + "-" + month.substring(4, 6));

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
            Map<String, Dto3_InsuranceStatus.InsuranceMetrics> isrMap = new LinkedHashMap<>();
            Map<String, List<CommissionDetailEmployee>> byIsr = details.stream()
                    .filter(d -> StringUtils.hasText(d.getPartnerCompany()))
                    .collect(Collectors.groupingBy(CommissionDetailEmployee::getPartnerCompany));

            for (Map.Entry<String, List<CommissionDetailEmployee>> isrEntry : byIsr.entrySet()) {
                Dto3_InsuranceStatus.InsuranceMetrics metrics = new Dto3_InsuranceStatus.InsuranceMetrics();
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
    /**
     * ContractMaster → CDE 변환 (기존 호환: 본사DATA = 수금사원 우선, 환산=0)
     */
    private List<CommissionDetailEmployee> convertCMtoCDE(List<ContractMaster> cmRecords, Set<String> empCodes) {
        return convertCMtoCDE(cmRecords, empCodes, "bonsa");
    }

    /**
     * ContractMaster → CDE 변환
     * @param dataSource "bonsa"=수금사원 우선+환산0, "saeobdan"=모집사원 우선+환산실제값
     */
    private List<CommissionDetailEmployee> convertCMtoCDE(List<ContractMaster> cmRecords, Set<String> empCodes, String dataSource) {
        boolean bonsa = isBonsa(dataSource);
        List<CommissionDetailEmployee> result = new ArrayList<>();
        for (ContractMaster cm : cmRecords) {
            String collEmp = cm.getCollectionEmployeeCode();
            String recEmp = cm.getRecruitEmployeeCode();
            String primary = bonsa ? collEmp : recEmp;
            String secondary = bonsa ? recEmp : collEmp;

            String empCode = null;
            if (empCodes != null) {
                if (StringUtils.hasText(primary) && empCodes.contains(primary)) {
                    empCode = primary;
                } else if (StringUtils.hasText(secondary) && empCodes.contains(secondary)) {
                    empCode = secondary;
                }
            }
            if (empCode == null) {
                empCode = StringUtils.hasText(primary) ? primary : secondary;
            }
            if (empCode == null || empCode.isEmpty()) continue;

            // 환산보험료: 본사DATA=0, 사업단DATA=실제값
            Long convertedP = bonsa ? 0L : (cm.getTotalConvertedPremium() != null ? cm.getTotalConvertedPremium() : 0L);

            CommissionDetailEmployee cde = CommissionDetailEmployee.builder()
                    .performanceMonth("")
                    .employeeCode(empCode)
                    .headquartersCode("")
                    .branchCode("")
                    .subBranchCode("")
                    .centerCode("")
                    .teamCode("")
                    .commissionName("")
                    .partnerCompany(cm.getInsuranceCompanyCode())
                    .policyNumber(cm.getPolicyNumber())
                    .installment(0)
                    .commissionType("FC")
                    .paymentType("")
                    .commissionAggregationType("")
                    .collectionEmployeeCode(cm.getCollectionEmployeeCode())
                    .productCategory(cm.getContractType())  // 계약구분: 장기/일반/자동차
                    .productInsuranceType(cm.getInsuranceTypeCode())  // 보종코드
                    .paidPremium(cm.getFirstPremium())  // 초회보험료
                    .convertedPremium(convertedP)  // 환산보험료
                    .contractDate(cm.getContractDate())
                    .contractStatus(cm.getContractStatus())
                    .build();
            result.add(cde);
        }
        return result;
    }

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
    public List<Dto5_DeptRanking> getDeptRanking(String storeCode, String contractDateFrom,
                                                String contractDateTo, String insurerCode,
                                                String insurerType, String contractStatus,
                                                String paymentMethod, String productType,
                                                String dataSource) {
        log.debug("getDeptRanking - storeCode: {}, from: {}, to: {}, insurer: {}, insurerType: {}, " +
                        "contractStatus: {}, paymentMethod: {}, productType: {}",
                storeCode, contractDateFrom, contractDateTo, insurerCode, insurerType,
                contractStatus, paymentMethod, productType);

        long t0 = System.currentTimeMillis();
        if (!StringUtils.hasText(contractDateFrom)) return List.of();
        String perfMonth = toPerformanceMonth(contractDateFrom);
        if (perfMonth == null) return List.of();

        String from = contractDateFrom.replace("-", "");
        String to = StringUtils.hasText(contractDateTo) ? contractDateTo.replace("-", "") : from;
        // YYYYMM → YYYYMMDD 변환
        if (from.length() == 6) from = from + "01";
        String toMonth = to.length() == 6 ? to : to.substring(0, 6);
        String toForContracts = calcLastDayOfMonth(toMonth);

        // 사원코드: 현재 org + 마감스냅샷 합집합 (업적총괄/보험사별현황과 동일)
        Set<String> empCodes = resolveEmployeeCodesCurrentOrg(storeCode);
        long t1 = System.currentTimeMillis();
        log.info("[PERF-DeptRank] resolveEmployeeCodesCurrentOrg: {}ms, empCodes={}", t1 - t0,
                empCodes != null ? empCodes.size() : "null");

        List<SyClosingEmployeeMaster> snapshotEmployees = getSnapshotEmployees(storeCode, perfMonth);
        if (snapshotEmployees != null) {
            Set<String> snapshotCodes = new HashSet<>();
            for (SyClosingEmployeeMaster se : snapshotEmployees) {
                snapshotCodes.add(se.getEmployeeCode());
            }
            if (empCodes == null) {
                empCodes = snapshotCodes;
            } else {
                empCodes.addAll(snapshotCodes);
            }
        }
        long t2 = System.currentTimeMillis();
        log.info("[PERF-DeptRank] getSnapshotEmployees: {}ms, total empCodes={}", t2 - t1,
                empCodes != null ? empCodes.size() : "null");

        // ContractMaster 기반 조회 — insurerCode를 SQL로 내려서 DB 단계에서 필터 (성능 최적화)
        List<ContractMaster> currentCM = fetchContractsForRanking(empCodes, from, toForContracts, true,
                StringUtils.hasText(insurerCode) ? insurerCode : null);
        long t3 = System.currentTimeMillis();
        log.info("[PERF-DeptRank] fetchContractsForRanking: {}ms, CM={}건", t3 - t2, currentCM.size());

        // 보험사 유형 필터 (생보/손보) — insurerCode 미지정 시만
        if (StringUtils.hasText(insurerType) && !StringUtils.hasText(insurerCode)) {
            currentCM = currentCM.stream().filter(c -> {
                if ("생보".equals(insurerType)) return isLifeInsurance(c.getInsuranceCompanyCode());
                if ("손보".equals(insurerType)) return isNonLifeInsurance(c.getInsuranceCompanyCode());
                return true;
            }).collect(Collectors.toList());
        }
        // 상품구분 필터
        if (StringUtils.hasText(productType)) {
            currentCM = currentCM.stream()
                    .filter(c -> productType.equals(c.getContractType()))
                    .collect(Collectors.toList());
        }
        List<CommissionDetailEmployee> details = convertCMtoCDE(currentCM, empCodes, dataSource);
        log.info("[PERF-DeptRank] 필터+변환: CM→CDE {}건→{}건 (dataSource={})", currentCM.size(), details.size(), dataSource);

        // contractMap: CM에서 직접 생성 (별도 batchFetch 불필요)
        Map<String, ContractMaster> contractMap = new HashMap<>();
        for (ContractMaster cm : currentCM) {
            if (cm.getPolicyNumber() != null && !cm.getPolicyNumber().isEmpty()) {
                contractMap.putIfAbsent(cm.getPolicyNumber(), cm);
            }
        }

        // 마감스냅샷 조직 매핑
        Set<String> allEmpCodes = details.stream()
                .map(CommissionDetailEmployee::getEmployeeCode)
                .filter(Objects::nonNull)
                .collect(Collectors.toSet());
        Map<String, SyClosingEmployeeMaster> closingEmpMap = buildClosingEmpMap(perfMonth, allEmpCodes);
        long t4 = System.currentTimeMillis();
        log.info("[PERF-DeptRank] buildClosingEmpMap: {}ms", t4 - t3);

        Map<String, Employee> empMap = batchFetchEmployees(allEmpCodes);
        long t5 = System.currentTimeMillis();
        log.info("[PERF-DeptRank] batchFetchEmployees: {}ms", t5 - t4);

        // 사원별 그룹핑
        Map<String, List<CommissionDetailEmployee>> empToDetails = details.stream()
                .filter(d -> StringUtils.hasText(d.getEmployeeCode()))
                .collect(Collectors.groupingBy(CommissionDetailEmployee::getEmployeeCode));

        List<Dto5_DeptRanking> rankings = empToDetails.entrySet().stream()
                .map(entry -> {
                    String empCode = entry.getKey();
                    List<CommissionDetailEmployee> empDetails = entry.getValue();
                    SyClosingEmployeeMaster ce = closingEmpMap.get(empCode);
                    Employee emp = empMap.get(empCode);

                    Dto5_DeptRanking dto = new Dto5_DeptRanking();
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
                .sorted(Comparator.comparing(Dto5_DeptRanking::getTotalCount,
                        Comparator.nullsLast(Comparator.reverseOrder())))
                .collect(Collectors.toList());

        // 순위 부여
        AtomicInteger rankCounter = new AtomicInteger(1);
        rankings.forEach(dto -> dto.setRank(rankCounter.getAndIncrement()));

        log.info("[PERF-DeptRank] 총={}ms, empResolve={}ms, snapshot={}ms, CM={}ms, closingMap={}ms, empMap={}ms, 결과={}행",
                System.currentTimeMillis() - t0, t1 - t0, t2 - t1, t3 - t2, t4 - t3, t5 - t4, rankings.size());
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
            List<Dto0_DailyReport> dtoList = reports.stream()
                    .map(map -> {
                        Dto0_DailyReport dto = new Dto0_DailyReport();
                        dto.setEmployeeName((String) map.getOrDefault("reportDate", null));
                        dto.setTotalCount((Integer) map.getOrDefault("totalContracts", null));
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
            List<Dto3_InsuranceStatus> list = getInsuranceStatus(storeCode, contractDateFrom, contractDateTo, insurerCode,
                    insurerType, contractStatus, paymentMethod, productType, employeeCode, employmentType, dataSource);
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
            List<Dto5_DeptRanking> list = getDeptRanking(storeCode, contractDateFrom, contractDateTo, insurerCode,
                    insurerType, contractStatus, paymentMethod, productType, dataSource);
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
            InsuranceRankingResult full = getInsuranceRankingFull(storeCode, performanceMonth, dataSource);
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
            List<Dto4_MonthlyPerformance> list = getMonthlyPerformance(storeCode, contractDateFrom, contractDateTo, insurerCode,
                    insurerType, productType, contractStatus, employmentType, paymentMethod, employeeCode, dataSource);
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
            List<Dto0_DailyReport> list = getDailyReportByPerson(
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
            List<Dto0_DailyReport> list = getDailyReportByOrg(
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
            List<Dto0_DailyReport.Detail> list = getDailyReportDetail(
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
            List<Dto2_PerformanceOverview> list = getPerformanceSummary(storeCode, contractDateFrom, contractDateTo,
                    insurerCode, insurerType, contractStatus, paymentMethod, productType, employeeCode, employeeName, employmentType, dataSource);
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
