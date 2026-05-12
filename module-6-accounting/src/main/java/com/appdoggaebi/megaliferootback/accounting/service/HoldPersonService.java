package com.appdoggaebi.megaliferootback.accounting.service;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.Dto5_SeizureManagement;
import com.appdoggaebi.megaliferootback.accounting.domain.entity.AccountingExternalBondSeizureManagement;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseSeizureManagement;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseSeizureManagementPage;
import com.appdoggaebi.megaliferootback.accounting.repository.AccountingExternalBondSeizureManagementRepository;
import com.appdoggaebi.megaliferootback.hr.domain.entity.Employee;
import com.appdoggaebi.megaliferootback.hr.repository.EmployeeRepository;
import jakarta.persistence.criteria.Predicate;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class HoldPersonService {

    private final AccountingExternalBondSeizureManagementRepository seizureRepository;
    private final EmployeeRepository employeeRepository;

    /**
     * 보류자 목록 조회 (필터 조건 적용)
     */
    public List<AccountingExternalBondSeizureManagement> findAll(String baseMonth,
                                                                  String employeeCode,
                                                                  String seizureStatus,
                                                                  String seizureType) {

        Specification<AccountingExternalBondSeizureManagement> spec = (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();

            if (baseMonth != null && !baseMonth.isEmpty()) {
                predicates.add(cb.equal(root.get("baseMonth"), baseMonth));
            }
            if (employeeCode != null && !employeeCode.isEmpty()) {
                predicates.add(cb.equal(root.get("employeeCode"), employeeCode));
            }
            if (seizureStatus != null && !seizureStatus.isEmpty()) {
                predicates.add(cb.equal(root.get("seizureStatus"), seizureStatus));
            }
            if (seizureType != null && !seizureType.isEmpty()) {
                predicates.add(cb.equal(root.get("seizureType"), seizureType));
            }

            return cb.and(predicates.toArray(new Predicate[0]));
        };

        return seizureRepository.findAll(spec);
    }

    /**
     * 보류자 기준년월별 조회
     */
    public List<AccountingExternalBondSeizureManagement> findByBaseMonth(String baseMonth) {
        return seizureRepository.findByBaseMonth(baseMonth);
    }

    /**
     * 보류자 사원코드별 조회
     */
    public List<AccountingExternalBondSeizureManagement> findByEmployeeCode(String employeeCode) {
        return seizureRepository.findByEmployeeCode(employeeCode);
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
    public ResponseSeizureManagementPage findAllResponse(String baseMonth, String employeeCode,
                                                          String seizureStatus, String seizureType) {
        ResponseSeizureManagementPage response = new ResponseSeizureManagementPage();
        try {
            List<AccountingExternalBondSeizureManagement> entities =
                    findAll(baseMonth, employeeCode, seizureStatus, seizureType);

            // Batch fetch Employee data for employee name
            List<String> empCodes = entities.stream()
                    .map(AccountingExternalBondSeizureManagement::getEmployeeCode)
                    .filter(c -> c != null && !c.isEmpty())
                    .distinct()
                    .toList();
            Map<String, Employee> employeeMap = empCodes.isEmpty() ? Map.of() :
                    employeeRepository.findByEmployeeCodeIn(empCodes).stream()
                            .collect(Collectors.toMap(Employee::getEmployeeCode, e -> e, (a, b) -> a));

            List<Dto5_SeizureManagement> dtos = entities.stream().map(e -> {
                Employee emp = employeeMap.get(e.getEmployeeCode());
                if (emp != null) {
                    return new Dto5_SeizureManagement(e, emp.getEmployeeName());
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
