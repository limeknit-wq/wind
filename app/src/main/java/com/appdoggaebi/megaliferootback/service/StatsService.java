package com.appdoggaebi.megaliferootback.service;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionDetailEmployee;
import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionSummaryEmployee;
import com.appdoggaebi.megaliferootback.commission.repository.CommissionDetailEmployeeRepository;
import com.appdoggaebi.megaliferootback.commission.repository.CommissionSummaryEmployeeRepository;
import com.appdoggaebi.megaliferootback.common.service.OrgFilterService;
import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMaster;
import com.appdoggaebi.megaliferootback.contract.repository.ContractMasterRepository;
import com.appdoggaebi.megaliferootback.domain.dto.*;
import com.appdoggaebi.megaliferootback.domain.response.*;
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
import java.util.function.Function;
import java.util.stream.Collectors;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class StatsService {

    private final ContractMasterRepository contractMasterRepository;
    private final EmployeeRepository employeeRepository;
    private final CommissionSummaryEmployeeRepository commissionSummaryEmployeeRepository;
    private final CommissionDetailEmployeeRepository commissionDetailEmployeeRepository;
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
        log.debug("마감 스냅샷 사원 {} 명 (월도={}, 점포수={})", result.size(), performanceMonth, descendants.size());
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
     * CommissionDetailEmployee 청크 쿼리 (2000건씩)
     */
    private List<CommissionDetailEmployee> fetchCommissionDetails(
            String performanceMonth, Set<String> employeeCodes, String partnerCompany) {
        if (employeeCodes == null) {
            // 필터 없음 → 전체 조회
            if (StringUtils.hasText(partnerCompany)) {
                return commissionDetailEmployeeRepository.findByPerformanceMonthAndPartnerCompany(performanceMonth, partnerCompany);
            }
            return commissionDetailEmployeeRepository.findByPerformanceMonth(performanceMonth);
        }
        if (employeeCodes.isEmpty()) return Collections.emptyList();

        List<String> codeList = new ArrayList<>(employeeCodes);
        List<CommissionDetailEmployee> result = new ArrayList<>();
        for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
            List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
            List<CommissionDetailEmployee> batch;
            if (StringUtils.hasText(partnerCompany)) {
                batch = commissionDetailEmployeeRepository.findByPerformanceMonthAndEmployeeCodeInAndPartnerCompany(
                        performanceMonth, chunk, partnerCompany);
            } else {
                batch = commissionDetailEmployeeRepository.findByPerformanceMonthAndEmployeeCodeIn(
                        performanceMonth, chunk);
            }
            result.addAll(batch);
        }
        return result;
    }

    /**
     * SyClosingEmployeeMaster → 사원코드별 조직계층 매핑
     */
    private Map<String, SyClosingEmployeeMaster> buildClosingEmpMap(String performanceMonth, Set<String> employeeCodes) {
        if (employeeCodes == null || employeeCodes.isEmpty()) return Collections.emptyMap();
        List<String> codeList = new ArrayList<>(employeeCodes);
        Map<String, SyClosingEmployeeMaster> result = new HashMap<>();
        for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
            List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
            List<SyClosingEmployeeMaster> batch =
                    syClosingEmployeeMasterRepository.findByPerformanceMonthAndEmployeeCodeIn(performanceMonth, chunk);
            for (SyClosingEmployeeMaster e : batch) {
                result.putIfAbsent(e.getEmployeeCode(), e);
            }
        }
        return result;
    }

    /** 대량 사원 배치 조회 */
    private Map<String, Employee> batchFetchEmployees(Set<String> empCodes) {
        Map<String, Employee> result = new HashMap<>();
        if (empCodes == null || empCodes.isEmpty()) return result;
        List<String> codeList = new ArrayList<>(empCodes);
        for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
            List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
            List<Employee> employees = employeeRepository.findByEmployeeCodeIn(chunk);
            for (Employee e : employees) {
                result.putIfAbsent(e.getEmployeeCode(), e);
            }
        }
        return result;
    }

    /** 대량 계약마스터 배치 조회 */
    private Map<String, ContractMaster> batchFetchContracts(Set<String> policyNos) {
        Map<String, ContractMaster> result = new HashMap<>();
        if (policyNos == null || policyNos.isEmpty()) return result;
        List<String> pnList = new ArrayList<>(policyNos);
        for (int i = 0; i < pnList.size(); i += CHUNK_SIZE) {
            List<String> chunk = pnList.subList(i, Math.min(i + CHUNK_SIZE, pnList.size()));
            List<ContractMaster> contracts = contractMasterRepository.findByPolicyNumberIn(chunk);
            for (ContractMaster cm : contracts) {
                result.putIfAbsent(cm.getPolicyNumber(), cm);
            }
        }
        return result;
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
        log.info("CommissionDetailEmployee for {} (storeCode={}): {}건", performanceMonth, storeCode, details.size());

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

        // 5. 사원코드별 그룹핑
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
                long monthlyP = d.getSettlementMonthPremium() != null ? d.getSettlementMonthPremium() : 0L;
                long converted = d.getConvertedPremium() != null ? d.getConvertedPremium() : 0L;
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
        log.debug("getDailyReportByOrg - storeCode: {}, from: {}, to: {}, orgLevel: {}",
                storeCode, contractDateFrom, contractDateTo, orgLevel);

        List<DtoDailyReportByPerson> personData = getDailyReportByPerson(
                storeCode, contractDateFrom, contractDateTo, paymentMethod, orgLevel,
                contractType, insurerType, insurerCode, employeeName, includeSubOrg);

        Function<DtoDailyReportByPerson, String> groupKeyFn;
        if ("본부".equals(orgLevel)) {
            groupKeyFn = p -> p.getHeadquarters() != null ? p.getHeadquarters() : "";
        } else if ("지점".equals(orgLevel)) {
            groupKeyFn = p -> p.getBranch() != null ? p.getBranch() : "";
        } else if ("센터".equals(orgLevel)) {
            groupKeyFn = p -> p.getCenter() != null ? p.getCenter() : "";
        } else if ("팀".equals(orgLevel)) {
            groupKeyFn = p -> p.getTeam() != null ? p.getTeam() : "";
        } else {
            groupKeyFn = p -> p.getBusinessUnit() != null ? p.getBusinessUnit() : "";
        }

        Map<String, List<DtoDailyReportByPerson>> grouped = personData.stream()
                .collect(Collectors.groupingBy(groupKeyFn));

        List<DtoDailyReportByOrg> orgList = grouped.entrySet().stream()
                .map(entry -> {
                    DtoDailyReportByOrg dto = new DtoDailyReportByOrg();
                    List<DtoDailyReportByPerson> members = entry.getValue();
                    DtoDailyReportByPerson first = members.get(0);

                    dto.setBusinessUnit(first.getBusinessUnit());
                    dto.setHeadquarters(first.getHeadquarters());
                    dto.setBranch(first.getBranch());
                    dto.setCenter(first.getCenter());
                    dto.setTeam(first.getTeam());
                    dto.setHeadCount(members.size());

                    aggregateOrgDto(dto, members);
                    return dto;
                })
                .sorted(Comparator.comparing(DtoDailyReportByOrg::getBusinessUnit,
                        Comparator.nullsLast(Comparator.naturalOrder())))
                .collect(Collectors.toList());

        // <회사전체> 합계 행
        if (!orgList.isEmpty()) {
            DtoDailyReportByOrg totalRow = new DtoDailyReportByOrg();
            totalRow.setBusinessUnit("<회사전체>");
            totalRow.setHeadCount(personData.size());
            aggregateOrgDto(totalRow, personData);
            orgList.add(0, totalRow);
        }

        return orgList;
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
    public List<DtoInsuranceRanking> getInsuranceRanking(String storeCode, String performanceMonth) {
        log.debug("getInsuranceRanking - storeCode: {}, performanceMonth: {}", storeCode, performanceMonth);

        if (!StringUtils.hasText(performanceMonth)) return List.of();

        Set<String> empCodes = resolveEmployeeCodes(storeCode, performanceMonth);

        // 당월 데이터
        List<CommissionDetailEmployee> details = fetchCommissionDetails(performanceMonth, empCodes, null);
        Map<String, List<CommissionDetailEmployee>> byIsr = details.stream()
                .filter(d -> StringUtils.hasText(d.getPartnerCompany()))
                .collect(Collectors.groupingBy(CommissionDetailEmployee::getPartnerCompany));

        // 전월 데이터
        String prevMonth = calcPrevMonth(performanceMonth);
        List<CommissionDetailEmployee> prevDetails = fetchCommissionDetails(prevMonth, empCodes, null);
        Map<String, List<CommissionDetailEmployee>> prevByIsr = prevDetails.stream()
                .filter(d -> StringUtils.hasText(d.getPartnerCompany()))
                .collect(Collectors.groupingBy(CommissionDetailEmployee::getPartnerCompany));

        // 당월 전체 월납화 합계 (점유율 계산용)
        long totalMonthlyAll = details.stream()
                .mapToLong(d -> d.getSettlementMonthPremium() != null ? d.getSettlementMonthPremium() : 0L)
                .sum();

        // ISR별 집계
        List<DtoInsuranceRanking> rankings = byIsr.entrySet().stream()
                .map(entry -> {
                    String isr = entry.getKey();
                    List<CommissionDetailEmployee> isrDetails = entry.getValue();
                    List<CommissionDetailEmployee> isrPrev = prevByIsr.getOrDefault(isr, Collections.emptyList());

                    DtoInsuranceRanking dto = new DtoInsuranceRanking();
                    dto.setInsuranceCompanyCode(isr);
                    dto.setInsuranceCompanyName(INSURANCE_COMPANY_NAME_MAP.getOrDefault(isr, isr));

                    // 당월
                    int count = countDistinctPolicies(isrDetails);
                    long monthlyP = isrDetails.stream().mapToLong(d -> d.getSettlementMonthPremium() != null ? d.getSettlementMonthPremium() : 0L).sum();
                    long firstP = isrDetails.stream().mapToLong(d -> d.getPaidPremium() != null ? d.getPaidPremium() : 0L).sum();

                    dto.setContractCount(count);
                    dto.setMonthlyPremium(monthlyP);
                    dto.setFirstPremium(firstP);
                    dto.setTotalPremium(monthlyP);
                    dto.setShareRate(totalMonthlyAll > 0 ? (double) monthlyP / totalMonthlyAll * 100.0 : 0.0);

                    // 전월
                    int prevCount = countDistinctPolicies(isrPrev);
                    long prevMonthlyP = isrPrev.stream().mapToLong(d -> d.getSettlementMonthPremium() != null ? d.getSettlementMonthPremium() : 0L).sum();
                    long prevFirstP = isrPrev.stream().mapToLong(d -> d.getPaidPremium() != null ? d.getPaidPremium() : 0L).sum();

                    dto.setPrevContractCount(prevCount);
                    dto.setPrevMonthlyPremium(prevMonthlyP);
                    dto.setPrevFirstPremium(prevFirstP);

                    dto.setCountChange(count - prevCount);
                    dto.setMonthlyPremiumChange(monthlyP - prevMonthlyP);
                    dto.setFirstPremiumChange(firstP - prevFirstP);

                    return dto;
                })
                .sorted(Comparator.comparing(DtoInsuranceRanking::getMonthlyPremium, Comparator.reverseOrder()))
                .collect(Collectors.toList());

        // 순위 부여
        AtomicInteger rankCounter = new AtomicInteger(1);
        rankings.forEach(dto -> dto.setRank(rankCounter.getAndIncrement()));

        return rankings;
    }

    private String calcPrevMonth(String performanceMonth) {
        if (performanceMonth == null || performanceMonth.length() < 6) return null;
        int year = Integer.parseInt(performanceMonth.substring(0, 4));
        int month = Integer.parseInt(performanceMonth.substring(4, 6));
        month--;
        if (month < 1) { month = 12; year--; }
        return String.format("%04d%02d", year, month);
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
     * 업적총괄 - CommissionDetailEmployee 기반, 사업단별 집계
     */
    public List<DtoPerformanceOverview> getPerformanceSummary(String storeCode, String performanceMonth) {
        log.debug("getPerformanceSummary - storeCode: {}, performanceMonth: {}", storeCode, performanceMonth);

        if (!StringUtils.hasText(performanceMonth)) return List.of();

        Set<String> empCodes = resolveEmployeeCodes(storeCode, performanceMonth);
        List<CommissionDetailEmployee> details = fetchCommissionDetails(performanceMonth, empCodes, null);

        // 마감스냅샷 조직 매핑
        Set<String> allEmpCodes = details.stream()
                .map(CommissionDetailEmployee::getEmployeeCode)
                .filter(Objects::nonNull)
                .collect(Collectors.toSet());
        Map<String, SyClosingEmployeeMaster> closingEmpMap = buildClosingEmpMap(performanceMonth, allEmpCodes);

        // 사업단별 사원 그룹핑
        Map<String, Set<String>> buToEmpCodes = new LinkedHashMap<>();
        for (String ec : allEmpCodes) {
            SyClosingEmployeeMaster ce = closingEmpMap.get(ec);
            String bu = ce != null && ce.getBusinessUnitName() != null ? ce.getBusinessUnitName() : "(미분류)";
            buToEmpCodes.computeIfAbsent(bu, k -> new HashSet<>()).add(ec);
        }

        // 전체 재적 사원수 (마감스냅샷 기준, 퇴직 제외)
        Map<String, Set<String>> buToAllEmpCodes = new LinkedHashMap<>();
        for (SyClosingEmployeeMaster ce : closingEmpMap.values()) {
            if ("Y".equals(ce.getResignedYn()) || "T".equals(ce.getResignedYn())) continue;
            String bu = ce.getBusinessUnitName() != null ? ce.getBusinessUnitName() : "(미분류)";
            buToAllEmpCodes.computeIfAbsent(bu, k -> new HashSet<>()).add(ce.getEmployeeCode());
        }

        // 사원코드별 수수료상세 그룹핑
        Map<String, List<CommissionDetailEmployee>> empToDetails = details.stream()
                .filter(d -> StringUtils.hasText(d.getEmployeeCode()))
                .collect(Collectors.groupingBy(CommissionDetailEmployee::getEmployeeCode));

        List<DtoPerformanceOverview> result = new ArrayList<>();

        for (Map.Entry<String, Set<String>> buEntry : buToEmpCodes.entrySet()) {
            String bu = buEntry.getKey();
            Set<String> buEmpCodes = buEntry.getValue();

            DtoPerformanceOverview dto = new DtoPerformanceOverview();
            dto.setBusinessUnit(bu);

            // 재적/가동
            Set<String> allBuEmps = buToAllEmpCodes.getOrDefault(bu, Collections.emptySet());
            int headTotal = allBuEmps.size();
            int headActive = (int) buEmpCodes.stream()
                    .filter(ec -> empToDetails.containsKey(ec) && !empToDetails.get(ec).isEmpty())
                    .count();
            dto.setHeadCountTotal(headTotal);
            dto.setHeadCountActive(headActive);
            dto.setActiveRate(headTotal > 0 ? (double) headActive / headTotal * 100.0 : 0.0);

            // 해당 사업단 사원의 수수료상세 집계
            List<CommissionDetailEmployee> buDetails = buEmpCodes.stream()
                    .flatMap(ec -> empToDetails.getOrDefault(ec, Collections.emptyList()).stream())
                    .collect(Collectors.toList());

            aggregatePerformanceOverview(dto, buDetails);
            result.add(dto);
        }

        return result.stream()
                .sorted(Comparator.comparing(DtoPerformanceOverview::getBusinessUnit,
                        Comparator.nullsLast(Comparator.naturalOrder())))
                .collect(Collectors.toList());
    }

    private void aggregatePerformanceOverview(DtoPerformanceOverview dto, List<CommissionDetailEmployee> details) {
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
            long monthlyP = d.getSettlementMonthPremium() != null ? d.getSettlementMonthPremium() : 0L;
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

    // ========== Screen 4: 보험사별현황 ==========

    /**
     * 보험사별 현황 - CommissionDetailEmployee 기반, 사원×ISR 피벗
     */
    public List<DtoInsuranceStatus> getInsuranceStatus(String storeCode,
                                                        String contractDateFrom, String contractDateTo) {
        log.debug("getInsuranceStatus - storeCode: {}, from: {}, to: {}", storeCode, contractDateFrom, contractDateTo);

        String perfMonth = toPerformanceMonth(contractDateFrom);
        if (perfMonth == null) return List.of();

        Set<String> empCodes = resolveEmployeeCodes(storeCode, perfMonth);
        List<CommissionDetailEmployee> details = fetchCommissionDetails(perfMonth, empCodes, null);

        // 마감스냅샷 조직 매핑
        Set<String> allEmpCodes = details.stream()
                .map(CommissionDetailEmployee::getEmployeeCode)
                .filter(Objects::nonNull)
                .collect(Collectors.toSet());
        Map<String, SyClosingEmployeeMaster> closingEmpMap = buildClosingEmpMap(perfMonth, allEmpCodes);
        Map<String, Employee> empMap = batchFetchEmployees(allEmpCodes);

        // 사업단별 그룹핑 → ISR별 집계
        Map<String, List<CommissionDetailEmployee>> buToDetails = new LinkedHashMap<>();
        for (CommissionDetailEmployee d : details) {
            SyClosingEmployeeMaster ce = closingEmpMap.get(d.getEmployeeCode());
            String bu = ce != null && ce.getBusinessUnitName() != null ? ce.getBusinessUnitName() : "(미분류)";
            buToDetails.computeIfAbsent(bu, k -> new ArrayList<>()).add(d);
        }

        List<DtoInsuranceStatus> result = new ArrayList<>();
        for (Map.Entry<String, List<CommissionDetailEmployee>> entry : buToDetails.entrySet()) {
            DtoInsuranceStatus dto = new DtoInsuranceStatus();
            dto.setBusinessUnit(entry.getKey());

            List<CommissionDetailEmployee> buDetails = entry.getValue();
            int totalCount = countDistinctPolicies(buDetails);
            long totalMonthlyP = buDetails.stream().mapToLong(d -> d.getSettlementMonthPremium() != null ? d.getSettlementMonthPremium() : 0L).sum();
            long totalFirstP = buDetails.stream().mapToLong(d -> d.getPaidPremium() != null ? d.getPaidPremium() : 0L).sum();
            long totalConverted = buDetails.stream().mapToLong(d -> d.getConvertedPremium() != null ? d.getConvertedPremium() : 0L).sum();

            dto.setTotalCount(totalCount);
            dto.setTotalMonthlyPremium(totalMonthlyP);
            dto.setTotalFirstPremium(totalFirstP);
            dto.setTotalConverted(totalConverted);

            // ISR별 집계
            Map<String, DtoInsuranceStatus.InsuranceMetrics> isrMap = new LinkedHashMap<>();
            Map<String, List<CommissionDetailEmployee>> byIsr = buDetails.stream()
                    .filter(d -> StringUtils.hasText(d.getPartnerCompany()))
                    .collect(Collectors.groupingBy(CommissionDetailEmployee::getPartnerCompany));

            for (Map.Entry<String, List<CommissionDetailEmployee>> isrEntry : byIsr.entrySet()) {
                DtoInsuranceStatus.InsuranceMetrics metrics = new DtoInsuranceStatus.InsuranceMetrics();
                List<CommissionDetailEmployee> isrDetails = isrEntry.getValue();
                metrics.setCount(countDistinctPolicies(isrDetails));
                metrics.setMonthlyPremium(isrDetails.stream().mapToLong(d -> d.getSettlementMonthPremium() != null ? d.getSettlementMonthPremium() : 0L).sum());
                metrics.setFirstPremium(isrDetails.stream().mapToLong(d -> d.getPaidPremium() != null ? d.getPaidPremium() : 0L).sum());
                metrics.setConverted(isrDetails.stream().mapToLong(d -> d.getConvertedPremium() != null ? d.getConvertedPremium() : 0L).sum());
                isrMap.put(isrEntry.getKey(), metrics);
            }
            dto.setInsuranceData(isrMap);

            result.add(dto);
        }

        return result.stream()
                .sorted(Comparator.comparing(DtoInsuranceStatus::getBusinessUnit,
                        Comparator.nullsLast(Comparator.naturalOrder())))
                .collect(Collectors.toList());
    }

    // ========== Screen 5: 월별업적현황 ==========

    /**
     * 월별 실적 - CommissionDetailEmployee 기반, 월별×ISR 피벗
     */
    public List<DtoMonthlyPerformance> getMonthlyPerformance(String storeCode,
                                                              String performanceMonthFrom,
                                                              String performanceMonthTo) {
        log.debug("getMonthlyPerformance - storeCode: {}, from: {}, to: {}", storeCode, performanceMonthFrom, performanceMonthTo);

        if (!StringUtils.hasText(performanceMonthFrom)) return List.of();
        String monthFrom = performanceMonthFrom.replace("-", "");
        String monthTo = StringUtils.hasText(performanceMonthTo) ? performanceMonthTo.replace("-", "") : monthFrom;
        if (monthFrom.length() > 6) monthFrom = monthFrom.substring(0, 6);
        if (monthTo.length() > 6) monthTo = monthTo.substring(0, 6);

        // 월도 범위 생성
        List<String> months = generateMonthRange(monthFrom, monthTo);

        List<DtoMonthlyPerformance> result = new ArrayList<>();
        for (String month : months) {
            Set<String> empCodes = resolveEmployeeCodes(storeCode, month);
            List<CommissionDetailEmployee> details = fetchCommissionDetails(month, empCodes, null);

            DtoMonthlyPerformance dto = new DtoMonthlyPerformance();
            dto.setPerformanceMonth(month);

            int count = countDistinctPolicies(details);
            long totalP = details.stream().mapToLong(d -> d.getPaidPremium() != null ? d.getPaidPremium() : 0L).sum();
            long monthlyP = details.stream().mapToLong(d -> d.getSettlementMonthPremium() != null ? d.getSettlementMonthPremium() : 0L).sum();
            long firstP = details.stream().mapToLong(d -> d.getPaidPremium() != null ? d.getPaidPremium() : 0L).sum();
            long conversionP = details.stream().mapToLong(d -> d.getConvertedPremium() != null ? d.getConvertedPremium() : 0L).sum();

            dto.setContractCount(count);
            dto.setTotalPremium(totalP);
            dto.setMonthlyPremium(monthlyP);
            dto.setFirstPremium(firstP);
            dto.setConversionPremium(conversionP);

            // ISR별 집계
            Map<String, DtoInsuranceStatus.InsuranceMetrics> isrMap = new LinkedHashMap<>();
            Map<String, List<CommissionDetailEmployee>> byIsr = details.stream()
                    .filter(d -> StringUtils.hasText(d.getPartnerCompany()))
                    .collect(Collectors.groupingBy(CommissionDetailEmployee::getPartnerCompany));

            for (Map.Entry<String, List<CommissionDetailEmployee>> isrEntry : byIsr.entrySet()) {
                DtoInsuranceStatus.InsuranceMetrics metrics = new DtoInsuranceStatus.InsuranceMetrics();
                List<CommissionDetailEmployee> isrDetails = isrEntry.getValue();
                metrics.setCount(countDistinctPolicies(isrDetails));
                metrics.setMonthlyPremium(isrDetails.stream().mapToLong(d -> d.getSettlementMonthPremium() != null ? d.getSettlementMonthPremium() : 0L).sum());
                metrics.setFirstPremium(isrDetails.stream().mapToLong(d -> d.getPaidPremium() != null ? d.getPaidPremium() : 0L).sum());
                metrics.setConverted(isrDetails.stream().mapToLong(d -> d.getConvertedPremium() != null ? d.getConvertedPremium() : 0L).sum());
                isrMap.put(isrEntry.getKey(), metrics);
            }
            dto.setInsuranceData(isrMap);

            result.add(dto);
        }

        return result;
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
     * 부서별 순위 - CommissionDetailEmployee 기반, 사원별 집계 후 순위
     */
    public List<DtoDeptRanking> getDeptRanking(String storeCode, String performanceMonth,
                                                String orgLevel, String insurerCode) {
        log.debug("getDeptRanking - storeCode: {}, performanceMonth: {}, orgLevel: {}", storeCode, performanceMonth, orgLevel);

        if (!StringUtils.hasText(performanceMonth)) return List.of();

        Set<String> empCodes = resolveEmployeeCodes(storeCode, performanceMonth);
        List<CommissionDetailEmployee> details = fetchCommissionDetails(performanceMonth, empCodes,
                StringUtils.hasText(insurerCode) ? insurerCode : null);

        // 마감스냅샷 조직 매핑
        Set<String> allEmpCodes = details.stream()
                .map(CommissionDetailEmployee::getEmployeeCode)
                .filter(Objects::nonNull)
                .collect(Collectors.toSet());
        Map<String, SyClosingEmployeeMaster> closingEmpMap = buildClosingEmpMap(performanceMonth, allEmpCodes);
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
                        dto.setBusinessUnit(ce.getBusinessUnitName());
                        dto.setHeadquarters(ce.getHeadquartersName());
                        dto.setBranch(ce.getSubBranchName());
                        dto.setCenter(ce.getName());
                        dto.setEmployeeName(ce.getEmployeeName());
                    } else if (emp != null) {
                        dto.setEmployeeName(emp.getEmployeeName());
                    }

                    // 생보/손보/자동차/일반 분류 집계
                    long lifeMonthlyP = 0, lifeFirstP = 0, lifeMonthlyIns = 0, lifeConverted = 0;
                    long nlMonthlyP = 0, nlFirstP = 0, nlMonthlyIns = 0, nlConverted = 0;
                    long autoMonthlyP = 0, autoFirstP = 0;
                    long genMonthlyP = 0, genFirstP = 0;
                    Set<String> lifePolicies = new HashSet<>(), nlPolicies = new HashSet<>();
                    Set<String> autoPolicies = new HashSet<>(), genPolicies = new HashSet<>();

                    for (CommissionDetailEmployee d : empDetails) {
                        String pc = d.getPartnerCompany();
                        String prodCat = d.getProductCategory();
                        long monthlyP = d.getSettlementMonthPremium() != null ? d.getSettlementMonthPremium() : 0L;
                        long paidP = d.getPaidPremium() != null ? d.getPaidPremium() : 0L;
                        long convertedP = d.getConvertedPremium() != null ? d.getConvertedPremium() : 0L;
                        String policyKey = (pc != null ? pc : "") + "|" + (d.getPolicyNumber() != null ? d.getPolicyNumber() : "");

                        boolean isAuto = prodCat != null && prodCat.contains("자동차");
                        boolean isGen = prodCat != null && prodCat.contains("일반");

                        if (isAuto) {
                            autoMonthlyP += monthlyP; autoFirstP += paidP; autoPolicies.add(policyKey);
                        } else if (isGen) {
                            genMonthlyP += monthlyP; genFirstP += paidP; genPolicies.add(policyKey);
                        } else if (isLifeInsurance(pc)) {
                            lifeMonthlyP += monthlyP; lifeFirstP += paidP; lifeMonthlyIns += convertedP;
                            lifeConverted += convertedP; lifePolicies.add(policyKey);
                        } else if (isNonLifeInsurance(pc)) {
                            nlMonthlyP += monthlyP; nlFirstP += paidP; nlMonthlyIns += convertedP;
                            nlConverted += convertedP; nlPolicies.add(policyKey);
                        }
                    }

                    dto.setLifeCount(lifePolicies.size());
                    dto.setLifeMonthlyPremium(lifeMonthlyP);
                    dto.setLifeFirstPremium(lifeFirstP);
                    dto.setLifeMonthlyInsurance(lifeMonthlyIns);
                    dto.setLifeConverted(lifeConverted);

                    dto.setNonLifeCount(nlPolicies.size());
                    dto.setNonLifeMonthlyPremium(nlMonthlyP);
                    dto.setNonLifeFirstPremium(nlFirstP);
                    dto.setNonLifeMonthlyInsurance(nlMonthlyIns);
                    dto.setNonLifeConverted(nlConverted);

                    dto.setAutoCount(autoPolicies.size());
                    dto.setAutoMonthlyPremium(autoMonthlyP);
                    dto.setAutoFirstPremium(autoFirstP);

                    dto.setGeneralCount(genPolicies.size());
                    dto.setGeneralMonthlyPremium(genMonthlyP);
                    dto.setGeneralFirstPremium(genFirstP);

                    dto.setTotalPremium(lifeMonthlyP + nlMonthlyP);
                    dto.setTotalConverted(lifeConverted + nlConverted);

                    return dto;
                })
                .sorted(Comparator.comparing(DtoDeptRanking::getTotalPremium,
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
                                                                  String contractDateFrom, String contractDateTo) {
        ResponseInsuranceStatusPage response = new ResponseInsuranceStatusPage();
        try {
            List<DtoInsuranceStatus> list = getInsuranceStatus(storeCode, contractDateFrom, contractDateTo);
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

    public ResponseDeptRankingPage getDeptRankingResponse(String storeCode, String performanceMonth,
                                                          String orgLevel, String insurerCode) {
        ResponseDeptRankingPage response = new ResponseDeptRankingPage();
        try {
            List<DtoDeptRanking> list = getDeptRanking(storeCode, performanceMonth, orgLevel, insurerCode);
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

    public ResponseInsuranceRankingPage getInsuranceRankingResponse(String storeCode, String performanceMonth) {
        ResponseInsuranceRankingPage response = new ResponseInsuranceRankingPage();
        try {
            List<DtoInsuranceRanking> list = getInsuranceRanking(storeCode, performanceMonth);
            response.setResult(true);
            response.setMessage("보험사별 순위 조회 성공");
            response.setContent(list);
            response.setTotalElements(list.size());
            response.setTotalPages(1);
            response.setSize(list.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("보험사별 순위 조회 실패", e);
            response.setResult(false);
            response.setMessage("보험사별 순위 조회 실패: " + e.getMessage());
            response.setContent(List.of());
        }
        return response;
    }

    public ResponseMonthlyPerformancePage getMonthlyPerformanceResponse(String storeCode,
                                                                       String performanceMonthFrom,
                                                                       String performanceMonthTo) {
        ResponseMonthlyPerformancePage response = new ResponseMonthlyPerformancePage();
        try {
            List<DtoMonthlyPerformance> list = getMonthlyPerformance(storeCode, performanceMonthFrom, performanceMonthTo);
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
                                                                          String includeSubOrg) {
        ResponseDailyReportByPersonPage response = new ResponseDailyReportByPersonPage();
        try {
            List<DtoDailyReportByPerson> list = getDailyReportByPerson(
                    storeCode, contractDateFrom, contractDateTo, paymentMethod, orgLevel,
                    contractType, insurerType, insurerCode, employeeName, includeSubOrg);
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
                                                                     String includeSubOrg) {
        ResponseDailyReportByOrgPage response = new ResponseDailyReportByOrgPage();
        try {
            List<DtoDailyReportByOrg> list = getDailyReportByOrg(
                    storeCode, contractDateFrom, contractDateTo, paymentMethod, orgLevel,
                    contractType, insurerType, insurerCode, employeeName, includeSubOrg);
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

    public ResponsePerformanceOverviewPage getPerformanceSummaryResponse(String storeCode, String performanceMonth) {
        ResponsePerformanceOverviewPage response = new ResponsePerformanceOverviewPage();
        try {
            List<DtoPerformanceOverview> list = getPerformanceSummary(storeCode, performanceMonth);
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
