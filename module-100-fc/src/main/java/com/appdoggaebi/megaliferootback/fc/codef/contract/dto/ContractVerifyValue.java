package com.appdoggaebi.megaliferootback.fc.codef.contract.dto;

/**
 * 프론트 ContractVerifyValue 미러.
 * - kind="sms"  : smsAuthNo 사용 (PASS 6자리)
 * - kind="simple": ok=true 면 simpleAuth="1", false 면 "0"
 */
public class ContractVerifyValue {

    private String kind;        // "sms" | "simple"
    private String smsAuthNo;
    private Boolean ok;

    public String getKind() { return kind; }
    public void setKind(String kind) { this.kind = kind; }

    public String getSmsAuthNo() { return smsAuthNo; }
    public void setSmsAuthNo(String smsAuthNo) { this.smsAuthNo = smsAuthNo; }

    public Boolean getOk() { return ok; }
    public void setOk(Boolean ok) { this.ok = ok; }
}
