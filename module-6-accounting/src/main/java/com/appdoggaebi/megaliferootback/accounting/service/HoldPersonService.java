package com.appdoggaebi.megaliferootback.accounting.service;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.Dto5_SeizureManagement;
import com.appdoggaebi.megaliferootback.accounting.domain.entity.AccountingExternalBondSeizureManagement;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseSeizureManagement;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseSeizureManagementPage;
import com.appdoggaebi.megaliferootback.accounting.repository.AccountingExternalBondSeizureManagementQdslRepository;
import com.appdoggaebi.megaliferootback.system.service.ClosingDataCacheService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Set;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class HoldPersonService {

    private final AccountingExternalBondSeizureManagementQdslRepository seizureRepository;
    private final ClosingDataCacheService closingDataCacheService;

    /**
     * 보류자 목록 조회 (필터 조건 적용)
     */
    public List<AccountingExternalBondSeizureManagement> findAll(String storeCode, String baseMonth,
                                                                  String employeeCode, String employeeName,
                                                                  String seizureStatus,
                                                                  String seizureType) {
        // 조직 필터: storeCode → 하위 사원코드 조회
        storeCode = closingDataCacheService.resolveStoreCode(storeCode); // 메가라이프 전용 모드 안전망
        Set<String> orgEmployeeCodes = null;
        if (storeCode != null && !storeCode.isEmpty()) {
            orgEmployeeCodes = closingDataCacheService.getOrgEmployeeCodes(storeCode, true);
            if (orgEmployeeCodes.isEmpty()) return List.of();
        }

        List<AccountingExternalBondSeizureManagement> results =
                seizureRepository.search(baseMonth, employeeCode, employeeName, seizureStatus, seizureType);

        // Java filter for org (MSSQL IN절 2100 제한 예외)
        if (orgEmployeeCodes != null) {
            Set<String> codes = orgEmployeeCodes;
            results = results.stream()
                    .filter(e -> e.getEmployeeCode() != null && codes.contains(e.getEmployeeCode()))
                    .toList();
        }

        // employeeName filter (테이블에 사원명 컬럼 없으므로 캐시 조회 후 Java 필터)
        if (employeeName != null && !employeeName.isEmpty()) {
            String nameFilter = employeeName;
            results = results.stream()
                    .filter(e -> {
                        String name = closingDataCacheService.getEmployeeName(e.getEmployeeCode());
                        return name != null && name.contains(nameFilter);
                    })
                    .toList();
        }
        return results;
    }

    /**
     * 보류자 기준년월별 조회
     */
    public List<AccountingExternalBondSeizureManagement> findByBaseMonth(String baseMonth) {
        return seizureRepository.search(baseMonth, null, null, null, null);
    }

    /**
     * 보류자 사원코드별 조회
     */
    public List<AccountingExternalBondSeizureManagement> findByEmployeeCode(String employeeCode) {
        return seizureRepository.search(null, employeeCode, null, null, null);
    }

    /**
     * 보류 설정 (압류상태 변경)
     */
    @Transactional
    public AccountingExternalBondSeizureManagement holdPerson(String employeeCode, String baseMonth,
                                                               String caseNumber, Integer seizureSerialNumber) {
        AccountingExternalBondSeizureManagement.Id id =
                new AccountingExternalBondSeizureManagement.Id(baseMonth, employeeCode, caseNumber, seizureSerialNumber);

        AccountingExternalBondSeizureManagement entity = seizureRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException(
                        "해당 보류자 정보를 찾을 수 없습니다. employeeCode=" + employeeCode));

        AccountingExternalBondSeizureManagement updated = AccountingExternalBondSeizureManagement.builder()
                .baseMonth(entity.getBaseMonth())
                .employeeCode(entity.getEmployeeCode())
                .caseNumber(entity.getCaseNumber())
                .seizureSerialNumber(entity.getSeizureSerialNumber())
                .receptionDate(entity.getReceptionDate())
                .claimAmount(entity.getClaimAmount())
                .seizureStatus("압류")
                .seizureType(entity.getSeizureType())
                .monthlyFixedTargetAmount(entity.getMonthlyFixedTargetAmount())
                .currentMonthDeductPayment(entity.getCurrentMonthDeductPayment())
                .seizureCumulative(entity.getSeizureCumulative())
                .seizureBalance(entity.getSeizureBalance())
                .releaseDate(entity.getReleaseDate())
                .paymentDate2(entity.getPaymentDate2())
                .paymentAmount2(entity.getPaymentAmount2())
                .registerEmployeeCode(entity.getRegisterEmployeeCode())
                .registerDate(entity.getRegisterDate())
                .modifyEmployeeCode(entity.getModifyEmployeeCode())
                .modifyDate(entity.getModifyDate())
                .build();

        return seizureRepository.save(updated);
    }

    /**
     * 보류 해제 (압류상태 변경)
     */
    @Transactional
    public AccountingExternalBondSeizureManagement releasePerson(String employeeCode, String baseMonth,
                                                                  String caseNumber, Integer seizureSerialNumber) {
        AccountingExternalBondSeizureManagement.Id id =
                new AccountingExternalBondSeizureManagement.Id(baseMonth, employeeCode, caseNumber, seizureSerialNumber);

        AccountingExternalBondSeizureManagement entity = seizureRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException(
                        "해당 보류자 정보를 찾을 수 없습니다. employeeCode=" + employeeCode));

        AccountingExternalBondSeizureManagement updated = AccountingExternalBondSeizureManagement.builder()
                .baseMonth(entity.getBaseMonth())
                .employeeCode(entity.getEmployeeCode())
                .caseNumber(entity.getCaseNumber())
                .seizureSerialNumber(entity.getSeizureSerialNumber())
                .receptionDate(entity.getReceptionDate())
                .claimAmount(entity.getClaimAmount())
                .seizureStatus("해제")
                .seizureType(entity.getSeizureType())
                .monthlyFixedTargetAmount(entity.getMonthlyFixedTargetAmount())
                .currentMonthDeductPayment(entity.getCurrentMonthDeductPayment())
                .seizureCumulative(entity.getSeizureCumulative())
                .seizureBalance(entity.getSeizureBalance())
                .releaseDate(entity.getReleaseDate())
                .paymentDate2(entity.getPaymentDate2())
                .paymentAmount2(entity.getPaymentAmount2())
                .registerEmployeeCode(entity.getRegisterEmployeeCode())
                .registerDate(entity.getRegisterDate())
                .modifyEmployeeCode(entity.getModifyEmployeeCode())
                .modifyDate(entity.getModifyDate())
                .build();

        return seizureRepository.save(updated);
    }

    /**
     * 보류자 목록 조회 (Response)
     */
    public ResponseSeizureManagementPage findAllResponse(String storeCode, String baseMonth, String employeeCode,
                                                          String employeeName, String seizureStatus, String seizureType) {
        ResponseSeizureManagementPage response = new ResponseSeizureManagementPage();
        try {
            List<AccountingExternalBondSeizureManagement> entities =
                    findAll(storeCode, baseMonth, employeeCode, employeeName, seizureStatus, seizureType);

            List<Dto5_SeizureManagement> dtos = entities.stream().map(e -> {
                String empName = closingDataCacheService.getEmployeeName(e.getEmployeeCode());
                if (empName != null) {
                    return new Dto5_SeizureManagement(e, empName);
                }
                return new Dto5_SeizureManagement(e);
            }).toList();
            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos);
            response.setTotalElements(dtos.size());
            response.setTotalPages(1);
            response.setSize(dtos.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("보류자 목록 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /**
     * 보류 설정 (Response)
     */
    @Transactional
    public ResponseSeizureManagement holdPersonResponse(String employeeCode, String baseMonth,
                                                         String caseNumber, Integer seizureSerialNumber) {
        ResponseSeizureManagement response = new ResponseSeizureManagement();
        try {
            AccountingExternalBondSeizureManagement entity = holdPerson(employeeCode, baseMonth, caseNumber, seizureSerialNumber);
            response.setResult(true);
            response.setMessage("보류 설정 성공");
            response.setContent(new Dto5_SeizureManagement(entity));
        } catch (Exception e) {
            log.error("보류 설정 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /**
     * 보류 해제 (Response)
     */
    @Transactional
    public ResponseSeizureManagement releasePersonResponse(String employeeCode, String baseMonth,
                                                            String caseNumber, Integer seizureSerialNumber) {
        ResponseSeizureManagement response = new ResponseSeizureManagement();
        try {
            AccountingExternalBondSeizureManagement entity = releasePerson(employeeCode, baseMonth, caseNumber, seizureSerialNumber);
            response.setResult(true);
            response.setMessage("보류 해제 성공");
            response.setContent(new Dto5_SeizureManagement(entity));
        } catch (Exception e) {
            log.error("보류 해제 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }
}
