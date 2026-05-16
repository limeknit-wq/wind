package com.appdoggaebi.megaliferootback.auth.sms.dto;

public class SmsRequest {
    /** 휴대폰 번호 (하이픈 포함/미포함 모두 허용, 서버에서 정규화) */
    private String phoneNo;
    /** verify 시점에만 사용. send 시점에는 null */
    private String code;

    public String getPhoneNo() { return phoneNo; }
    public void setPhoneNo(String phoneNo) { this.phoneNo = phoneNo; }

    public String getCode() { return code; }
    public void setCode(String code) { this.code = code; }
}
