package com.appdoggaebi.megaliferootback.fc.domain.response;

/**
 * 강 단위 진도 — 공용에서 받은 강 메타 + FC 학습 상태 머지.
 *
 * <p>{@code lastPositionSeconds} 가 0보다 크면 player 진입 시 그 위치로 seek.
 * {@code maxReachedSeconds} 는 진도율 표시·완료 여부 판정에 사용 (monotonic).
 */
public record FcEducationLessonProgress(
        Long lessonId,
        Integer sequence,
        String title,
        String duration,
        Boolean preview,
        String muxPlaybackId,        // 본인 구매 시 공개, 비구매(preview만) 시는 본 화면 자체 안 노출
        String muxStatus,
        Boolean completed,
        String completedAt,
        Integer maxReachedSeconds,
        Integer lastPositionSeconds,
        Integer videoDurationSeconds,
        /** 마지막 학습 시각 (포커스 복원용). null 이면 한 번도 본 적 없음. */
        String lastWatchedAt
) {}
