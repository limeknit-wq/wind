package com.appdoggaebi.megaliferootback.commission.service;

import com.appdoggaebi.megaliferootback.commission.domain.dto.Dto2_UnrecoveredMaster;
import com.appdoggaebi.megaliferootback.commission.domain.entity.PayUnrecoveredMaster;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponseUnrecoveredMasterPage;
import com.appdoggaebi.megaliferootback.commission.repository.PayUnrecoveredMasterQdslRepository;
import com.appdoggaebi.megaliferootback.common.service.OrgFilterService;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingEmployeeMaster;
import com.appdoggaebi.megaliferootback.system.service.ClosingDataCacheService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.*;
import java.util.stream.Collectors;

/**
 * 미환수관리 — Pay_미환수마스터 테이블 기준 (SP P_경리회계_미환수관리조회와 동일)
 */
@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class UnrecoveredService {

    private final PayUnrecoveredMasterQdslRepository payUnrecoveredRepository;
    private final ClosingDataCacheService closingDataCacheService;
    private final OrgFilterService orgFilterService;

    /**
     * 미환수 요약 - 사원별 최신행 + 건수/전월금액/당월환수금액/당월미환수잔액 계산
     */
    public ResponseUnrecoveredMasterPage searchSummaryResponse(
            String paymentMonth, String storeCode, String employeeCode,
            int page, int size) {

        ResponseUnrecoveredMasterPage response = new ResponseUnrecoveredMasterPage();
        try {
            long t0 = System.currentTimeMillis();

            Set<String> orgEmployeeCodes = null;
            if (storeCode != null && !storeCode.isBlank()) {
                orgEmployeeCodes = orgFilterService.getOrgEmployeeCodes(storeCode);
            }

            List<PayUnrecoveredMaster> allRows;
            if (employeeCode != null) {
                allRows = payUnrecoveredRepository.search(null, paymentMonth, employeeCode, false);
            } else {
                allRows = payUnrecoveredRepository.search(null, paymentMonth, null, false);
            }

            if (orgEmployeeCodes != null) {
                Set<String> empCodes = orgEmployeeCodes;
                allRows = allRows.stream()
                        .filter(r -> empCodes.contains(r.getEmployeeCode()))
                        .collect(Collectors.toList());
            }

            // 사원별 그룹핑 → 요약행
            Map<String, List<PayUnrecoveredMaster>> grouped = allRows.stream()
                    .collect(Collectors.groupingBy(PayUnrecoveredMaster::getEmployeeCode,
                            LinkedHashMap::new, Collectors.toList()));

            List<Dto2_UnrecoveredMaster> dtos = new ArrayList<>();
            for (var entry : grouped.entrySet()) {
                List<PayUnrecoveredMaster> rows = entry.getValue();
                rows.sort(Comparator.comparing(r -> r.getPayment() != null ? r.getPayment() : ""));

                // 전월금액 = 마지막행 이전 누적, 당월환수금액 = 전체 환수합, 당월미환수잔액 = 전체 누적
                long totalRefund = 0;
                long totalCurrent = 0;
                long prevAmount = 0;
                for (int i = 0; i < rows.size(); i++) {
                    PayUnrecoveredMaster r = rows.get(i);
                    long refund = r.getRefundAmount() != null ? r.getRefundAmount() : 0;
                    long current = r.getCurrentMonthAmount() != null ? r.getCurrentMonthAmount() : 0;
                    totalRefund += refund;
                    totalCurrent += current;
                    if (i < rows.size() - 1) {
                        prevAmount += current;
                    }
                }

                PayUnrecoveredMaster latest = rows.get(rows.size() - 1);
                Dto2_UnrecoveredMaster dto = new Dto2_UnrecoveredMaster(latest);
                dto.setCount(rows.size());
                // 요약에서는 전월금액/당월환수금액/당월미환수잔액 매핑
                dto.setPreviousDayAmount(latest.getPreviousMonthAmount());
                dto.setRefundAmount(totalRefund);
                dto.setCurrentDayAmount(totalCurrent);
                dtos.add(dto);
            }

            enrichNames(dtos);
            log.info("[PERF-UNRETURNED-SUMMARY] 조회: {}ms, {}건", System.currentTimeMillis() - t0, dtos.size());
            applyPagination(response, dtos, page, size);
        } catch (Exception e) {
            log.error("미환수 요약 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /**
     * 미환수 상세 - 특정 사원 전체 이력, 내림차순 정렬
     */
    public ResponseUnrecoveredMasterPage searchDetailResponse(
            String employeeCode, String startDate, String endDate,
            int page, int size) {

        ResponseUnrecoveredMasterPage response = new ResponseUnrecoveredMasterPage();
        try {
            long t0 = System.currentTimeMillis();

            List<PayUnrecoveredMaster> allRows = payUnrecoveredRepository.search(
                    null, null, employeeCode, false);

            List<Dto2_UnrecoveredMaster> dtos = allRows.stream()
                    .map(Dto2_UnrecoveredMaster::new).collect(Collectors.toList());

            // 기간 필터
            if (startDate != null && endDate != null) {
                dtos = dtos.stream()
                        .filter(d -> d.getUnrecoveredDate() != null
                                && d.getUnrecoveredDate().compareTo(startDate) >= 0
                                && d.getUnrecoveredDate().compareTo(endDate) <= 0)
                        .collect(Collectors.toList());
            }

            // 내림차순 정렬 (최신이 위)
            dtos.sort((a, b) -> {
                String da = a.getUnrecoveredDate() != null ? a.getUnrecoveredDate() : "";
                String db = b.getUnrecoveredDate() != null ? b.getUnrecoveredDate() : "";
                return db.compareTo(da);
            });

            enrichNames(dtos);
            log.info("[PERF-UNRETURNED-DETAIL] 조회: {}ms, {}건", System.currentTimeMillis() - t0, dtos.size());
            applyPagination(response, dtos, page, size);
        } catch (Exception e) {
            log.error("미환수 상세 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /**
     * @deprecated 하위 호환용 — searchSummaryResponse/searchDetailResponse 사용 권장
     */
    @Deprecated
    public ResponseUnrecoveredMasterPage searchResponse(
            String paymentMonth, String employeeCode, String headquartersCode,
            int page, int size) {
        if (employeeCode != null) {
            return searchDetailResponse(employeeCode, null, null, page, size);
        }
        return searchSummaryResponse(paymentMonth, headquartersCode, null, page, size);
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
