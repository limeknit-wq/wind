package com.appdoggaebi.megaliferootback.fc.domain.response;

import java.util.List;

/**
 * e-클린 보험설계사 정보 조회(eclean.knia.or.kr) 응답.
 *
 * <p>스크래핑 가능한 범위만 포함 — 보험소비자 메뉴의 "보험설계사정보조회" 흐름.
 * 모집실적/교육정보는 본인 인증이 필요한 "모집종사자 본인정보조회" 흐름이라 자동화 대상 아님.
 *
 * <p>퍼센트 값은 표시 그대로 문자열로 보관 — 사이트가 결측치 표기를 {@code "-"} 로 보내므로
 * Number 변환은 프론트에서 처리 (또는 표시 그대로 노출).
 */
public record KniaCleanAgentInfo(
        String name,                  // 성명
        String uno,                   // 고유번호
        String corpName,              // 현 소속사
        String asOfDate,              // YYYY.MM.DD (조회 시점 표시용)
        List<Career> careers,         // 경력
        List<Sanction> sanctions,     // 제재이력
        List<FraudSanction> fraudSanctions,  // 보험사기 관련 자체제재
        List<Excellence> excellences, // 우수설계사인증
        boolean infOpenYn,            // 신뢰도정보 공개 동의 여부
        List<RatioRow> badSalesRates, // 불완전판매율 (월별/연도 합계)
        List<RatioRow> retentionRates, // 보험계약유지율
        List<IndustryAverage> industryAverages  // 업계 평균 참고치
) {
    /** 경력 1행. */
    public record Career(String period, String corpName) {}

    /** 제재이력 1행 — 데이터 없을 때 emptyMessage 채움. */
    public record Sanction(String period, String content, String emptyMessage) {}

    /** 보험사기 자체제재 1행. */
    public record FraudSanction(
            String reportedDate, String company, String type,
            String amount, String startDate, String endDate,
            String emptyMessage
    ) {}

    /** 우수설계사인증 1행. */
    public record Excellence(String year, String corpName, String type, String certNo, String emptyMessage) {}

    /**
     * 신뢰도 통계 1행 (월 또는 연도 합계).
     * <ul>
     *   <li>pefoYm: 표시용 라벨 (예: "2025.합계", "2025.02월")</li>
     *   <li>life13, nonLife13: 13차월 유지율 또는 불완전판매율 생/손</li>
     *   <li>life25, nonLife25: 25차월 유지율 (불완전판매율은 null/미사용)</li>
     *   <li>total: 불완전판매율 합계 (유지율은 null)</li>
     * </ul>
     * 결측치는 "-" 로 표기.
     */
    public record RatioRow(
            String pefoYm,
            String life13,
            String nonLife13,
            String life25,
            String nonLife25,
            String total,
            boolean isYearTotal  // "합계" 행이면 true (배경색 강조용)
    ) {}

    /** 업계 평균 1행 (연도별). */
    public record IndustryAverage(
            String year,
            String lifeBadSales,
            String nonLifeBadSales,
            String life13Retention,
            String nonLife13Retention,
            String life25Retention,
            String nonLife25Retention
    ) {}
}
