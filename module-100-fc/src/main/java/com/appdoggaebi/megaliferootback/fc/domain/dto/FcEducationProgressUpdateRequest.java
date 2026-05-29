package com.appdoggaebi.megaliferootback.fc.domain.dto;

/**
 * 강 단위 진도 update. 두 가지 모드 — 한 번에 하나만 보내거나, 함께 보내도 됨.
 * <ul>
 *   <li>{@code completed} — true/false 명시적 완료 토글. (기존 호환)</li>
 *   <li>{@code positionSeconds} + {@code durationSeconds} — Player tick 저장.
 *       서버는 maxReached = max(기존, position), lastPosition = position 으로 갱신.
 *       maxReached/duration ≥ 0.9 면 자동 완료 처리.</li>
 * </ul>
 */
public record FcEducationProgressUpdateRequest(
        Boolean completed,
        Integer positionSeconds,
        Integer durationSeconds
) {}
