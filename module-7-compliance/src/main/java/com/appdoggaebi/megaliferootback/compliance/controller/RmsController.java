package com.appdoggaebi.megaliferootback.compliance.controller;

import com.appdoggaebi.megaliferootback.common.domain.response.GenericPageResponse;
import com.appdoggaebi.megaliferootback.compliance.domain.response.ResponseRmsResultPage;
import com.appdoggaebi.megaliferootback.compliance.service.RmsService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/compliance/rms")
public class RmsController {

    private final RmsService rmsService;

    @GetMapping("/results")
    public ResponseRmsResultPage getRmsResults(
            @RequestParam(required = false) String applyMonth,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return rmsService.findRmsResultsResponse(applyMonth, storeCode, employeeCode, page, size);
    }

    /**
     * RMS 가중치설정 — SY_HRCODE 테이블에서 CL_CODE 기준 조회
     * MegaNet TX: RMSRisk_SetWeightF_s (CL_CODE 파라미터로 필터)
     * 그리드 컬럼: 구분(subject), 코드(cdCode), 상세명칭(nmCode), 가중치(strRelation1)
     */
    @GetMapping("/weights")
    public GenericPageResponse getRmsWeights(
            @RequestParam(required = false) String clCode,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return rmsService.findRmsWeightsResponse(clCode, page, size);
    }

    /**
     * RMS 가중치 구분 코드 목록 (드롭다운용)
     * MegaNet TX: RMSRisk_SetWeightCodeF_s
     * MRM001~MRM009, MRM201~MRM202 (11개)
     */
    @GetMapping("/weight-codes")
    public GenericPageResponse getRmsWeightCodes() {
        return rmsService.findRmsWeightCodes();
    }

    /**
     * RMS 사업단별분포(월별)
     * MegaNet TX: RMSGrpDistF_s
     * RMS_산출결과를 사업단별 evaluationGrade 집계 (정상/관심/요주의/집중관리)
     */
    @GetMapping("/bu-distribution")
    public GenericPageResponse getBuDistribution(
            @RequestParam(required = false) String applyMonth,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "50") int size) {
        return rmsService.findBuDistributionResponse(applyMonth, page, size);
    }

    /**
     * RMS 조직별잔존리스크
     * MegaNet TX: RMSExtantRiskF_s
     * RMS_산출결과 + SY_마감_사원마스터 org hierarchy
     */
    @GetMapping("/org-residual-risk")
    public GenericPageResponse getOrgResidualRisk(
            @RequestParam(required = false) String applyMonth,
            @RequestParam(required = false) String evaluationGrade,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return rmsService.findOrgResidualRiskResponse(applyMonth, evaluationGrade, page, size);
    }
}
