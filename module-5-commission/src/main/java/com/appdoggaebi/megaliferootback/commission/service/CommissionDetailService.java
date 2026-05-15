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
        return commissionDetailEmployeeRepository.search(performanceMonth, null, employeeCode, null, null, null);
    }

    /**
     * 수수료건별리스트 - 업적년월 기준 전체 수수료상세 조회
     */
    public List<CommissionDetailEmployee> findByPerformanceMonth(String performanceMonth) {
        return commissionDetailEmployeeRepository.search(performanceMonth, null, null, null, null, null);
    }

    /**
     * 수수료건별리스트 - 본부코드 필터
     */
    public List<CommissionDetailEmployee> findByPerformanceMonthAndHeadquarters(String performanceMonth, String headquartersCode) {
        return commissionDetailEmployeeRepository.search(performanceMonth, headquartersCode, null, null, null, null);
    }

    /**
     * 증권번호로 수수료상세 조회
     */
    public List<CommissionDetailEmployee> findByPerformanceMonthAndPolicyNumber(String performanceMonth, String policyNumber) {
        return commissionDetailEmployeeRepository.search(performanceMonth, null, null, null, null, policyNumber);
    }

    /**
     * 수수료구분별 조회 — search()는 commissionType을 직접 지원하지 않으므로 search 후 필터
     * (특수 케이스: search의 partnerCompany에 commissionType을 넘기는 것은 의미가 다르므로 별도 처리)
     */
    public List<CommissionDetailEmployee> findByPerformanceMonthAndCommissionType(
            String performanceMonth, String employeeCode, String commissionType) {
        // search 에서 모든 필터 가능하도록 employeeCode 기반 조회 후 commissionType Java 필터
        List<CommissionDetailEmployee> results = commissionDetailEmployeeRepository.search(
                performanceMonth, null, employeeCode, null, null, null);
        if (commissionType != null) {
            return results.stream()
                    .filter(e -> commissionType.equals(e.getCommissionType()))
                    .toList();
        }
        return results;
    }

    /**
     * 제휴사별 조회
     */
    public List<CommissionDetailEmployee> findByPerformanceMonthAndPartnerCompany(String performanceMonth, String partnerCompany) {
        return commissionDetailEmployeeRepository.search(performanceMonth, null, null, partnerCompany, null, null);
    }

    /**
     * 수수료내역조회(본인) - 기간별 상세
     */
    public List<CommissionDetailEmployee> findPersonalDetailHistory(String employeeCode, String startMonth, String endMonth) {
        return commissionDetailEmployeeRepository.searchByRange(employeeCode, startMonth, endMonth);
    }
}
