package com.appdoggaebi.megaliferootback.accounting.service;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.Dto0_FcAccountTransfer;
import com.appdoggaebi.megaliferootback.accounting.domain.dto.Dto2_FpAccount;
import com.appdoggaebi.megaliferootback.accounting.domain.dto.Dto0_Transfer;
import com.appdoggaebi.megaliferootback.accounting.domain.dto.Dto0_TransferAccount;
import com.appdoggaebi.megaliferootback.accounting.domain.dto.Dto3_TransferClose;
import com.appdoggaebi.megaliferootback.accounting.domain.entity.FiFPPREMIUMTRANSFER;
import com.appdoggaebi.megaliferootback.accounting.domain.entity.FiFpACCOUNT;
import com.appdoggaebi.megaliferootback.accounting.domain.entity.FiTRANSFERCLOSE;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseFcAccountTransferPage;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseFpAccountPage;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseTransferAccount;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseTransferClosePage;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseTransferPage;
import com.appdoggaebi.megaliferootback.accounting.repository.FiFPPREMIUMTRANSFERRepository;
import com.appdoggaebi.megaliferootback.accounting.repository.FiFpACCOUNTRepository;
import com.appdoggaebi.megaliferootback.accounting.repository.FiTRANSFERCLOSERepository;
import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionSummaryEmployee;
import com.appdoggaebi.megaliferootback.commission.repository.CommissionSummaryEmployeeQdslRepository;
import com.appdoggaebi.megaliferootback.common.domain.entity.HuPERSON;
import com.appdoggaebi.megaliferootback.common.repository.HuPERSONRepository;
import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreMaster;
import com.appdoggaebi.megaliferootback.hr.repository.StoreMasterRepository;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingEmployeeMaster;
import com.appdoggaebi.megaliferootback.system.repository.SyClosingEmployeeMasterRepository;
import jakarta.persistence.criteria.Predicate;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.*;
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
    private final StoreMasterRepository storeMasterRepository;
    private final CommissionSummaryEmployeeQdslRepository commissionSummaryEmployeeRepository;
    private final SyClosingEmployeeMasterRepository syClosingEmployeeMasterRepository;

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
     * - 퇴직자제외, 보류여부 필터 추가
     */
    public ResponseTransferPage findTransfersResponse(String accyymm, String cdDept,
                                                       String headquartersCode, String branchCode,
                                                       String subBranchCode, String teamCode,
                                                       String noEmp, String nmKorname,
                                                       String ynSend, String excludePayment,
                                                       String excludeRetired, String holdStatus,
                                                       int page, int size) {
        ResponseTransferPage response = new ResponseTransferPage();
        try {
            List<FiFPPREMIUMTRANSFER> transfers = findTransfers(accyymm, cdDept, headquartersCode, branchCode,
                    subBranchCode, teamCode, noEmp, nmKorname, ynSend, excludePayment);

            // Batch fetch HU_PERSON data for org hierarchy + employee details
            List<String> empNos = transfers.stream()
                    .map(FiFPPREMIUMTRANSFER::getNoEmp)
                    .filter(e -> e != null && !e.isEmpty())
                    .distinct()
                    .toList();
            Map<String, HuPERSON> personMap = empNos.isEmpty() ? Map.of() :
                    huPersonRepository.findAllById(empNos).stream()
                            .collect(Collectors.toMap(HuPERSON::getNoEmp, p -> p, (a, b) -> a));

            // 점포코드 → 점포명 매핑
            Set<String> allStoreCodes = new HashSet<>();
            for (HuPERSON p : personMap.values()) {
                if (p.getCdDept05() != null) allStoreCodes.add(p.getCdDept05());
                if (p.getCdDept06() != null) allStoreCodes.add(p.getCdDept06());
            }
            Map<String, String> storeNameMap = allStoreCodes.isEmpty() ? Map.of() :
                    storeMasterRepository.findAllById(allStoreCodes).stream()
                            .collect(Collectors.toMap(StoreMaster::getStoreCode, StoreMaster::getStoreName, (a, b) -> a));

            List<Dto0_Transfer> dtos = transfers.stream().map(t -> {
                HuPERSON p = personMap.get(t.getNoEmp());
                Dto0_Transfer dto;
                if (p != null) {
                    dto = new Dto0_Transfer(t, p.getYnRetire(),
                            p.getCdDept00(), p.getCdDept05(), p.getCdDept06(), p.getCdDept08());
                    dto.setHeadquartersName(storeNameMap.getOrDefault(p.getCdDept05(), ""));
                    dto.setBranchName(storeNameMap.getOrDefault(p.getCdDept06(), ""));
                    dto.setJobPosition(p.getCdJobpos());
                    dto.setAppointDate(p.getDtCoent());
                    dto.setDismissDate(p.getDtRetire());
                } else {
                    dto = new Dto0_Transfer(t);
                }
                // 본사보류 여부 파생
                dto.setHoldStatus(t.getBonsaholdAmt() != null && t.getBonsaholdAmt() > 0 ? "보류" : "정상");
                return dto;
            }).toList();

            // 퇴직자 제외 필터
            if ("Y".equals(excludeRetired)) {
                dtos = dtos.stream()
                        .filter(d -> !"Y".equals(d.getYnRetire()))
                        .toList();
            }

            // 보류여부 필터 (1=보류, 2=정상)
            if ("1".equals(holdStatus)) {
                dtos = dtos.stream()
                        .filter(d -> "보류".equals(d.getHoldStatus()))
                        .toList();
            } else if ("2".equals(holdStatus)) {
                dtos = dtos.stream()
                        .filter(d -> "정상".equals(d.getHoldStatus()))
                        .toList();
            }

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
                response.setContent(new Dto0_TransferAccount(entity));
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
            List<Dto3_TransferClose> dtos = findTransferClose(accyymm)
                    .stream().map(Dto3_TransferClose::new).toList();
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

    /**
     * FP입금계좌 목록 조회 (FPDepositAccount 화면)
     * - FI_FP_ACCOUNT + HU_PERSON 조인 + 점포마스터 이름 조회
     * - storeCode 조직 필터 적용
     */
    public ResponseFpAccountPage findFpAccountsResponse(String storeCode) {
        ResponseFpAccountPage response = new ResponseFpAccountPage();
        try {
            List<FiFpACCOUNT> accounts = accountRepository.findAll();

            // Batch fetch HU_PERSON
            List<String> empNos = accounts.stream()
                    .map(FiFpACCOUNT::getNoEmp)
                    .filter(e -> e != null && !e.isEmpty())
                    .distinct()
                    .toList();
            Map<String, HuPERSON> personMap = empNos.isEmpty() ? Map.of() :
                    huPersonRepository.findAllById(empNos).stream()
                            .collect(Collectors.toMap(HuPERSON::getNoEmp, p -> p, (a, b) -> a));

            // storeCode 필터: BFS 하위 조직 포함
            Set<String> targetStoreCodes = new HashSet<>();
            if (storeCode != null && !storeCode.isEmpty()) {
                targetStoreCodes = findDescendantStoreCodes(storeCode);
                targetStoreCodes.add(storeCode);
            }

            // 점포코드 → 점포명 매핑 (Batch)
            Set<String> allStoreCodes = new HashSet<>();
            for (HuPERSON p : personMap.values()) {
                if (p.getCdDept05() != null) allStoreCodes.add(p.getCdDept05());
                if (p.getCdDept06() != null) allStoreCodes.add(p.getCdDept06());
                if (p.getCdDept() != null) allStoreCodes.add(p.getCdDept());
            }
            Map<String, String> storeNameMap = allStoreCodes.isEmpty() ? Map.of() :
                    storeMasterRepository.findAllById(allStoreCodes).stream()
                            .collect(Collectors.toMap(StoreMaster::getStoreCode, StoreMaster::getStoreName, (a, b) -> a));

            final Set<String> finalTargetStoreCodes = targetStoreCodes;
            List<Dto2_FpAccount> dtos = accounts.stream()
                    .filter(acct -> {
                        if (finalTargetStoreCodes.isEmpty()) return true;
                        HuPERSON p = personMap.get(acct.getNoEmp());
                        if (p == null) return false;
                        // 사원의 직할점포코드가 타겟 조직에 포함되는지
                        return finalTargetStoreCodes.contains(p.getCdDept());
                    })
                    .map(acct -> {
                        Dto2_FpAccount dto = new Dto2_FpAccount();
                        dto.setNoEmp(acct.getNoEmp());
                        dto.setAccountnum(acct.getAccountnum());
                        dto.setBanknm(acct.getBanknm());
                        dto.setDepositor(acct.getDepositor());
                        dto.setAcctargetyn(acct.getAcctargetyn());
                        dto.setDivtargetyn(acct.getDivtargetyn());
                        dto.setStandardyn(acct.getStandardyn());

                        HuPERSON p = personMap.get(acct.getNoEmp());
                        if (p != null) {
                            dto.setEmployeeName(p.getNmKorname());
                            dto.setWorkStatus("Y".equals(p.getYnRetire()) ? "퇴직" : "재직");
                            // 조직명 조회: cdDept05=본부, cdDept06=지점(지사)
                            dto.setHeadquartersName(storeNameMap.getOrDefault(p.getCdDept05(), ""));
                            dto.setBranchName(storeNameMap.getOrDefault(p.getCdDept06(), ""));
                            dto.setSubBranchName(storeNameMap.getOrDefault(p.getCdDept(), ""));
                        }
                        return dto;
                    })
                    .toList();

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos);
            response.setTotalElements(dtos.size());
        } catch (Exception e) {
            log.error("FP입금계좌 목록 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /**
     * FC계좌이체 (PayGrpListF_banking 화면) — 최종 인별 지급 파일
     * - 수수료집계_사원 + HU_PERSON + FI_FP_ACCOUNT + 점포마스터
     */
    public ResponseFcAccountTransferPage findFcAccountTransferResponse(
            String storeCode, String performanceMonth,
            String holdStatus, String excludeRetired,
            String employeeCode, String employeeName) {

        ResponseFcAccountTransferPage response = new ResponseFcAccountTransferPage();
        try {
            if (performanceMonth == null || performanceMonth.isEmpty()) {
                response.setResult(false);
                response.setMessage("지급년월을 선택해주세요.");
                return response;
            }

            // 1. 수수료집계_사원 조회 (업적년월 기준)
            List<CommissionSummaryEmployee> summaries =
                    commissionSummaryEmployeeRepository.findByPerformanceMonth(performanceMonth);

            // 2. 사원코드 목록 추출
            List<String> empCodes = summaries.stream()
                    .map(CommissionSummaryEmployee::getEmployeeCode)
                    .filter(e -> e != null && !e.isEmpty())
                    .distinct()
                    .toList();

            // 3. SY_마감_사원마스터 최신월도 배치 조회 (Employee 대신 — 덤프 시점 차이 해소)
            String latestMonth = syClosingEmployeeMasterRepository.findMaxPerformanceMonth();
            if (latestMonth == null) latestMonth = "202604";
            Map<String, SyClosingEmployeeMaster> employeeMap = new HashMap<>();
            for (int i = 0; i < empCodes.size(); i += 2000) {
                List<String> chunk = empCodes.subList(i, Math.min(i + 2000, empCodes.size()));
                syClosingEmployeeMasterRepository.findByPerformanceMonthAndEmployeeCodeIn(latestMonth, chunk)
                        .forEach(e -> employeeMap.put(e.getEmployeeCode(), e));
            }

            // 4. HU_PERSON 배치 조회 — cdEmployee로 은행/계좌 정보 조회
            Map<String, HuPERSON> personMap = new HashMap<>(); // key: cdEmployee
            for (int i = 0; i < empCodes.size(); i += 2000) {
                List<String> chunk = empCodes.subList(i, Math.min(i + 2000, empCodes.size()));
                huPersonRepository.findByCdEmployeeIn(chunk).forEach(p ->
                        personMap.put(p.getCdEmployee(), p));
            }
            log.debug("FC계좌이체 - empCodes={}, employeeMap={}, personMap={}", empCodes.size(), employeeMap.size(), personMap.size());

            // 5. 점포코드 → 점포명 매핑
            Set<String> allStoreCodes = new HashSet<>();
            for (CommissionSummaryEmployee s : summaries) {
                if (s.getHeadquartersCode() != null) allStoreCodes.add(s.getHeadquartersCode());
                if (s.getBranchCode() != null) allStoreCodes.add(s.getBranchCode());
                if (s.getSubBranchCode() != null) allStoreCodes.add(s.getSubBranchCode());
                if (s.getCenterCode() != null) allStoreCodes.add(s.getCenterCode());
            }
            Map<String, String> storeNameMap = new HashMap<>();
            if (!allStoreCodes.isEmpty()) {
                List<String> storeCodeList = new ArrayList<>(allStoreCodes);
                for (int i = 0; i < storeCodeList.size(); i += 2000) {
                    List<String> chunk = storeCodeList.subList(i, Math.min(i + 2000, storeCodeList.size()));
                    storeMasterRepository.findAllById(chunk).forEach(sm ->
                            storeNameMap.put(sm.getStoreCode(), sm.getStoreName()));
                }
            }

            // 6. 조직 필터: storeCode가 있으면 BFS 하위 조직 포함
            Set<String> targetStoreCodes = new HashSet<>();
            if (storeCode != null && !storeCode.isEmpty()) {
                targetStoreCodes = findDescendantStoreCodes(storeCode);
                targetStoreCodes.add(storeCode);
            }

            final Set<String> finalTargetStoreCodes = targetStoreCodes;

            // 7. DTO 변환 + 필터
            List<Dto0_FcAccountTransfer> dtos = summaries.stream()
                    .filter(s -> {
                        // 조직 필터
                        if (!finalTargetStoreCodes.isEmpty()) {
                            boolean match = finalTargetStoreCodes.contains(s.getHeadquartersCode())
                                    || finalTargetStoreCodes.contains(s.getBranchCode())
                                    || finalTargetStoreCodes.contains(s.getSubBranchCode())
                                    || finalTargetStoreCodes.contains(s.getCenterCode())
                                    || finalTargetStoreCodes.contains(s.getTeamCode());
                            if (!match) return false;
                        }
                        return true;
                    })
                    .map(s -> {
                        Dto0_FcAccountTransfer dto = new Dto0_FcAccountTransfer();
                        dto.setPerformanceDate(s.getPerformanceMonth());
                        dto.setEmployeeCode(s.getEmployeeCode());
                        dto.setPreTaxPayment(s.getPreTaxPayment());
                        dto.setIncomeTax(s.getIncomeTax());
                        dto.setResidentTax(s.getResidentTax());
                        dto.setAmount(s.getActualPayment());

                        // 보류대상
                        dto.setHoldStatus(s.getHoldPayment() != null && s.getHoldPayment() > 0 ? "Y" : "N");

                        // SY_마감_사원마스터 정보 (사원명, 재직구분, 주민번호)
                        SyClosingEmployeeMaster emp = employeeMap.get(s.getEmployeeCode());
                        if (emp != null) {
                            dto.setEmployeeName(emp.getEmployeeName());
                            dto.setResidentNumber(emp.getResidentNumber());
                            // resignedYn: F=재직, T/Y=퇴직 → employmentType 호환 변환
                            dto.setEmploymentStatus(
                                    "F".equals(emp.getResignedYn()) ? "001" : "002");
                        }

                        // HU_PERSON 정보 (은행/계좌 — HU_PERSON에 저장)
                        HuPERSON person = personMap.get(s.getEmployeeCode());
                        if (person != null) {
                            dto.setBankName(person.getBanknm());
                            dto.setAccountNumber(person.getAccountnum());
                            dto.setAccountHolder(person.getDepositor());
                        }

                        // 점포명 (조직명)
                        dto.setBusinessUnitName(storeNameMap.getOrDefault(s.getBranchCode(), ""));
                        dto.setHeadquartersName(storeNameMap.getOrDefault(s.getHeadquartersCode(), ""));
                        dto.setBranchName(storeNameMap.getOrDefault(s.getSubBranchCode(), ""));
                        dto.setCenterName(storeNameMap.getOrDefault(s.getCenterCode(), ""));

                        return dto;
                    })
                    .toList();

            // 8. 퇴직자 제외 — Employee.employmentType 기반 (001=재직, 100=내근 → 포함, 나머지 제외)
            if ("Y".equals(excludeRetired)) {
                dtos = dtos.stream()
                        .filter(d -> {
                            String et = d.getEmploymentStatus();
                            return "001".equals(et) || "100".equals(et);
                        })
                        .toList();
            }

            // 8-2. 세전지급액 <= 0 제외 (MegaNet은 지급액>0인 건만 표시)
            dtos = dtos.stream()
                    .filter(d -> d.getPreTaxPayment() != null && d.getPreTaxPayment() > 0)
                    .toList();

            // 9. 보류여부 필터 (1=보류, 0=정상)
            if ("1".equals(holdStatus)) {
                dtos = dtos.stream().filter(d -> "Y".equals(d.getHoldStatus())).toList();
            } else if ("0".equals(holdStatus)) {
                dtos = dtos.stream().filter(d -> "N".equals(d.getHoldStatus())).toList();
            }

            // 10. 사원코드/사원명 필터
            if (employeeCode != null && !employeeCode.isEmpty()) {
                dtos = dtos.stream()
                        .filter(d -> employeeCode.equals(d.getEmployeeCode()))
                        .toList();
            }
            if (employeeName != null && !employeeName.isEmpty()) {
                final String nameFilter = employeeName;
                dtos = dtos.stream()
                        .filter(d -> d.getEmployeeName() != null && d.getEmployeeName().contains(nameFilter))
                        .toList();
            }

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos);
            response.setTotalElements(dtos.size());
        } catch (Exception e) {
            log.error("FC계좌이체 목록 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /**
     * BFS로 하위 조직 코드 전체 조회
     */
    private Set<String> findDescendantStoreCodes(String parentStoreCode) {
        Set<String> result = new HashSet<>();
        Queue<String> queue = new LinkedList<>();
        queue.add(parentStoreCode);

        while (!queue.isEmpty()) {
            String current = queue.poll();
            List<StoreMaster> children = storeMasterRepository.findByDirectStoreCode(current);
            for (StoreMaster child : children) {
                if (child.getStoreCode() != null && !child.getStoreCode().equals(current)
                        && !result.contains(child.getStoreCode())) {
                    result.add(child.getStoreCode());
                    queue.add(child.getStoreCode());
                }
            }
        }
        return result;
    }
}
