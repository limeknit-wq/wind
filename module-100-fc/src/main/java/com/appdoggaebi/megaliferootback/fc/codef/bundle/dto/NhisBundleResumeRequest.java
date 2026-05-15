package com.appdoggaebi.megaliferootback.fc.codef.bundle.dto;

import com.appdoggaebi.megaliferootback.fc.codef.dto.TwoWayContext;

/**
 * Bundle resume 요청.
 *
 * - input: start 와 동일한 본인정보
 * - id: start 에서 발급받은 묶음 식별값
 * - treatmentTwoWay / healthCheckupTwoWay / healthAgeTwoWay: 각 API 1차 응답에서 추출한 추가인증 컨텍스트
 *   (해당 API 1차 호출이 실패했다면 null 가능 — 백엔드에서 nullable 처리)
 */
public class NhisBundleResumeRequest {
    private NhisBundleAuthInput input;
    private String id;
    private TwoWayContext treatmentTwoWay;
    private TwoWayContext healthCheckupTwoWay;
    private TwoWayContext healthAgeTwoWay;

    public NhisBundleAuthInput getInput() { return input; }
    public void setInput(NhisBundleAuthInput input) { this.input = input; }

    public String getId() { return id; }
    public void setId(String id) { this.id = id; }

    public TwoWayContext getTreatmentTwoWay() { return treatmentTwoWay; }
    public void setTreatmentTwoWay(TwoWayContext treatmentTwoWay) { this.treatmentTwoWay = treatmentTwoWay; }

    public TwoWayContext getHealthCheckupTwoWay() { return healthCheckupTwoWay; }
    public void setHealthCheckupTwoWay(TwoWayContext healthCheckupTwoWay) { this.healthCheckupTwoWay = healthCheckupTwoWay; }

    public TwoWayContext getHealthAgeTwoWay() { return healthAgeTwoWay; }
    public void setHealthAgeTwoWay(TwoWayContext healthAgeTwoWay) { this.healthAgeTwoWay = healthAgeTwoWay; }
}
