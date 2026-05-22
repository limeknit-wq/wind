package com.appdoggaebi.megaliferootback.commission.service;

import com.appdoggaebi.megaliferootback.commission.domain.dto.Dto1_CommissionSummaryEmployee;
import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionSummaryEmployee;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponseCommissionSummaryEmployeePage;
import com.appdoggaebi.megaliferootback.commission.repository.CommissionSummaryEmployeeQdslRepository;
import com.appdoggaebi.megaliferootback.commission.repository.TransferFundSummaryQdslRepository;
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
public class CommissionSummaryService {

    private final CommissionSummaryEmployeeQdslRepository commissionSummaryEmployeeRepository;
    private final TransferFundSummaryQdslRepository transferFundSummaryRepository;
    private final ClosingDataCacheService closingDataCacheService;

    /**
     * 설계사별현황 - 업적년월 + 조직 필터로 수수료집계 조회
     * storeCode → BFS 하위 점포코드 → 수수료집계_사원의 본부/지사/지점/센터/팀 컬럼 직접 필터
     */
    public List<CommissionSummaryEmployee> findByPerformanceMonth(
            String performanceMonth,
            String performanceMonthTo,
            String headquartersCode,
            String branchCode,
            String subBranchCode,
            String centerCode,
            String teamCode,
            String employeeCode) {

        // 가장 깊은 조직코드로 BFS 하위 점포코드 조회
        String targetStoreCode = teamCode != null ? teamCode
                : centerCode != null ? centerCode
                : subBranchCode != null ? subBranchCode
                : branchCode != null ? branchCode
                : headquartersCode;

        Set<String> orgStoreCodes = null;
        if (targetStoreCode != null && !targetStoreCode.isBlank()) {
            orgStoreCodes = closingDataCacheService.getOrgStoreCodesForMonth(targetStoreCode, performanceMonth);
        }

        if (performanceMonthTo != null && !performanceMonthTo.isEmpty()
                && !performanceMonthTo.equals(performanceMonth)) {
            // 범위 조회 + 조직 필터
            List<CommissionSummaryEmployee> results = commissionSummaryEmployeeRepository.searchByRange(
                    performanceMonth, performanceMonthTo,
                    employeeCode, null, null, null, null, null);
            if (orgStoreCodes != null && !orgStoreCodes.isEmpty()) {
                final Set<String> codes = orgStoreCodes;
                results = results.stream()
                        .filter(e -> codes.contains(e.getHeadquartersCode())
                                || codes.contains(e.getBranchCode())
                                || codes.contains(e.getSubBranchCode())
                                || codes.contains(e.getCenterCode())
                                || codes.contains(e.getTeamCode()))
                        .collect(java.util.stream.Collectors.toList());
            }
            return results;
        }

        return commissionSummaryEmployeeRepository.searchWithOrgSubquery(
                performanceMonth, orgStoreCodes, null, null);
    }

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
     * 수수료내역조회(사업단) - 본부코드 기준 업적년월별 수수료집계 조회
     */
    public List<CommissionSummaryEmployee> findByHeadquarters(String performanceMonth, String headquartersCode) {
        return commissionSummaryEmployeeRepository.search(performanceMonth, null, headquartersCode, null, null, null, null);
    }

    /**
     * 설계사별현황 / 수당명세서 - Response 래핑
     * activeOnly=true: SY_마감_사원마스터 서브쿼리로 재직자만 반환 (수당명세서용)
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
            int page,
            int size) {

        ResponseCommissionSummaryEmployeePage response = new ResponseCommissionSummaryEmployeePage();
        try {
            // 가장 깊은 조직코드로 BFS 하위 점포코드 조회
            String targetStoreCode = teamCode != null ? teamCode
                    : centerCode != null ? centerCode
                    : subBranchCode != null ? subBranchCode
                    : branchCode != null ? branchCode
                    : headquartersCode;

            Set<String> orgStoreCodes = null;
            if (targetStoreCode != null && !targetStoreCode.isBlank()) {
                orgStoreCodes = closingDataCacheService.getOrgStoreCodesForMonth(targetStoreCode, performanceMonth);
            }

            String activeOnlyLatestMonth = activeOnly ? closingDataCacheService.getLatestMonth() : null;

            List<CommissionSummaryEmployee> results = commissionSummaryEmployeeRepository.searchWithOrgSubquery(
                    performanceMonth, performanceMonthTo, orgStoreCodes, employeeCode,
                    null, null, activeOnlyLatestMonth);

            List<Dto1_CommissionSummaryEmployee> dtos = results.stream()
                    .map(Dto1_CommissionSummaryEmployee::new).toList();

            enrichEmployeeNames(dtos);
            enrichCrossTableFields(dtos, performanceMonth,
                    headquartersCode != null ? headquartersCode : "0000000010");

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
            log.error("수수료집계 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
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

    /**
     * 크로스테이블 enrichment: 원천세기공제, 기지급공제, 미환수수수료당월환수액
     */
    private void enrichCrossTableFields(List<Dto1_CommissionSummaryEmployee> dtos,
                                         String performanceMonth, String storeCode) {
        if (dtos.isEmpty() || performanceMonth == null) return;

        Map<String, Long> withholdingMap = transferFundSummaryRepository.sumWithholdingTaxByEmployee(performanceMonth, storeCode);
        Map<String, Long> prevPaymentMap = transferFundSummaryRepository.sumPreviousPaymentByEmployee(performanceMonth, storeCode);
        Map<String, Long> unrecoveredMap = transferFundSummaryRepository.sumUnrecoveredRefundByEmployee(performanceMonth);

        for (Dto1_CommissionSummaryEmployee dto : dtos) {
            String ec = dto.getEmployeeCode();
            if (ec == null) continue;
            dto.setWithholdingTaxDeduction(withholdingMap.getOrDefault(ec, null));
            dto.setPreviousPaymentDeduction(prevPaymentMap.getOrDefault(ec, null));
            dto.setUnrecoveredMonthlyRefund(unrecoveredMap.getOrDefault(ec, null));
        }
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
