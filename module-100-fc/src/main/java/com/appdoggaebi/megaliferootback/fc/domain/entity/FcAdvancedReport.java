package com.appdoggaebi.megaliferootback.fc.domain.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.NoArgsConstructor;
import org.hibernate.annotations.Nationalized;

import java.time.LocalDateTime;

/**
 * FC AI 고급 보고서 — 설문토큰별 Gemini 응답 캐시.
 *
 * <p>흐름: GET 시점에 row 없으면 PENDING INSERT + Gemini 비동기 호출 → READY/FAILED 로 UPDATE.
 * UNIQUE(담당자코드, 설문토큰) — 같은 설문은 한 번만 호출.
 */
@Entity
@Table(name = "FC_고급보고서")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class FcAdvancedReport {

    public static final String STATUS_PENDING = "P";
    public static final String STATUS_READY = "R";
    public static final String STATUS_FAILED = "F";

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "일련번호")
    private Long id;

    @Column(name = "담당자코드", nullable = false, length = 10)
    private String managerEmployeeCode;

    @Column(name = "설문토큰", nullable = false, length = 32)
    private String surveyToken;

    @Column(name = "상태", nullable = false, length = 1)
    private String status;

    @Nationalized
    @Column(name = "응답JSON", columnDefinition = "NVARCHAR(MAX)")
    private String responseJson;

    @Column(name = "모델", length = 50)
    private String model;

    @Nationalized
    @Column(name = "실패사유", length = 500)
    private String failureReason;

    @Column(name = "등록일시", nullable = false)
    private LocalDateTime registeredAt;

    @Column(name = "수정일시", nullable = false)
    private LocalDateTime modifiedAt;

    public static FcAdvancedReport createPending(String managerEmployeeCode, String surveyToken) {
        FcAdvancedReport r = new FcAdvancedReport();
        r.managerEmployeeCode = managerEmployeeCode;
        r.surveyToken = surveyToken;
        r.status = STATUS_PENDING;
        LocalDateTime now = LocalDateTime.now();
        r.registeredAt = now;
        r.modifiedAt = now;
        return r;
    }

    public void markReady(String responseJson, String model) {
        this.status = STATUS_READY;
        this.responseJson = responseJson;
        this.model = model;
        this.failureReason = null;
        this.modifiedAt = LocalDateTime.now();
    }

    public void markFailed(String reason) {
        this.status = STATUS_FAILED;
        this.failureReason = reason == null ? "Unknown" : reason.substring(0, Math.min(reason.length(), 500));
        this.modifiedAt = LocalDateTime.now();
    }

    public void markPendingRetry() {
        this.status = STATUS_PENDING;
        this.failureReason = null;
        this.modifiedAt = LocalDateTime.now();
    }

    public boolean isPending()  { return STATUS_PENDING.equals(this.status); }
    public boolean isReady()    { return STATUS_READY.equals(this.status); }
    public boolean isFailed()   { return STATUS_FAILED.equals(this.status); }

    public boolean isOwnedBy(String managerEmployeeCode) {
        return this.managerEmployeeCode != null && this.managerEmployeeCode.equals(managerEmployeeCode);
    }
}
