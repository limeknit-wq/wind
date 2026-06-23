package com.appdoggaebi.megaliferootback.commission.service;

import com.appdoggaebi.megaliferootback.commission.domain.dto.Dto1_CommissionSummaryEmployee;
import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionSummaryEmployee;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponseCommissionSummaryEmployeePage;
import com.appdoggaebi.megaliferootback.commission.repository.CommissionAccumulationQdslRepository;
import com.appdoggaebi.megaliferootback.commission.repository.CommissionDetailEmployeeQdslRepository;
import com.appdoggaebi.megaliferootback.commission.repository.CommissionSummaryEmployeeQdslRepository;
import com.appdoggaebi.megaliferootback.commission.repository.TransferFundSummaryQdslRepository;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingEmployeeMaster;
import com.appdoggaebi.megaliferootback.system.service.ClosingDataCacheService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.stream.Collectors;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class CommissionSummaryService {

    private final CommissionSummaryEmployeeQdslRepository commissionSummaryEmployeeRepository;
    private final TransferFundSummaryQdslRepository transferFundSummaryRepository;
    private final CommissionDetailEmployeeQdslRepository commissionDetailEmployeeRepository;
    private final CommissionAccumulationQdslRepository commissionAccumulationRepository;
    private final ClosingDataCacheService closingDataCacheService;
    private final JdbcTemplate jdbcTemplate;

    /**
     * 수수료내역조회(본인) - 사원코드 기준 기간별 수수료집계 조회
     */
    public List<CommissionSummaryEmployee> findPersonalHistory(String employeeCode, String startMonth, String endMonth) {
        if (startMonth != null && endMonth != null) {
            return commissionSummaryEmployeeRepository.searchByRange(employeeCode, startMonth, endMonth);
        }
        return commissionSummaryEmployeeRepository.search(null, employeeCode, null, null, null, null, null);
    }


    /**
     * 설계사별현황 - 크로스테이블 enrichment 포함 (모집고/OV/원천세기공제 등)
     */
    public ResponseCommissionSummaryEmployeePage findByPerformanceMonthResponse(
            String performanceMonth,
            String performanceMonthTo,
            String headquartersCode,
            String branchCode,
            String subBranchCode,
            String centerCode,
            String teamCode,
            String employeeCode,
            boolean activeOnly,
            boolean pointInTime,
            int page,
            int size) {

        ResponseCommissionSummaryEmployeePage response = new ResponseCommissionSummaryEmployeePage();
        try {
            List<Dto1_CommissionSummaryEmployee> dtos = queryAndEnrich(
                    performanceMonth, performanceMonthTo, headquartersCode, branchCode,
                    subBranchCode, centerCode, teamCode, employeeCode, activeOnly, pointInTime);

            // 크로스테이블 enrichment (설계사별현황 전용)
            if (!dtos.isEmpty() && performanceMonth != null) {
                String storeCode = headquartersCode != null ? headquartersCode : "0000000010";

                @SuppressWarnings("unchecked")
                Map<String, Long>[] exceptionMaps = transferFundSummaryRepository.sumExceptionAmountsByEmployee(performanceMonth, storeCode);
                Map<String, Long> withholdingMap = exceptionMaps[0];
                Map<String, Long> prevPaymentMap = exceptionMaps[1];
                Map<String, Long> unrecoveredMap = transferFundSummaryRepository.sumUnrecoveredRefundByEmployee(performanceMonth);
                Map<String, Long> depositMap = transferFundSummaryRepository.sumMonthlyDepositByEmployee(performanceMonth);

                @SuppressWarnings("unchecked")
                Map<String, Long>[] commMaps = commissionDetailEmployeeRepository.sumAllCommissionsByEmployee(performanceMonth, storeCode);
                Map<String, Long> recruitMap = commMaps[0];
                Map<String, Long> ovMap = commMaps[1];
                Map<String, Long> otherMap = commMaps[2];

                Map<String, Long> accumMap = commissionAccumulationRepository.sumMonthlyAccumulationByEmployee(performanceMonth);

                for (Dto1_CommissionSummaryEmployee dto : dtos) {
                    String ec = dto.getEmployeeCode();
                    if (ec == null) continue;
                    dto.setWithholdingTaxDeduction(withholdingMap.get(ec));
                    dto.setPreviousPaymentDeduction(prevPaymentMap.get(ec));
                    dto.setUnrecoveredMonthlyRefund(unrecoveredMap.get(ec));
                    dto.setRecruitmentCommission(recruitMap.get(ec));
                    dto.setOverrideCommission(ovMap.get(ec));
                    dto.setOtherCommission(otherMap.get(ec));
                    dto.setTotalCommission(sumNullable(recruitMap.get(ec), ovMap.get(ec), otherMap.get(ec)));
                    dto.setMonthlyAccumulation(accumMap.get(ec));
                    dto.setMonthlyDeposit(depositMap.get(ec));
                }
            }

            fillResponse(response, dtos, page, size);
        } catch (Exception e) {
            log.error("설계사별현황 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /**
     * 수당명세서(조직/사업단/시점별) - enrichCrossTableFields 없음 (SP에 없는 항목)
     */
    public ResponseCommissionSummaryEmployeePage findAllowanceResponse(
            String performanceMonth,
            String performanceMonthTo,
            String headquartersCode,
            String branchCode,
            String subBranchCode,
            String centerCode,
            String teamCode,
            String employeeCode,
            boolean activeOnly,
            boolean pointInTime,
            int page,
            int size) {

        ResponseCommissionSummaryEmployeePage response = new ResponseCommissionSummaryEmployeePage();
        try {
            List<Dto1_CommissionSummaryEmployee> dtos = queryAndEnrich(
                    performanceMonth, performanceMonthTo, headquartersCode, branchCode,
                    subBranchCode, centerCode, teamCode, employeeCode, activeOnly, pointInTime);

            // ISR207(현대해상) 자동차 신계약건수/보험료 de-dup (P_수수료리스트2 동일 로직)
            String effectiveHq = headquartersCode != null ? headquartersCode : "0000000010";
            if ("0000000010".equals(effectiveHq) || "0000000006".equals(effectiveHq)) {
                String monthFrom = performanceMonth;
                String monthTo = (performanceMonthTo != null && !performanceMonthTo.isBlank())
                        ? performanceMonthTo : performanceMonth;
                if (monthFrom != null && !monthFrom.isBlank()) {
                    applyIsr207AutoDedupToDto(dtos, monthFrom, monthTo);
                }
            }

            fillResponse(response, dtos, page, size);
        } catch (Exception e) {
            log.error("수당명세서 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /**
     * 수당명세서(사업단)_시점별 — 사원점포변경이력 기반 소속 필터
     */
    public ResponseCommissionSummaryEmployeePage findAllowancePointInTimeResponse(
            String performanceMonth,
            String storeCode,
            String employeeCode,
            boolean activeOnly,
            int page, int size) {

        ResponseCommissionSummaryEmployeePage response = new ResponseCommissionSummaryEmployeePage();
        try {
            storeCode = closingDataCacheService.resolveStoreCode(storeCode); // 메가라이프 전용 모드 안전망
            Set<String> orgStoreCodes = null;
            if (storeCode != null && !storeCode.isBlank()) {
                orgStoreCodes = closingDataCacheService.getOrgStoreCodesForMonth(storeCode, performanceMonth);
            }

            String channelCode = storeCode != null ? storeCode : "0000000010";

            String latestMonth = activeOnly ? closingDataCacheService.getLatestMonth() : null;

            List<CommissionSummaryEmployee> results = commissionSummaryEmployeeRepository
                    .searchPointInTime(performanceMonth, orgStoreCodes, employeeCode, channelCode, activeOnly, latestMonth);

            List<Dto1_CommissionSummaryEmployee> dtos = results.stream()
                    .map(Dto1_CommissionSummaryEmployee::new).toList();
            enrichEmployeeNames(dtos);

            fillResponse(response, dtos, page, size);
        } catch (Exception e) {
            log.error("수당명세서 시점별 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    private List<Dto1_CommissionSummaryEmployee> queryAndEnrich(
            String performanceMonth, String performanceMonthTo,
            String headquartersCode, String branchCode, String subBranchCode,
            String centerCode, String teamCode, String employeeCode,
            boolean activeOnly, boolean pointInTime) {

        String targetStoreCode = teamCode != null ? teamCode
                : centerCode != null ? centerCode
                : subBranchCode != null ? subBranchCode
                : branchCode != null ? branchCode
                : headquartersCode;

        targetStoreCode = closingDataCacheService.resolveStoreCode(targetStoreCode); // 메가라이프 전용 모드 안전망
        Set<String> orgStoreCodes = null;
        if (targetStoreCode != null && !targetStoreCode.isBlank()) {
            orgStoreCodes = closingDataCacheService.getOrgStoreCodesForMonth(targetStoreCode, performanceMonth);
        }

        String activeOnlyLatestMonth = activeOnly
                ? (pointInTime ? performanceMonth : closingDataCacheService.getLatestMonth())
                : null;

        List<CommissionSummaryEmployee> results = commissionSummaryEmployeeRepository.searchWithOrgSubquery(
                performanceMonth, performanceMonthTo, orgStoreCodes, employeeCode,
                null, null, activeOnlyLatestMonth);

        List<Dto1_CommissionSummaryEmployee> dtos = results.stream()
                .map(Dto1_CommissionSummaryEmployee::new).toList();

        enrichEmployeeNames(dtos);
        return dtos;
    }

    private void fillResponse(ResponseCommissionSummaryEmployeePage response,
                              List<Dto1_CommissionSummaryEmployee> dtos, int page, int size) {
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

    /**
     * SY_마감_사원마스터에서 사원명/조직명 enrichment — 캐시 사용
     */
    private void enrichEmployeeNames(List<Dto1_CommissionSummaryEmployee> dtos) {
        if (dtos.isEmpty()) return;
        Map<String, SyClosingEmployeeMaster> empMap = closingDataCacheService.getEmployeeMap();
        for (Dto1_CommissionSummaryEmployee dto : dtos) {
            SyClosingEmployeeMaster emp = empMap.get(dto.getEmployeeCode());
            if (emp != null) {
                dto.setEmployeeName(emp.getEmployeeName());
                dto.setHeadquartersName(emp.getHeadquartersName());
                dto.setBranchName(emp.getSubBranchName());
                dto.setSubBranchName(emp.getSubBranchName());
                dto.setCenterName(emp.getName());
                dto.setTeamName(emp.getTeamName());
                dto.setEmploymentStatus("F".equals(emp.getResignedYn()) ? "재직" : "퇴직");
            }
        }
    }

    private Long sumNullable(Long... values) {
        Long sum = null;
        for (Long v : values) {
            if (v != null) {
                sum = (sum == null ? 0L : sum) + v;
            }
        }
        return sum;
    }

    /**
     * ISR207(현대해상) 자동차 신계약건수/보험료 de-dup — P_수수료리스트2 동일 로직.
     * 프로덕션 수수료상세_사원 테이블 기준. DTO 리스트를 직접 수정한다.
     */
    private void applyIsr207AutoDedupToDto(List<Dto1_CommissionSummaryEmployee> dtos,
                                            String monthFrom, String monthTo) {
        if (dtos.isEmpty()) return;

        // 1. 비-현대해상자동차 건수/보험료
        String sqlNonAuto =
                "SELECT 사원코드, 업적년월, COUNT(*) AS cnt, SUM(ISNULL(납입보험료,0)) AS prem " +
                "FROM 수수료상세_사원 WITH (NOLOCK) " +
                "WHERE LEFT(업적년월,6) BETWEEN ? AND ? " +
                "  AND 수수료명 IN (N'초회수수료',N'모집수수료') " +
                "  AND NOT(제휴사 = 'ISR207' AND ISNULL(상품종류,'') = N'자동차') " +
                "GROUP BY 사원코드, 업적년월";

        // 2. 현대해상자동차: 증권번호+회차 GROUP BY 후 de-dup
        String sqlAuto =
                "SELECT AA.사원코드, AA.업적년월, COUNT(*) AS cnt, SUM(ISNULL(AA.납입보험료,0)) AS prem " +
                "FROM (" +
                "  SELECT 사원코드, 업적년월, 증권번호, 회차, " +
                "    MAX(ISNULL(납입보험료,0)) AS 납입보험료 " +
                "  FROM 수수료상세_사원 WITH (NOLOCK) " +
                "  WHERE LEFT(업적년월,6) BETWEEN ? AND ? " +
                "    AND 수수료명 IN (N'초회수수료',N'모집수수료') " +
                "    AND 지급액 <> 0 " +
                "    AND 제휴사 = 'ISR207' " +
                "    AND ISNULL(상품종류,'') = N'자동차' " +
                "  GROUP BY 사원코드, 업적년월, 제휴사, 증권번호, 회차, 지급구분" +
                ") AA " +
                "GROUP BY AA.사원코드, AA.업적년월";

        // key = 사원코드 + "_" + 업적년월, value = [건수, 보험료]
        Map<String, long[]> dedupMap = new HashMap<>();

        for (Map<String, Object> r : jdbcTemplate.queryForList(sqlNonAuto, monthFrom, monthTo)) {
            String key = r.get("사원코드") + "_" + r.get("업적년월");
            long cnt = ((Number) r.get("cnt")).longValue();
            long prem = ((Number) r.get("prem")).longValue();
            dedupMap.merge(key, new long[]{cnt, prem},
                    (a, b) -> new long[]{a[0] + b[0], a[1] + b[1]});
        }

        for (Map<String, Object> r : jdbcTemplate.queryForList(sqlAuto, monthFrom, monthTo)) {
            String key = r.get("사원코드") + "_" + r.get("업적년월");
            long cnt = ((Number) r.get("cnt")).longValue();
            long prem = ((Number) r.get("prem")).longValue();
            dedupMap.merge(key, new long[]{cnt, prem},
                    (a, b) -> new long[]{a[0] + b[0], a[1] + b[1]});
        }

        int overrideCount = 0;
        for (Dto1_CommissionSummaryEmployee dto : dtos) {
            String key = dto.getEmployeeCode() + "_" + dto.getPerformanceMonth();
            long[] vals = dedupMap.get(key);
            if (vals != null) {
                dto.setNewContractCount((int) vals[0]);
                dto.setNewContractPremium(vals[1]);
                overrideCount++;
            }
        }
        log.info("[ISR207 de-dup] {} 사원 신계약건수/보험료 보정 (수수료상세_사원, {}~{})", overrideCount, monthFrom, monthTo);
    }

    /**
     * 수수료내역조회(본인) - Response 래핑
     */
    public ResponseCommissionSummaryEmployeePage findPersonalHistoryResponse(String employeeCode, String startMonth, String endMonth, int page, int size) {
        ResponseCommissionSummaryEmployeePage response = new ResponseCommissionSummaryEmployeePage();
        try {
            List<Dto1_CommissionSummaryEmployee> dtos = findPersonalHistory(employeeCode, startMonth, endMonth)
                    .stream().map(Dto1_CommissionSummaryEmployee::new).toList();
            enrichEmployeeNames(dtos);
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
            log.error("개인 수수료 이력 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }
}
