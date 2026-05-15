package com.appdoggaebi.megaliferootback.commission.service;

import com.appdoggaebi.megaliferootback.commission.domain.dto.Dto2_UnrecoveredMaster;
import com.appdoggaebi.megaliferootback.commission.domain.entity.UnrecoveredMaster;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponseUnrecoveredMasterPage;
import com.appdoggaebi.megaliferootback.commission.repository.UnrecoveredMasterQdslRepository;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingEmployeeMaster;
import com.appdoggaebi.megaliferootback.system.repository.SyClosingEmployeeMasterQdslRepository;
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
public class UnrecoveredService {

    private final UnrecoveredMasterQdslRepository unrecoveredMasterRepository;
    private final SyClosingEmployeeMasterQdslRepository syClosingEmployeeMasterRepository;

    /**
     * 미환수관리 - 누적 조회 (기준일자 이하 전체)
     * MegaNet SP(PayRedemptionF_s)와 동일: 미환수일자 <= 기준일자
     */
    public List<UnrecoveredMaster> search(
            String unrecoveredDate,
            String employeeCode,
            String headquartersCode) {

        if (employeeCode != null) {
            return unrecoveredMasterRepository.search(null, employeeCode, null);
        }
        if (headquartersCode != null && unrecoveredDate != null) {
            return unrecoveredMasterRepository.searchLoe(unrecoveredDate, headquartersCode);
        }
        if (unrecoveredDate != null) {
            return unrecoveredMasterRepository.searchLoe(unrecoveredDate, null);
        }
        return unrecoveredMasterRepository.search(null, null, null);
    }

    /**
     * 미환수관리 - Response 래핑 (사원별 최신 행만 반환)
     */
    public ResponseUnrecoveredMasterPage searchResponse(
            String unrecoveredDate,
            String employeeCode,
            String headquartersCode,
            int page,
            int size) {

        ResponseUnrecoveredMasterPage response = new ResponseUnrecoveredMasterPage();
        try {
            long t0 = System.currentTimeMillis();
            List<UnrecoveredMaster> latestRows;

            // 사원별 최신행을 DB 서브쿼리로 직접 조회
            if (employeeCode != null) {
                latestRows = unrecoveredMasterRepository.search(null, employeeCode, null);
            } else if (headquartersCode != null && unrecoveredDate != null) {
                latestRows = unrecoveredMasterRepository.findLatestPerEmployeeLoeByHq(headquartersCode, unrecoveredDate);
            } else if (unrecoveredDate != null) {
                latestRows = unrecoveredMasterRepository.findLatestPerEmployeeLoe(unrecoveredDate);
            } else {
                List<UnrecoveredMaster> all = unrecoveredMasterRepository.search(null, null, null);
                Map<String, UnrecoveredMaster> latestByEmployee = new LinkedHashMap<>();
                for (UnrecoveredMaster um : all) {
                    String key = um.getEmployeeCode();
                    UnrecoveredMaster existing = latestByEmployee.get(key);
                    if (existing == null || um.getUnrecoveredDate().compareTo(existing.getUnrecoveredDate()) > 0) {
                        latestByEmployee.put(key, um);
                    }
                }
                latestRows = new ArrayList<>(latestByEmployee.values());
            }

            List<Dto2_UnrecoveredMaster> dtos = latestRows.stream()
                    .map(Dto2_UnrecoveredMaster::new).toList();
            enrichUnrecoveredNames(dtos);
            log.info("[PERF-UNRETURNED] 조회: {}ms, {}건", System.currentTimeMillis() - t0, dtos.size());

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

    private void enrichUnrecoveredNames(List<Dto2_UnrecoveredMaster> dtos) {
        if (dtos.isEmpty()) return;
        String latestMonth = syClosingEmployeeMasterRepository.findMaxPerformanceMonth();
        if (latestMonth == null) latestMonth = "202604";
        Set<String> empCodes = dtos.stream().map(Dto2_UnrecoveredMaster::getEmployeeCode).collect(Collectors.toSet());
        List<String> codeList = new ArrayList<>(empCodes);
        Map<String, SyClosingEmployeeMaster> empMap = new HashMap<>();
        for (int i = 0; i < codeList.size(); i += 2000) {
            List<String> chunk = codeList.subList(i, Math.min(i + 2000, codeList.size()));
            syClosingEmployeeMasterRepository.search(latestMonth, null, chunk, null)
                    .forEach(e -> empMap.put(e.getEmployeeCode(), e));
        }
        for (Dto2_UnrecoveredMaster dto : dtos) {
            SyClosingEmployeeMaster emp = empMap.get(dto.getEmployeeCode());
            if (emp != null) {
                dto.setEmployeeName(emp.getEmployeeName());
                dto.setHeadquartersName(emp.getHeadquartersName());
                dto.setBranchName(emp.getSubBranchName());
                dto.setSubBranchName(emp.getSubBranchName());
            }
        }
    }
}
