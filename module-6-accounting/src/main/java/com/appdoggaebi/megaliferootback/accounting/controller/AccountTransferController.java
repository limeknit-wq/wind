package com.appdoggaebi.megaliferootback.accounting.controller;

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
     * FC계좌이체 목록 조회
     * - 조직(본부/지사/지점/팀), 업적년월, 사원검색(사원코드/사원명), 전송여부, 지급제외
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
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {

        return accountTransferService.findTransfersResponse(
                accyymm, cdDept, headquartersCode, branchCode, subBranchCode, teamCode,
                noEmp, nmKorname, ynSend, excludePayment, page, size);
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
}
