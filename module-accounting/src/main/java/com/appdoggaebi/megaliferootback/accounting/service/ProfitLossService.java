package com.appdoggaebi.megaliferootback.accounting.service;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.DtoBranchDeduct;
import com.appdoggaebi.megaliferootback.accounting.domain.dto.DtoDivisionDeduct;
import com.appdoggaebi.megaliferootback.accounting.domain.dto.DtoDivisionPremium;
import com.appdoggaebi.megaliferootback.accounting.domain.dto.DtoProfitLoss;
import com.appdoggaebi.megaliferootback.accounting.domain.dto.DtoProfitLossCommission;
import com.appdoggaebi.megaliferootback.accounting.domain.dto.DtoProfitLossSCh;
import com.appdoggaebi.megaliferootback.accounting.domain.dto.DtoYearBizResult;
import com.appdoggaebi.megaliferootback.accounting.domain.entity.BrBRANCHDEDUCT;
import com.appdoggaebi.megaliferootback.accounting.domain.entity.BrBRANCHYearBIZRESULT;
import com.appdoggaebi.megaliferootback.accounting.domain.entity.BrDIVISIONDEDUCTACCOUNT;
import com.appdoggaebi.megaliferootback.accounting.domain.entity.BrDIVISIONPREMIUMACCOUNT;
import com.appdoggaebi.megaliferootback.accounting.domain.entity.BranchProfitLossCommission;
import com.appdoggaebi.megaliferootback.accounting.domain.entity.BranchProfitLossProfitLoss2;
import com.appdoggaebi.megaliferootback.accounting.domain.entity.BranchProfitLossSCh;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseBranchDeductPage;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseDivisionDeductPage;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseDivisionPremiumPage;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseProfitLossCommissionPage;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseProfitLossPage;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseProfitLossSChPage;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseYearBizResultPage;
import com.appdoggaebi.megaliferootback.accounting.repository.BrBRANCHDEDUCTRepository;
import com.appdoggaebi.megaliferootback.accounting.repository.BrBRANCHYearBIZRESULTRepository;
import com.appdoggaebi.megaliferootback.accounting.repository.BrDIVISIONDEDUCTACCOUNTRepository;
import com.appdoggaebi.megaliferootback.accounting.repository.BrDIVISIONPREMIUMACCOUNTRepository;
import com.appdoggaebi.megaliferootback.accounting.repository.BranchProfitLossCommissionRepository;
import com.appdoggaebi.megaliferootback.accounting.repository.BranchProfitLossProfitLoss2Repository;
import com.appdoggaebi.megaliferootback.accounting.repository.BranchProfitLossSChRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class ProfitLossService {

    private final BranchProfitLossProfitLoss2Repository profitLossRepository;
    private final BranchProfitLossCommissionRepository profitLossCommissionRepository;
    private final BranchProfitLossSChRepository profitLossSChRepository;
    private final BrBRANCHDEDUCTRepository branchDeductRepository;
    private final BrBRANCHYearBIZRESULTRepository yearBizResultRepository;
    private final BrDIVISIONPREMIUMACCOUNTRepository divisionPremiumAccountRepository;
    private final BrDIVISIONDEDUCTACCOUNTRepository divisionDeductAccountRepository;

    /**
     * 사업단 손익 조회 (업적년월 + 지사코드)
     */
    public List<BranchProfitLossProfitLoss2> findProfitLoss(String performanceMonth, String branchCode) {
        if (branchCode != null && !branchCode.isEmpty()) {
            return profitLossRepository.findByPerformanceMonthAndBranchCode(performanceMonth, branchCode);
        }
        return profitLossRepository.findByPerformanceMonth(performanceMonth);
    }

    /**
     * 사업단 손익 수수료 조회 (업적년월 + 지사코드)
     */
    public List<BranchProfitLossCommission> findProfitLossCommission(String performanceMonth, String branchCode) {
        if (branchCode != null && !branchCode.isEmpty()) {
            return profitLossCommissionRepository.findByPerformanceMonthAndBranchCode(performanceMonth, branchCode);
        }
        return profitLossCommissionRepository.findByPerformanceMonth(performanceMonth);
    }

    /**
     * 사업단 손익 시책 조회 (업적년월 + 지사코드)
     */
    public List<BranchProfitLossSCh> findProfitLossSCh(String performanceMonth, String branchCode) {
        if (branchCode != null && !branchCode.isEmpty()) {
            return profitLossSChRepository.findByPerformanceMonthAndBranchCode(performanceMonth, branchCode);
        }
        return profitLossSChRepository.findByPerformanceMonth(performanceMonth);
    }

    /**
     * 지사공제 조회 (업적년월 + 조직코드)
     */
    public List<BrBRANCHDEDUCT> findBranchDeduct(String accyymm, String cdDept) {
        if (cdDept != null && !cdDept.isEmpty()) {
            return branchDeductRepository.findByAccyymmAndCdDept(accyymm, cdDept);
        }
        return branchDeductRepository.findByAccyymm(accyymm);
    }

    /**
     * 지사 연간 사업실적 조회 (회계연도 + 지사코드)
     */
    public List<BrBRANCHYearBIZRESULT> findYearBizResult(String accyyyy, String cdBranch) {
        if (cdBranch != null && !cdBranch.isEmpty()) {
            return yearBizResultRepository.findByAccyyyyAndCdBranch(accyyyy, cdBranch);
        }
        return yearBizResultRepository.findByAccyyyy(accyyyy);
    }

    /**
     * 사업단 보험료정산 조회 (업적년월 + 사업단코드)
     */
    public List<BrDIVISIONPREMIUMACCOUNT> findDivisionPremiumAccount(String accyymm, String cdDivision) {
        if (cdDivision != null && !cdDivision.isEmpty()) {
            return divisionPremiumAccountRepository.findByAccyymmAndCdDivision(accyymm, cdDivision);
        }
        return divisionPremiumAccountRepository.findByAccyymm(accyymm);
    }

    /**
     * 사업단 공제정산 조회 (업적년월 + 사업단코드)
     */
    public List<BrDIVISIONDEDUCTACCOUNT> findDivisionDeductAccount(String accyymm, String cdDivision) {
        if (cdDivision != null && !cdDivision.isEmpty()) {
            return divisionDeductAccountRepository.findByAccyymmAndCdDivision(accyymm, cdDivision);
        }
        return divisionDeductAccountRepository.findByAccyymm(accyymm);
    }

    /**
     * 사업단 손익 조회 (Response)
     */
    public ResponseProfitLossPage findProfitLossResponse(String performanceMonth, String branchCode) {
        ResponseProfitLossPage response = new ResponseProfitLossPage();
        try {
            List<DtoProfitLoss> dtos = findProfitLoss(performanceMonth, branchCode)
                    .stream().map(DtoProfitLoss::new).toList();
            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos);
            response.setTotalElements(dtos.size());
            response.setTotalPages(1);
            response.setSize(dtos.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("사업단 손익 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /**
     * 사업단 손익 수수료 조회 (Response)
     */
    public ResponseProfitLossCommissionPage findProfitLossCommissionResponse(String performanceMonth, String branchCode) {
        ResponseProfitLossCommissionPage response = new ResponseProfitLossCommissionPage();
        try {
            List<DtoProfitLossCommission> dtos = findProfitLossCommission(performanceMonth, branchCode)
                    .stream().map(DtoProfitLossCommission::new).toList();
            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos);
            response.setTotalElements(dtos.size());
            response.setTotalPages(1);
            response.setSize(dtos.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("사업단 손익 수수료 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /**
     * 사업단 손익 시책 조회 (Response)
     */
    public ResponseProfitLossSChPage findProfitLossSChResponse(String performanceMonth, String branchCode) {
        ResponseProfitLossSChPage response = new ResponseProfitLossSChPage();
        try {
            List<DtoProfitLossSCh> dtos = findProfitLossSCh(performanceMonth, branchCode)
                    .stream().map(DtoProfitLossSCh::new).toList();
            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos);
            response.setTotalElements(dtos.size());
            response.setTotalPages(1);
            response.setSize(dtos.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("사업단 손익 시책 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /**
     * 지사공제 조회 (Response)
     */
    public ResponseBranchDeductPage findBranchDeductResponse(String accyymm, String cdDept) {
        ResponseBranchDeductPage response = new ResponseBranchDeductPage();
        try {
            List<DtoBranchDeduct> dtos = findBranchDeduct(accyymm, cdDept)
                    .stream().map(DtoBranchDeduct::new).toList();
            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos);
            response.setTotalElements(dtos.size());
            response.setTotalPages(1);
            response.setSize(dtos.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("지사공제 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /**
     * 지사 연간 사업실적 조회 (Response)
     */
    public ResponseYearBizResultPage findYearBizResultResponse(String accyyyy, String cdBranch) {
        ResponseYearBizResultPage response = new ResponseYearBizResultPage();
        try {
            List<DtoYearBizResult> dtos = findYearBizResult(accyyyy, cdBranch)
                    .stream().map(DtoYearBizResult::new).toList();
            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos);
            response.setTotalElements(dtos.size());
            response.setTotalPages(1);
            response.setSize(dtos.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("지사 연간 사업실적 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /**
     * 사업단 보험료정산 조회 (Response)
     */
    public ResponseDivisionPremiumPage findDivisionPremiumAccountResponse(String accyymm, String cdDivision) {
        ResponseDivisionPremiumPage response = new ResponseDivisionPremiumPage();
        try {
            List<DtoDivisionPremium> dtos = findDivisionPremiumAccount(accyymm, cdDivision)
                    .stream().map(DtoDivisionPremium::new).toList();
            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos);
            response.setTotalElements(dtos.size());
            response.setTotalPages(1);
            response.setSize(dtos.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("사업단 보험료정산 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /**
     * 사업단 공제정산 조회 (Response)
     */
    public ResponseDivisionDeductPage findDivisionDeductAccountResponse(String accyymm, String cdDivision) {
        ResponseDivisionDeductPage response = new ResponseDivisionDeductPage();
        try {
            List<DtoDivisionDeduct> dtos = findDivisionDeductAccount(accyymm, cdDivision)
                    .stream().map(DtoDivisionDeduct::new).toList();
            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos);
            response.setTotalElements(dtos.size());
            response.setTotalPages(1);
            response.setSize(dtos.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("사업단 공제정산 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }
}
