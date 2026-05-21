package com.appdoggaebi.megaliferootback.commission.service;

import com.appdoggaebi.megaliferootback.commission.domain.dto.Dto4_CommissionPaymentBranchDetail;
import com.appdoggaebi.megaliferootback.commission.domain.dto.Dto1_CommissionSummaryEmployee;
import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionPaymentBranchDetail;
import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionSummaryEmployee;
import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionSummaryEmployeeMegaNet;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponseCommissionPaymentBranchDetailPage;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponseCommissionSummaryEmployeePage;
import com.appdoggaebi.megaliferootback.commission.repository.CommissionPaymentBranchDetailQdslRepository;
import com.appdoggaebi.megaliferootback.commission.repository.CommissionSummaryEmployeeQdslRepository;
import com.appdoggaebi.megaliferootback.commission.repository.CommissionSummaryEmployeeMegaNetQdslRepository;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingEmployeeMaster;
import com.appdoggaebi.megaliferootback.system.repository.SyClosingEmployeeMasterQdslRepository;
import com.appdoggaebi.megaliferootback.system.service.ClosingDataCacheService;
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

    private final CommissionSummaryEmployeeQdslRepository summaryRepository;
    private final CommissionSummaryEmployeeMegaNetQdslRepository megaNetSummaryRepository;
    private final CommissionPaymentBranchDetailQdslRepository branchDetailRepository;
    private final SyClosingEmployeeMasterQdslRepository syClosingEmployeeMasterRepository;
    private final ClosingDataCacheService closingDataCacheService;

    /**
     * 배치명세 조회 (수수료지급_지사상세)
     * SY_마감_사원마스터 기반 조직/급별 필터 적용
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
            // SY_마감_사원마스터 기반 조직/급별 필터링 → DB레벨
            Set<String> filteredEmployeeCodes = getFilteredEmployeeCodes(
                    performanceMonth, headquartersCode, branchCode, subBranchCode, teamCode, commissionGrade);
            Boolean excludeZero = "Y".equals(excludePayment) ? true : null;

            List<CommissionPaymentBranchDetail> filtered = branchDetailRepository.search(
                    performanceMonth, null, null, null, null, filteredEmployeeCodes, excludeZero);

            List<Dto4_CommissionPaymentBranchDetail> dtos;
            if ("sum".equals(displayType)) {
                // 합산 모드: 전체 합산하여 단일 행 반환
                dtos = List.of(aggregateBranchDetails(filtered, performanceMonth));
            } else {
                dtos = filtered.stream().map(Dto4_CommissionPaymentBranchDetail::new).toList();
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
     * 월별 정산 명세서 조회 (수수료집계_사원_메가넷)
     * SY_마감_사원마스터 기반 조직/급별 필터 적용 (배치명세와 동일 패턴)
     */
    public ResponseCommissionSummaryEmployeePage findMonthlySettlement(
            String performanceMonth,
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
            // SY_마감_사원마스터 기반 조직/급별 필터링 → DB레벨 (배치명세와 동일 패턴)
            Set<String> filteredEmployeeCodes = getFilteredEmployeeCodes(
                    performanceMonth, headquartersCode, branchCode, subBranchCode, teamCode, commissionGrade);

            // 수수료집계_사원_메가넷 테이블에서 조회
            List<CommissionSummaryEmployeeMegaNet> summaries;
            if (filteredEmployeeCodes != null) {
                summaries = megaNetSummaryRepository.searchByEmployeeCodes(performanceMonth, filteredEmployeeCodes);
            } else {
                summaries = megaNetSummaryRepository.search(performanceMonth, null, null, null);
            }

            // 지급제외 필터 (actualPayment == 0 제거)
            if ("Y".equals(excludePayment)) {
                summaries = summaries.stream()
                        .filter(s -> s.getActualPayment() != null && s.getActualPayment() != 0)
                        .collect(Collectors.toList());
            }

            List<Dto1_CommissionSummaryEmployee> dtos;
            if ("sum".equals(displayType)) {
                dtos = List.of(aggregateMegaNetSummaries(summaries, performanceMonth));
            } else {
                dtos = summaries.stream().map(Dto1_CommissionSummaryEmployee::new).toList();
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
     * SY_마감_사원마스터 기반 조직/급별 조건에 맞는 사원코드 집합 반환
     */
    private Set<String> getFilteredEmployeeCodes(
            String performanceMonth,
            String headquartersCode, String branchCode, String subBranchCode,
            String teamCode, Integer commissionGrade) {

        boolean hasOrgFilter = headquartersCode != null || branchCode != null
                || subBranchCode != null || teamCode != null;
        boolean hasGradeFilter = commissionGrade != null;

        if (!hasOrgFilter && !hasGradeFilter) return null;

        List<SyClosingEmployeeMaster> employees;

        Integer gradeParam = hasGradeFilter ? commissionGrade : null;

        if (hasOrgFilter) {
            String targetStoreCode = teamCode != null ? teamCode
                    : subBranchCode != null ? subBranchCode
                    : branchCode != null ? branchCode
                    : headquartersCode;

            Set<String> descendants = getClosingStoreDescendants(targetStoreCode, performanceMonth);
            if (!descendants.isEmpty()) {
                employees = syClosingEmployeeMasterRepository
                        .search(performanceMonth, descendants, null, null,
                                null, null, null, gradeParam);
            } else {
                employees = syClosingEmployeeMasterRepository.search(
                        performanceMonth, null, null, null,
                        headquartersCode, subBranchCode, teamCode, gradeParam);
            }
        } else {
            employees = syClosingEmployeeMasterRepository.search(
                    performanceMonth, null, null, null,
                    null, null, null, gradeParam);
        }

        return employees.stream()
                .map(SyClosingEmployeeMaster::getEmployeeCode)
                .collect(Collectors.toSet());
    }

    /**
     * SY_마감_사원마스터 기반 급별 필터링
     */
    private Set<String> getEmployeeCodesByGrade(String performanceMonth, Integer commissionGrade) {
        return syClosingEmployeeMasterRepository.search(performanceMonth, null, null, null,
                null, null, null, commissionGrade).stream()
                .map(SyClosingEmployeeMaster::getEmployeeCode)
                .collect(Collectors.toSet());
    }

    /**
     * CommissionPaymentBranchDetail 합산
     */
    private Dto4_CommissionPaymentBranchDetail aggregateBranchDetails(
            List<CommissionPaymentBranchDetail> list, String performanceMonth) {

        Dto4_CommissionPaymentBranchDetail agg = new Dto4_CommissionPaymentBranchDetail();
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
    private Dto1_CommissionSummaryEmployee aggregateSummaries(
            List<CommissionSummaryEmployee> list, String performanceMonth) {

        Dto1_CommissionSummaryEmployee agg = new Dto1_CommissionSummaryEmployee();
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

    /**
     * CommissionSummaryEmployeeMegaNet 합산
     */
    private Dto1_CommissionSummaryEmployee aggregateMegaNetSummaries(
            List<CommissionSummaryEmployeeMegaNet> list, String performanceMonth) {

        Dto1_CommissionSummaryEmployee agg = new Dto1_CommissionSummaryEmployee();
        agg.setPerformanceMonth(performanceMonth);
        agg.setEmployeeCode("합산");
        agg.setPaidCommission(sumLong(list, CommissionSummaryEmployeeMegaNet::getPaidCommission));
        agg.setOtherPaymentPreTax(sumLong(list, CommissionSummaryEmployeeMegaNet::getOtherPaymentPreTax));
        agg.setOtherDeductionPreTax(sumLong(list, CommissionSummaryEmployeeMegaNet::getOtherDeductionPreTax));
        agg.setOtherPaymentPreTaxGoods(sumLong(list, CommissionSummaryEmployeeMegaNet::getOtherPaymentPreTaxGoods));
        agg.setPreTaxPayment(sumLong(list, CommissionSummaryEmployeeMegaNet::getPreTaxPayment));
        agg.setIncomeTax(sumLong(list, CommissionSummaryEmployeeMegaNet::getIncomeTax));
        agg.setResidentTax(sumLong(list, CommissionSummaryEmployeeMegaNet::getResidentTax));
        agg.setAfterTaxPayment(sumLong(list, CommissionSummaryEmployeeMegaNet::getAfterTaxPayment));
        agg.setOtherPaymentAfterTax(sumLong(list, CommissionSummaryEmployeeMegaNet::getOtherPaymentAfterTax));
        agg.setOtherDeductionAfterTax(sumLong(list, CommissionSummaryEmployeeMegaNet::getOtherDeductionAfterTax));
        agg.setHoldPayment(sumLong(list, CommissionSummaryEmployeeMegaNet::getHoldPayment));
        agg.setHeldPayment(sumLong(list, CommissionSummaryEmployeeMegaNet::getHeldPayment));
        agg.setActualPayment(sumLong(list, CommissionSummaryEmployeeMegaNet::getActualPayment));
        agg.setPreviousMonthUnrecoveredBalance(sumLong(list, CommissionSummaryEmployeeMegaNet::getPreviousMonthUnrecoveredBalance));
        agg.setCurrentMonthRefundAmount(sumLong(list, CommissionSummaryEmployeeMegaNet::getCurrentMonthRefundAmount));
        agg.setCurrentMonthUnrecoveredBalance(sumLong(list, CommissionSummaryEmployeeMegaNet::getCurrentMonthUnrecoveredBalance));
        return agg;
    }

    private <T> Long sumLong(List<T> list, Function<T, Long> getter) {
        return list.stream()
                .map(getter)
                .filter(Objects::nonNull)
                .reduce(0L, Long::sum);
    }

    /**
     * 하위 점포코드 집합 — ClosingDataCacheService 위임
     */
    private Set<String> getClosingStoreDescendants(String storeCode, String performanceMonth) {
        if (storeCode == null || storeCode.isBlank() || performanceMonth == null) return Collections.emptySet();
        return closingDataCacheService.getOrgStoreCodesForMonth(storeCode, performanceMonth);
    }

    /**
     * 마감 스냅샷 기반 사원코드 조회 — ClosingDataCacheService 위임.
     * 수수료 정산은 퇴직자도 포함 (퇴직 전 수수료 정산 필요)
     */
    private Set<String> getSnapshotEmpCodes(String storeCode, String performanceMonth) {
        if (storeCode == null || storeCode.isBlank() || performanceMonth == null) return null;
        Set<String> result = closingDataCacheService.getOrgEmployeeCodesForMonth(storeCode, performanceMonth, true);
        if (result.isEmpty()) {
            log.debug("마감 사원 스냅샷 없음 (월도={}), 폴백", performanceMonth);
            return null;
        }
        log.info("[PERF-TRANSFER] 마감스냅샷 사원 {}명 (월도={}, 퇴직포함)", result.size(), performanceMonth);
        return result;
    }
}
