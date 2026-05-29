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

import java.time.LocalDateTime;

/** 강 단위 학습 완료 플래그 — lazy upsert (학습 시점에 INSERT). */
@Entity
@Table(name = "FC_교육진도")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class FcEducationProgress {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "일련번호")
    private Long id;

    @Column(name = "교육구매id", nullable = false)
    private Long purchaseId;

    /** root-common 교육강.일련번호. */
    @Column(name = "교육강id", nullable = false)
    private Long educationLessonId;

    /** 'T' / 'F'. */
    @Column(name = "완료여부", nullable = false, length = 1)
    private String completedYn;

    @Column(name = "완료일시")
    private LocalDateTime completedAt;

    @Column(name = "수정일시", nullable = false)
    private LocalDateTime modifiedAt;

    /** 진도율 계산용 — monotonic, max(기존, 신규). 한 번 도달한 위치는 되돌리지 않음. */
    @Column(name = "최대도달위치초")
    private Integer maxReachedSeconds;

    /** 이어보기 seek 용 — 마지막 저장 시점의 player time, 0초로 되돌릴 수 있음. */
    @Column(name = "마지막위치초")
    private Integer lastPositionSeconds;

    /** 영상 총 길이(초). 진도율 분모 — 첫 저장 시점에 기록. */
    @Column(name = "영상길이초")
    private Integer videoDurationSeconds;

    @Column(name = "마지막학습일시")
    private LocalDateTime lastWatchedAt;

    public static FcEducationProgress create(Long purchaseId, Long lessonId) {
        FcEducationProgress p = new FcEducationProgress();
        p.purchaseId = purchaseId;
        p.educationLessonId = lessonId;
        p.completedYn = "F";
        p.modifiedAt = LocalDateTime.now();
        return p;
    }

    public void markCompleted() {
        this.completedYn = "T";
        this.completedAt = LocalDateTime.now();
        this.modifiedAt = this.completedAt;
    }

    public void markIncomplete() {
        this.completedYn = "F";
        this.completedAt = null;
        this.modifiedAt = LocalDateTime.now();
    }

    public boolean isCompleted() {
        return "T".equals(this.completedYn);
    }

    /**
     * 학습 시간 갱신.
     * <ul>
     *   <li>maxReachedSeconds: max(기존, position) — 절대 감소하지 않음</li>
     *   <li>lastPositionSeconds: position 으로 덮어씀 (0초로 되돌릴 수 있음)</li>
     *   <li>videoDurationSeconds: 처음 비어있을 때만 기록 (영상 메타 신뢰)</li>
     *   <li>maxReached / duration ≥ 0.9 이고 아직 미완료면 자동 완료 처리</li>
     * </ul>
     */
    public void updatePosition(int positionSeconds, Integer durationSeconds) {
        if (positionSeconds < 0) positionSeconds = 0;
        if (this.maxReachedSeconds == null || positionSeconds > this.maxReachedSeconds) {
            this.maxReachedSeconds = positionSeconds;
        }
        this.lastPositionSeconds = positionSeconds;
        if (durationSeconds != null && durationSeconds > 0 && this.videoDurationSeconds == null) {
            this.videoDurationSeconds = durationSeconds;
        }
        LocalDateTime now = LocalDateTime.now();
        this.lastWatchedAt = now;
        this.modifiedAt = now;
        // 자동 완료 (90% 임계)
        int denom = this.videoDurationSeconds != null && this.videoDurationSeconds > 0
                ? this.videoDurationSeconds
                : (durationSeconds != null && durationSeconds > 0 ? durationSeconds : 0);
        if (denom > 0 && !isCompleted() && this.maxReachedSeconds * 10.0 / denom >= 9.0) {
            markCompleted();
        }
    }
}
