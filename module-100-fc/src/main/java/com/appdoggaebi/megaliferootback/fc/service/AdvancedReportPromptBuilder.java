package com.appdoggaebi.megaliferootback.fc.service;

import com.appdoggaebi.megaliferootback.fc.domain.dto.AdvancedReportContext;
import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Component;

/**
 * AI 고급 보고서 프롬프트 빌더 — Gemini Pro 3-way 호출.
 *
 * <p>각 빌더 메서드는 단일 JSON 응답을 강제하고, 객관식만 입력된 경우에도 페이지가 비지 않도록
 * {@link SurveyOptionDefaults} 의 통계 상수를 함께 주입한다. 임의 추정은 금지하며, 옵션·통계·custom
 * 외 정보는 {@code "미지정"} 또는 {@code null} 로 표기하고 {@code estimated:true} 플래그로 구분한다.
 */
@Component
public class AdvancedReportPromptBuilder {

    private static final Logger log = LoggerFactory.getLogger(AdvancedReportPromptBuilder.class);

    private final ObjectMapper mapper = new ObjectMapper();

    /**
     * 보고서 호칭 — customer.name 전체 + " 님" (예: "김종완 님").
     * 이름이 비어있거나 추출 불가하면 "고객님" 폴백.
     */
    private static String extractHonorific(Object customerObj) {
        if (!(customerObj instanceof java.util.Map)) return "고객님";
        Object name = ((java.util.Map<?, ?>) customerObj).get("name");
        if (!(name instanceof String s) || s.isBlank()) return "고객님";
        return s.trim() + " 님";
    }

    private static String honorificBlock(Object customerObj) {
        String honor = extractHonorific(customerObj);
        return "\n\n## ★ 본 응답에서 사용할 호칭 (절대 변경 금지)\n"
                + "고객을 부르는 호칭은 본 보고서 전체에서 오직 **`" + honor + "`** 만 사용한다.\n"
                + "성씨만 따로 줄여서 부르지 말 것 (예: 위 호칭이 '김종완 님' 이면 '김 님' 으로 줄이지 말고 '김종완 님' 전체로 호칭).\n"
                + "임의로 다른 이름이나 호칭을 만들지 않는다. 예시 프롬프트에 박힌 다른 성씨가 있어도 그대로 베끼지 않는다.\n";
    }

    // ==================================================================
    // 호출 1 — 성향·가치관 + 설문 응답 요약
    // ==================================================================
    public String buildPersonalityAndSummary(AdvancedReportContext ctx) {
        String customerJson = safeJson(ctx.getCustomer());
        String surveyJson = safeJson(ctx.getSurvey());

        return ""
                + COMMON_HEADER
                + honorificBlock(ctx.getCustomer())
                + "\n\n## 이번 호출 목적\n"
                + "1. **설문 응답 요약 (INDEX 4)** — Q1~Q10 응답을 표 형태로 정리한다.\n"
                + "2. **성향·가치관 분석 (INDEX 7)** — Q2 응답을 6대 축으로 분석하고 본 보고서 전반의 어조 가이드를 결정한다.\n"
                + "\n## 입력\n"
                + "\n### customer\n```json\n" + customerJson + "\n```\n"
                + "\n### survey (설문 envelope)\n```json\n" + surveyJson + "\n```\n"
                + "\n" + RULES_OPTION_ONLY
                + "\n\n## 응답 JSON 스키마 (정확히 이 형태로만 반환)\n"
                + "```json\n"
                + "{\n"
                + "  \"surveySummary\": {\n"
                + "    \"intro\": \"본 보고서 13~16번 챕터의 코칭은 이 응답을 기반으로 작성되었습니다 (1문장).\",\n"
                + "    \"rows\": [\n"
                + "      { \"no\": \"Q1\", \"category\": \"직업\", \"selectedPills\": [\"사무직/회사원\"], \"customNote\": \"고객이 자유 입력한 텍스트 또는 빈 문자열\" },\n"
                + "      ... 총 10개 (Q1~Q10)\n"
                + "    ]\n"
                + "  },\n"
                + "  \"personality\": {\n"
                + "    \"keywords\": [\"신중·내향\", \"분석가형\", \"안정 추구\", \"가족 중심\", \"숫자 신뢰\"],  // 정확히 5개\n"
                + "    \"axes\": {\n"
                + "      \"extroversion\": { \"value\": 20, \"label\": \"내향 80%\", \"interpretation\": \"한 문장\" },\n"
                + "      \"logic\":         { \"value\": 75, \"label\": \"논리 75%\", \"interpretation\": \"한 문장\" },\n"
                + "      \"planning\":      { \"value\": 85, \"label\": \"계획 85%\", \"interpretation\": \"한 문장\" },\n"
                + "      \"stability\":     { \"value\": 80, \"label\": \"안정 80%\", \"interpretation\": \"한 문장\" },\n"
                + "      \"familyFocus\":   { \"value\": 90, \"label\": \"가족 90%\", \"interpretation\": \"한 문장\" },\n"
                + "      \"trust\":         { \"value\": 50, \"label\": \"균형(다소 의심)\", \"interpretation\": \"한 문장\" }\n"
                + "    },\n"
                + "    \"effectiveApproach\": [\"설명은 데이터·근거 중심으로...\", \"...\"],  // 3~6개\n"
                + "    \"avoidApproach\":     [\"시간 압박 → 거부 트리거\", \"...\"],         // 3~6개\n"
                + "    \"toneGuide\": \"본 보고서의 어조 — 한 단락 (3~4문장). 데이터 우선/감정 우선, 분할 의사결정 권유 여부 등 명시\"\n"
                + "  }\n"
                + "}\n"
                + "```\n"
                + "\n응답은 위 JSON만 반환. 마크다운, 설명, 코드블록 펜스 모두 금지. 첫 글자가 `{` 여야 한다.";
    }

    // ==================================================================
    // 호출 2 — 재무·자산 코칭 + 직업·커리어 분석
    // ==================================================================
    public String buildFinanceAndCareer(AdvancedReportContext ctx) {
        String customerJson = safeJson(ctx.getCustomer());
        String surveyJson = safeJson(ctx.getSurvey());
        String bioAgeJson = safeJson(ctx.getBioAge());
        String contractJson = safeJson(ctx.getContractSummary());

        return ""
                + COMMON_HEADER
                + honorificBlock(ctx.getCustomer())
                + "\n\n## 이번 호출 목적\n"
                + "1. **재무·자산 코칭 (INDEX 5)** — 가구 현금흐름 + 자산·부채 대차 + 노후 시뮬레이션 3 영역.\n"
                + "2. **직업·커리어 분석 (INDEX 6)** — 직군 건강 리스크 + 소득 곡선 시뮬레이션 + 4가지 커리어 시나리오.\n"
                + "\n## 입력\n"
                + "\n### customer\n```json\n" + customerJson + "\n```\n"
                + "\n### survey\n```json\n" + surveyJson + "\n```\n"
                + "\n### bioAge (자체 산출 생체나이/장기나이)\n```json\n" + bioAgeJson + "\n```\n"
                + "\n### contractSummary (보유 보험 요약)\n```json\n" + contractJson + "\n```\n"
                + "\n" + RULES_OPTION_ONLY
                + "\n\n## 응답 JSON 스키마\n"
                + "```json\n"
                + "{\n"
                + "  \"finance\": {\n"
                + "    \"estimated\": true,                              // custom 비어있어 옵션·통계로 추정한 경우 true\n"
                + "    \"asOfMonth\": \"{{현재년월 YYYY.MM}}\",\n"
                + "    \"householdIncomeWon\": null,                     // Q3 구간 중앙값 (만원→원). 비정기/미지정 시 null\n"
                + "    \"savingRate\": null,                             // 0.0~1.0. Q4 매핑값 (예: 30~50% 저축 → 0.40)\n"
                + "    \"debtRatio\": null,                              // 0.0~1.0, custom 에 부채 정보 있을 때만\n"
                + "    \"cashflow\": [\n"
                + "      // ▼ 형식 예시. 실제는 Q3 소득 + Q4 저축률 + Q5 자산 + Q6 가족 기반 8~14개 행.\n"
                + "      { \"category\": \"총소득(세후)\", \"amountWon\": null, \"ratio\": 1.0, \"diagnosis\": \"한 문장\" },\n"
                + "      ... (8~14개 행)\n"
                + "    ],\n"
                + "    \"cashflowVerdict\": { \"headline\": \"{{한 줄 진단 요약}}\", \"body\": \"3~4문장 진단. Q3/Q4/Q5 기반\" },\n"
                + "    \"balanceSheet\": [\n"
                + "      // ▼ Q5 자산현황 옵션에 따라 행 구성. 부동산/예적금/주식/가상자산/연금 등.\n"
                + "      { \"category\": \"{{자산 카테고리}}\", \"amountWon\": null, \"ratio\": null, \"note\": \"\" },\n"
                + "      ... (5~8개 행)\n"
                + "    ],\n"
                + "    \"keyRatios\": [\n"
                + "      // ▼ 3개. 실제 응답의 자산 구성에 따른 비율로 (부동산 편중도 / 유동자산 비율 / DTI 등 중 적합한 것).\n"
                + "      // body 는 1~2 짧은 문장 (총 2줄 분량). 길게 늘어뜨리지 말 것.\n"
                + "      { \"title\": \"{{비율 이름 + 수치}}\", \"body\": \"1~2 짧은 문장 (총 2줄 분량)\" },\n"
                + "      { \"title\": \"{{...}}\",             \"body\": \"...\" },\n"
                + "      { \"title\": \"{{...}}\",             \"body\": \"...\" }\n"
                + "    ],\n"
                + "    \"rebalance3y\": [\n"
                + "      { \"category\": \"{{자산 카테고리}}\", \"current\": \"{{%}}\", \"target\": \"{{%~%}}\", \"action\": \"한 문장\" },\n"
                + "      ... (4~6개 행)\n"
                + "    ],\n"
                + "    \"retirement\": {\n"
                + "      \"neededWon\": null,    // 65세 노후필요액. customer.age 기준 산출. 미지정 null.\n"
                + "      \"expectedWon\": null,  // 현 패턴 유지 시 예상 자산\n"
                + "      \"shortageWon\": null,  // 차이 (음수 가능)\n"
                + "      \"assumptions\": [\n"
                + "        { \"category\": \"{{자산 항목}}\", \"current\": \"{{현재}}\", \"at65\": \"{{65세 예상}}\", \"basis\": \"한 줄\" },\n"
                + "        ... (5~7개 행)\n"
                + "      ]\n"
                + "    },\n"
                + "    \"shortageScenarios\": [\n"
                + "      // ▼ 3개. 노후 채널 신설 / 자산 재배분 / 은퇴 시기 연장 등.\n"
                + "      { \"title\": \"① {{시나리오}}\", \"body\": \"3~4문장\", \"outcome\": \"{{결과 요약}}\" },\n"
                + "      { \"title\": \"② {{...}}\",     \"body\": \"...\",    \"outcome\": \"...\" },\n"
                + "      { \"title\": \"③ {{...}}\",     \"body\": \"...\",    \"outcome\": \"...\" }\n"
                + "    ],\n"
                + "    \"recommendation\": \"권장 결론 — 3~4문장\",\n"
                + "    \"coreMessage\": \"💡 핵심 메시지 박스 — 3~5문장 (도미노 시나리오 등 강조)\"\n"
                + "  },\n"
                + "  \"career\": {\n"
                + "    \"estimated\": true,\n"
                + "    \"position\": {\n"
                + "      // ▼ Q1 직업 옵션 + custom 텍스트 기반. custom 비어있으면 옵션 그대로 (예: \"사무직 / 회사원\").\n"
                + "      \"company\":  \"{{소속·직무 — Q1 기반}}\",\n"
                + "      \"role\":     \"{{역할 — custom 에서 추출, 없으면 직군 일반 표현}}\",\n"
                + "      \"workType\": \"{{근무 형태 — custom 에서 추출, 없으면 \\\"미지정\\\"}}\"\n"
                + "    },\n"
                + "    \"riskProfile\": [\n"
                + "      // ▼ Q1 직업 옵션의 직군 특성에 맞춘 리스크 (좌식/스트레스/야간/통근 등). 5~7개.\n"
                + "      { \"area\": \"{{리스크 영역}}\", \"intensity\": \"{{매우 높음|높음|중상|낮음}}\", \"interpretation\": \"한 줄\" },\n"
                + "      ... (5~7개 행)\n"
                + "    ],\n"
                + "    \"incomeCurve\": [\n"
                + "      // ▼ Q1 직업 기반 연차별 추정 곡선. 현재 나이부터 정년까지 5~7개 행.\n"
                + "      { \"age\": \"{{현재나이}}세 (현재)\", \"annualWon\": null, \"monthlyNetWon\": null, \"basis\": \"한 줄\" },\n"
                + "      ... (5~7개 행)\n"
                + "    ],\n"
                + "    \"scenarios\": [\n"
                + "      // ▼ 정확히 4개. 합계 1.0. Q1 직업 + Q2 성향 기반 시나리오와 확률.\n"
                + "      { \"name\": \"A. {{시나리오}}\", \"probability\": 0.0, \"flow\": \"한 줄\", \"insuranceImplication\": \"한 줄\" },\n"
                + "      { \"name\": \"B. {{...}}\",     \"probability\": 0.0, \"flow\": \"...\", \"insuranceImplication\": \"...\" },\n"
                + "      { \"name\": \"C. {{...}}\",     \"probability\": 0.0, \"flow\": \"...\", \"insuranceImplication\": \"...\" },\n"
                + "      { \"name\": \"D. {{...}}\",     \"probability\": 0.0, \"flow\": \"...\", \"insuranceImplication\": \"...\" }\n"
                + "    ],\n"
                + "    \"coachingCore\": \"커리어 코칭 핵심 — 3~4문장. 시나리오 합산 % + 보장 시사점 강조\"\n"
                + "  }\n"
                + "}\n"
                + "```\n"
                + "\n응답은 위 JSON만. 첫 글자가 `{` 여야 한다.";
    }

    // ==================================================================
    // 호출 3 — 가족·관계 분석 + 핵심 고민 & AI 종합 코칭
    // ==================================================================
    public String buildFamilyAndCoreConcern(AdvancedReportContext ctx) {
        String customerJson = safeJson(ctx.getCustomer());
        String surveyJson = safeJson(ctx.getSurvey());
        String bioAgeJson = safeJson(ctx.getBioAge());
        String contractJson = safeJson(ctx.getContractSummary());

        return ""
                + COMMON_HEADER
                + honorificBlock(ctx.getCustomer())
                + "\n\n## 이번 호출 목적\n"
                + "1. **가족·관계 분석 (INDEX 8)** — 가족 구성원 프로파일 + 부양 부담 타임라인 + 가족 보장 핵심 결론.\n"
                + "2. **핵심 고민 & AI 종합 코칭 (INDEX 14)** — Q10 발화 인용 + 4대 과제 + Decision Fatigue 진단 + 3단계 로드맵 + 편지체 코칭 + 생애 타임라인.\n"
                + "\n## 입력\n"
                + "\n### customer\n```json\n" + customerJson + "\n```\n"
                + "\n### survey\n```json\n" + surveyJson + "\n```\n"
                + "\n### bioAge\n```json\n" + bioAgeJson + "\n```\n"
                + "\n### contractSummary\n```json\n" + contractJson + "\n```\n"
                + "\n" + RULES_OPTION_ONLY
                + "\n\n## 응답 JSON 스키마\n"
                + "```json\n"
                + "{\n"
                + "  \"family\": {\n"
                + "    \"members\": [\n"
                + "      { \"role\": \"본인 ({{나이}}세)\", \"status\": \"\", \"insuranceImplication\": \"한 줄\", \"detail\": \"한 줄\" },\n"
                + "      { \"role\": \"{{구성원 역할 — Q6 + customer 정보 기반}}\", \"status\": \"\", \"insuranceImplication\": \"\", \"detail\": \"\" },\n"
                + "      ... (Q6 응답 기반 실제 구성원 수만큼. 없으면 본인 1명만)\n"
                + "    ],\n"
                + "    \"sandwichTimeline\": [\n"
                + "      { \"period\": \"{{년도~년도 (나이대)}}\", \"childStage\": \"{{Q6 자녀 상태 기반}}\", \"parentStage\": \"{{Q6 부모 부양 여부 기반}}\", \"situation\": \"한 줄\" },\n"
                + "      ... (4~6 구간, 본인 현재 나이~80세까지 자연 분할)\n"
                + "    ],\n"
                + "    \"coverageConclusions\": [\n"
                + "      { \"priority\": 1, \"title\": \"{{가족 구성에 따른 1순위 보장}}\", \"body\": \"2~3문장. 부족액 수치 + 시간 기준 명시\" },\n"
                + "      { \"priority\": 2, \"title\": \"{{2순위 보장}}\",                 \"body\": \"...\" }\n"
                + "    ]\n"
                + "  },\n"
                + "  \"coreConcern\": {\n"
                + "    \"q10Quote\": \"Q10 자유입력 그대로 인용. 비어있으면 Q7 1순위 + Q6 기반으로 일반화한 1~2문장\",\n"
                + "    \"q10QuoteEstimated\": false,\n"
                + "    \"fourTasks\": [\n"
                + "      // ▼ 정확히 4개. title/deadline/gap 은 모두 Q7(고민 1·2순위) + Q6(가족) + Q9(라이프단계) + customer.age 기반.\n"
                + "      // colorTone 는 [orange, red, green, blue] 4색 순환. 아래는 형식 예시이므로 텍스트 그대로 베끼지 말 것.\n"
                + "      { \"colorTone\": \"orange\", \"title\": \"{{1순위 과제}}\", \"deadline\": \"{{시간 기준}}\", \"gap\": \"{{부족 수치 또는 데드라인}}\" },\n"
                + "      { \"colorTone\": \"red\",    \"title\": \"{{2순위 과제}}\", \"deadline\": \"{{시간 기준}}\", \"gap\": \"{{부족 수치 또는 데드라인}}\" },\n"
                + "      { \"colorTone\": \"green\",  \"title\": \"{{3순위 과제}}\", \"deadline\": \"{{시간 기준}}\", \"gap\": \"{{부족 수치 또는 데드라인}}\" },\n"
                + "      { \"colorTone\": \"blue\",   \"title\": \"{{4순위 과제}}\", \"deadline\": \"{{시간 기준}}\", \"gap\": \"{{부족 수치 또는 데드라인}}\" }\n"
                + "    ],\n"
                + "    \"decisionFatigue\": \"Decision Fatigue 진단 — 3~4문장. 시간축이 다른 문제의 동시 비교 한계 + 분석형·안정 추구 성향 설명\",\n"
                + "    \"resolutionPrinciple\": \"해결의 핵심 — 동시에 시작하는 것이 아니라 순서를 잡는 것 — 2~3문장\",\n"
                + "    \"threeStageRoadmap\": [\n"
                + "      // ▼ 4단계. 위 fourTasks 와 1:1 매핑 (1단계=1순위 과제 해결). period 는 현재월 부터 분기 단위로.\n"
                + "      { \"stage\": 1, \"period\": \"{{시기 — 분기 단위}}\", \"action\": \"{{과제 1순위 해결 액션}}\", \"monthlyBurden\": \"{{+/-만원}}\" },\n"
                + "      { \"stage\": 2, \"period\": \"{{...}}\",              \"action\": \"{{과제 2순위 해결}}\",     \"monthlyBurden\": \"{{...}}\" },\n"
                + "      { \"stage\": 3, \"period\": \"{{...}}\",              \"action\": \"{{과제 3순위 해결}}\",     \"monthlyBurden\": \"{{...}}\" },\n"
                + "      { \"stage\": 4, \"period\": \"{{...}}\",              \"action\": \"{{과제 4순위 해결}}\",     \"monthlyBurden\": \"{{...}}\" }\n"
                + "    ],\n"
                + "    \"lifeCoachingMessage\": \"📪 편지체 코칭 메시지. 8~12문장 600~800자. 따뜻한 어조. 생체나이/단체보험 단절/도미노/타임축 다름 강조\",\n"
                + "    \"lifeTimeline\": [\n"
                + "      // ▼ 본인 현재 나이 ~ 기대수명까지 6~10 구간. period 는 \"YYYY~YYYY ({{나이}}세)\" 형식.\n"
                + "      { \"period\": \"{{현재년~+1년}} ({{현재나이}}세, 지금)\", \"label\": \"{{단기 핵심 액션}}\", \"detail\": \"한 줄\" },\n"
                + "      { \"period\": \"{{...}}\",                                   \"label\": \"{{중기 마일스톤}}\", \"detail\": \"한 줄\" },\n"
                + "      ... (6~10 구간, 65세/기대수명 포함. 자녀·부모 단계는 Q6 기반)\n"
                + "    ],\n"
                + "    \"finalMessage\": \"마지막 한 마디 박스 — 3~4문장. 따뜻한 어조 + '이미 충분히 하고 계신다' 인정 + '작은 공백 하나만' 결론\"\n"
                + "  }\n"
                + "}\n"
                + "```\n"
                + "\n응답은 위 JSON만. 첫 글자가 `{` 여야 한다.";
    }

    // ==================================================================
    // 공통 헤더 — 모든 호출에 적용되는 시스템 가이드
    // ==================================================================
    private static final String COMMON_HEADER = ""
            + "# AI 보험 분석 보고서 — 고급 분석 (사전 설문 응답 기반)\n"
            + "\n당신은 한국 보험·재무 전문 컨설턴트입니다. AI 보험 분석 보고서의 한 섹션을 작성합니다.\n"
            + "보고서는 30~40대 직장인 고객을 대상으로 하며, 매우 디테일한 정량 데이터와 따뜻한 정성 코칭이 혼합된 형태입니다.\n"
            + "\n## 보고서 시그니처 어휘 (가능한 사용)\n"
            + "- \"샌드위치 구간\" (자녀 + 부모 부양 동시 시기)\n"
            + "- \"Decision Fatigue\" / \"의사결정 피로\" (시간축이 다른 과제의 동시 비교 한계)\n"
            + "- \"분할 로드맵\" / \"순서를 잡는 것\" (동시 시작 X)\n"
            + "- \"동년배 대비\" (통계 비교)\n"
            + "- \"마지노선\" (가입 데드라인)\n"
            + "- \"단체보험 단절\" (이직·퇴사 시 0)\n"
            + "- \"이미 하시는 일을 더 똑똑하게\" (새 부담 X)\n";

    private static final String RULES_OPTION_ONLY = ""
            + "## ★ 입력이 객관식 옵션만 있는 경우 (custom 비어있음) — 매우 중요\n"
            + "고객이 자유입력(custom)을 비워두고 객관식만 선택한 경우가 많습니다. 그래도 페이지를 **비우지 말 것**.\n"
            + "\n- **옵션 + 통계 상수만으로도 페이지를 채운다.** 옵션이 의미하는 구간/카테고리 + 동년배 통계를 조합하여 일반 분석을 작성한다.\n"
            + "- **임의 추정 금지.** 옵션·통계·custom 외 정보(가족 이름, 회사명, 정확한 금액)는 추측하지 않는다.\n"
            + "- **\"미지정\" 명시.** 구체 값이 없으면 `\"미지정\"` 또는 `null` 로 표기. 빈 문자열 X.\n"
            + "- **`estimated: true` 플래그.** 옵션 중앙값으로 추정한 수치는 반드시 `estimated: true` 와 함께. 실측 시 false.\n"
            + "- **분량 자동 조정.** custom 풍부 시 full 분량(3~4문장), 옵션만이면 압축(1~2문장). 단, 표 행 수는 항상 유지.\n"
            + "- **\"이 구간이라면 일반적으로…\" 어조.** 옵션만 있을 때는 구체 단정형 대신 일반화 어조.\n"
            + "\n## 옵션 → 통계 매핑 (참고)\n"
            + "- Q1 직업: " + summarizeMap(SurveyOptionDefaults.Q1_JOB_PROFILE) + "\n"
            + "- Q3 소득(만원): " + SurveyOptionDefaults.Q3_INCOME_MEDIAN_MAN + "\n"
            + "- Q4 저축률: " + SurveyOptionDefaults.Q4_SAVING_RATE + "\n"
            + "- Q6 가족: " + summarizeMap(SurveyOptionDefaults.Q6_FAMILY_SCENARIO) + "\n"
            + "- Q9 라이프단계: " + summarizeMap(SurveyOptionDefaults.Q9_LIFE_STAGE) + "\n"
            + "\n## 국가 통계 상수 (보고서 인용용)\n"
            + summarizeMap(SurveyOptionDefaults.NATIONAL_STATS)
            + "\n\n## 절대 규칙\n"
            + "- 응답은 반드시 단일 JSON 객체. 마크다운/설명/코드블록 펜스(` ``` `) 금지. 첫 글자 `{`.\n"
            + "- 스키마 외 필드 추가 금지. 누락 시 `null`.\n"
            + "- 한국어로 작성. 인용·신용평가 회사명 같은 고유명사만 영문 허용.\n"
            + "- **호칭은 위쪽의 '★ 본 응답에서 사용할 호칭' 블록에 지정된 값만 사용**. 임의로 다른 성씨를 만들어내지 말 것. 전화/주소 등 식별정보는 노출 금지.\n"
            + "- **이모지·픽토그램 사용 금지** (💡 📪 ✓ ✗ 🏃 ✈ 🎬 💰 🐾 🌱 등). 보고서 폰트(NanumGothic)에 이모지 글리프가 없어 PDF에서 □□ 로 깨진다. 대신 「」 같은 한국어 따옴표나 ·, ▶ 같은 일반 활자 기호만 사용.\n"
            + "- **소득·자산 수치 보수적 가정** — 한국 30~40세 가구 월평균 약 540~620만 수준(통계청 2024). 720만+ 같은 과대 평균 인용 금지.\n"
            + "- **고급/은유 표현 자제** — \"성과 같다\", \"내부의 적\", \"방어 시스템\", \"골든타임\" 같은 군사·전쟁 은유 금지. 간결한 보험·재무 전문 어조 유지.\n"
            + "- **예시 프롬프트 텍스트 그대로 베끼기 금지**. 아래 스키마의 모든 값(딸 4세, 부모 60대 후반, 8.34억, 1.18억, 2026.06까지, S&P500 같은 구체 수치/대상)은 모두 \"이런 형태로 채워라\" 라는 **예시일 뿐**, 실제 출력에는 입력(customer + survey)에 기반한 값만 들어가야 한다. 입력에 정보가 없으면 \"미지정\" / `null` / 일반 통계 기반 추정값.\n";

    private static String summarizeMap(java.util.Map<String, ?> m) {
        StringBuilder sb = new StringBuilder();
        for (var e : m.entrySet()) {
            sb.append("\n  · ").append(e.getKey()).append(" → ").append(e.getValue());
        }
        return sb.toString();
    }

    private String safeJson(Object obj) {
        if (obj == null) return "null";
        try {
            return mapper.writeValueAsString(obj);
        } catch (JsonProcessingException e) {
            log.warn("[adv-report] JSON 직렬화 실패: {}", e.toString());
            return "null";
        }
    }
}
