package com.appdoggaebi.megaliferootback.accounting.service;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.DtoTransfer;
import com.appdoggaebi.megaliferootback.accounting.domain.dto.DtoTransferAccount;
import com.appdoggaebi.megaliferootback.accounting.domain.dto.DtoTransferClose;
import com.appdoggaebi.megaliferootback.accounting.domain.entity.FiFPPREMIUMTRANSFER;
import com.appdoggaebi.megaliferootback.accounting.domain.entity.FiFpACCOUNT;
import com.appdoggaebi.megaliferootback.accounting.domain.entity.FiTRANSFERCLOSE;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseTransferAccount;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseTransferClosePage;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseTransferPage;
import com.appdoggaebi.megaliferootback.accounting.repository.FiFPPREMIUMTRANSFERRepository;
import com.appdoggaebi.megaliferootback.accounting.repository.FiFpACCOUNTRepository;
import com.appdoggaebi.megaliferootback.accounting.repository.FiTRANSFERCLOSERepository;
import jakarta.persistence.criteria.Predicate;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class AccountTransferService {

    private final FiFPPREMIUMTRANSFERRepository transferRepository;
    private final FiFpACCOUNTRepository accountRepository;
    private final FiTRANSFERCLOSERepository transferCloseRepository;

    /**
     * FC계좌이체 목록 조회 (필터 조건 적용)
     */
    public List<FiFPPREMIUMTRANSFER> findTransfers(String accyymm, String cdDept,
                                                     String noEmp, String nmKorname,
                                                     String ynSend) {

        Specification<FiFPPREMIUMTRANSFER> spec = (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();

            if (accyymm != null && !accyymm.isEmpty()) {
                predicates.add(cb.equal(root.get("accyymm"), accyymm));
            }
            if (cdDept != null && !cdDept.isEmpty()) {
                predicates.add(cb.equal(root.get("cdDept"), cdDept));
            }
            if (noEmp != null && !noEmp.isEmpty()) {
                predicates.add(cb.equal(root.get("noEmp"), noEmp));
            }
            if (nmKorname != null && !nmKorname.isEmpty()) {
                predicates.add(cb.like(root.get("nmKorname"), "%" + nmKorname + "%"));
            }
            if (ynSend != null && !ynSend.isEmpty()) {
                predicates.add(cb.equal(root.get("ynSend"), ynSend));
            }

            return cb.and(predicates.toArray(new Predicate[0]));
        };

        return transferRepository.findAll(spec);
    }

    /**
     * FC계좌이체 업적년월 기준 조회
     */
    public List<FiFPPREMIUMTRANSFER> findByAccyymm(String accyymm) {
        return transferRepository.findByAccyymm(accyymm);
    }

    /**
     * FC계좌 조회 (사원코드 기준)
     */
    public Optional<FiFpACCOUNT> findAccountByNoEmp(String noEmp) {
        return accountRepository.findById(noEmp);
    }

    /**
     * FC계좌 전체 목록
     */
    public List<FiFpACCOUNT> findAllAccounts() {
        return accountRepository.findAll();
    }

    /**
     * 이체마감 조회
     */
    public List<FiTRANSFERCLOSE> findTransferClose(String accyymm) {
        return transferCloseRepository.findByAccyymm(accyymm);
    }

    /**
     * 이체마감 상세 조회
     */
    public Optional<FiTRANSFERCLOSE> findTransferClose(String accyymm, String cdBranch) {
        return transferCloseRepository.findById(new FiTRANSFERCLOSE.Id(accyymm, cdBranch));
    }

    /**
     * FC계좌이체 목록 조회 (Response)
     */
    public ResponseTransferPage findTransfersResponse(String accyymm, String cdDept,
                                                       String noEmp, String nmKorname,
                                                       String ynSend, int page, int size) {
        ResponseTransferPage response = new ResponseTransferPage();
        try {
            List<DtoTransfer> dtos = findTransfers(accyymm, cdDept, noEmp, nmKorname, ynSend)
                    .stream().map(DtoTransfer::new).toList();
            int totalElements = dtos.size();
            int totalPages = (int) Math.ceil((double) totalElements / size);
            int fromIndex = Math.min(page * size, totalElements);
            int toIndex = Math.min(fromIndex + size, totalElements);
            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos.subList(fromIndex, toIndex));
            response.setTotalElements(totalElements);
            response.setTotalPages(totalPages);
            response.setSize(size);
            response.setCurrentPage(page);
        } catch (Exception e) {
            log.error("FC계좌이체 목록 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /**
     * FC계좌 조회 (Response)
     */
    public ResponseTransferAccount findAccountByNoEmpResponse(String noEmp) {
        ResponseTransferAccount response = new ResponseTransferAccount();
        try {
            FiFpACCOUNT entity = findAccountByNoEmp(noEmp).orElse(null);
            if (entity != null) {
                response.setResult(true);
                response.setMessage("조회 성공");
                response.setContent(new DtoTransferAccount(entity));
            } else {
                response.setResult(false);
                response.setMessage("계좌 정보를 찾을 수 없습니다.");
            }
        } catch (Exception e) {
            log.error("FC계좌 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /**
     * 이체마감 조회 (Response)
     */
    public ResponseTransferClosePage findTransferCloseResponse(String accyymm) {
        ResponseTransferClosePage response = new ResponseTransferClosePage();
        try {
            List<DtoTransferClose> dtos = findTransferClose(accyymm)
                    .stream().map(DtoTransferClose::new).toList();
            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos);
            response.setTotalElements(dtos.size());
            response.setTotalPages(1);
            response.setSize(dtos.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("이체마감 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }
}
