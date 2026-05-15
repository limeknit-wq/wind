package com.appdoggaebi.megaliferootback.fc.codef.healthAge.dto;

import com.appdoggaebi.megaliferootback.fc.codef.dto.TwoWayContext;

public class HealthAgeResumeRequest {
    private HealthAgeAuthInput input;
    private TwoWayContext twoWay;

    public HealthAgeAuthInput getInput() { return input; }
    public void setInput(HealthAgeAuthInput input) { this.input = input; }

    public TwoWayContext getTwoWay() { return twoWay; }
    public void setTwoWay(TwoWayContext twoWay) { this.twoWay = twoWay; }
}
