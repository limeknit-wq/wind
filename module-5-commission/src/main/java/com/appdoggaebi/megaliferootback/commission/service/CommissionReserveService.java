package com.appdoggaebi.megaliferootback.commission.service;

import com.appdoggaebi.megaliferootback.commission.domain.dto.Dto1_CommissionAccumulation;
import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionAccumulation;
import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionAccumulationMegaF;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponseCommissionAccumulationPage;
import com.appdoggaebi.megaliferootback.commission.repository.CommissionAccumulationMegaFQdslRepository;
import com.appdoggaebi.megaliferootback.commission.repository.CommissionAccumulationQdslRepository;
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
 * 적립금관리 — SP P_Pay_수수료적립_조회 정합
 * 수수료적립V 뷰 = 수수료적립(본부코드≠메가에프) UNION ALL 수수료적립_메가에프
 */
@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class CommissionReserveService {

    private static final String MEGA_F_HQ = "0000004683"; // 메가에프 본부코드

    private final CommissionAccumulationQdslRepository commissionAccumulationRepository;
    private final CommissionAccumulationMegaFQdslRepository megaFRepository;
    private final ClosingDataCacheService closingDataCacheService;

    /**
     * 두 테이블 데이터를 통합 DTO 리스트로 변환 (뷰 UNION 시뮬레이션)
     * 수수료적립 WHERE 본부코드 <> 메가에프 + 수수료적립_메가에프 전체
     */
    private List<Dto1_CommissionAccumulation> loadAllRows(String dateLoe, String employeeCode) {
        // 1. 수수료적립 (메가에프 제외, 금액<>0은 Repository에서 처리)
        List<CommissionAccumulation> mainRows = commissionAccumulationRepository.search(
                null, dateLoe, null, null, employeeCode, null, null, false);
        mainRows = mainRows.stream()
                .filter(r -> !MEGA_F_HQ.equals(r.getHeadquartersCode()))
                .collect(Collectors.toList());

        List<Dto1_CommissionAccumulation> allDtos = new ArrayList<>();
        for (CommissionAccumulation r : mainRows) {
            Dto1_CommissionAccumulation dto = new Dto1_CommissionAccumulation(r);
            allDtos.add(dto);
        }

        // 2. 수수료적립_메가에프 (금액<>0은 Repository에서 처리)
        List<CommissionAccumulationMegaF> megaFRows = megaFRepository.search(dateLoe, employeeCode);
        for (CommissionAccumulationMegaF r : megaFRows) {
            Dto1_CommissionAccumulation dto = new Dto1_CommissionAccumulation();
            dto.setAccumulationDate(r.getAccumulationDate());
            dto.setEmployeeCode(r.getEmployeeCode());
            dto.setAccumulationType(r.getAccumulationType());
            dto.setHeadquartersCode(r.getHeadquartersCode());
            dto.setAmount(r.getAmount() != null ? r.getAmount().intValue() : 0);
            dto.setRepaymentDate(r.getRepaymentDate());
            dto.setRemarks(r.getRemarks());
            allDtos.add(dto);
        }

        return allDtos;
    }

    /**
     * 적립금관리 - 요약 조회
     * SP P_Pay_수수료적립_조회 구분='m' 정합:
     * - 사원코드 기준 MAX(적립일자) 행 반환
     * - 전월잔액/당월잔액: 적립구분 무관 사원 전체 누적 (뷰 계산)
     * - 건수: 사원코드 기준 COUNT(*)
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

            // 조직필터 — 퇴직자 포함 (SP: 사원마스터V JOIN = 퇴직 무관, 적립금 잔액은 퇴직자도 있음)
            storeCode = closingDataCacheService.resolveStoreCode(storeCode); // 메가라이프 전용 모드 안전망
            Set<String> orgEmployeeCodes = null;
            if (storeCode != null && !storeCode.isBlank()) {
                orgEmployeeCodes = closingDataCacheService.getOrgEmployeeCodes(storeCode, true);
            }

            List<Dto1_CommissionAccumulation> allDtos = loadAllRows(accumulationDate, employeeCode);

            // 조직필터 적용
            if (orgEmployeeCodes != null) {
                Set<String> empCodes = orgEmployeeCodes;
                allDtos = allDtos.stream()
                        .filter(r -> empCodes.contains(r.getEmployeeCode()))
                        .collect(Collectors.toList());
            }

            // 사원코드별 그룹핑 (적립구분 무관 — SP 정합)
            Map<String, List<Dto1_CommissionAccumulation>> grouped = allDtos.stream()
                    .collect(Collectors.groupingBy(Dto1_CommissionAccumulation::getEmployeeCode,
                            LinkedHashMap::new, Collectors.toList()));

            List<Dto1_CommissionAccumulation> results = new ArrayList<>();
            for (var entry : grouped.entrySet()) {
                List<Dto1_CommissionAccumulation> rows = entry.getValue();
                // 적립일자 오름차순 정렬
                rows.sort(Comparator.comparing(r -> r.getAccumulationDate() != null ? r.getAccumulationDate() : ""));

                // 전월잔액 = 최신행 이전까지 누적합 (적립구분 무관)
                // 당월잔액 = 전체 누적합
                long totalSum = 0;
                long prevSum = 0;
                for (int i = 0; i < rows.size(); i++) {
                    int amt = rows.get(i).getAmount() != null ? rows.get(i).getAmount() : 0;
                    totalSum += amt;
                    if (i < rows.size() - 1) {
                        prevSum += amt;
                    }
                }

                // 최신행 기준 DTO
                Dto1_CommissionAccumulation latest = rows.get(rows.size() - 1);
                latest.setPreviousMonthBalance(prevSum);
                latest.setCurrentMonthBalance(totalSum);
                latest.setCount(rows.size());
                results.add(latest);
            }

            enrichAccumulationNames(results);
            log.info("[PERF-RESERVE-SUMMARY] 조회: {}ms, {}건", System.currentTimeMillis() - t0, results.size());
            applyPagination(response, results, page, size);
        } catch (Exception e) {
            log.error("적립금 요약 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /**
     * 적립금관리 - 상세 조회
     * SP P_Pay_수수료적립_조회 구분='t' 정합:
     * - 특정 사원의 전체 이력
     * - 전월잔액/당월잔액: 적립구분 무관 사원 전체 누적 (뷰 계산)
     * - 적립일자 내림차순 정렬
     */
    public ResponseCommissionAccumulationPage searchDetailResponse(
            String employeeCode,
            String storeCode,
            String accumulationType,
            String startDate,
            String endDate,
            int page, int size) {

        ResponseCommissionAccumulationPage response = new ResponseCommissionAccumulationPage();
        try {
            long t0 = System.currentTimeMillis();

            // employeeCode가 없으면 전체사원조회 (SP 구분='da')
            List<Dto1_CommissionAccumulation> allDtos = loadAllRows(null,
                    (employeeCode != null && !employeeCode.isBlank()) ? employeeCode : null);

            // 조직필터 적용 (전체사원조회 시) — 퇴직자 포함
            storeCode = closingDataCacheService.resolveStoreCode(storeCode); // 메가라이프 전용 모드 안전망
            if ((employeeCode == null || employeeCode.isBlank()) && storeCode != null && !storeCode.isBlank()) {
                Set<String> orgEmpCodes = closingDataCacheService.getOrgEmployeeCodes(storeCode, true);
                allDtos = allDtos.stream()
                        .filter(r -> orgEmpCodes.contains(r.getEmployeeCode()))
                        .collect(Collectors.toList());
            }

            // 사원별 그룹 → 각 사원 내에서 적립일자 오름차순 누적합 (적립구분 무관)
            Map<String, List<Dto1_CommissionAccumulation>> byEmployee = allDtos.stream()
                    .collect(Collectors.groupingBy(Dto1_CommissionAccumulation::getEmployeeCode,
                            LinkedHashMap::new, Collectors.toList()));

            List<Dto1_CommissionAccumulation> computed = new ArrayList<>();
            for (var entry : byEmployee.entrySet()) {
                List<Dto1_CommissionAccumulation> empRows = entry.getValue();
                empRows.sort(Comparator.comparing(r -> r.getAccumulationDate() != null ? r.getAccumulationDate() : ""));
                long cumulativeSum = 0;
                for (Dto1_CommissionAccumulation dto : empRows) {
                    int amt = dto.getAmount() != null ? dto.getAmount() : 0;
                    dto.setPreviousMonthBalance(cumulativeSum);
                    cumulativeSum += amt;
                    dto.setCurrentMonthBalance(cumulativeSum);
                }
                computed.addAll(empRows);
            }
            allDtos = computed;

            // 기간 필터 (전월잔액은 전체 이력 기반이어야 하므로 계산 후 필터)
            if (startDate != null && !startDate.isBlank() && endDate != null && !endDate.isBlank()) {
                allDtos = allDtos.stream()
                        .filter(d -> d.getAccumulationDate() != null
                                && d.getAccumulationDate().compareTo(startDate) >= 0
                                && d.getAccumulationDate().compareTo(endDate) <= 0)
                        .collect(Collectors.toList());
            }

            // 내림차순 정렬 (SP: ORDER BY 사원코드, 적립일자 DESC)
            allDtos.sort((a, b) -> {
                int empCmp = (a.getEmployeeCode() != null ? a.getEmployeeCode() : "")
                        .compareTo(b.getEmployeeCode() != null ? b.getEmployeeCode() : "");
                if (empCmp != 0) return empCmp;
                String da = a.getAccumulationDate() != null ? a.getAccumulationDate() : "";
                String db = b.getAccumulationDate() != null ? b.getAccumulationDate() : "";
                return db.compareTo(da);
            });

            enrichAccumulationNames(allDtos);
            log.info("[PERF-RESERVE-DETAIL] 조회: {}ms, {}건", System.currentTimeMillis() - t0, allDtos.size());
            applyPagination(response, allDtos, page, size);
        } catch (Exception e) {
            log.error("적립금 상세 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    private void applyPagination(ResponseCommissionAccumulationPage response,
                                 List<Dto1_CommissionAccumulation> dtos, int page, int size) {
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
