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
import com.appdoggaebi.megaliferootback.commission.repository.TransferFundSummaryQdslRepository;
import com.appdoggaebi.megaliferootback.system.service.ClosingDataCacheService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.*;
import java.util.function.Function;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class TransferFundStatementService {

    private final CommissionSummaryEmployeeQdslRepository summaryRepository;
    private final CommissionSummaryEmployeeMegaNetQdslRepository megaNetSummaryRepository;
    private final CommissionPaymentBranchDetailQdslRepository branchDetailRepository;
    private final TransferFundSummaryQdslRepository transferFundSummaryRepository;
    private final ClosingDataCacheService closingDataCacheService;

    /**
     * 배치명세 조회 (수수료지급_지사상세)
     * 조직/급별 필터: SY_마감_사원마스터 서브쿼리 1회로 처리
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
            Set<String> orgStoreCodes = resolveOrgStoreCodes(
                    performanceMonth, headquartersCode, branchCode, subBranchCode, teamCode);
            Boolean excludeZero = "Y".equals(excludePayment) ? true : null;

            List<CommissionPaymentBranchDetail> filtered = branchDetailRepository.searchWithOrgSubquery(
                    performanceMonth, orgStoreCodes, commissionGrade, excludeZero);

            List<Dto4_CommissionPaymentBranchDetail> dtos;
            if ("sum".equals(displayType)) {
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
     * 조직/급별 필터: SY_마감_사원마스터 서브쿼리 1회로 처리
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
            Set<String> orgStoreCodes = resolveOrgStoreCodes(
                    performanceMonth, headquartersCode, branchCode, subBranchCode, teamCode);
            Boolean excludeZero = "Y".equals(excludePayment) ? true : null;

            // 수수료집계_사원_메가넷 테이블에서 조회 (서브쿼리 기반 조직/급별 필터)
            List<CommissionSummaryEmployeeMegaNet> summaries = megaNetSummaryRepository.searchWithOrgSubquery(
                    performanceMonth, orgStoreCodes, commissionGrade, excludeZero);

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
     * 조직 계층에서 가장 깊은 점포코드를 기준으로 BFS 하위 점포코드 집합 반환.
     * 조직 필터 없으면 null 반환 (전체 조회).
     */
    private Set<String> resolveOrgStoreCodes(
            String performanceMonth,
            String headquartersCode, String branchCode,
            String subBranchCode, String teamCode) {

        String targetStoreCode = teamCode != null ? teamCode
                : subBranchCode != null ? subBranchCode
                : branchCode != null ? branchCode
                : headquartersCode;

        if (targetStoreCode == null || targetStoreCode.isBlank()) return null;

        Set<String> descendants = closingDataCacheService.getOrgStoreCodesForMonth(
                targetStoreCode, performanceMonth);
        return descendants.isEmpty() ? null : descendants;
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

    /**
     * 이전자금명세서 요약 15행 조회 (로컬 DB 기반)
     * Pay_증권번호별수수료 + Pay_수수료_예외처리2 에서 계산
     */
    public List<Map<String, String>> findTransferFundSummary(String performanceMonth, String storeCode) {
        String effectiveStore = (storeCode != null && !storeCode.isBlank()) ? storeCode : "0000000010";

        // ① 수입수수료
        long r1 = transferFundSummaryRepository.sumIncomeCommission(performanceMonth, effectiveStore);

        // ② 분담금 반영
        long[] r2Detail = transferFundSummaryRepository.sumContributionReflectedDetail(performanceMonth, effectiveStore);
        long r2_pay = r2Detail[0];
        long r2_ded = r2Detail[1];
        long r2 = r2_pay - r2_ded;

        // ③ 분담금 미반영
        long[] r3Detail = transferFundSummaryRepository.sumContributionUnreflectedDetail(performanceMonth, effectiveStore);
        long r3_pay = r3Detail[0];
        long r3_ded = r3Detail[1];
        long r3 = r3_pay - r3_ded;

        // ④ 과표액 합계
        long r4 = r1 + r2 + r3;

        // ⑤ 세액 (소득세 + 주민세, 10원 미만 절사)
        long incomeTax = (r4 * 3 / 100 / 10) * 10;
        long residentTax = (incomeTax * 10 / 100 / 10) * 10;
        long r5 = incomeTax + residentTax;

        // ⑥ (기)공제 세액
        long r6 = 0;

        // ⑦ 세후지급액
        long r7 = r4 - r5 + r6;

        // ⑧ (기)지급정산금
        long r8 = transferFundSummaryRepository.sumPreviousPayment(performanceMonth, effectiveStore);

        // ⑨ 최종세후지급액
        long r9 = r7 - r8;

        // ⑩ 세후공제액
        long r10 = transferFundSummaryRepository.sumAfterTaxDeduction(performanceMonth, effectiveStore);

        // ⑪ 최종지급액
        long r11 = r9 - r10;

        // 15행 구성
        List<Map<String, String>> rows = new ArrayList<>();
        rows.add(row("수입수수료", "\u2460 수입수수료", r1, ""));
        rows.add(row("분담금반영", "\u2461 분담금 반영", r2, "과표"));
        rows.add(row("분담금반영_지급", "          지급", r2_pay, "과표"));
        rows.add(row("분담금반영_공제", "          공제", r2_ded, "과표"));
        rows.add(row("분담금미반영", "\u2462 분담금 미반영", r3, "과표"));
        rows.add(row("분담금미반영_지급", "          지급", r3_pay, "과표"));
        rows.add(row("분담금미반영_공제", "          공제", r3_ded, "과표"));
        rows.add(row("과표액합계", "(\u2460+\u2461+\u2462)\u2463 과표액 합계", r4, ""));
        rows.add(row("소득세_주민세", "          \u2464 세액", r5, "세액"));
        rows.add(row("기공제_소득세_주민세", "       \u2465 (기)공제 세액", r6, "세액"));
        rows.add(row("세후지급액", "(\u2463-\u2464+\u2465)\u2466 세후지급액", r7, ""));
        rows.add(row("기지급정산금", "\u2467 (기)지급정산금", r8, "세후"));
        rows.add(row("최종세후지급액", "(\u2466-\u2467)\u2468 최종세후지급액", r9, "세후"));
        rows.add(row("세후공제액", "\u2469 세후공제액", r10, "세후"));
        rows.add(row("최종지급액", "(\u2468-\u2469)\u246A 최종지급액", r11, "세후"));

        return rows;
    }

    private Map<String, String> row(String name, String detail, long amount, String category) {
        Map<String, String> m = new LinkedHashMap<>();
        m.put("항목명", name);
        m.put("항목상세", detail);
        m.put("금액", String.valueOf(amount));
        if (!category.isEmpty()) m.put("구분", category);
        return m;
    }

    private <T> Long sumLong(List<T> list, Function<T, Long> getter) {
        return list.stream()
                .map(getter)
                .filter(Objects::nonNull)
                .reduce(0L, Long::sum);
    }
}
