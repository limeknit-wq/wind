package com.appdoggaebi.megaliferootback.commission.service;

import com.appdoggaebi.megaliferootback.commission.domain.dto.Dto1_CommissionAccumulation;
import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionAccumulation;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponseCommissionAccumulationPage;
import com.appdoggaebi.megaliferootback.commission.repository.CommissionAccumulationQdslRepository;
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
public class CommissionReserveService {

    private final CommissionAccumulationQdslRepository commissionAccumulationRepository;
    private final SyClosingEmployeeMasterQdslRepository syClosingEmployeeMasterRepository;

    /**
     * 적립금관리 - 누적 조회 (기준일자 이하 전체 -> 사원별 최신 잔액)
     * MegaNet SP(PaySavingF_s)와 동일: 적립일자 <= 기준일자, 사원별 GROUP BY
     */
    public List<CommissionAccumulation> search(
            String accumulationDate,
            String employeeCode,
            String accumulationType,
            String headquartersCode) {

        if (employeeCode != null) {
            return commissionAccumulationRepository.search(null, employeeCode, null, null);
        }
        if (headquartersCode != null && accumulationDate != null) {
            return commissionAccumulationRepository.searchLoe(accumulationDate, headquartersCode);
        }
        if (accumulationDate != null) {
            return commissionAccumulationRepository.searchLoe(accumulationDate, null);
        }
        return commissionAccumulationRepository.search(null, null, null, null);
    }

    /**
     * 적립금관리 - Response 래핑 (사원별 최신 행만 반환)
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
            long t0 = System.currentTimeMillis();
            List<CommissionAccumulation> latestRows;

            // 사원별 최신행을 DB 서브쿼리로 직접 조회 (Java groupBy 대체)
            if (employeeCode != null) {
                latestRows = commissionAccumulationRepository.search(null, employeeCode, null, null);
            } else if (headquartersCode != null && accumulationDate != null) {
                latestRows = commissionAccumulationRepository.findLatestPerEmployeeLoeByHq(headquartersCode, accumulationDate);
            } else if (accumulationDate != null) {
                latestRows = commissionAccumulationRepository.findLatestPerEmployeeLoe(accumulationDate);
            } else {
                // 날짜 없으면 기존 방식 (전체 -> 사원별 최신)
                List<CommissionAccumulation> all = commissionAccumulationRepository.search(null, null, null, null);
                Map<String, CommissionAccumulation> latestByEmployee = new LinkedHashMap<>();
                for (CommissionAccumulation ca : all) {
                    String key = ca.getEmployeeCode();
                    CommissionAccumulation existing = latestByEmployee.get(key);
                    if (existing == null || ca.getAccumulationDate().compareTo(existing.getAccumulationDate()) > 0) {
                        latestByEmployee.put(key, ca);
                    }
                }
                latestRows = new ArrayList<>(latestByEmployee.values());
            }

            List<Dto1_CommissionAccumulation> dtos = latestRows.stream()
                    .map(Dto1_CommissionAccumulation::new).toList();
            enrichAccumulationNames(dtos);
            log.info("[PERF-RESERVE] 조회: {}ms, {}건", System.currentTimeMillis() - t0, dtos.size());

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

    private void enrichAccumulationNames(List<Dto1_CommissionAccumulation> dtos) {
        if (dtos.isEmpty()) return;
        String latestMonth = syClosingEmployeeMasterRepository.findMaxPerformanceMonth();
        if (latestMonth == null) latestMonth = "202604";
        Set<String> empCodes = dtos.stream().map(Dto1_CommissionAccumulation::getEmployeeCode).collect(Collectors.toSet());
        List<String> codeList = new ArrayList<>(empCodes);
        Map<String, SyClosingEmployeeMaster> empMap = new HashMap<>();
        for (int i = 0; i < codeList.size(); i += 2000) {
            List<String> chunk = codeList.subList(i, Math.min(i + 2000, codeList.size()));
            syClosingEmployeeMasterRepository.search(latestMonth, null, chunk, null)
                    .forEach(e -> empMap.put(e.getEmployeeCode(), e));
        }
        for (Dto1_CommissionAccumulation dto : dtos) {
            SyClosingEmployeeMaster emp = empMap.get(dto.getEmployeeCode());
            if (emp != null) {
                dto.setEmployeeName(emp.getEmployeeName());
                dto.setHeadquartersName(emp.getHeadquartersName());
                dto.setBranchName(emp.getSubBranchName());
                dto.setSubBranchName(emp.getSubBranchName());
                dto.setCenterName(emp.getName());
                dto.setTeamName(emp.getTeamName());
            }
        }
    }
}
