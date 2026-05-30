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
 * 담당자(FC) × 생성일자 1건의 영업궁합 분석 결과. UNIQUE 보장.
 *
 * <p>흐름: GET /match/today 시 selector 가 본인 고객 중 룰베이스 점수 최고 1명 선정 →
 * PENDING INSERT + 비동기 Gemini → READY/FAILED. 변경 버튼은 같은 row UPDATE
 * (당일 분석 1건만 유지, 이력 X).
 *
 * <p>예상성사율 / 영업궁합점수는 Gemini 응답값 (룰베이스 점수는 selector 후보 정렬용으로만 사용,
 * 여기 저장 X).
 */
@Entity
@Table(name = "FC_영업궁합")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class FcMatch {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "일련번호")
    private Long id;

    @Column(name = "담당자코드", nullable = false, length = 10)
    private String managerEmployeeCode;

    /** yyyyMMdd (예: "20260530"). */
    @Column(name = "생성일자", nullable = false, length = 8)
    private String createdDate;

    /** 'P' / 'R' / 'F' — {@link FcMatchStatus} 와 동기. */
    @Column(name = "상태", nullable = false, length = 1)
    private String status;

    /** FC_고객.일련번호 — PENDING 시점부터 채워짐 (변경 시 갱신). */
    @Column(name = "고객일련번호")
    private Long customerId;

    @Column(name = "예상성사율")
    private Integer expectedSuccessRate;

    @Column(name = "영업궁합점수")
    private Integer matchScore;

    /** 콤마 구분. 예: "데이터 중심,신중형". */
    @Nationalized @Column(name = "고객성향", length = 200)
    private String traits;

    /** 콤마 구분. 예: "건강보험,종신보험". */
    @Nationalized @Column(name = "추천상품군", length = 200)
    private String productSuggestion;

    @Nationalized @Column(name = "추천전략", length = 500)
    private String strategy;

    @Nationalized @Column(name = "주의포인트", length = 500)
    private String caution;

    @Nationalized @Column(name = "응답원문", columnDefinition = "NVARCHAR(MAX)")
    private String rawResponse;

    @Nationalized @Column(name = "실패사유", length = 500)
    private String failureReason;

    @Column(name = "등록일시", nullable = false)
    private LocalDateTime registeredAt;

    @Column(name = "수정일시", nullable = false)
    private LocalDateTime modifiedAt;

    public static FcMatch createPending(String managerEmployeeCode, String createdDate, Long customerId) {
        FcMatch m = new FcMatch();
        m.managerEmployeeCode = managerEmployeeCode;
        m.createdDate = createdDate;
        m.status = FcMatchStatus.PENDING.getCode();
        m.customerId = customerId;
        LocalDateTime now = LocalDateTime.now();
        m.registeredAt = now;
        m.modifiedAt = now;
        return m;
    }

    public void markReady(Integer expectedSuccessRate, Integer matchScore, String traits,
                          String productSuggestion, String strategy, String caution, String rawResponse) {
        this.status = FcMatchStatus.READY.getCode();
        this.expectedSuccessRate = expectedSuccessRate;
        this.matchScore = matchScore;
        this.traits = traits;
        this.productSuggestion = productSuggestion;
        this.strategy = strategy;
        this.caution = caution;
        this.rawResponse = rawResponse;
        this.failureReason = null;
        this.modifiedAt = LocalDateTime.now();
    }

    public void markFailed(String reason) {
        this.status = FcMatchStatus.FAILED.getCode();
        this.failureReason = reason == null ? "Unknown"
                : reason.substring(0, Math.min(reason.length(), 500));
        this.modifiedAt = LocalDateTime.now();
    }

    /** 변경 버튼: 같은 row 의 고객을 교체하고 PENDING 으로 되돌림. */
    public void changeCustomer(Long newCustomerId) {
        this.customerId = newCustomerId;
        this.status = FcMatchStatus.PENDING.getCode();
        this.expectedSuccessRate = null;
        this.matchScore = null;
        this.traits = null;
        this.productSuggestion = null;
        this.strategy = null;
        this.caution = null;
        this.rawResponse = null;
        this.failureReason = null;
        this.modifiedAt = LocalDateTime.now();
    }

    /** retry — failed 상태를 다시 pending 으로 (Gemini 재호출 준비). 고객은 그대로. */
    public void markPendingRetry() {
        this.status = FcMatchStatus.PENDING.getCode();
        this.failureReason = null;
        this.modifiedAt = LocalDateTime.now();
    }

    public FcMatchStatus getStatusEnum() {
        return FcMatchStatus.fromCode(this.status);
    }

    public boolean isOwnedBy(String managerEmployeeCode) {
        return this.managerEmployeeCode != null && this.managerEmployeeCode.equals(managerEmployeeCode);
    }
}
