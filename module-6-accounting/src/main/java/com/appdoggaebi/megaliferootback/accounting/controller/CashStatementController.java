package com.appdoggaebi.megaliferootback.accounting.controller;

import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseCashDailyPage;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseCashStatementDGSOOPage;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseCashStatementEtcPage;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseCashStatementPage;
import com.appdoggaebi.megaliferootback.accounting.service.CashStatementService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/accounting/cash")
@Slf4j
public class CashStatementController {

    private final CashStatementService cashStatementService;

    /**
     * 시재표 통장시재표 조회
     */
    @GetMapping("/statement")
    public ResponseCashStatementPage getCashStatements(
            @RequestParam(required = false) String accyymm,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate,
            @RequestParam(required = false) String accountNumber,
            @RequestParam(required = false) String accountSubject,
            @RequestParam(required = false) String voucherType,
            @RequestParam(required = false) String transactionCategory) {

        return cashStatementService.findCashStatementsResponse(
                accyymm, storeCode, transactionCategory,
                startDate, endDate, accountNumber, accountSubject, voucherType);
    }

    /**
     * 시재표 업로드통계 조회 (통장시재표)
     */
    @GetMapping("/statement/upload-stats")
    public ResponseCashStatementPage getCashStatementUploadStats(
            @RequestParam(required = false) String accyymm) {
        return cashStatementService.findCashStatementUploadStatsResponse(accyymm);
    }

    /**
     * 시재표(기타) 기타거래내역 조회
     */
    @GetMapping("/statement-etc")
    public ResponseCashStatementEtcPage getCashStatementEtc(
            @RequestParam(required = false) String accyymm,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate,
            @RequestParam(required = false) String accountSubject) {

        return cashStatementService.findCashStatementEtcResponse(accyymm, storeCode, startDate, endDate, accountSubject);
    }

    /**
     * 시재표(기타) 업로드통계 조회
     */
    @GetMapping("/statement-etc/upload-stats")
    public ResponseCashStatementEtcPage getCashStatementEtcUploadStats(
            @RequestParam(required = false) String accyymm) {
        return cashStatementService.findCashStatementEtcUploadStatsResponse(accyymm);
    }

    /**
     * 시재표 당기순이익 (결산의견서) 조회
     */
    @GetMapping("/dgsoo")
    public ResponseCashStatementDGSOOPage getCashStatementDGSOO(
            @RequestParam(required = false) String performanceMonth,
            @RequestParam(required = false) String storeCode) {
        return cashStatementService.findCashStatementDGSOOResponse(performanceMonth, storeCode);
    }

    /**
     * 현금출납부 일일 조회
     */
    @GetMapping("/daily")
    public ResponseCashDailyPage getCashDaily(
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate,
            @RequestParam(required = false) String transactionType) {
        return cashStatementService.findCashDailyResponse(startDate, endDate, transactionType);
    }
}
