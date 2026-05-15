package com.appdoggaebi.megaliferootback.hr.service;

import com.appdoggaebi.megaliferootback.hr.domain.dto.Dto4_EmployeeSJInsuranceManagement;
import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeSJInsuranceManagement;
import com.appdoggaebi.megaliferootback.hr.domain.response.ResponseEmployeeSJInsuranceManagementPage;
import com.appdoggaebi.megaliferootback.hr.repository.EmployeeSJInsuranceManagementQdslRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class EmployeeSJInsuranceManagementService {

    private final EmployeeSJInsuranceManagementQdslRepository repository;

    /**
     * 4대보험관리 목록 조회 (필터 조건 적용)
     */
    public List<EmployeeSJInsuranceManagement> findAll(String employeeCode,
                                                         String category,
                                                         String progressStatus) {
        return repository.search(employeeCode, category, progressStatus);
    }

    /**
     * 4대보험관리 목록 조회 (Response)
     */
    public ResponseEmployeeSJInsuranceManagementPage findResponse(String employeeCode,
                                                                     String category,
                                                                     String progressStatus,
                                                                     int page, int size) {
        ResponseEmployeeSJInsuranceManagementPage response = new ResponseEmployeeSJInsuranceManagementPage();
        try {
            List<Dto4_EmployeeSJInsuranceManagement> dtos = findAll(employeeCode, category, progressStatus)
                    .stream().map(Dto4_EmployeeSJInsuranceManagement::new).toList();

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
            log.error("4대보험관리 목록 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }
}
