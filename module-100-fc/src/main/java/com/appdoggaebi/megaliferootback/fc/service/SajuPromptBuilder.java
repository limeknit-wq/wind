package com.appdoggaebi.megaliferootback.fc.service;

import com.appdoggaebi.megaliferootback.fc.domain.dto.SajuPromptContext;
import org.springframework.stereotype.Component;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

/**
 * 사주풀이 프롬프트 빌더 — Phase A (페이지 ① 종합운세).
 *
 * <h3>입력</h3>
 * <ul>
 *   <li>{@link SajuPromptContext} — 의료/보험 컨텍스트</li>
 *   <li>{@link SajuPillarCalculator.Pillars} — deterministic 산출된 4기둥 + 세운</li>
 * </ul>
 *
 * <h3>출력 스키마</h3>
 * <pre>
 * {
 *   "overall":   "종합 운세 5~7문장",
 *   "fortunes": {
 *     "health":  "건강 운 2~3문장",
 *     "wealth":  "금전 운 2~3문장",
 *     "family":  "가족 운 2~3문장",
 *     "career":  "커리어 운 2~3문장"
 *   },
 *   "monthlyAlerts": [
 *     { "month": "YYYY.MM", "element": "火 旺 | 水 始 | 金 旺 ...",
 *       "point": "한 문장 주의 포인트" }
 *   ]
 * }
 * </pre>
 *
 * <h3>한자 정책 (Phase A 부터 반전)</h3>
 * <ul>
 *   <li>사주 4기둥/세운/오행/천간/지지 표기는 <b>한자 사용 권장</b> — 명리학 정통 표기.
 *       예: {@code 辛未}, {@code 癸巳}, {@code 火 旺}.</li>
 *   <li>본문은 한글 위주, 핵심 사주 용어만 한자 병기 허용 ({@code 火 기운}, {@code 甲木 일간} 등).</li>
 *   <li>의학·재무 어휘 직접 노출은 여전히 회피 (사주명리학의 언어로 풀이).</li>
 * </ul>
 */
@Component
public class SajuPromptBuilder {

    /** Phase A — 새 페이지 ① 응답 스키마. */
    public String build(SajuPromptContext ctx, SajuPillarCalculator.Pillars pillars) {
        SajuPromptContext.Customer customer = ctx.getCustomer() != null
                ? ctx.getCustomer()
                : new SajuPromptContext.Customer();

        String name = orDash(customer.getName());
        String gender = orDash(customer.getGender());
        String birthDate = orDash(customer.getBirthDate());
        String bioAge = orValue(ctx.getBioAgeDesc(), "미산출");
        String smoking = orValue(ctx.getSmokingDesc(), "-");
        String metrics = joinOrDash(ctx.getMetrics(), ", ");
        String ownDiseases = joinOrEmpty(ctx.getOwnDiseases(), ", ", "없음");
        String familyHistory = joinOrEmpty(ctx.getFamilyHistory(), ", ", "없음");
        String topDiseases = joinOrEmpty(ctx.getTopDiseases(), " / ", "없음");
        String topCancers = joinOrEmpty(ctx.getTopCancers(), " / ", "없음");
        String topGaps = joinOrEmpty(ctx.getTopGaps(), " / ", "없음");

        String pillarStr = pillars.yearGanji() + " / " + pillars.monthGanji()
                + " / " + pillars.dayGanji()
                + " / " + (pillars.hourGanji() != null ? pillars.hourGanji() : "—");
        String seunStr = pillars.seunYear() + " 세운 " + pillars.seunGanji() + " (" + pillars.seunElementDesc() + ")";
        String dayStem = pillars.dayStem();
        String dayElement = elementOfStem(dayStem);

        StringBuilder sb = new StringBuilder();
        sb.append("당신은 한국 사주명리학에 통달한 명리학자입니다. 아래 사주 4기둥과 세운을 기반으로 ");
        sb.append(name).append(" 님의 운세를 한국어로 풀어냅니다.\n");
        sb.append("[백그라운드 컨텍스트] 의료·보험 정보는 운세의 톤·강조점을 잡는 참고일 뿐, 직접 언급하지 마세요.\n");
        sb.append("\n");

        sb.append("[고객]\n");
        sb.append("- 이름: ").append(name).append("\n");
        sb.append("- 성별: ").append(gender).append("\n");
        sb.append("- 생년월일: ").append(birthDate).append("\n");
        sb.append("\n");

        sb.append("[사주 정보 — deterministic 계산값, 그대로 사용]\n");
        sb.append("- 4기둥(연주/월주/일주/시주): ").append(pillarStr).append("\n");
        sb.append("- 일간(日干): ").append(dayStem).append(" (").append(dayElement).append(")\n");
        sb.append("- 세운: ").append(seunStr).append("\n");
        sb.append("\n");

        sb.append("[백그라운드 컨텍스트 — 결과 본문에 직접 노출 금지]\n");
        sb.append("- 생체나이: ").append(bioAge).append("\n");
        sb.append("- 흡연: ").append(smoking).append("\n");
        sb.append("- 핵심 수치: ").append(metrics).append("\n");
        sb.append("- 본인 진단/약물치료: ").append(ownDiseases).append("\n");
        sb.append("- 가족력: ").append(familyHistory).append("\n");
        sb.append("- 위험도 상위(경고 이상): 질병 ").append(topDiseases).append(" | 암 ").append(topCancers).append("\n");
        sb.append("- 부족 보장 TOP: ").append(topGaps).append("\n");
        sb.append("\n");

        // 월별 주의 시기 — 현재 월부터 12개월 (rolling 1년)
        List<String> rollingMonths = buildRollingMonths(12);
        String firstMonth = rollingMonths.get(0);
        String lastMonth = rollingMonths.get(rollingMonths.size() - 1);
        String monthListLiteral = String.join(", ", rollingMonths);

        sb.append("응답 형식 (반드시 유효한 JSON, 다른 텍스트·코드블록 금지):\n");
        sb.append("{\n");
        sb.append("  \"overall\": \"종합 운세 한 단락 (5~7문장, 약 220~320자). 일간 특성 + 세운의 큰 흐름 + 활동량/결단력/건강 부담 등 한 해 키워드를 자연스럽게 엮어주세요. 마지막에 1~2문장은 '특히 ~월에는 ~ 자제하시는 것이 좋습니다' 같은 구체 시점 조언.\",\n");
        sb.append("  \"fortunes\": {\n");
        sb.append("    \"health\": \"정확히 2문장. 계절 흐름 + 살펴야 할 부위/습관.\",\n");
        sb.append("    \"wealth\": \"정확히 2문장. 자산 정리 시기 / 신중·확장 시점 / 세제 적기 등 흐름 중심.\",\n");
        sb.append("    \"family\": \"정확히 2문장. 가족 경사 가능성 / 부모님 살펴야 할 시기 / 자녀·배우자 흐름.\",\n");
        sb.append("    \"career\": \"정확히 2문장. 역할 확장 / 책임 변화 / 인사이동 가능성 등 흐름 중심.\"\n");
        sb.append("  },\n");
        sb.append("  \"monthlyAlerts\": [\n");
        sb.append("    { \"month\": \"YYYY.MM\", \"element\": \"火 旺|水 始|金 旺 같은 짧은 라벨\", \"point\": \"한 문장 주의/권유 포인트\" }\n");
        sb.append("  ]\n");
        sb.append("}\n");
        sb.append("\n");

        sb.append("[작성 규칙]\n");
        sb.append("1. 한자 사용 정책: **사주 용어(辛未, 癸巳, 甲木, 火 旺 등)는 한자 표기 권장**. 본문은 한글 위주, 핵심 용어만 한자 병기 가능 (예: \"甲木 일간으로\", \"丙午 세운은 火 기운이 강해\"). 의미 불명확한 한자 단어 나열 금지.\n");
        sb.append("2. 톤: 따뜻하고 긍정적, 단정·경고 표현 자제. \"여생/평생\" 같은 무거운 표현 금지.\n");
        sb.append("3. 사주명리학 어휘 사용: 오행(목/화/토/금/수), 천간/지지, 일간, 세운, 운기, 흐름.\n");
        sb.append("4. 백그라운드 직접 언급 금지: \"BMI\", \"검진 결과\", \"진단받은\", \"+OO%\", \"위험도\" 등 데이터 분석가의 어휘 금지. 단, 본 보고서 내 \"02번(생체나이)\", \"10번(질병)\" 같은 챕터 번호 인용은 1~2회 허용.\n");
        sb.append("5. 의학/재무 직접 권고 금지: \"약을 드세요\", \"OO만원 가입하세요\" 같은 직접 권고 금지. \"무리한 야근·음주 자제\", \"종합검진 권장\", \"보장 가입 적기\" 같은 부드러운 권고만.\n");
        sb.append("6. 이름은 자연스럽게 한 번씩 호명. \"" + name + "님의 사주는…\" / \"" + name + " 님께서…\" 같은 정중체.\n");
        sb.append("7. **monthlyAlerts 는 정확히 12개**. 다음 12개월 — ").append(firstMonth).append(" ~ ").append(lastMonth).append(" 순서로 빠짐없이 채워주세요. 사용해야 할 month 값(YYYY.MM 형식): ").append(monthListLiteral).append(". 월별 element 라벨은 짧게 (\"火 旺\", \"水 始\", \"金 旺\" 등 한자 표기).\n");
        sb.append("8. monthlyAlerts.point 은 한 문장(40~70자). 배경 컨텍스트의 위험 키워드(심혈관·종합검진·연말정산 등)를 사주적 시점 조언으로 연결.\n");
        sb.append("\n");
        sb.append("응답은 JSON만. 다른 설명·머리말·코드블록 마크 금지.\n");

        return sb.toString();
    }

    /** 현재 월부터 N개월의 YYYY.MM 라벨 (시스템 시간 기준). */
    private static List<String> buildRollingMonths(int count) {
        List<String> out = new ArrayList<>(count);
        LocalDate cursor = LocalDate.now().withDayOfMonth(1);
        for (int i = 0; i < count; i++) {
            out.add(String.format("%04d.%02d", cursor.getYear(), cursor.getMonthValue()));
            cursor = cursor.plusMonths(1);
        }
        return out;
    }

    /** Phase A 이전 호환 — 일부 다른 호출자가 있을 수 있어 유지. */
    @Deprecated
    public String build(SajuPromptContext ctx) {
        SajuPromptContext.Customer customer = ctx.getCustomer() != null ? ctx.getCustomer() : new SajuPromptContext.Customer();
        return "당신은 한국 사주명리학에 통달한 명리학자입니다. " + orDash(customer.getName()) + " 님의 사주를 풀어주세요. "
                + "응답은 JSON: {\"saju\":{\"general\":\"...\",\"health\":\"...\",\"business\":\"...\",\"finance\":\"...\",\"love\":\"...\"},\"coverageInsights\":[]}";
    }

    /** 천간 → 오행 한글 표기. */
    private static String elementOfStem(String stem) {
        return switch (stem) {
            case "甲", "乙" -> "목";
            case "丙", "丁" -> "화";
            case "戊", "己" -> "토";
            case "庚", "辛" -> "금";
            case "壬", "癸" -> "수";
            default -> "";
        };
    }

    /**
     * (사용 중지) Phase A 부터 한자 허용 — 호환을 위해 정의만 유지.
     */
    @Deprecated
    public static String stripHanja(String s) {
        // Phase A: 한자 허용 — pass-through. 호출자가 추가 정제 원하면 직접.
        return s;
    }

    private static String orDash(String v) { return v == null || v.isBlank() ? "-" : v; }
    private static String orValue(String v, String fallback) { return v == null || v.isBlank() ? fallback : v; }
    private static String joinOrDash(List<String> list, String sep) {
        if (list == null || list.isEmpty()) return "-";
        return String.join(sep, list);
    }
    private static String joinOrEmpty(List<String> list, String sep, String emptyLabel) {
        if (list == null || list.isEmpty()) return emptyLabel;
        return String.join(sep, list);
    }
}
