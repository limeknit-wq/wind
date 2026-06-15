package com.appdoggaebi.megaliferootback.fc.domain.response;

import com.appdoggaebi.megaliferootback.fc.domain.entity.FcSurvey;

import java.time.format.DateTimeFormatter;

/** 공개 설문 페이지 진입 시 토큰 메타 — 고객 식별 정보 + 만료/완료 여부. */
public class FcSurveyPublicMeta {

    private static final DateTimeFormatter ISO = DateTimeFormatter.ISO_LOCAL_DATE_TIME;

    private final String customerName;
    private final String birthDate;
    private final String phone;
    private final String expiresAt;
    private final String status;
    private final boolean editable;

    public FcSurveyPublicMeta(FcSurvey e, boolean editable) {
        this.customerName = e.getCustomerName();
        this.birthDate = e.getBirthDate();
        this.phone = e.getPhone();
        this.expiresAt = e.getExpiresAt() == null ? null : e.getExpiresAt().format(ISO);
        this.status = e.getStatus();
        this.editable = editable;
    }

    public String getCustomerName() { return customerName; }
    public String getBirthDate() { return birthDate; }
    public String getPhone() { return phone; }
    public String getExpiresAt() { return expiresAt; }
    public String getStatus() { return status; }
    public boolean isEditable() { return editable; }
}
