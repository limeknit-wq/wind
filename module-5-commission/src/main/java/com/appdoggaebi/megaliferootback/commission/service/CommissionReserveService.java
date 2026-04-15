package com.appdoggaebi.megaliferootback.commission.service;

import com.appdoggaebi.megaliferootback.commission.domain.dto.DtoCommissionAccumulation;
import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionAccumulation;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponseCommissionAccumulationPage;
import com.appdoggaebi.megaliferootback.commission.repository.CommissionAccumulationRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class CommissionReserveService {

    private final CommissionAccumulationRepository commissionAccumulationRepository;

    /**
     * 적립금관리 - 전체 목록 조회
     */
    public List<CommissionAccumulation> findAll() {
        return commissionAccumulationRepository.findAll();
    }

    /**
     * 적립금관리 - 적립일자 기준 조회
     */
    public List<CommissionAccumulation> findByAccumulationDate(String accumulationDate) {
        return commissionAccumulationRepository.findByAccumulationDate(accumulationDate);
    }

    /**
     * 적립금관리 - 사원코드 기준 조회
     */
    public List<CommissionAccumulation> findByEmployeeCode(String employeeCode) {
        return commissionAccumulationRepository.findByEmployeeCode(employeeCode);
    }

    /**
     * 적립금관리 - 적립일자 + 사원코드 기준 조회
     */
    public List<CommissionAccumulation> findByAccumulationDateAndEmployeeCode(String accumulationDate, String employeeCode) {
        return commissionAccumulationRepository.findByAccumulationDateAndEmployeeCode(accumulationDate, employeeCode);
    }

    /**
     * 적립금관리 - 적립구분별 조회
     */
    public List<CommissionAccumulation> findByAccumulationDateAndType(String accumulationDate, String accumulationType) {
        return commissionAccumulationRepository.findByAccumulationDateAndAccumulationType(accumulationDate, accumulationType);
    }

    /**
     * 적립금관리 - 사원별 기간 조회
     */
    public List<CommissionAccumulation> findByEmployeeAndDateRange(String employeeCode, String startDate, String endDate) {
        return commissionAccumulationRepository.findByEmployeeCodeAndAccumulationDateBetween(employeeCode, startDate, endDate);
    }

    /**
     * 적립금관리 - 본부코드 + 적립일자 기준 조회
     */
    public List<CommissionAccumulation> findByHeadquartersAndDate(String headquartersCode, String accumulationDate) {
        return commissionAccumulationRepository.findByHeadquartersCodeAndAccumulationDate(headquartersCode, accumulationDate);
    }

    /**
     * 적립금관리 - 필터 조건에 따른 동적 조회
     */
    public List<CommissionAccumulation> search(
            String accumulationDate,
            String employeeCode,
            String accumulationType,
            String headquartersCode) {

        if (accumulationDate != null && employeeCode != null) {
            return commissionAccumulationRepository.findByAccumulationDateAndEmployeeCode(accumulationDate, employeeCode);
        }
        if (accumulationDate != null && accumulationType != null) {
            return commissionAccumulationRepository.findByAccumulationDateAndAccumulationType(accumulationDate, accumulationType);
        }
        if (headquartersCode != null && accumulationDate != null) {
            return commissionAccumulationRepository.findByHeadquartersCodeAndAccumulationDate(headquartersCode, accumulationDate);
        }
        if (accumulationDate != null) {
            return commissionAccumulationRepository.findByAccumulationDate(accumulationDate);
        }
        if (employeeCode != null) {
            return commissionAccumulationRepository.findByEmployeeCode(employeeCode);
        }
        return commissionAccumulationRepository.findAll();
    }

    /**
     * 적립금관리 - Response 래핑
     */
    public ResponseCommissionAccumulationPage searchResponse(
            String accumulationDate,
            String employeeCode,
            String accumulationType,
            String headquartersCode,
            int page,
            int size) {

        ResponseCommissionAccumulationPage response = new ResponseCommissionAccumulationPage();
        try {
            List<DtoCommissionAccumulation> dtos = search(accumulationDate, employeeCode, accumulationType, headquartersCode)
                    .stream().map(DtoCommissionAccumulation::new).toList();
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
            log.error("적립금 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }
}
