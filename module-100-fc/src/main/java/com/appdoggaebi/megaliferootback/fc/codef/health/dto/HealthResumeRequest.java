package com.appdoggaebi.megaliferootback.fc.codef.health.dto;

import com.appdoggaebi.megaliferootback.fc.codef.dto.TwoWayContext;

public class HealthResumeRequest {

    private HealthCheckupAuthInput input;
    private TwoWayContext twoWay;

    public HealthCheckupAuthInput getInput() { return input; }
    public void setInput(HealthCheckupAuthInput input) { this.input = input; }

    public TwoWayContext getTwoWay() { return twoWay; }
    public void setTwoWay(TwoWayContext twoWay) { this.twoWay = twoWay; }
}
