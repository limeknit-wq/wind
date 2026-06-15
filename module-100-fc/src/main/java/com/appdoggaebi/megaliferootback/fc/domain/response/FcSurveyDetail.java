package com.appdoggaebi.megaliferootback.fc.domain.response;

import com.appdoggaebi.megaliferootback.fc.domain.entity.FcSurvey;

import java.time.format.DateTimeFormatter;
import java.util.Map;

/** FC 상세 — 응답 본문(parsed Map) 포함. */
public class FcSurveyDetail {

    private static final DateTimeFormatter ISO = DateTimeFormatter.ISO_LOCAL_DATE_TIME;

    private final Long id;
    private final String token;
    private final String customerName;
    private final String phone;
    private final String birthDate;
    private final String status;
    private final String sentAt;
    private final String expiresAt;
    private final String completedAt;
    private final String alimtalkStatus;
    private final Map<String, Object> response;

    public FcSurveyDetail(FcSurvey e, Map<String, Object> parsedResponse) {
        this.id = e.getId();
        this.token = e.getToken();
        this.customerName = e.getCustomerName();
        this.phone = e.getPhone();
        this.birthDate = e.getBirthDate();
        this.status = e.getStatus();
        this.sentAt = e.getSentAt() == null ? null : e.getSentAt().format(ISO);
        this.expiresAt = e.getExpiresAt() == null ? null : e.getExpiresAt().format(ISO);
        this.completedAt = e.getCompletedAt() == null ? null : e.getCompletedAt().format(ISO);
        this.alimtalkStatus = e.getAlimtalkStatus();
        this.response = parsedResponse;
    }

    public Long getId() { return id; }
    public String getToken() { return token; }
    public String getCustomerName() { return customerName; }
    public String getPhone() { return phone; }
    public String getBirthDate() { return birthDate; }
    public String getStatus() { return status; }
    public String getSentAt() { return sentAt; }
    public String getExpiresAt() { return expiresAt; }
    public String getCompletedAt() { return completedAt; }
    public String getAlimtalkStatus() { return alimtalkStatus; }
    public Map<String, Object> getResponse() { return response; }
}
