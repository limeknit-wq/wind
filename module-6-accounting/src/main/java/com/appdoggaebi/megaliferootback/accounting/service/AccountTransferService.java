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
import com.appdoggaebi.megaliferootback.common.domain.entity.HuPERSON;
import com.appdoggaebi.megaliferootback.common.repository.HuPERSONRepository;
import jakarta.persistence.criteria.Predicate;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.stream.Collectors;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class AccountTransferService {

    private final FiFPPREMIUMTRANSFERRepository transferRepository;
    private final FiFpACCOUNTRepository accountRepository;
    private final FiTRANSFERCLOSERepository transferCloseRepository;
    private final HuPERSONRepository huPersonRepository;

    /**
     * FC계좌이체 목록 조회 (필터 조건 적용)
     */
    public List<FiFPPREMIUMTRANSFER> findTransfers(String accyymm, String cdDept,
                                                     String headquartersCode, String branchCode,
                                                     String subBranchCode, String teamCode,
                                                     String noEmp, String nmKorname,
                                                     String ynSend, String excludePayment) {

        Specification<FiFPPREMIUMTRANSFER> spec = (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();

            if (accyymm != null && !accyymm.isEmpty()) {
                predicates.add(cb.equal(root.get("accyymm"), accyymm));
            }
            if (cdDept != null && !cdDept.isEmpty()) {
                predicates.add(cb.equal(root.get("cdDept"), cdDept));
            }
            // 조직 계층 필터 (부서코드 like 검색)
            if (headquartersCode != null && !headquartersCode.isEmpty()) {
                predicates.add(cb.like(root.get("cdDept"), headquartersCode + "%"));
            }
            if (branchCode != null && !branchCode.isEmpty()) {
                predicates.add(cb.like(root.get("cdDept"), branchCode + "%"));
            }
            if (subBranchCode != null && !subBranchCode.isEmpty()) {
                predicates.add(cb.like(root.get("cdDept"), subBranchCode + "%"));
            }
            if (teamCode != null && !teamCode.isEmpty()) {
                predicates.add(cb.equal(root.get("cdDept"), teamCode));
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
            // 지급제외: payAmount가 0인 항목 제외
            if ("Y".equals(excludePayment)) {
                predicates.add(cb.or(
                        cb.isNull(root.get("payAmount")),
                        cb.greaterThan(root.get("payAmount"), 0L)
                ));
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
                                                       String headquartersCode, String branchCode,
                                                       String subBranchCode, String teamCode,
                                                       String noEmp, String nmKorname,
                                                       String ynSend, String excludePayment,
                                                       int page, int size) {
        ResponseTransferPage response = new ResponseTransferPage();
        try {
            List<FiFPPREMIUMTRANSFER> transfers = findTransfers(accyymm, cdDept, headquartersCode, branchCode,
                    subBranchCode, teamCode, noEmp, nmKorname, ynSend, excludePayment);

            // Batch fetch HU_PERSON data for org hierarchy
            List<String> empNos = transfers.stream()
                    .map(FiFPPREMIUMTRANSFER::getNoEmp)
                    .filter(e -> e != null && !e.isEmpty())
                    .distinct()
                    .toList();
            Map<String, HuPERSON> personMap = empNos.isEmpty() ? Map.of() :
                    huPersonRepository.findAllById(empNos).stream()
                            .collect(Collectors.toMap(HuPERSON::getNoEmp, p -> p, (a, b) -> a));

            List<DtoTransfer> dtos = transfers.stream().map(t -> {
                HuPERSON p = personMap.get(t.getNoEmp());
                if (p != null) {
                    return new DtoTransfer(t, p.getYnRetire(),
                            p.getCdDept00(), p.getCdDept05(), p.getCdDept06(), p.getCdDept08());
                }
                return new DtoTransfer(t);
            }).toList();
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
