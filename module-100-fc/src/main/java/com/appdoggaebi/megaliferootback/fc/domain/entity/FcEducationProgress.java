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
}
