package com.appdoggaebi.megaliferootback.accounting.service;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.Dto1_BranchDeduct;
import com.appdoggaebi.megaliferootback.accounting.domain.dto.Dto1_DivisionDeduct;
import com.appdoggaebi.megaliferootback.accounting.domain.dto.Dto1_DivisionPremium;
import com.appdoggaebi.megaliferootback.accounting.domain.dto.Dto1_ProfitLoss;
import com.appdoggaebi.megaliferootback.accounting.domain.dto.Dto1_YearBizResult;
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
import com.appdoggaebi.megaliferootback.accounting.repository.BrBRANCHDEDUCTQdslRepository;
import com.appdoggaebi.megaliferootback.accounting.repository.BrBRANCHYearBIZRESULTQdslRepository;
import com.appdoggaebi.megaliferootback.accounting.repository.BrDIVISIONDEDUCTACCOUNTQdslRepository;
import com.appdoggaebi.megaliferootback.accounting.repository.BrDIVISIONPREMIUMACCOUNTQdslRepository;
import com.appdoggaebi.megaliferootback.accounting.repository.BranchProfitLossCommissionQdslRepository;
import com.appdoggaebi.megaliferootback.accounting.repository.BranchProfitLossQdslRepository;
import com.appdoggaebi.megaliferootback.accounting.repository.BranchProfitLossSChQdslRepository;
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

    private final BranchProfitLossQdslRepository profitLossRepository;
    private final BranchProfitLossCommissionQdslRepository profitLossCommissionRepository;
    private final BranchProfitLossSChQdslRepository profitLossSChRepository;
    private final BrBRANCHDEDUCTQdslRepository branchDeductRepository;
    private final BrBRANCHYearBIZRESULTQdslRepository yearBizResultRepository;
    private final BrDIVISIONPREMIUMACCOUNTQdslRepository divisionPremiumAccountRepository;
    private final BrDIVISIONDEDUCTACCOUNTQdslRepository divisionDeductAccountRepository;

    /**
     * 사업단 손익 조회 (업적년월 범위 + 지사코드)
     */
    public List<BranchProfitLossProfitLoss2> findProfitLoss(String performanceMonth,
                                                              String startDate, String endDate, String branchCode) {
        return profitLossRepository.search(performanceMonth, startDate, endDate, branchCode);
    }

    /**
     * 사업단 손익 수수료 조회 (업적년월 + 지사코드)
     */
    public List<BranchProfitLossCommission> findProfitLossCommission(String performanceMonth, String branchCode) {
        return profitLossCommissionRepository.search(performanceMonth, branchCode);
    }

    /**
     * 사업단 손익 시책 조회 (업적년월 + 지사코드)
     */
    public List<BranchProfitLossSCh> findProfitLossSCh(String performanceMonth, String branchCode) {
        return profitLossSChRepository.search(performanceMonth, branchCode);
    }

    /**
     * 지사공제 조회 (업적년월 + 조직코드)
     */
    public List<BrBRANCHDEDUCT> findBranchDeduct(String accyymm, String cdDept) {
        return branchDeductRepository.search(accyymm, cdDept);
    }

    /**
     * 지사 연간 사업실적 조회 (회계연도 + 지사코드)
     */
    public List<BrBRANCHYearBIZRESULT> findYearBizResult(String accyyyy, String cdBranch) {
        return yearBizResultRepository.search(accyyyy, cdBranch);
    }

    /**
     * 사업단 보험료정산 조회 (업적년월 + 사업단코드)
     */
    public List<BrDIVISIONPREMIUMACCOUNT> findDivisionPremiumAccount(String accyymm, String cdDivision) {
        return divisionPremiumAccountRepository.search(accyymm, cdDivision);
    }

    /**
     * 사업단 공제정산 조회 (업적년월 + 사업단코드)
     */
    public List<BrDIVISIONDEDUCTACCOUNT> findDivisionDeductAccount(String accyymm, String cdDivision) {
        return divisionDeductAccountRepository.search(accyymm, cdDivision);
    }

    /**
     * 사업단 손익 조회 (Response)
     */
    public ResponseProfitLossPage findProfitLossResponse(String performanceMonth,
                                                          String startDate, String endDate, String branchCode) {
        ResponseProfitLossPage response = new ResponseProfitLossPage();
        try {
            List<Dto1_ProfitLoss> dtos = findProfitLoss(performanceMonth, startDate, endDate, branchCode)
                    .stream().map(Dto1_ProfitLoss::new).toList();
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
            List<Dto1_ProfitLoss.Commission> dtos = findProfitLossCommission(performanceMonth, branchCode)
                    .stream().map(Dto1_ProfitLoss.Commission::new).toList();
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
            List<Dto1_ProfitLoss.SCh> dtos = findProfitLossSCh(performanceMonth, branchCode)
                    .stream().map(Dto1_ProfitLoss.SCh::new).toList();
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
            List<Dto1_BranchDeduct> dtos = findBranchDeduct(accyymm, cdDept)
                    .stream().map(Dto1_BranchDeduct::new).toList();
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
            List<Dto1_YearBizResult> dtos = findYearBizResult(accyyyy, cdBranch)
                    .stream().map(Dto1_YearBizResult::new).toList();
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
            List<Dto1_DivisionPremium> dtos = findDivisionPremiumAccount(accyymm, cdDivision)
                    .stream().map(Dto1_DivisionPremium::new).toList();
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
            List<Dto1_DivisionDeduct> dtos = findDivisionDeductAccount(accyymm, cdDivision)
                    .stream().map(Dto1_DivisionDeduct::new).toList();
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
