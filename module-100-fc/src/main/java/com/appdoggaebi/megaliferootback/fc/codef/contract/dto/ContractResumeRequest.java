package com.appdoggaebi.megaliferootback.fc.codef.contract.dto;

import com.appdoggaebi.megaliferootback.fc.codef.dto.TwoWayContext;

public class ContractResumeRequest {

    private ContractInfoAuthInput input;
    private TwoWayContext twoWay;
    private ContractVerifyValue verify;

    public ContractInfoAuthInput getInput() { return input; }
    public void setInput(ContractInfoAuthInput input) { this.input = input; }

    public TwoWayContext getTwoWay() { return twoWay; }
    public void setTwoWay(TwoWayContext twoWay) { this.twoWay = twoWay; }

    public ContractVerifyValue getVerify() { return verify; }
    public void setVerify(ContractVerifyValue verify) { this.verify = verify; }
}
