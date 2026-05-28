package com.appdoggaebi.megaliferootback.fc.domain.response;

/** 강 단위 진도 — 공용에서 받은 강 메타 + FC 학습 상태 머지. */
public record FcEducationLessonProgress(
        Long lessonId,
        Integer sequence,
        String title,
        String duration,
        Boolean preview,
        String muxPlaybackId,        // 본인 구매 시 공개, 비구매(preview만) 시는 본 화면 자체 안 노출
        String muxStatus,
        Boolean completed,
        String completedAt
) {}
