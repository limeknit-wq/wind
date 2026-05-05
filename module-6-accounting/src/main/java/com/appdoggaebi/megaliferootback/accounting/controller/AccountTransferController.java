package com.appdoggaebi.megaliferootback.accounting.controller;

import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseFcAccountTransferPage;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseFpAccountPage;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseTransferAccount;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseTransferClosePage;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseTransferPage;
import com.appdoggaebi.megaliferootback.accounting.service.AccountTransferService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/accounting/transfer")
@Slf4j
public class AccountTransferController {

    private final AccountTransferService accountTransferService;

    /**
     * FC계좌이체 목록 조회 (PremiumAccountTransferRequest 화면)
     * - 조직, 지급년월, 사원명검색, 퇴직자제외, 보류여부
     */
    @GetMapping
    public ResponseTransferPage getTransfers(
            @RequestParam(required = false) String accyymm,
            @RequestParam(required = false) String cdDept,
            @RequestParam(required = false) String headquartersCode,
            @RequestParam(required = false) String branchCode,
            @RequestParam(required = false) String subBranchCode,
            @RequestParam(required = false) String teamCode,
            @RequestParam(required = false) String noEmp,
            @RequestParam(required = false) String nmKorname,
            @RequestParam(required = false) String ynSend,
            @RequestParam(required = false) String excludePayment,
            @RequestParam(required = false) String excludeRetired,
            @RequestParam(required = false) String holdStatus,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {

        return accountTransferService.findTransfersResponse(
                accyymm, cdDept, headquartersCode, branchCode, subBranchCode, teamCode,
                noEmp, nmKorname, ynSend, excludePayment, excludeRetired, holdStatus, page, size);
    }

    /**
     * FC계좌 상세 조회 (사원코드 기준)
     */
    @GetMapping("/account/{noEmp}")
    public ResponseTransferAccount getAccount(@PathVariable String noEmp) {
        return accountTransferService.findAccountByNoEmpResponse(noEmp);
    }

    /**
     * 이체마감 조회 (업적년월)
     */
    @GetMapping("/close")
    public ResponseTransferClosePage getTransferClose(
            @RequestParam String accyymm) {

        return accountTransferService.findTransferCloseResponse(accyymm);
    }

    /**
     * FP입금계좌 목록 조회 (FPDepositAccount)
     */
    @GetMapping("/fp-account")
    public ResponseFpAccountPage getFpAccounts(
            @RequestParam(required = false) String storeCode) {

        return accountTransferService.findFpAccountsResponse(storeCode);
    }

    /**
     * FC계좌이체 (PayGrpListF_banking 화면) - 최종 인별 지급 파일
     * 필터: 조직, 지급년월, 사원, 퇴직자제외, 보류여부
     */
    @GetMapping("/fc-transfer")
    public ResponseFcAccountTransferPage getFcAccountTransfer(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String performanceMonth,
            @RequestParam(required = false) String holdStatus,
            @RequestParam(required = false) String excludeRetired,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String employeeName) {

        return accountTransferService.findFcAccountTransferResponse(
                storeCode, performanceMonth, holdStatus, excludeRetired, employeeCode, employeeName);
    }
}
