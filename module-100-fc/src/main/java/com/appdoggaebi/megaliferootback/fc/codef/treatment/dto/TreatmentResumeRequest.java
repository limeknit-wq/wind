package com.appdoggaebi.megaliferootback.fc.codef.treatment.dto;

import com.appdoggaebi.megaliferootback.fc.codef.dto.TwoWayContext;

public class TreatmentResumeRequest {

    private TreatmentAuthInput input;
    private TwoWayContext twoWay;

    public TreatmentAuthInput getInput() { return input; }
    public void setInput(TreatmentAuthInput input) { this.input = input; }

    public TwoWayContext getTwoWay() { return twoWay; }
    public void setTwoWay(TwoWayContext twoWay) { this.twoWay = twoWay; }
}
