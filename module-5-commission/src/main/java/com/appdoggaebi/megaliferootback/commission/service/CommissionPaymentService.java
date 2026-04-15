package com.appdoggaebi.megaliferootback.commission.service;

import com.appdoggaebi.megaliferootback.commission.domain.dto.DtoCommissionDetailEmployee;
import com.appdoggaebi.megaliferootback.commission.domain.dto.DtoPayPaymentByItem;
import com.appdoggaebi.megaliferootback.commission.domain.dto.DtoPayPaymentByPolicy;
import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionDetailEmployee;
import com.appdoggaebi.megaliferootback.commission.domain.entity.PayPaymentCommissionONameByItem;
import com.appdoggaebi.megaliferootback.commission.domain.entity.PayPaymentCommissionPolicyNumber2ByItem;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponseCommissionDetailEmployeePage;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponsePayPaymentByItemPage;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponsePayPaymentByPolicyPage;
import com.appdoggaebi.megaliferootback.commission.repository.CommissionDetailEmployeeRepository;
import com.appdoggaebi.megaliferootback.commission.repository.PayPaymentCommissionONameByItemRepository;
import com.appdoggaebi.megaliferootback.commission.repository.PayPaymentCommissionPolicyNumber2ByItemRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class CommissionPaymentService {

    private final PayPaymentCommissionONameByItemRepository payByNameRepository;
    private final PayPaymentCommissionPolicyNumber2ByItemRepository payByPolicyRepository;
    private final CommissionDetailEmployeeRepository commissionDetailEmployeeRepository;

    // ──────────────────────────────────────────────────
    // 지급수수료(설계사별) - Pay_지급수수료_인명별항목
    // ──────────────────────────────────────────────────

    /**
     * 설계사별 지급수수료 - 지급년월 기준 조회
     */
    public List<PayPaymentCommissionONameByItem> findPaymentByAgent(String paymentMonth) {
        return payByNameRepository.findByPayment(paymentMonth);
    }

    /**
     * 설계사별 지급수수료 - 지급년월 + 사원코드 기준 조회
     */
    public List<PayPaymentCommissionONameByItem> findPaymentByAgentAndEmployee(String paymentMonth, String employeeCode) {
        return payByNameRepository.findByPaymentAndEmployeeCode(paymentMonth, employeeCode);
    }

    /**
     * 설계사별 지급수수료 - 사원코드 기준 조회
     */
    public List<PayPaymentCommissionONameByItem> findPaymentByEmployeeCode(String employeeCode) {
        return payByNameRepository.findByEmployeeCode(employeeCode);
    }

    /**
     * 설계사별 지급수수료 - 지급년월 + 수수료코드 기준 조회
     */
    public List<PayPaymentCommissionONameByItem> findPaymentByAgentAndCommissionCode(String paymentMonth, String commissionCode) {
        return payByNameRepository.findByPaymentAndCommissionCode(paymentMonth, commissionCode);
    }

    /**
     * 설계사별 지급수수료 - 필터 조건에 따른 동적 조회
     */
    public List<PayPaymentCommissionONameByItem> searchPaymentByAgent(
            String paymentMonth,
            String employeeCode,
            String commissionCode) {

        if (paymentMonth != null && employeeCode != null) {
            return payByNameRepository.findByPaymentAndEmployeeCode(paymentMonth, employeeCode);
        }
        if (paymentMonth != null && commissionCode != null) {
            return payByNameRepository.findByPaymentAndCommissionCode(paymentMonth, commissionCode);
        }
        if (paymentMonth != null) {
            return payByNameRepository.findByPayment(paymentMonth);
        }
        if (employeeCode != null) {
            return payByNameRepository.findByEmployeeCode(employeeCode);
        }
        return payByNameRepository.findAll();
    }

    // ──────────────────────────────────────────────────
    // 지급수수료(증번별) - Pay_지급수수료_증권번호별항목
    // ──────────────────────────────────────────────────

    /**
     * 증권번호별 지급수수료 - 지급년월 기준 조회
     */
    public List<PayPaymentCommissionPolicyNumber2ByItem> findPaymentByPolicy(String paymentMonth) {
        return payByPolicyRepository.findByPayment(paymentMonth);
    }

    /**
     * 증권번호별 지급수수료 - 지급년월 + 사원코드 기준 조회
     */
    public List<PayPaymentCommissionPolicyNumber2ByItem> findPaymentByPolicyAndEmployee(String paymentMonth, String employeeCode) {
        return payByPolicyRepository.findByPaymentAndEmployeeCode(paymentMonth, employeeCode);
    }

    /**
     * 증권번호별 지급수수료 - 지급년월 + 증권번호 기준 조회
     */
    public List<PayPaymentCommissionPolicyNumber2ByItem> findPaymentByPolicyNumber(String paymentMonth, String policyNumber) {
        return payByPolicyRepository.findByPaymentAndPolicyNumber(paymentMonth, policyNumber);
    }

    /**
     * 증권번호별 지급수수료 - 필터 조건에 따른 동적 조회
     */
    public List<PayPaymentCommissionPolicyNumber2ByItem> searchPaymentByPolicy(
            String paymentMonth,
            String employeeCode,
            String policyNumber,
            String commissionCode) {

        if (paymentMonth != null && policyNumber != null) {
            return payByPolicyRepository.findByPaymentAndPolicyNumber(paymentMonth, policyNumber);
        }
        if (paymentMonth != null && employeeCode != null) {
            return payByPolicyRepository.findByPaymentAndEmployeeCode(paymentMonth, employeeCode);
        }
        if (paymentMonth != null && commissionCode != null) {
            return payByPolicyRepository.findByPaymentAndCommissionCode(paymentMonth, commissionCode);
        }
        if (paymentMonth != null) {
            return payByPolicyRepository.findByPayment(paymentMonth);
        }
        if (employeeCode != null) {
            return payByPolicyRepository.findByEmployeeCode(employeeCode);
        }
        return payByPolicyRepository.findAll();
    }

    // ──────────────────────────────────────────────────
    // 지급상세내역 - 수수료상세_사원
    // ──────────────────────────────────────────────────

    /**
     * 지급상세내역 - 업적년월 + 사원코드 기준 상세 조회
     */
    public List<CommissionDetailEmployee> findPaymentDetail(String performanceMonth, String employeeCode) {
        return commissionDetailEmployeeRepository.findByPerformanceMonthAndEmployeeCode(performanceMonth, employeeCode);
    }

    /**
     * 수수료건별리스트 - 업적년월 기준 조회 (조직 필터 포함)
     */
    public List<CommissionDetailEmployee> findCommissionList(String performanceMonth, String headquartersCode) {
        if (headquartersCode != null) {
            return commissionDetailEmployeeRepository.findByPerformanceMonthAndHeadquartersCode(performanceMonth, headquartersCode);
        }
        return commissionDetailEmployeeRepository.findByPerformanceMonth(performanceMonth);
    }

    // ──────────────────────────────────────────────────
    // Response 래핑 메서드
    // ──────────────────────────────────────────────────

    /**
     * 설계사별 지급수수료 - Response 래핑
     */
    public ResponsePayPaymentByItemPage searchPaymentByAgentResponse(
            String paymentMonth,
            String employeeCode,
            String commissionCode,
            int page,
            int size) {

        ResponsePayPaymentByItemPage response = new ResponsePayPaymentByItemPage();
        try {
            List<DtoPayPaymentByItem> dtos = searchPaymentByAgent(paymentMonth, employeeCode, commissionCode)
                    .stream().map(DtoPayPaymentByItem::new).toList();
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
            log.error("설계사별 지급수수료 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /**
     * 증권번호별 지급수수료 - Response 래핑
     */
    public ResponsePayPaymentByPolicyPage searchPaymentByPolicyResponse(
            String paymentMonth,
            String employeeCode,
            String policyNumber,
            String commissionCode,
            int page,
            int size) {

        ResponsePayPaymentByPolicyPage response = new ResponsePayPaymentByPolicyPage();
        try {
            List<DtoPayPaymentByPolicy> dtos = searchPaymentByPolicy(paymentMonth, employeeCode, policyNumber, commissionCode)
                    .stream().map(DtoPayPaymentByPolicy::new).toList();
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
            log.error("증권번호별 지급수수료 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /**
     * 지급상세내역 - Response 래핑
     */
    public ResponseCommissionDetailEmployeePage findPaymentDetailResponse(String performanceMonth, String employeeCode, int page, int size) {
        ResponseCommissionDetailEmployeePage response = new ResponseCommissionDetailEmployeePage();
        try {
            List<DtoCommissionDetailEmployee> dtos = findPaymentDetail(performanceMonth, employeeCode)
                    .stream().map(DtoCommissionDetailEmployee::new).toList();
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
            log.error("지급상세내역 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /**
     * 수수료건별리스트 - Response 래핑
     */
    public ResponseCommissionDetailEmployeePage findCommissionListResponse(String performanceMonth, String headquartersCode, int page, int size) {
        ResponseCommissionDetailEmployeePage response = new ResponseCommissionDetailEmployeePage();
        try {
            List<DtoCommissionDetailEmployee> dtos = findCommissionList(performanceMonth, headquartersCode)
                    .stream().map(DtoCommissionDetailEmployee::new).toList();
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
            log.error("수수료건별리스트 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }
}
