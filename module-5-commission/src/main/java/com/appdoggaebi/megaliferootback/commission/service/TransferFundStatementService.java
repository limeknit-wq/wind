package com.appdoggaebi.megaliferootback.commission.service;

import com.appdoggaebi.megaliferootback.commission.domain.dto.DtoCommissionPaymentBranchDetail;
import com.appdoggaebi.megaliferootback.commission.domain.dto.DtoCommissionSummaryEmployee;
import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionPaymentBranchDetail;
import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionSummaryEmployee;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponseCommissionPaymentBranchDetailPage;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponseCommissionSummaryEmployeePage;
import com.appdoggaebi.megaliferootback.commission.repository.CommissionPaymentBranchDetailRepository;
import com.appdoggaebi.megaliferootback.commission.repository.CommissionSummaryEmployeeRepository;
import com.appdoggaebi.megaliferootback.hr.domain.entity.Employee;
import com.appdoggaebi.megaliferootback.hr.repository.EmployeeRepository;
import com.appdoggaebi.megaliferootback.common.service.OrgFilterService;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingStoreMaster;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingEmployeeMaster;
import com.appdoggaebi.megaliferootback.system.repository.SyClosingStoreMasterRepository;
import com.appdoggaebi.megaliferootback.system.repository.SyClosingEmployeeMasterRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.*;
import java.util.function.Function;
import java.util.stream.Collectors;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class TransferFundStatementService {

    private final CommissionSummaryEmployeeRepository summaryRepository;
    private final CommissionPaymentBranchDetailRepository branchDetailRepository;
    private final EmployeeRepository employeeRepository;
    private final OrgFilterService orgFilterService;
    private final SyClosingStoreMasterRepository syClosingStoreMasterRepository;
    private final SyClosingEmployeeMasterRepository syClosingEmployeeMasterRepository;

    /**
     * 배치명세 조회 (수수료지급_지사상세)
     * Employee 조인으로 조직/급별 필터 적용
     */
    public ResponseCommissionPaymentBranchDetailPage findBatchDetail(
            String performanceMonth,
            String headquartersCode,
            String branchCode,
            String subBranchCode,
            String teamCode,
            Integer commissionGrade,
            String excludePayment,
            String displayType) {

        ResponseCommissionPaymentBranchDetailPage response = new ResponseCommissionPaymentBranchDetailPage();
        try {
            List<CommissionPaymentBranchDetail> details = branchDetailRepository.findByPerformanceMonth(performanceMonth);

            // Employee 조인으로 조직/급별 필터링
            Set<String> filteredEmployeeCodes = getFilteredEmployeeCodes(
                    headquartersCode, branchCode, subBranchCode, teamCode, commissionGrade);

            List<CommissionPaymentBranchDetail> filtered = details;
            if (filteredEmployeeCodes != null) {
                filtered = details.stream()
                        .filter(d -> filteredEmployeeCodes.contains(d.getEmployeeCode()))
                        .collect(Collectors.toList());
            }

            // 지급제외: 실지급액이 0인 항목 제외
            if ("Y".equals(excludePayment)) {
                filtered = filtered.stream()
                        .filter(d -> d.getActualPayment() != null && d.getActualPayment() != 0)
                        .collect(Collectors.toList());
            }

            List<DtoCommissionPaymentBranchDetail> dtos;
            if ("sum".equals(displayType)) {
                // 합산 모드: 전체 합산하여 단일 행 반환
                dtos = List.of(aggregateBranchDetails(filtered, performanceMonth));
            } else {
                dtos = filtered.stream().map(DtoCommissionPaymentBranchDetail::new).toList();
            }

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos);
            response.setTotalElements(dtos.size());
            response.setTotalPages(1);
            response.setSize(dtos.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("배치명세 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /**
     * 월별 정산 명세서 조회 (수수료집계_사원)
     * Employee 조인으로 급별 필터 적용
     */
    public ResponseCommissionSummaryEmployeePage findMonthlySettlement(
            String performanceMonth,
            String storeCode,
            String headquartersCode,
            String branchCode,
            String subBranchCode,
            String centerCode,
            String teamCode,
            Integer commissionGrade,
            String excludePayment,
            String displayType) {

        ResponseCommissionSummaryEmployeePage response = new ResponseCommissionSummaryEmployeePage();
        try {
            // 조직필터: 마감 스냅샷(SY_마감_사원마스터) 기반 사원코드 + headquartersCode 합집합
            List<CommissionSummaryEmployee> summaries;
            if (storeCode != null && !storeCode.isBlank()) {
                // 1) 마감 스냅샷 기반 사원코드
                Set<String> snapshotCodes = getSnapshotEmpCodes(storeCode, performanceMonth);
                // 2) BFS 하위 점포코드 (headquartersCode IN 필터용)
                Set<String> descendantCodes = orgFilterService.findDescendantStoreCodes(storeCode);

                List<CommissionSummaryEmployee> all = summaryRepository.findByPerformanceMonth(performanceMonth);
                summaries = all.stream()
                        .filter(s -> {
                            // headquartersCode가 하위점포에 포함되거나, 사원코드가 마감스냅샷에 포함
                            boolean hqMatch = descendantCodes.contains(s.getHeadquartersCode());
                            boolean empMatch = snapshotCodes != null && snapshotCodes.contains(s.getEmployeeCode());
                            return hqMatch || empMatch;
                        })
                        .collect(Collectors.toList());
                log.info("[PERF-TRANSFER] 조직필터: hq하위점포={}개, 스냅샷사원={}명, 결과={}건",
                        descendantCodes.size(),
                        snapshotCodes != null ? snapshotCodes.size() : 0,
                        summaries.size());
            } else {
                summaries = findSummaryByOrgHierarchy(
                        performanceMonth, headquartersCode, branchCode, subBranchCode, centerCode, teamCode);
            }

            // 급별 필터 (Employee 조인)
            if (commissionGrade != null) {
                Set<String> gradedCodes = getEmployeeCodesByGrade(commissionGrade);
                if (gradedCodes != null) {
                    summaries = summaries.stream()
                            .filter(s -> gradedCodes.contains(s.getEmployeeCode()))
                            .collect(Collectors.toList());
                }
            }

            // 지급제외
            if ("Y".equals(excludePayment)) {
                summaries = summaries.stream()
                        .filter(s -> s.getActualPayment() != null && s.getActualPayment() != 0)
                        .collect(Collectors.toList());
            }

            List<DtoCommissionSummaryEmployee> dtos;
            if ("sum".equals(displayType)) {
                dtos = List.of(aggregateSummaries(summaries, performanceMonth));
            } else {
                dtos = summaries.stream().map(DtoCommissionSummaryEmployee::new).toList();
            }

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos);
            response.setTotalElements(dtos.size());
            response.setTotalPages(1);
            response.setSize(dtos.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("월별 정산 명세서 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    // ──────────── private helpers ────────────

    /**
     * Employee 테이블에서 조직/급별 조건에 맞는 사원코드 집합 반환
     */
    private Set<String> getFilteredEmployeeCodes(
            String headquartersCode, String branchCode, String subBranchCode,
            String teamCode, Integer commissionGrade) {

        boolean hasOrgFilter = headquartersCode != null || branchCode != null
                || subBranchCode != null || teamCode != null;
        boolean hasGradeFilter = commissionGrade != null;

        if (!hasOrgFilter && !hasGradeFilter) return null;

        List<Employee> employees;
        if (teamCode != null) {
            employees = employeeRepository.findAll().stream()
                    .filter(e -> teamCode.equals(e.getTeamCode())).toList();
        } else if (subBranchCode != null) {
            employees = employeeRepository.findAll().stream()
                    .filter(e -> subBranchCode.equals(e.getSubBranchCode())).toList();
        } else if (branchCode != null) {
            employees = employeeRepository.findByBranchCode(branchCode);
        } else if (headquartersCode != null) {
            employees = employeeRepository.findByHeadquartersCode(headquartersCode);
        } else {
            employees = employeeRepository.findAll();
        }

        if (hasGradeFilter) {
            employees = employees.stream()
                    .filter(e -> commissionGrade.equals(e.getCommissionGrade()))
                    .collect(Collectors.toList());
        }

        return employees.stream()
                .map(Employee::getEmployeeCode)
                .collect(Collectors.toSet());
    }

    /**
     * 급별로만 필터링
     */
    private Set<String> getEmployeeCodesByGrade(Integer commissionGrade) {
        return employeeRepository.findAll().stream()
                .filter(e -> commissionGrade.equals(e.getCommissionGrade()))
                .map(Employee::getEmployeeCode)
                .collect(Collectors.toSet());
    }

    /**
     * CommissionSummaryEmployee 조직 계층 필터
     */
    private List<CommissionSummaryEmployee> findSummaryByOrgHierarchy(
            String performanceMonth, String headquartersCode, String branchCode,
            String subBranchCode, String centerCode, String teamCode) {

        if (teamCode != null) {
            return summaryRepository.findByPerformanceMonthAndHeadquartersCodeAndBranchCodeAndSubBranchCodeAndCenterCodeAndTeamCode(
                    performanceMonth, headquartersCode, branchCode, subBranchCode, centerCode, teamCode);
        }
        if (centerCode != null) {
            return summaryRepository.findByPerformanceMonthAndHeadquartersCodeAndBranchCodeAndSubBranchCodeAndCenterCode(
                    performanceMonth, headquartersCode, branchCode, subBranchCode, centerCode);
        }
        if (subBranchCode != null) {
            return summaryRepository.findByPerformanceMonthAndHeadquartersCodeAndBranchCodeAndSubBranchCode(
                    performanceMonth, headquartersCode, branchCode, subBranchCode);
        }
        if (branchCode != null) {
            return summaryRepository.findByPerformanceMonthAndHeadquartersCodeAndBranchCode(
                    performanceMonth, headquartersCode, branchCode);
        }
        if (headquartersCode != null) {
            return summaryRepository.findByPerformanceMonthAndHeadquartersCode(performanceMonth, headquartersCode);
        }
        return summaryRepository.findByPerformanceMonth(performanceMonth);
    }

    /**
     * CommissionPaymentBranchDetail 합산
     */
    private DtoCommissionPaymentBranchDetail aggregateBranchDetails(
            List<CommissionPaymentBranchDetail> list, String performanceMonth) {

        DtoCommissionPaymentBranchDetail agg = new DtoCommissionPaymentBranchDetail();
        agg.setPerformanceMonth(performanceMonth);
        agg.setEmployeeCode("합산");
        agg.setCommissionAlt(sumLong(list, CommissionPaymentBranchDetail::getCommissionAlt));
        agg.setPreviousMonthUnrecoveredBalance(sumLong(list, CommissionPaymentBranchDetail::getPreviousMonthUnrecoveredBalance));
        agg.setAchievementCommission2(sumLong(list, CommissionPaymentBranchDetail::getAchievementCommission2));
        agg.setCommission3(sumLong(list, CommissionPaymentBranchDetail::getCommission3));
        agg.setTaxDeduction(sumLong(list, CommissionPaymentBranchDetail::getTaxDeduction));
        agg.setTaxDeduction2(sumLong(list, CommissionPaymentBranchDetail::getTaxDeduction2));
        agg.setTaxDeduction3(sumLong(list, CommissionPaymentBranchDetail::getTaxDeduction3));
        agg.setTaxDeduction4(sumLong(list, CommissionPaymentBranchDetail::getTaxDeduction4));
        agg.setEtc(sumLong(list, CommissionPaymentBranchDetail::getEtc));
        agg.setEtc2(sumLong(list, CommissionPaymentBranchDetail::getEtc2));
        agg.setCommission(sumLong(list, CommissionPaymentBranchDetail::getCommission));
        agg.setIncomeTax(sumLong(list, CommissionPaymentBranchDetail::getIncomeTax));
        agg.setResidentTax(sumLong(list, CommissionPaymentBranchDetail::getResidentTax));
        agg.setPaymentAmount(sumLong(list, CommissionPaymentBranchDetail::getPaymentAmount));
        agg.setEtc3(sumLong(list, CommissionPaymentBranchDetail::getEtc3));
        agg.setEtc4(sumLong(list, CommissionPaymentBranchDetail::getEtc4));
        agg.setAccounting(sumLong(list, CommissionPaymentBranchDetail::getAccounting));
        agg.setAccumulation(sumLong(list, CommissionPaymentBranchDetail::getAccumulation));
        agg.setCommission2(sumLong(list, CommissionPaymentBranchDetail::getCommission2));
        agg.setPaymentAmount2(sumLong(list, CommissionPaymentBranchDetail::getPaymentAmount2));
        agg.setActualPayment(sumLong(list, CommissionPaymentBranchDetail::getActualPayment));
        return agg;
    }

    /**
     * CommissionSummaryEmployee 합산
     */
    private DtoCommissionSummaryEmployee aggregateSummaries(
            List<CommissionSummaryEmployee> list, String performanceMonth) {

        DtoCommissionSummaryEmployee agg = new DtoCommissionSummaryEmployee();
        agg.setPerformanceMonth(performanceMonth);
        agg.setEmployeeCode("합산");
        agg.setPaidCommission(sumLong(list, CommissionSummaryEmployee::getPaidCommission));
        agg.setRefundCommission(sumLong(list, CommissionSummaryEmployee::getRefundCommission));
        agg.setOtherPaymentPreTax(sumLong(list, CommissionSummaryEmployee::getOtherPaymentPreTax));
        agg.setOtherDeductionPreTax(sumLong(list, CommissionSummaryEmployee::getOtherDeductionPreTax));
        agg.setOtherPaymentPreTaxGoods(sumLong(list, CommissionSummaryEmployee::getOtherPaymentPreTaxGoods));
        agg.setPreTaxPayment(sumLong(list, CommissionSummaryEmployee::getPreTaxPayment));
        agg.setIncomeTax(sumLong(list, CommissionSummaryEmployee::getIncomeTax));
        agg.setResidentTax(sumLong(list, CommissionSummaryEmployee::getResidentTax));
        agg.setVatTax(sumLong(list, CommissionSummaryEmployee::getVatTax));
        agg.setAfterTaxPayment(sumLong(list, CommissionSummaryEmployee::getAfterTaxPayment));
        agg.setOtherPaymentAfterTax(sumLong(list, CommissionSummaryEmployee::getOtherPaymentAfterTax));
        agg.setOtherDeductionAfterTax(sumLong(list, CommissionSummaryEmployee::getOtherDeductionAfterTax));
        agg.setHoldPayment(sumLong(list, CommissionSummaryEmployee::getHoldPayment));
        agg.setHeldPayment(sumLong(list, CommissionSummaryEmployee::getHeldPayment));
        agg.setActualPayment(sumLong(list, CommissionSummaryEmployee::getActualPayment));
        agg.setPreviousMonthUnrecoveredBalance(sumLong(list, CommissionSummaryEmployee::getPreviousMonthUnrecoveredBalance));
        agg.setCurrentMonthRefundAmount(sumLong(list, CommissionSummaryEmployee::getCurrentMonthRefundAmount));
        agg.setCurrentMonthUnrecoveredBalance(sumLong(list, CommissionSummaryEmployee::getCurrentMonthUnrecoveredBalance));
        return agg;
    }

    private <T> Long sumLong(List<T> list, Function<T, Long> getter) {
        return list.stream()
                .map(getter)
                .filter(Objects::nonNull)
                .reduce(0L, Long::sum);
    }

    /**
     * 마감 스냅샷(SY_마감_사원마스터) 기반 사원코드 조회.
     * 점포 계층: SY_마감_점포마스터 (해당 월도, 사용여부='Y')로 BFS
     * 사원 매핑: SY_마감_사원마스터 (해당 월도, 퇴직여부≠'Y'/'T')
     */
    private Set<String> getSnapshotEmpCodes(String storeCode, String performanceMonth) {
        if (storeCode == null || storeCode.isBlank() || performanceMonth == null) return null;

        // 1. 마감 점포 스냅샷으로 BFS
        List<SyClosingStoreMaster> closingStores = syClosingStoreMasterRepository.findByPerformanceMonth(performanceMonth);
        if (closingStores.isEmpty()) {
            log.debug("마감 점포 스냅샷 없음 (월도={}), 폴백", performanceMonth);
            return null;
        }

        Map<String, String> storeToParent = new HashMap<>();
        for (SyClosingStoreMaster s : closingStores) {
            if (!"F".equals(s.getUseYn())) {
                storeToParent.put(s.getStoreCode(), s.getDirectStoreCode());
            }
        }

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

        // 2. 마감 사원 스냅샷에서 해당 점포 소속 사원 조회
        List<SyClosingEmployeeMaster> employees =
                syClosingEmployeeMasterRepository.findByPerformanceMonthAndDirectStoreCodeIn(performanceMonth, descendants);

        if (employees.isEmpty()) {
            log.debug("마감 사원 스냅샷 없음 (월도={}, 점포수={}), 폴백", performanceMonth, descendants.size());
            return null;
        }

        // 수수료 정산은 퇴직자도 포함 (퇴직 전 수수료 정산 필요)
        Set<String> result = employees.stream()
                .map(SyClosingEmployeeMaster::getEmployeeCode)
                .collect(Collectors.toSet());
        log.info("[PERF-TRANSFER] 마감스냅샷 사원 {}명 (월도={}, 점포수={}, 퇴직포함)", result.size(), performanceMonth, descendants.size());
        return result;
    }
}
