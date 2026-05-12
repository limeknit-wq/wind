package com.appdoggaebi.megaliferootback.commission.service;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionDetailEmployee;
import com.appdoggaebi.megaliferootback.commission.repository.CommissionDetailEmployeeQdslRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class CommissionDetailService {

    private final CommissionDetailEmployeeQdslRepository commissionDetailEmployeeRepository;

    /**
     * 지급상세내역 - 사원코드 + 업적년월 기준 수수료상세 조회
     */
    public List<CommissionDetailEmployee> findByEmployeeAndPerformanceMonth(String performanceMonth, String employeeCode) {
        return commissionDetailEmployeeRepository.findByPerformanceMonthAndEmployeeCode(performanceMonth, employeeCode);
    }

    /**
     * 수수료건별리스트 - 업적년월 기준 전체 수수료상세 조회
     */
    public List<CommissionDetailEmployee> findByPerformanceMonth(String performanceMonth) {
        return commissionDetailEmployeeRepository.findByPerformanceMonth(performanceMonth);
    }

    /**
     * 수수료건별리스트 - 본부코드 필터
     */
    public List<CommissionDetailEmployee> findByPerformanceMonthAndHeadquarters(String performanceMonth, String headquartersCode) {
        return commissionDetailEmployeeRepository.findByPerformanceMonthAndHeadquartersCode(performanceMonth, headquartersCode);
    }

    /**
     * 증권번호로 수수료상세 조회
     */
    public List<CommissionDetailEmployee> findByPerformanceMonthAndPolicyNumber(String performanceMonth, String policyNumber) {
        return commissionDetailEmployeeRepository.findByPerformanceMonthAndPolicyNumber(performanceMonth, policyNumber);
    }

    /**
     * 수수료구분별 조회
     */
    public List<CommissionDetailEmployee> findByPerformanceMonthAndCommissionType(
            String performanceMonth, String employeeCode, String commissionType) {
        return commissionDetailEmployeeRepository.findByPerformanceMonthAndEmployeeCodeAndCommissionType(
                performanceMonth, employeeCode, commissionType);
    }

    /**
     * 제휴사별 조회
     */
    public List<CommissionDetailEmployee> findByPerformanceMonthAndPartnerCompany(String performanceMonth, String partnerCompany) {
        return commissionDetailEmployeeRepository.findByPerformanceMonthAndPartnerCompany(performanceMonth, partnerCompany);
    }

    /**
     * 수수료내역조회(본인) - 기간별 상세
     */
    public List<CommissionDetailEmployee> findPersonalDetailHistory(String employeeCode, String startMonth, String endMonth) {
        return commissionDetailEmployeeRepository.findByEmployeeCodeAndPerformanceMonthBetween(employeeCode, startMonth, endMonth);
    }
}
