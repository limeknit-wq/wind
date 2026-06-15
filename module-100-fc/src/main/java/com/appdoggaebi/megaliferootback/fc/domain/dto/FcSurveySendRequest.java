package com.appdoggaebi.megaliferootback.fc.domain.dto;

/**
 * FC가 고객에게 사전 설문지 알림톡 발송 요청.
 *
 * 좌측 고객정보(이름/휴대전화)는 필수, 생년월일은 옵셔널.
 * 휴대전화는 형식 무관 입력 — 서버에서 숫자만 추출.
 */
public class FcSurveySendRequest {
    /** 알림톡 본문 {@code #{고객명}} 치환값. */
    private String customerName;
    /** 휴대전화 — 숫자/형식 무관 입력 (예: "010-1234-5678"). 서버에서 normalize. */
    private String phone;
    /** YYYYMMDD 또는 YYYY-MM-DD (옵셔널). */
    private String birthDate;

    public String getCustomerName() { return customerName; }
    public void setCustomerName(String customerName) { this.customerName = customerName; }

    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }

    public String getBirthDate() { return birthDate; }
    public void setBirthDate(String birthDate) { this.birthDate = birthDate; }
}
