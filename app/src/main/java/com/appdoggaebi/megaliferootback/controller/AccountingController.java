package com.appdoggaebi.megaliferootback.controller;

import com.appdoggaebi.megaliferootback.accounting.domain.response.*;
import com.appdoggaebi.megaliferootback.accounting.service.AccountTransferService;
import com.appdoggaebi.megaliferootback.accounting.service.HoldPersonService;
import com.appdoggaebi.megaliferootback.accounting.service.ProfitLossService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/accounting")
@Slf4j
public class AccountingController {

    private final AccountTransferService accountTransferService;
    private final HoldPersonService holdPersonService;
    private final ProfitLossService profitLossService;

    // ── Transfer endpoints ──

    @GetMapping("/transfer")
    public ResponseTransferPage getTransfers(
            @RequestParam(required = false) String accyymm,
            @RequestParam(required = false) String cdDept,
            @RequestParam(required = false) String noEmp,
            @RequestParam(required = false) String nmKorname,
            @RequestParam(required = false) String ynSend) {
        return accountTransferService.findTransfersResponse(accyymm, cdDept, noEmp, nmKorname, ynSend);
    }

    @GetMapping("/transfer/account/{noEmp}")
    public ResponseTransferAccount getAccount(@PathVariable String noEmp) {
        return accountTransferService.findAccountByNoEmpResponse(noEmp);
    }

    @GetMapping("/transfer/close")
    public ResponseTransferClosePage getTransferClose(@RequestParam String accyymm) {
        return accountTransferService.findTransferCloseResponse(accyymm);
    }

    // ── Hold Person endpoints ──

    @GetMapping("/hold-persons")
    public ResponseSeizureManagementPage getHoldPersons(
            @RequestParam(required = false) String baseMonth,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String seizureStatus,
            @RequestParam(required = false) String seizureType) {
        return holdPersonService.findAllResponse(baseMonth, employeeCode, seizureStatus, seizureType);
    }

    @PostMapping("/hold-persons/{employeeCode}/hold")
    public ResponseSeizureManagement holdPerson(
            @PathVariable String employeeCode,
            @RequestParam String baseMonth,
            @RequestParam String caseNumber,
            @RequestParam Integer seizureSerialNumber) {
        return holdPersonService.holdPersonResponse(employeeCode, baseMonth, caseNumber, seizureSerialNumber);
    }

    @PostMapping("/hold-persons/{employeeCode}/release")
    public ResponseSeizureManagement releasePerson(
            @PathVariable String employeeCode,
            @RequestParam String baseMonth,
            @RequestParam String caseNumber,
            @RequestParam Integer seizureSerialNumber) {
        return holdPersonService.releasePersonResponse(employeeCode, baseMonth, caseNumber, seizureSerialNumber);
    }

    // ── Profit Loss endpoints ──

    @GetMapping("/profit-loss")
    public ResponseProfitLossPage getProfitLoss(
            @RequestParam String performanceMonth,
            @RequestParam(required = false) String branchCode) {
        return profitLossService.findProfitLossResponse(performanceMonth, branchCode);
    }

    @GetMapping("/profit-loss/commission")
    public ResponseProfitLossCommissionPage getProfitLossCommission(
            @RequestParam String performanceMonth,
            @RequestParam(required = false) String branchCode) {
        return profitLossService.findProfitLossCommissionResponse(performanceMonth, branchCode);
    }

    @GetMapping("/profit-loss/policy")
    public ResponseProfitLossSChPage getProfitLossPolicy(
            @RequestParam String performanceMonth,
            @RequestParam(required = false) String branchCode) {
        return profitLossService.findProfitLossSChResponse(performanceMonth, branchCode);
    }

    @GetMapping("/profit-loss/branch-deduct")
    public ResponseBranchDeductPage getBranchDeduct(
            @RequestParam String accyymm,
            @RequestParam(required = false) String cdDept) {
        return profitLossService.findBranchDeductResponse(accyymm, cdDept);
    }

    @GetMapping("/profit-loss/year-biz-result")
    public ResponseYearBizResultPage getYearBizResult(
            @RequestParam String accyyyy,
            @RequestParam(required = false) String cdBranch) {
        return profitLossService.findYearBizResultResponse(accyyyy, cdBranch);
    }

    @GetMapping("/profit-loss/division-premium")
    public ResponseDivisionPremiumPage getDivisionPremiumAccount(
            @RequestParam String accyymm,
            @RequestParam(required = false) String cdDivision) {
        return profitLossService.findDivisionPremiumAccountResponse(accyymm, cdDivision);
    }

    @GetMapping("/profit-loss/division-deduct")
    public ResponseDivisionDeductPage getDivisionDeductAccount(
            @RequestParam String accyymm,
            @RequestParam(required = false) String cdDivision) {
        return profitLossService.findDivisionDeductAccountResponse(accyymm, cdDivision);
    }
}
