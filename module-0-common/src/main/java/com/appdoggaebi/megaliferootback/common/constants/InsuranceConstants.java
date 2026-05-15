package com.appdoggaebi.megaliferootback.common.constants;

import java.util.Map;

/**
 * 보험사/보험종목 공통 코드 매핑
 * — 프로젝트 전체에서 이 상수를 사용할 것 (각 모듈 중복 금지)
 */
public final class InsuranceConstants {

    private InsuranceConstants() {}

    /** 보험사코드 → 보험사명 */
    public static final Map<String, String> INSURANCE_COMPANY_NAME_MAP = Map.ofEntries(
            // 생보
            Map.entry("ISR101", "교보생명"),
            Map.entry("ISR102", "DB생명"),
            Map.entry("ISR103", "동양생명"),
            Map.entry("ISR104", "흥국생명"),
            Map.entry("ISR105", "KDB생명"),
            Map.entry("ISR106", "미래에셋생명"),
            Map.entry("ISR107", "한화생명"),
            Map.entry("ISR108", "삼성생명"),
            Map.entry("ISR109", "AIA생명"),
            Map.entry("ISR110", "ABL생명"),
            Map.entry("ISR111", "(구)신한생명"),
            Map.entry("ISR112", "메트라이프"),
            Map.entry("ISR113", "iM라이프"),
            Map.entry("ISR114", "라이나생명"),
            Map.entry("ISR115", "PCA생명"),
            Map.entry("ISR116", "NH생명"),
            Map.entry("ISR117", "푸본현대생명"),
            Map.entry("ISR118", "신한라이프"),
            Map.entry("ISR119", "KB라이프"),
            Map.entry("ISR120", "처브라이프생명"),
            Map.entry("ISR121", "푸르덴셜생명"),
            Map.entry("ISR122", "IBK연금"),
            Map.entry("ISR124", "카디프생명"),
            Map.entry("ISR126", "하나생명"),
            // 손보
            Map.entry("ISR201", "KB손보"),
            Map.entry("ISR202", "DB손보"),
            Map.entry("ISR203", "MG손보"),
            Map.entry("ISR204", "AIG손보"),
            Map.entry("ISR205", "메리츠화재"),
            Map.entry("ISR206", "한화손보"),
            Map.entry("ISR207", "현대해상"),
            Map.entry("ISR208", "흥국화재"),
            Map.entry("ISR209", "롯데손보"),
            Map.entry("ISR210", "삼성화재"),
            Map.entry("ISR211", "하나손보"),
            Map.entry("ISR212", "농협손보"),
            Map.entry("ISR213", "라이나손보")
    );

    /** 자동차 보험종목 코드 → 명칭 */
    public static final Map<String, String> AUTO_INSURANCE_TYPE_MAP = Map.of(
            "1", "개인용",
            "2", "업무용",
            "3", "영업용",
            "4", "이륜차",
            "5", "화물차"
    );

    /** 보험사코드 → 보험사명 조회 (없으면 코드 그대로 반환) */
    public static String getInsuranceCompanyName(String code) {
        if (code == null) return null;
        return INSURANCE_COMPANY_NAME_MAP.getOrDefault(code, code);
    }

    /** 생보 여부 */
    public static boolean isLifeInsurance(String code) {
        return code != null && code.startsWith("ISR1");
    }

    /** 손보 여부 */
    public static boolean isNonLifeInsurance(String code) {
        return code != null && code.startsWith("ISR2");
    }
}
