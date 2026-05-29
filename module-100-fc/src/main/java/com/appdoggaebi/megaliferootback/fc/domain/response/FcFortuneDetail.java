package com.appdoggaebi.megaliferootback.fc.domain.response;

/**
 * FC 오늘 운세 응답.
 *
 * <p>{@code status} 가 "ready" 일 때만 운세 데이터 필드가 채워짐. "pending" / "failed" 는 빈 값.
 * 프론트는 status 분기로 카드/모달 표시 결정.
 */
public record FcFortuneDetail(
        String status,                // ready / pending / failed
        String fortuneDate,           // yyyy-MM-dd
        Integer overallScore,
        String overall,
        String sales,
        String relationship,
        String wealth,
        String health,
        String advice,
        LuckyColor luckyColor,
        Integer luckyNumber,
        String luckyDirection,
        String luckyTime,
        String failureReason          // status=failed 일 때 노출 가능
) {
    public record LuckyColor(String name, String hex) {}
}
