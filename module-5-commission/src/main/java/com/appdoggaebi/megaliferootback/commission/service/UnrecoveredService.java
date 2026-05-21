package com.appdoggaebi.megaliferootback.commission.service;

import com.appdoggaebi.megaliferootback.commission.domain.dto.Dto2_UnrecoveredMaster;
import com.appdoggaebi.megaliferootback.commission.domain.entity.UnrecoveredMaster;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponseUnrecoveredMasterPage;
import com.appdoggaebi.megaliferootback.commission.repository.UnrecoveredMasterQdslRepository;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingEmployeeMaster;
import com.appdoggaebi.megaliferootback.system.service.ClosingDataCacheService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.*;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class UnrecoveredService {

    private final UnrecoveredMasterQdslRepository unrecoveredMasterRepository;
    private final ClosingDataCacheService closingDataCacheService;

    /**
     * 미환수관리 - 누적 조회 (기준일자 이하 전체)
     * MegaNet SP(PayRedemptionF_s)와 동일: 미환수일자 <= 기준일자
     */
    public List<UnrecoveredMaster> search(
            String unrecoveredDate,
            String employeeCode,
            String headquartersCode) {

        if (employeeCode != null) {
            return unrecoveredMasterRepository.search(null, null, null, null, employeeCode, null, false);
        }
        if (unrecoveredDate != null) {
            return unrecoveredMasterRepository.search(null, unrecoveredDate, null, null, null, headquartersCode, false);
        }
        return unrecoveredMasterRepository.search(null, null, null, null, null, null, false);
    }

    /**
     * 미환수관리 - Response 래핑 (사원별 최신 행만 반환)
     *
     * 조직 필터: SY_마감_사원마스터 서브쿼리로 DB 레벨에서 처리
     * WHERE 사원코드 IN (SELECT 사원코드 FROM SY_마감_사원마스터
     *   WHERE 업적년월=:latestMonth AND 직상점포코드 IN (:orgStoreCodes))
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

            if (employeeCode != null) {
                // 사원 특정 조회 — 전체 이력
                latestRows = unrecoveredMasterRepository.search(null, null, null, null, employeeCode, null, false);
            } else if (unrecoveredDate != null) {
                // 누적 조회 — 사원별 최신행 (DB 서브쿼리)
                if (headquartersCode != null && !headquartersCode.isBlank()) {
                    // 조직 필터: SY_마감_사원마스터 서브쿼리
                    Set<String> orgStoreCodes = closingDataCacheService.getOrgStoreCodes(headquartersCode);
                    String latestMonth = closingDataCacheService.getLatestMonth();
                    latestRows = unrecoveredMasterRepository.searchWithOrgSubquery(
                            unrecoveredDate, orgStoreCodes, latestMonth, true);
                } else {
                    latestRows = unrecoveredMasterRepository.search(null, unrecoveredDate, null, null, null, null, true);
                }
            } else {
                // 날짜 없으면 전체 → 사원별 최신 (Java fallback — 서브쿼리용 dateLoe 없음)
                List<UnrecoveredMaster> all = unrecoveredMasterRepository.search(null, null, null, null, null, null, false);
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
        Map<String, SyClosingEmployeeMaster> empMap = closingDataCacheService.getEmployeeMap();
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
