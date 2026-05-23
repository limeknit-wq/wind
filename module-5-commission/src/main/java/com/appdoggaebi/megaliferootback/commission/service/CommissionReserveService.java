package com.appdoggaebi.megaliferootback.commission.service;

import com.appdoggaebi.megaliferootback.commission.domain.dto.Dto1_CommissionAccumulation;
import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionAccumulation;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponseCommissionAccumulationPage;
import com.appdoggaebi.megaliferootback.commission.repository.CommissionAccumulationQdslRepository;
import com.appdoggaebi.megaliferootback.common.service.OrgFilterService;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingEmployeeMaster;
import com.appdoggaebi.megaliferootback.system.service.ClosingDataCacheService;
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
    private final ClosingDataCacheService closingDataCacheService;
    private final OrgFilterService orgFilterService;

    /**
     * 적립금관리 - 요약 조회 (사원별 최신행 + 전월잔액/당월잔액/건수 계산)
     */
    public ResponseCommissionAccumulationPage searchSummaryResponse(
            String accumulationDate,
            String storeCode,
            String employeeCode,
            String accumulationType,
            int page, int size) {

        ResponseCommissionAccumulationPage response = new ResponseCommissionAccumulationPage();
        try {
            long t0 = System.currentTimeMillis();

            // 조직필터로 사원코드 Set 조회
            Set<String> orgEmployeeCodes = null;
            if (storeCode != null && !storeCode.isBlank()) {
                orgEmployeeCodes = orgFilterService.getOrgEmployeeCodes(storeCode);
            }

            // 사원별 전체 이력 조회 (accumulationDate 이하)
            List<CommissionAccumulation> allRows;
            if (employeeCode != null) {
                allRows = commissionAccumulationRepository.search(null, accumulationDate, null, null, employeeCode, accumulationType, null, false);
            } else {
                allRows = commissionAccumulationRepository.search(null, accumulationDate, null, null, null, accumulationType, null, false);
            }

            // 조직필터 적용
            if (orgEmployeeCodes != null) {
                Set<String> empCodes = orgEmployeeCodes;
                allRows = allRows.stream()
                        .filter(r -> empCodes.contains(r.getEmployeeCode()))
                        .collect(Collectors.toList());
            }

            // 사원+적립구분별 그룹핑 → 요약행 생성
            Map<String, List<CommissionAccumulation>> grouped = allRows.stream()
                    .collect(Collectors.groupingBy(
                            r -> r.getEmployeeCode() + "|" + r.getAccumulationType(),
                            LinkedHashMap::new, Collectors.toList()));

            List<Dto1_CommissionAccumulation> dtos = new ArrayList<>();
            for (Map.Entry<String, List<CommissionAccumulation>> entry : grouped.entrySet()) {
                List<CommissionAccumulation> rows = entry.getValue();
                // 적립일자 오름차순 정렬
                rows.sort(Comparator.comparing(CommissionAccumulation::getAccumulationDate));

                // 전월잔액 = 마지막 행 이전까지 누적합, 당월잔액 = 전체 누적합
                long totalSum = 0;
                long prevSum = 0;
                for (int i = 0; i < rows.size(); i++) {
                    int amt = rows.get(i).getAmount() != null ? rows.get(i).getAmount() : 0;
                    if (i < rows.size() - 1) {
                        prevSum += amt;
                    }
                    totalSum += amt;
                }

                // 마지막 행 기준 DTO
                CommissionAccumulation latest = rows.get(rows.size() - 1);
                Dto1_CommissionAccumulation dto = new Dto1_CommissionAccumulation(latest);
                dto.setPreviousMonthBalance(prevSum);
                dto.setCurrentMonthBalance(totalSum);
                dto.setCount(rows.size());
                dtos.add(dto);
            }

            enrichAccumulationNames(dtos);
            log.info("[PERF-RESERVE-SUMMARY] 조회: {}ms, {}건", System.currentTimeMillis() - t0, dtos.size());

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
            log.error("적립금 요약 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /**
     * 적립금관리 - 상세 조회 (특정 사원의 전체 이력 + 전월잔액/당월잔액 행별 계산)
     * 적립일자 내림차순 정렬
     */
    public ResponseCommissionAccumulationPage searchDetailResponse(
            String employeeCode,
            String accumulationType,
            String startDate,
            String endDate,
            int page, int size) {

        ResponseCommissionAccumulationPage response = new ResponseCommissionAccumulationPage();
        try {
            long t0 = System.currentTimeMillis();

            // 사원의 전체 이력 조회
            List<CommissionAccumulation> allRows = commissionAccumulationRepository.search(
                    null, null, null, null, employeeCode, accumulationType, null, false);

            // 적립일자 오름차순 정렬 → 누적합 계산
            allRows.sort(Comparator.comparing(CommissionAccumulation::getAccumulationDate));

            List<Dto1_CommissionAccumulation> dtos = new ArrayList<>();
            long cumulativeSum = 0;
            for (CommissionAccumulation row : allRows) {
                Dto1_CommissionAccumulation dto = new Dto1_CommissionAccumulation(row);
                int amt = row.getAmount() != null ? row.getAmount() : 0;
                dto.setPreviousMonthBalance(cumulativeSum);
                cumulativeSum += amt;
                dto.setCurrentMonthBalance(cumulativeSum);
                dtos.add(dto);
            }

            // 기간 필터 적용 (계산 후 필터 — 전월잔액은 전체 이력 기반이어야 하므로)
            if (startDate != null && endDate != null) {
                dtos = dtos.stream()
                        .filter(d -> d.getAccumulationDate() != null
                                && d.getAccumulationDate().compareTo(startDate) >= 0
                                && d.getAccumulationDate().compareTo(endDate) <= 0)
                        .collect(Collectors.toList());
            }

            // 내림차순 정렬 (최신 적립이 위에)
            dtos.sort((a, b) -> b.getAccumulationDate().compareTo(a.getAccumulationDate()));

            enrichAccumulationNames(dtos);
            log.info("[PERF-RESERVE-DETAIL] 조회: {}ms, {}건", System.currentTimeMillis() - t0, dtos.size());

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
            log.error("적립금 상세 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /**
     * @deprecated 기존 통합 메서드 — searchSummaryResponse/searchDetailResponse 사용 권장
     */
    @Deprecated
    public ResponseCommissionAccumulationPage searchResponse(
            String accumulationDate,
            String employeeCode,
            String accumulationType,
            String headquartersCode,
            int page, int size) {
        if (employeeCode != null) {
            return searchDetailResponse(employeeCode, accumulationType, null, null, page, size);
        }
        return searchSummaryResponse(accumulationDate, headquartersCode, null, accumulationType, page, size);
    }

    private void enrichAccumulationNames(List<Dto1_CommissionAccumulation> dtos) {
        if (dtos.isEmpty()) return;
        Map<String, SyClosingEmployeeMaster> empMap = closingDataCacheService.getEmployeeMap();
        for (Dto1_CommissionAccumulation dto : dtos) {
            SyClosingEmployeeMaster emp = empMap.get(dto.getEmployeeCode());
            if (emp != null) {
                dto.setEmployeeName(emp.getEmployeeName());
                dto.setHeadquartersName(emp.getBusinessUnitName());
                dto.setBranchName(emp.getHeadquartersName());
                dto.setSubBranchName(emp.getSubBranchName());
                dto.setCenterName(emp.getName());
                dto.setTeamName(emp.getTeamName());
            }
        }
    }
}
