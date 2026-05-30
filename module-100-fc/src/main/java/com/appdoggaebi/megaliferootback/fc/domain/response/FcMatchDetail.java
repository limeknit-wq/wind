package com.appdoggaebi.megaliferootback.fc.domain.response;

import java.util.List;

/**
 * 영업궁합 응답.
 *
 * <p>status:
 * <ul>
 *   <li>"pending" — Gemini 응답 대기 중. 프론트는 3초 폴링.</li>
 *   <li>"ready" — 모든 필드 채워짐.</li>
 *   <li>"failed" — Gemini 실패. failureReason 표시 + 재시도 버튼.</li>
 *   <li>"empty" — 본인 고객 0건. 카드 빈 상태 ("고객을 먼저 등록해주세요").</li>
 * </ul>
 *
 * <p>traits 는 콤마-구분 문자열을 서비스에서 split 해 List 로 변환.
 */
public record FcMatchDetail(
        String status,                  // "pending" / "ready" / "failed" / "empty"
        Long customerId,                // 분석 대상 고객 ID (status="empty" 면 null)
        String customerName,
        String customerProgressStatus,  // 카드 메타: 진행단계 ("진행"/"대기"/"계약"/"취소")
        String customerLastContactedAt, // 카드 메타: 최근 상담일 "yyyy-MM-dd HH:mm" (null 가능)
        Integer expectedSuccessRate,    // 0~100 (도넛 표시)
        Integer matchScore,             // 0~100 (헤드라인)
        List<String> traits,            // 2~3개
        String productSuggestion,       // 콤마 구분
        String strategy,
        String caution,
        String failureReason,           // status="failed" 일 때만
        String registeredAt             // "yyyy-MM-dd HH:mm" — 분석 생성시각
) {}
