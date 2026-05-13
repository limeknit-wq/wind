package com.appdoggaebi.megaliferootback.compliance.service;

import com.appdoggaebi.megaliferootback.common.domain.response.GenericPageResponse;
import com.appdoggaebi.megaliferootback.common.service.OrgFilterService;
import com.appdoggaebi.megaliferootback.compliance.domain.entity.RmsSChResult;
import com.appdoggaebi.megaliferootback.compliance.domain.response.ResponseRmsResultPage;
import com.appdoggaebi.megaliferootback.compliance.repository.RmsSChResultRepository;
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

    private final RmsSChResultRepository rmsSChResultRepository;
    private final OrgFilterService orgFilterService;
    private final SyHRCODERepository syHRCODERepository;
    private final SyClosingEmployeeMasterRepository syClosingEmployeeMasterRepository;

    // --- RMS Results (RMS 결과조회 - RMS_산출결과 테이블) ---

    public List<RmsSChResult> findRmsResults(String applyMonth, String storeCode, String employeeCode) {
        List<RmsSChResult> list;
        if (applyMonth != null && employeeCode != null && !employeeCode.isEmpty()) {
            list = rmsSChResultRepository.findByApplyMonthAndEmployeeCode(applyMonth, employeeCode);
        } else if (applyMonth != null) {
            list = rmsSChResultRepository.findByApplyMonth(applyMonth);
        } else if (employeeCode != null && !employeeCode.isEmpty()) {
            list = rmsSChResultRepository.findByEmployeeCode(employeeCode);
        } else {
            list = rmsSChResultRepository.findAll();
        }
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

    /**
     * MegaNet TX: RMSRisk_SetWeightF_s
     * SY_HRCODE에서 CL_CODE(예: 'MRM001')에 해당하는 가중치 설정 목록 조회.
     * CD_CODE='*'인 행은 카테고리 헤더이므로 제외.
     */
    public GenericPageResponse findRmsWeightsResponse(String clCode, int page, int size) {
        try {
            if (clCode == null || clCode.isEmpty()) {
                clCode = "MRM001"; // 기본값: RMS생보
            }
            // CD_CODE='*'는 카테고리 헤더 행이므로 제외
            List<SyHRCODE> list = syHRCODERepository.findByClCodeIgnoreCaseAndCdCodeNot(clCode, "*");

            // 구분(subject) 표시명: CL_CODE='*' 행의 NM_CODE
            // MRM 코드의 한글명을 찾아서 subject 필드에 넣기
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

    /**
     * MegaNet TX: RMSRisk_SetWeightCodeF_s
     * 가중치설정 드롭다운용 구분 코드 목록 (MRM001~MRM202)
     */
    public GenericPageResponse findRmsWeightCodes() {
        try {
            List<SyHRCODE> mrmCodes = syHRCODERepository.findByClCodeStartingWithOrderByClCodeAscCdCodeAsc("MRM");
            // CD_CODE='*'인 행만 = 카테고리 헤더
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
            // CL_CODE의 표시명은 같은 CL_CODE + CD_CODE='*' 행의 NM_CODE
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

    // --- RMS 사업단별분포(월별) - RMS_산출결과를 사업단별 evaluationGrade 집계 ---

    /**
     * MegaNet TX: RMSGrpDistF_s
     * RMS_산출결과에서 적용월 기준 사원별 evaluationGrade를 사업단별로 집계.
     * SY_마감_사원마스터로 사원→사업단명 매핑.
     * 결과: 사업단명, 구성_정상/관심/요주의/집중관리/총합계, 구성비_정상/관심/요주의/집중관리
     */
    public GenericPageResponse findBuDistributionResponse(String applyMonth, int page, int size) {
        try {
            if (applyMonth == null || applyMonth.isEmpty()) {
                return GenericPageResponse.error("적용월(applyMonth) 파라미터가 필요합니다.");
            }

            List<RmsSChResult> results = rmsSChResultRepository.findByApplyMonth(applyMonth);
            if (results.isEmpty()) {
                return GenericPageResponse.success(Collections.emptyList(), 0, 0, size, page);
            }

            // SY_마감_사원마스터에서 사원→org 매핑 (같은 월도 사용)
            Set<String> empCodeSet = results.stream()
                    .map(RmsSChResult::getEmployeeCode)
                    .collect(Collectors.toSet());
            Map<String, SyClosingEmployeeMaster> empMap = loadClosingEmployeeMap(applyMonth, empCodeSet);

            // 사업단별 evaluationGrade 집계
            // MegaNet SP(RMSGrpDistF_s)는 퇴직 여부와 무관하게 RMS 산출결과에 있는 모든 사원을 포함
            Map<String, Map<String, Long>> buGradeCounts = new LinkedHashMap<>();
            for (RmsSChResult r : results) {
                String grade = r.getEvaluationGrade();
                // evaluationGrade가 null인 레코드만 제외 (등급 미산출)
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

            // 응답 맵 생성 (SAZ와 동일한 컬럼 구조)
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

    // --- RMS 조직별잔존리스크 - RMS_산출결과 + org hierarchy ---

    /**
     * MegaNet TX: RMSExtantRiskF_s
     * RMS_산출결과에서 적용월 기준 사원별 잔존리스크를 org hierarchy와 함께 반환.
     * evaluationGrade 필터 지원.
     */
    public GenericPageResponse findOrgResidualRiskResponse(String applyMonth, String evaluationGrade, int page, int size) {
        try {
            if (applyMonth == null || applyMonth.isEmpty()) {
                return GenericPageResponse.error("적용월(applyMonth) 파라미터가 필요합니다.");
            }

            List<RmsSChResult> results = rmsSChResultRepository.findByApplyMonth(applyMonth);
            if (evaluationGrade != null && !evaluationGrade.isEmpty()) {
                results = results.stream()
                        .filter(r -> evaluationGrade.equals(r.getEvaluationGrade()))
                        .collect(Collectors.toList());
            }
            if (results.isEmpty()) {
                return GenericPageResponse.success(Collections.emptyList(), 0, 0, size, page);
            }

            // SY_마감_사원마스터에서 사원→org hierarchy 매핑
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

    // --- Helper: SY_마감_사원마스터 employeeCode → businessUnitName 매핑 ---

    private Map<String, String> buildEmpToBuNameMap(String month, List<RmsSChResult> results) {
        Set<String> empCodes = results.stream()
                .map(RmsSChResult::getEmployeeCode)
                .collect(Collectors.toSet());
        Map<String, SyClosingEmployeeMaster> empMap = loadClosingEmployeeMap(month, empCodes);
        Map<String, String> buNameMap = new HashMap<>();
        for (Map.Entry<String, SyClosingEmployeeMaster> entry : empMap.entrySet()) {
            String buName = entry.getValue().getBusinessUnitName();
            buNameMap.put(entry.getKey(), buName != null && !buName.isEmpty() ? buName : "미분류");
        }
        return buNameMap;
    }

    private Map<String, SyClosingEmployeeMaster> loadClosingEmployeeMap(String month, Set<String> empCodes) {
        // MSSQL 2100 파라미터 제한 → 2000건씩 청크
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
