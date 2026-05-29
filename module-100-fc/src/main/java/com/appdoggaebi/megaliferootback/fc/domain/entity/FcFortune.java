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
 * FC 사원의 오늘 운세 — Gemini 생성, 사원×날짜 1건 (UNIQUE 보장).
 *
 * <p>흐름: GET 시점에 없으면 PENDING 으로 INSERT 후 Gemini 비동기 호출 → 완료 시 READY/FAILED 로 UPDATE.
 */
@Entity
@Table(name = "FC_운세")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class FcFortune {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "일련번호")
    private Long id;

    @Column(name = "사원코드", nullable = false, length = 10)
    private String employeeCode;

    /** yyyyMMdd (예: "20260530"). */
    @Column(name = "운세날짜", nullable = false, length = 8)
    private String fortuneDate;

    /** 'P' / 'R' / 'F' — {@link FcFortuneStatus} 와 동기. */
    @Column(name = "상태", nullable = false, length = 1)
    private String status;

    @Column(name = "종합운점수")
    private Integer overallScore;

    @Nationalized @Column(name = "종합운", columnDefinition = "NVARCHAR(MAX)")
    private String overall;

    @Nationalized @Column(name = "영업운", columnDefinition = "NVARCHAR(MAX)")
    private String sales;

    @Nationalized @Column(name = "인간관계운", columnDefinition = "NVARCHAR(MAX)")
    private String relationship;

    @Nationalized @Column(name = "재물운", columnDefinition = "NVARCHAR(MAX)")
    private String wealth;

    @Nationalized @Column(name = "건강운", columnDefinition = "NVARCHAR(MAX)")
    private String health;

    @Nationalized @Column(name = "오늘의조언", length = 500)
    private String advice;

    @Nationalized @Column(name = "행운의색명", length = 30)
    private String luckyColorName;

    @Column(name = "행운의색hex", length = 7)
    private String luckyColorHex;

    @Column(name = "행운의숫자")
    private Integer luckyNumber;

    @Nationalized @Column(name = "행운의방향", length = 20)
    private String luckyDirection;

    @Nationalized @Column(name = "행운의시간", length = 20)
    private String luckyTime;

    @Nationalized @Column(name = "응답원문", columnDefinition = "NVARCHAR(MAX)")
    private String rawResponse;

    @Nationalized @Column(name = "실패사유", length = 500)
    private String failureReason;

    @Column(name = "등록일시", nullable = false)
    private LocalDateTime registeredAt;

    @Column(name = "수정일시", nullable = false)
    private LocalDateTime modifiedAt;

    public static FcFortune createPending(String employeeCode, String fortuneDate) {
        FcFortune f = new FcFortune();
        f.employeeCode = employeeCode;
        f.fortuneDate = fortuneDate;
        f.status = FcFortuneStatus.PENDING.getCode();
        LocalDateTime now = LocalDateTime.now();
        f.registeredAt = now;
        f.modifiedAt = now;
        return f;
    }

    public void markReady(Integer overallScore, String overall, String sales,
                          String relationship, String wealth, String health,
                          String advice, String luckyColorName, String luckyColorHex,
                          Integer luckyNumber, String luckyDirection, String luckyTime,
                          String rawResponse) {
        this.status = FcFortuneStatus.READY.getCode();
        this.overallScore = overallScore;
        this.overall = overall;
        this.sales = sales;
        this.relationship = relationship;
        this.wealth = wealth;
        this.health = health;
        this.advice = advice;
        this.luckyColorName = luckyColorName;
        this.luckyColorHex = luckyColorHex;
        this.luckyNumber = luckyNumber;
        this.luckyDirection = luckyDirection;
        this.luckyTime = luckyTime;
        this.rawResponse = rawResponse;
        this.failureReason = null;
        this.modifiedAt = LocalDateTime.now();
    }

    public void markFailed(String reason) {
        this.status = FcFortuneStatus.FAILED.getCode();
        this.failureReason = reason == null ? "Unknown" : reason.substring(0, Math.min(reason.length(), 500));
        this.modifiedAt = LocalDateTime.now();
    }

    /** retry — failed 상태를 다시 pending 으로 (Gemini 재호출 준비). */
    public void markPendingRetry() {
        this.status = FcFortuneStatus.PENDING.getCode();
        this.failureReason = null;
        this.modifiedAt = LocalDateTime.now();
    }

    public FcFortuneStatus getStatusEnum() {
        return FcFortuneStatus.fromCode(this.status);
    }

    public boolean isOwnedBy(String employeeCode) {
        return this.employeeCode != null && this.employeeCode.equals(employeeCode);
    }
}
