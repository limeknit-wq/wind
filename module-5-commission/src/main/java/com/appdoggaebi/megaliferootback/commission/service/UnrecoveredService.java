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

import java.util.ArrayList;
import java.util.Comparator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.stream.Collectors;

/**
 * 미환수관리 — 미환수마스터 테이블 기준 (MegaNet SAZ 응답과 동일 테이블)
 * SAZ 컬럼: 미환수일자, 전일금액, 환수금액, 당일금액, 본부코드
 */
@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class UnrecoveredService {

    private final UnrecoveredMasterQdslRepository unrecoveredRepository;
    private final ClosingDataCacheService closingDataCacheService;

    /**
     * 미환수 요약 + 상세 — 사원별 요약행(content) + 전체 개별 row(details) 를 한번에 반환
     * 프론트에서 사원 클릭 시 details에서 필터링하므로 별도 API 호출 불필요
     */
    public ResponseUnrecoveredMasterPage searchSummaryResponse(
            String paymentMonth, String storeCode, String employeeCode,
            int page, int size) {

        ResponseUnrecoveredMasterPage response = new ResponseUnrecoveredMasterPage();
        try {
            long t0 = System.currentTimeMillis();

            // 미환수마스터: 미환수일자 <= paymentMonth + 조직필터(DB 서브쿼리)
            storeCode = closingDataCacheService.resolveStoreCode(storeCode); // 메가라이프 전용 모드 안전망
            Set<String> orgStoreCodes = null;
            String latestMonth = null;
            if (storeCode != null && !storeCode.isBlank()) {
                orgStoreCodes = closingDataCacheService.getOrgStoreCodes(storeCode);
                latestMonth = closingDataCacheService.getLatestMonth();
            }
            List<UnrecoveredMaster> allRows = unrecoveredRepository.search(
                    null, paymentMonth, null, null, employeeCode, null, false,
                    orgStoreCodes, latestMonth);

            // 개별 row → details (내림차순)
            List<Dto2_UnrecoveredMaster> details = new ArrayList<>(allRows.size());
            for (UnrecoveredMaster r : allRows) {
                details.add(new Dto2_UnrecoveredMaster(r));
            }
            details.sort((a, b) -> {
                String da = a.getUnrecoveredDate() != null ? a.getUnrecoveredDate() : "";
                String db = b.getUnrecoveredDate() != null ? b.getUnrecoveredDate() : "";
                return db.compareTo(da);
            });

            // 사원별 그룹핑 → 요약행
            Map<String, List<UnrecoveredMaster>> grouped = allRows.stream()
                    .collect(Collectors.groupingBy(UnrecoveredMaster::getEmployeeCode,
                            LinkedHashMap::new, Collectors.toList()));

            List<Dto2_UnrecoveredMaster> dtos = new ArrayList<>();
            for (var entry : grouped.entrySet()) {
                List<UnrecoveredMaster> rows = entry.getValue();
                rows.sort(Comparator.comparing(r -> r.getUnrecoveredDate() != null ? r.getUnrecoveredDate() : ""));

                UnrecoveredMaster latest = rows.get(rows.size() - 1);
                Dto2_UnrecoveredMaster dto = new Dto2_UnrecoveredMaster();
                dto.setEmployeeCode(latest.getEmployeeCode());
                dto.setUnrecoveredDate(latest.getUnrecoveredDate());
                dto.setCount(rows.size());
                dto.setPreviousDayAmount(latest.getPreviousDayAmount() != null ? latest.getPreviousDayAmount() : 0);
                dto.setRefundAmount(latest.getRefundAmount() != null ? latest.getRefundAmount() : 0);
                dto.setCurrentDayAmount(latest.getCurrentDayAmount() != null ? latest.getCurrentDayAmount() : 0);
                dtos.add(dto);
            }

            enrichNames(dtos);
            enrichNames(details);
            log.info("[PERF-UNRETURNED] 조회: {}ms, 요약={}건, 상세={}건",
                    System.currentTimeMillis() - t0, dtos.size(), details.size());
            applyPagination(response, dtos, page, size);
            response.setDetails(details);
        } catch (Exception e) {
            log.error("미환수 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    private void applyPagination(ResponseUnrecoveredMasterPage response,
                                 List<Dto2_UnrecoveredMaster> dtos, int page, int size) {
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
    }

    private void enrichNames(List<Dto2_UnrecoveredMaster> dtos) {
        if (dtos.isEmpty()) return;
        Map<String, SyClosingEmployeeMaster> empMap = closingDataCacheService.getEmployeeMap();
        for (Dto2_UnrecoveredMaster dto : dtos) {
            SyClosingEmployeeMaster emp = empMap.get(dto.getEmployeeCode());
            if (emp != null) {
                dto.setEmployeeName(emp.getEmployeeName());
                dto.setHeadquartersName(emp.getBusinessUnitName());
                dto.setBranchName(emp.getHeadquartersName());
                dto.setSubBranchName(emp.getSubBranchName());
            }
        }
    }
}
