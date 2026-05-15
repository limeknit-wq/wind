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
import com.appdoggaebi.megaliferootback.accounting.repository.FiFPPREMIUMTRANSFERQdslRepository;
import com.appdoggaebi.megaliferootback.accounting.repository.FiFpACCOUNTQdslRepository;
import com.appdoggaebi.megaliferootback.accounting.repository.FiTRANSFERCLOSEQdslRepository;
import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionSummaryEmployeeMegaNet;
import com.appdoggaebi.megaliferootback.commission.domain.entity.PayCommissionAccountTransferMegaNet;
import com.appdoggaebi.megaliferootback.commission.repository.CommissionSummaryEmployeeMegaNetQdslRepository;
import com.appdoggaebi.megaliferootback.commission.repository.PayCommissionAccountTransferMegaNetQdslRepository;
import com.appdoggaebi.megaliferootback.system.repository.SyClosingEmployeeMasterQdslRepository;
import com.appdoggaebi.megaliferootback.common.domain.entity.HuPERSON;
import com.appdoggaebi.megaliferootback.common.repository.HuPERSONRepository;
import com.appdoggaebi.megaliferootback.system.service.ClosingDataCacheService;
import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreMaster;
import com.appdoggaebi.megaliferootback.hr.repository.StoreMasterQdslRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.*;
import java.util.stream.Collectors;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class AccountTransferService {

    private final FiFPPREMIUMTRANSFERQdslRepository transferRepository;
    private final FiFpACCOUNTQdslRepository accountRepository;
    private final FiTRANSFERCLOSEQdslRepository transferCloseRepository;
    private final HuPERSONRepository huPersonRepository;
    private final StoreMasterQdslRepository storeMasterRepository;
    private final CommissionSummaryEmployeeMegaNetQdslRepository commissionSummaryRepository;
    private final PayCommissionAccountTransferMegaNetQdslRepository accountTransferMegaNetRepository;
    private final SyClosingEmployeeMasterQdslRepository closingEmployeeRepository;
    private final ClosingDataCacheService closingDataCacheService;

    /**
     * FC계좌이체 목록 조회 (필터 조건 적용)
     */
    public List<FiFPPREMIUMTRANSFER> findTransfers(String accyymm, String cdDept,
                                                     String headquartersCode, String branchCode,
                                                     String subBranchCode, String teamCode,
                                                     String noEmp, String nmKorname,
                                                     String ynSend, String excludePayment) {
        return transferRepository.search(accyymm, cdDept, headquartersCode, branchCode,
                subBranchCode, teamCode, noEmp, nmKorname, ynSend, excludePayment);
    }

    /**
     * FC계좌이체 업적년월 기준 조회
     */
    public List<FiFPPREMIUMTRANSFER> findByAccyymm(String accyymm) {
        return transferRepository.search(accyymm, null, null, null, null, null, null, null, null, null);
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
        return accountRepository.search(null);
    }

    /**
     * 이체마감 조회
     */
    public List<FiTRANSFERCLOSE> findTransferClose(String accyymm) {
        return transferCloseRepository.search(accyymm);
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
            List<FiFpACCOUNT> accounts = accountRepository.search(null);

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
     * 베이스: 수수료집계_사원_메가넷 (실지급액!=0 + 퇴직자 제외)
     * 보강: Pay_수수료계좌이체_메가넷 (은행 정보, 주민번호, 재직구분)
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

            // 1. DB 레벨 통합 검색 (실지급액!=0 + 보류 + 사원코드/사원명)
            List<CommissionSummaryEmployeeMegaNet> entities =
                    commissionSummaryRepository.searchForTransfer(
                            performanceMonth, holdStatus, employeeCode, employeeName);

            // 2. 퇴직자 제외 — Java 레벨 (NOT IN 2100 제한 회피)
            if ("Y".equals(excludeRetired)) {
                String latestMonth = closingEmployeeRepository.findMaxPerformanceMonth();
                if (latestMonth != null) {
                    Set<String> retiredCodes = new HashSet<>(
                            closingEmployeeRepository.searchEmployeeCodes(latestMonth, true));
                    entities = entities.stream()
                            .filter(e -> !retiredCodes.contains(e.getEmployeeCode()))
                            .collect(Collectors.toCollection(ArrayList::new));
                }
            }

            // 3. 조직 필터 — 선택 조직의 점포분류에 따라 해당 계층 이름 매칭
            if (storeCode != null && !storeCode.isEmpty()) {
                StoreMaster selectedStore = storeMasterRepository.findById(storeCode).orElse(null);
                if (selectedStore != null) {
                    String storeName = selectedStore.getStoreName();
                    String cls = selectedStore.getStoreClassification();
                    if ("01".equals(cls)) {
                        entities = entities.stream()
                                .filter(e -> storeName.equals(e.getBusinessUnitName()))
                                .collect(Collectors.toCollection(ArrayList::new));
                    } else if ("02".equals(cls)) {
                        entities = entities.stream()
                                .filter(e -> storeName.equals(e.getHeadquartersName()))
                                .collect(Collectors.toCollection(ArrayList::new));
                    } else if ("04".equals(cls)) {
                        StoreMaster parentStore = storeMasterRepository.findById(selectedStore.getDirectStoreCode()).orElse(null);
                        String parentName = parentStore != null ? parentStore.getStoreName() : null;
                        entities = entities.stream()
                                .filter(e -> storeName.equals(e.getSubBranchName())
                                        && (parentName == null || parentName.equals(e.getHeadquartersName())))
                                .collect(Collectors.toCollection(ArrayList::new));
                    } else {
                        StoreMaster parentStore = storeMasterRepository.findById(selectedStore.getDirectStoreCode()).orElse(null);
                        String parentName = parentStore != null ? parentStore.getStoreName() : null;
                        entities = entities.stream()
                                .filter(e -> storeName.equals(e.getCenterName())
                                        && (parentName == null || parentName.equals(e.getSubBranchName())))
                                .collect(Collectors.toCollection(ArrayList::new));
                    }
                }
            }

            // 6. 은행 정보 보강 — 필터 후 사원코드로만 조회
            Set<String> empCodes = entities.stream()
                    .map(CommissionSummaryEmployeeMegaNet::getEmployeeCode)
                    .collect(Collectors.toSet());
            Map<String, PayCommissionAccountTransferMegaNet> bankMap;
            if (empCodes.isEmpty()) {
                bankMap = Collections.emptyMap();
            } else {
                List<PayCommissionAccountTransferMegaNet> bankList = new ArrayList<>();
                List<String> codeList = new ArrayList<>(empCodes);
                for (int i = 0; i < codeList.size(); i += 2000) {
                    List<String> chunk = codeList.subList(i, Math.min(i + 2000, codeList.size()));
                    bankList.addAll(accountTransferMegaNetRepository
                            .search(performanceMonth, chunk));
                }
                bankMap = bankList.stream()
                        .collect(Collectors.toMap(
                                PayCommissionAccountTransferMegaNet::getEmployeeCode,
                                b -> b, (a, b) -> a));
            }

            // 7. Entity → DTO 변환
            List<Dto0_FcAccountTransfer> dtos = entities.stream()
                    .map(e -> toFcAccountTransferDto(e, bankMap.get(e.getEmployeeCode())))
                    .collect(Collectors.toList());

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

    private Dto0_FcAccountTransfer toFcAccountTransferDto(CommissionSummaryEmployeeMegaNet e,
                                                           PayCommissionAccountTransferMegaNet bank) {
        Dto0_FcAccountTransfer dto = new Dto0_FcAccountTransfer();
        dto.setPerformanceDate(e.getPerformanceMonth());
        dto.setPaymentDate(e.getPaymentDate());
        dto.setEmployeeCode(e.getEmployeeCode());
        dto.setEmployeeName(e.getEmployeeName());
        dto.setPreTaxPayment(e.getPreTaxPayment());
        dto.setIncomeTax(e.getIncomeTax());
        dto.setResidentTax(e.getResidentTax());
        dto.setAmount(e.getActualPayment());
        dto.setBusinessUnitName(e.getBusinessUnitName());
        dto.setHeadquartersName(e.getHeadquartersName());
        dto.setBranchName(e.getSubBranchName());
        dto.setCenterName(e.getCenterName());
        dto.setHoldStatus(e.getHoldPayment() != null && e.getHoldPayment() > 0 ? "1" : "0");
        // 은행 정보: Pay_수수료계좌이체_메가넷에 있으면 사용
        if (bank != null) {
            dto.setBankCode(bank.getBankCode());
            dto.setBankName(bank.getBankName());
            dto.setAccountNumber(bank.getAccountNumber());
            dto.setAccountHolder(bank.getAccountHolder());
            dto.setResidentNumber(bank.getResidentNumber());
            dto.setEmploymentStatus(bank.getEmploymentStatus());
        } else {
            dto.setBankCode("");
            dto.setBankName("");
            dto.setAccountNumber("");
            dto.setAccountHolder("");
            dto.setResidentNumber("");
            dto.setEmploymentStatus("");
        }
        return dto;
    }

    /**
     * BFS로 하위 조직 코드 전체 조회 (FP입금계좌 등 기존 메서드용)
     */
    private Set<String> findDescendantStoreCodes(String parentStoreCode) {
        return closingDataCacheService.getAllChildStoreCodes(parentStoreCode);
    }
}
