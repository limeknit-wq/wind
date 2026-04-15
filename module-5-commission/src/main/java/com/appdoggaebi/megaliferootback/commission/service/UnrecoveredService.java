package com.appdoggaebi.megaliferootback.commission.service;

import com.appdoggaebi.megaliferootback.commission.domain.dto.DtoUnrecoveredMaster;
import com.appdoggaebi.megaliferootback.commission.domain.entity.UnrecoveredMaster;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponseUnrecoveredMasterPage;
import com.appdoggaebi.megaliferootback.commission.repository.UnrecoveredMasterRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class UnrecoveredService {

    private final UnrecoveredMasterRepository unrecoveredMasterRepository;

    /**
     * 미환수관리 - 전체 목록 조회
     */
    public List<UnrecoveredMaster> findAll() {
        return unrecoveredMasterRepository.findAll();
    }

    /**
     * 미환수관리 - 미환수일자 기준 조회
     */
    public List<UnrecoveredMaster> findByUnrecoveredDate(String unrecoveredDate) {
        return unrecoveredMasterRepository.findByUnrecoveredDate(unrecoveredDate);
    }

    /**
     * 미환수관리 - 사원코드 기준 조회
     */
    public List<UnrecoveredMaster> findByEmployeeCode(String employeeCode) {
        return unrecoveredMasterRepository.findByEmployeeCode(employeeCode);
    }

    /**
     * 미환수관리 - 미환수일자 + 사원코드 기준 조회
     */
    public List<UnrecoveredMaster> findByUnrecoveredDateAndEmployeeCode(String unrecoveredDate, String employeeCode) {
        return unrecoveredMasterRepository.findByUnrecoveredDateAndEmployeeCode(unrecoveredDate, employeeCode);
    }

    /**
     * 미환수관리 - 본부코드 + 미환수일자 기준 조회
     */
    public List<UnrecoveredMaster> findByHeadquartersAndDate(String headquartersCode, String unrecoveredDate) {
        return unrecoveredMasterRepository.findByHeadquartersCodeAndUnrecoveredDate(headquartersCode, unrecoveredDate);
    }

    /**
     * 미환수관리 - 사원별 기간 조회
     */
    public List<UnrecoveredMaster> findByEmployeeAndDateRange(String employeeCode, String startDate, String endDate) {
        return unrecoveredMasterRepository.findByEmployeeCodeAndUnrecoveredDateBetween(employeeCode, startDate, endDate);
    }

    /**
     * 미환수관리 - 필터 조건에 따른 동적 조회
     */
    public List<UnrecoveredMaster> search(
            String unrecoveredDate,
            String employeeCode,
            String headquartersCode) {

        if (unrecoveredDate != null && employeeCode != null) {
            return unrecoveredMasterRepository.findByUnrecoveredDateAndEmployeeCode(unrecoveredDate, employeeCode);
        }
        if (headquartersCode != null && unrecoveredDate != null) {
            return unrecoveredMasterRepository.findByHeadquartersCodeAndUnrecoveredDate(headquartersCode, unrecoveredDate);
        }
        if (unrecoveredDate != null) {
            return unrecoveredMasterRepository.findByUnrecoveredDate(unrecoveredDate);
        }
        if (employeeCode != null) {
            return unrecoveredMasterRepository.findByEmployeeCode(employeeCode);
        }
        return unrecoveredMasterRepository.findAll();
    }

    /**
     * 미환수관리 - Response 래핑
     */
    public ResponseUnrecoveredMasterPage searchResponse(
            String unrecoveredDate,
            String employeeCode,
            String headquartersCode,
            int page,
            int size) {

        ResponseUnrecoveredMasterPage response = new ResponseUnrecoveredMasterPage();
        try {
            List<DtoUnrecoveredMaster> dtos = search(unrecoveredDate, employeeCode, headquartersCode)
                    .stream().map(DtoUnrecoveredMaster::new).toList();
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
            log.error("미환수 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }
}
