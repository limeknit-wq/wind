package com.appdoggaebi.megaliferootback.compliance.service;

import com.appdoggaebi.megaliferootback.common.domain.response.GenericPageResponse;
import com.appdoggaebi.megaliferootback.common.service.OrgFilterService;
import com.appdoggaebi.megaliferootback.compliance.domain.entity.RmsSChResult;
import com.appdoggaebi.megaliferootback.compliance.domain.response.ResponseRmsResultPage;
import com.appdoggaebi.megaliferootback.compliance.repository.RmsSChResultQdslRepository;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingEmployeeMaster;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyHRCODE;
import com.appdoggaebi.megaliferootback.system.repository.SyClosingEmployeeMasterRepository;
import com.appdoggaebi.megaliferootback.system.repository.SyHRCODERepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.*;
import java.util.stream.Collectors;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class RmsService {

    private final RmsSChResultQdslRepository rmsSChResultQdslRepository;
    private final OrgFilterService orgFilterService;
    private final SyHRCODERepository syHRCODERepository;
    private final SyClosingEmployeeMasterRepository syClosingEmployeeMasterRepository;

    // --- RMS Results (RMS 결과조회 - RMS_산출결과 테이블) ---

    public List<RmsSChResult> findRmsResults(String applyMonth, String storeCode, String employeeCode) {
        List<RmsSChResult> list = rmsSChResultQdslRepository.search(applyMonth, employeeCode);
        // Org filter
        if (storeCode != null && !storeCode.isEmpty()) {
            Set<String> empCodes = orgFilterService.resolveEmployeeCodesByStoreCode(storeCode);
            if (empCodes != null && !empCodes.isEmpty()) {
                list = list.stream().filter(e -> empCodes.contains(e.getEmployeeCode())).collect(Collectors.toList());
            }
        }
        return list;
    }

    public ResponseRmsResultPage findRmsResultsResponse(String applyMonth, String storeCode, int page, int size) {
        return findRmsResultsResponse(applyMonth, storeCode, null, page, size);
    }

    public ResponseRmsResultPage findRmsResultsResponse(String applyMonth, String storeCode, String employeeCode, int page, int size) {
        ResponseRmsResultPage response = new ResponseRmsResultPage();
        try {
            List<RmsSChResult> entities = findRmsResults(applyMonth, storeCode, employeeCode);
            List<Map<String, Object>> mapList = entities.stream()
                    .map(this::rmsResultToMap)
                    .collect(Collectors.toList());
            int totalElements = mapList.size();
            int totalPages = (int) Math.ceil((double) totalElements / size);
            int fromIndex = Math.min(page * size, totalElements);
            int toIndex = Math.min(fromIndex + size, totalElements);
            response.setMessage("success");
            response.setResult(true);
            response.setContent(mapList.subList(fromIndex, toIndex));
            response.setTotalElements(totalElements);
            response.setTotalPages(totalPages);
            response.setSize(size);
            response.setCurrentPage(page);
        } catch (Exception e) {
            response.setMessage("error: " + e.getMessage());
            response.setResult(false);
        }
        return response;
    }

    // --- RMS Weights (RMS 가중치설정 - SY_HRCODE 테이블) ---

    public GenericPageResponse findRmsWeightsResponse(String clCode, int page, int size) {
        try {
            if (clCode == null || clCode.isEmpty()) {
                clCode = "MRM001";
            }
            List<SyHRCODE> list = syHRCODERepository.findByClCodeIgnoreCaseAndCdCodeNot(clCode, "*");
            String subject = resolveClCodeName(clCode);

            final String subjectFinal = subject;
            List<Map<String, Object>> mapList = list.stream()
                    .map(e -> hrCodeToWeightMap(e, subjectFinal))
                    .collect(Collectors.toList());

            int totalElements = mapList.size();
            int totalPages = (int) Math.ceil((double) totalElements / size);
            int fromIndex = Math.min(page * size, totalElements);
            int toIndex = Math.min(fromIndex + size, totalElements);
            return GenericPageResponse.success(
                    mapList.subList(fromIndex, toIndex),
                    totalElements, totalPages, size, page);
        } catch (Exception e) {
            return GenericPageResponse.error(e.getMessage());
        }
    }

    public GenericPageResponse findRmsWeightCodes() {
        try {
            List<SyHRCODE> mrmCodes = syHRCODERepository.findByClCodeStartingWithOrderByClCodeAscCdCodeAsc("MRM");
            List<Map<String, Object>> mapList = mrmCodes.stream()
                    .filter(e -> "*".equals(e.getCdCode()))
                    .map(e -> {
                        Map<String, Object> map = new HashMap<>();
                        map.put("clCode", e.getClCode());
                        map.put("nmCode", e.getNmCode());
                        return map;
                    })
                    .collect(Collectors.toList());
            return GenericPageResponse.success(mapList, mapList.size(), 1, mapList.size(), 0);
        } catch (Exception e) {
            return GenericPageResponse.error(e.getMessage());
        }
    }

    private String resolveClCodeName(String clCode) {
        try {
            List<SyHRCODE> mrmCodes = syHRCODERepository.findByClCodeStartingWithOrderByClCodeAscCdCodeAsc("MRM");
            return mrmCodes.stream()
                    .filter(e -> "*".equals(e.getCdCode()) && e.getClCode().equalsIgnoreCase(clCode))
                    .map(SyHRCODE::getNmCode)
                    .findFirst()
                    .orElse(clCode);
        } catch (Exception e) {
            return clCode;
        }
    }

    private Map<String, Object> hrCodeToWeightMap(SyHRCODE e, String subject) {
        Map<String, Object> map = new HashMap<>();
        map.put("subject", subject);
        map.put("clCode", e.getClCode());
        map.put("cdCode", e.getCdCode());
        map.put("nmCode", e.getNmCode());
        map.put("strRelation1", e.getStrRelation1());
        return map;
    }

    private Map<String, Object> rmsResultToMap(RmsSChResult e) {
        Map<String, Object> map = new HashMap<>();
        map.put("applyMonth", e.getApplyMonth());
        map.put("employeeCode", e.getEmployeeCode());
        map.put("employeeName", e.getEmployeeName());
        map.put("termWholeLife", e.getTermWholeLife());
        map.put("lifeNonLifeTotal", e.getLifeNonLifeTotal());
        map.put("baseRisk", e.getBaseRisk());
        map.put("overdueRate", e.getOverdueRate());
        map.put("overdue", e.getOverdue());
        map.put("nonMaintenanceTotal", e.getNonMaintenanceTotal());
        map.put("nonMaintenanceRateWeight", e.getNonMaintenanceRateWeight());
        map.put("endDateRatio", e.getEndDateRatio());
        map.put("endDateWeight", e.getEndDateWeight());
        map.put("tenureMonths", e.getTenureMonths());
        map.put("tenureMonthWeight", e.getTenureMonthWeight());
        map.put("riskTotal", e.getRiskTotal());
        map.put("guaranteeAmount", e.getGuaranteeAmount());
        map.put("residualRisk", e.getResidualRisk());
        map.put("evaluationGrade", e.getEvaluationGrade());
        map.put("previousMonthManagementYn", e.getPreviousMonthManagementYn());
        return map;
    }

    // --- RMS 사업단별분포(월별) ---

    public GenericPageResponse findBuDistributionResponse(String applyMonth, int page, int size) {
        try {
            if (applyMonth == null || applyMonth.isEmpty()) {
                return GenericPageResponse.error("적용월(applyMonth) 파라미터가 필요합니다.");
            }

            List<RmsSChResult> results = rmsSChResultQdslRepository.findByApplyMonth(applyMonth);
            if (results.isEmpty()) {
                return GenericPageResponse.success(Collections.emptyList(), 0, 0, size, page);
            }

            Set<String> empCodeSet = results.stream()
                    .map(RmsSChResult::getEmployeeCode)
                    .collect(Collectors.toSet());
            Map<String, SyClosingEmployeeMaster> empMap = loadClosingEmployeeMap(applyMonth, empCodeSet);

            Map<String, Map<String, Long>> buGradeCounts = new LinkedHashMap<>();
            for (RmsSChResult r : results) {
                String grade = r.getEvaluationGrade();
                if (grade == null || grade.isEmpty()) continue;

                SyClosingEmployeeMaster emp = empMap.get(r.getEmployeeCode());
                String buName;
                if (emp != null) {
                    buName = emp.getBusinessUnitName();
                    if (buName == null || buName.isEmpty()) buName = "미분류";
                } else {
                    buName = "미분류";
                }
                buGradeCounts.computeIfAbsent(buName, k -> new LinkedHashMap<>())
                        .merge(grade, 1L, Long::sum);
            }

            List<Map<String, Object>> mapList = new ArrayList<>();
            for (Map.Entry<String, Map<String, Long>> entry : buGradeCounts.entrySet()) {
                Map<String, Long> grades = entry.getValue();
                long normal = grades.getOrDefault("정상", 0L);
                long caution = grades.getOrDefault("관심", 0L);
                long warning = grades.getOrDefault("요주의", 0L);
                long intensive = grades.getOrDefault("집중관리", 0L);
                long total = normal + caution + warning + intensive;

                Map<String, Object> row = new LinkedHashMap<>();
                row.put("businessUnitName", entry.getKey());
                row.put("countNormal", normal);
                row.put("countCaution", caution);
                row.put("countWarning", warning);
                row.put("countIntensive", intensive);
                row.put("countTotal", total);
                row.put("ratioNormal", total > 0 ? BigDecimal.valueOf(normal * 100.0 / total).setScale(1, RoundingMode.HALF_UP) : BigDecimal.ZERO);
                row.put("ratioCaution", total > 0 ? BigDecimal.valueOf(caution * 100.0 / total).setScale(1, RoundingMode.HALF_UP) : BigDecimal.ZERO);
                row.put("ratioWarning", total > 0 ? BigDecimal.valueOf(warning * 100.0 / total).setScale(1, RoundingMode.HALF_UP) : BigDecimal.ZERO);
                row.put("ratioIntensive", total > 0 ? BigDecimal.valueOf(intensive * 100.0 / total).setScale(1, RoundingMode.HALF_UP) : BigDecimal.ZERO);
                mapList.add(row);
            }

            int totalElements = mapList.size();
            int totalPages = (int) Math.ceil((double) totalElements / size);
            int fromIndex = Math.min(page * size, totalElements);
            int toIndex = Math.min(fromIndex + size, totalElements);
            return GenericPageResponse.success(
                    mapList.subList(fromIndex, toIndex),
                    totalElements, totalPages, size, page);
        } catch (Exception e) {
            log.error("RMS 사업단별분포 조회 실패", e);
            return GenericPageResponse.error(e.getMessage());
        }
    }

    // --- RMS 조직별잔존리스크 ---

    public GenericPageResponse findOrgResidualRiskResponse(String applyMonth, String evaluationGrade, int page, int size) {
        try {
            if (applyMonth == null || applyMonth.isEmpty()) {
                return GenericPageResponse.error("적용월(applyMonth) 파라미터가 필요합니다.");
            }

            List<RmsSChResult> results = rmsSChResultQdslRepository.findByApplyMonth(applyMonth);
            if (evaluationGrade != null && !evaluationGrade.isEmpty()) {
                results = results.stream()
                        .filter(r -> evaluationGrade.equals(r.getEvaluationGrade()))
                        .collect(Collectors.toList());
            }
            if (results.isEmpty()) {
                return GenericPageResponse.success(Collections.emptyList(), 0, 0, size, page);
            }

            Set<String> empCodeSet = results.stream()
                    .map(RmsSChResult::getEmployeeCode)
                    .collect(Collectors.toSet());
            Map<String, SyClosingEmployeeMaster> empMap = loadClosingEmployeeMap(applyMonth, empCodeSet);

            List<Map<String, Object>> mapList = new ArrayList<>();
            for (RmsSChResult r : results) {
                SyClosingEmployeeMaster emp = empMap.get(r.getEmployeeCode());
                Map<String, Object> row = new LinkedHashMap<>();
                row.put("employeeCode", r.getEmployeeCode());
                row.put("employeeName", r.getEmployeeName());
                row.put("residualRisk", r.getResidualRisk());
                row.put("evaluationGrade", r.getEvaluationGrade());
                row.put("riskTotal", r.getRiskTotal());
                row.put("guaranteeAmount", r.getGuaranteeAmount());
                if (emp != null) {
                    row.put("businessUnitName", emp.getBusinessUnitName());
                    row.put("headquartersName", emp.getHeadquartersName());
                    row.put("subBranchName", emp.getSubBranchName());
                    row.put("businessUnitCode", emp.getBusinessUnitCode());
                    row.put("headquartersCode", emp.getHeadquartersCode());
                    row.put("subBranchCode", emp.getSubBranchCode());
                } else {
                    row.put("businessUnitName", "");
                    row.put("headquartersName", "");
                    row.put("subBranchName", "");
                    row.put("businessUnitCode", "");
                    row.put("headquartersCode", "");
                    row.put("subBranchCode", "");
                }
                mapList.add(row);
            }

            int totalElements = mapList.size();
            int totalPages = (int) Math.ceil((double) totalElements / size);
            int fromIndex = Math.min(page * size, totalElements);
            int toIndex = Math.min(fromIndex + size, totalElements);
            return GenericPageResponse.success(
                    mapList.subList(fromIndex, toIndex),
                    totalElements, totalPages, size, page);
        } catch (Exception e) {
            log.error("RMS 조직별잔존리스크 조회 실패", e);
            return GenericPageResponse.error(e.getMessage());
        }
    }

    // --- Helper ---

    private Map<String, SyClosingEmployeeMaster> loadClosingEmployeeMap(String month, Set<String> empCodes) {
        Map<String, SyClosingEmployeeMaster> result = new HashMap<>();
        List<String> codeList = new ArrayList<>(empCodes);
        for (int i = 0; i < codeList.size(); i += 2000) {
            List<String> chunk = codeList.subList(i, Math.min(i + 2000, codeList.size()));
            List<SyClosingEmployeeMaster> batch = syClosingEmployeeMasterRepository
                    .findByPerformanceMonthAndEmployeeCodeIn(month, chunk);
            for (SyClosingEmployeeMaster e : batch) {
                result.put(e.getEmployeeCode(), e);
            }
        }
        return result;
    }
}
