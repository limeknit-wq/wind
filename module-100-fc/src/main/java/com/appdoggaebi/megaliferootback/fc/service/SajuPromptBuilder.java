package com.appdoggaebi.megaliferootback.fc.service;

import com.appdoggaebi.megaliferootback.fc.domain.dto.SajuPromptContext;
import org.springframework.stereotype.Component;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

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

    /** Phase A+B — 페이지 ①(종합운세) + 페이지 ④(오행 100분위) 통합 응답 스키마. */
    public String build(SajuPromptContext ctx,
                        SajuPillarCalculator.Pillars pillars,
                        SajuFiveElementCalculator.Distribution distribution) {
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

        // ── 오행/음양 분포 (deterministic) — 페이지 ④ 해석용 컨텍스트 ──
        Map<String, Integer> percentiles = distribution.elementPercentiles();
        sb.append("[오행 100분위 — deterministic 산출값, 해석 시 그대로 참고]\n");
        for (var entry : percentiles.entrySet()) {
            String label = elementCategoryLabel(entry.getValue());
            sb.append("- ").append(entry.getKey()).append(": ")
                    .append(entry.getValue()).append("분위 (").append(label).append(")\n");
        }
        sb.append("- 가장 강한 오행: ").append(distribution.strongest()).append("\n");
        sb.append("- 가장 약한 오행: ").append(distribution.weakest()).append("\n");
        sb.append("- 음양 비율: 양 ").append(distribution.yangPercentile()).append("% / 음 ").append(distribution.yinPercentile()).append("%\n");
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
        sb.append("  ],\n");
        sb.append("  \"fiveElements\": {\n");
        sb.append("    \"wood\":  \"목(木) 분위에 맞춰 강/약 톤. 일간과 관계 한 줄, 본인 의미 한 줄. 정확히 1~2문장.\",\n");
        sb.append("    \"fire\":  \"화(火) 동일 가이드.\",\n");
        sb.append("    \"earth\": \"토(土) 동일 가이드.\",\n");
        sb.append("    \"metal\": \"금(金) 동일 가이드.\",\n");
        sb.append("    \"water\": \"수(水) 동일 가이드.\"\n");
        sb.append("  },\n");
        sb.append("  \"yinYang\": {\n");
        sb.append("    \"yang\": \"양 기운 정확히 1문장. 활동성·외향성 톤. 4기둥에서 양 기운의 자리 1~2개 언급 (예: 일간 甲木 + 月支 巳火 중심).\",\n");
        sb.append("    \"yin\":  \"음 기운 정확히 1문장. 신중함·내향성 톤. 4기둥에서 음 기운의 자리 1~2개 언급.\"\n");
        sb.append("  },\n");
        sb.append("  \"fiveElementCoaching\": {\n");
        sb.append("    \"headline\": \"한 줄 한글 헤드라인 (12~22자, 가장 약한 오행 또는 가장 강한 오행 키워드로). 예: '토(土) 보강이 평생 과제'.\",\n");
        sb.append("    \"body\": \"3~5문장. 강/약 분포 → 일간 특성 → 직업·생활 흐름 자연 연결. 한자 병기는 1~2회.\",\n");
        sb.append("    \"recommendations\": [\n");
        sb.append("      \"권고 1 — 부족 오행 보강 (자연 환경/식습관/취미 등 일상 차원, 한 문장)\",\n");
        sb.append("      \"권고 2 — 강한 오행 활용 (직업·관계·취미 강점, 한 문장)\",\n");
        sb.append("      \"권고 3 — 균형 유지 또는 절제 (과한 부분, 한 문장)\"\n");
        sb.append("    ]\n");
        sb.append("  }\n");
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
        sb.append("9. fiveElements 각 항목: 위 deterministic 분위(50 기준 강/약)에 맞춰 톤을 잡아주세요. 약한 오행(분위<40)은 '보강 필요', 강한 오행(분위>60)은 '강함/원천' 톤. 분위 숫자 자체는 본문에 노출 금지 (PDF 가 별도 표시).\n");
        sb.append("10. fiveElementCoaching.headline 은 가장 약한 오행 보강을 주제로 작성하기를 권장. body 는 강·약 분포 + 일간 특성을 사주적 톤으로 풀어 쓰되 의료·재무 직접 권고 금지. recommendations 는 정확히 3개.\n");
        sb.append("11. yinYang 각 항목: 양 % / 음 % 비율과 4기둥 자리(일간/月支/月干/年柱 등)를 자연스럽게 1~2개 언급. 분위 숫자 자체 노출은 금지.\n");
        sb.append("\n");
        sb.append("응답은 JSON만. 다른 설명·머리말·코드블록 마크 금지.\n");

        return sb.toString();
    }

    /**
     * Phase C — 토정비결 별도 호출 프롬프트.
     * 본괘 번호는 deterministic 산출값이 주어지고, AI 는 그 본괘에 맞는 정통 토정비결 정보를 응답.
     */
    public String buildTojeong(SajuPromptContext ctx,
                               SajuPillarCalculator.Pillars pillars,
                               TojeongCalculator.GwaNumber gwa) {
        SajuPromptContext.Customer customer = ctx.getCustomer() != null
                ? ctx.getCustomer()
                : new SajuPromptContext.Customer();
        String name = orDash(customer.getName());

        int seunYear = Integer.parseInt(pillars.seunYear());
        String seunGanji = pillars.seunGanji();
        String pillarStr = pillars.yearGanji() + " / " + pillars.monthGanji()
                + " / " + pillars.dayGanji()
                + " / " + (pillars.hourGanji() != null ? pillars.hourGanji() : "—");

        StringBuilder sb = new StringBuilder();
        sb.append("당신은 정통 토정비결(土亭祕訣) 명리학자입니다. 토정 이지함 선생이 정리한 144괘 체계로 ").append(name).append(" 님의 ").append(seunYear).append("년(").append(seunGanji).append("年) 운세를 풀어냅니다.\n");
        sb.append("\n");

        sb.append("[고객]\n");
        sb.append("- 이름: ").append(name).append("\n");
        sb.append("- 사주 4기둥: ").append(pillarStr).append("\n");
        sb.append("- ").append(seunYear).append("년 세운: ").append(seunGanji).append("\n");
        sb.append("\n");

        sb.append("[deterministic 산출값 — 그대로 사용]\n");
        sb.append("- 본괘 번호: ").append(gwa.number()).append("괘 (상괘 ").append(gwa.upper()).append(", 중괘 ").append(gwa.middle()).append(", 하괘 ").append(gwa.lower()).append(")\n");
        sb.append("- 음력 생년월일: ").append(gwa.lunarYear()).append("년 ").append(gwa.isLeapMonth() ? "윤 " : "").append(gwa.lunarMonth()).append("월 ").append(gwa.lunarDay()).append("일\n");
        sb.append("\n");

        sb.append("응답 형식 (반드시 유효한 JSON, 다른 텍스트·코드블록 금지):\n");
        sb.append("{\n");
        sb.append("  \"mainGwa\": {\n");
        sb.append("    \"hanja\": \"본괘 한자 4자 (예: 水雷屯). 토정비결 144괘 정통 자료의 ").append(gwa.number()).append("괘 한자명. 모르면 144괘 패턴(상괘 8자 × 중괘 6자 × 하괘 3자 조합)에 맞춰 적절히 작성.\",\n");
        sb.append("    \"hangul\": \"본괘 한글 (예: 수뢰둔). 위 hanja의 한자음.\",\n");
        sb.append("    \"oneLineSummary\": \"한 줄 요약 (예: '싹이 트되, 뿌리를 깊이 내리는 해'). 본괘의 상징 + ").append(seunYear).append("년 흐름.\",\n");
        sb.append("    \"fortuneSummary\": \"길흉 종합 한 줄 (예: '선난후이 — 먼저 어렵고 나중 쉬움'). 본괘 정통 평가.\"\n");
        sb.append("  },\n");
        sb.append("  \"mainGwaInterpretation\": \"본괘 풀이 **정확히 3문장** (약 150~220자). 본괘의 상징(예: 만물이 처음 싹을 틔우는 형상) + ").append(name).append(" 님의 사주 4기둥 특성 + ").append(seunYear).append("년 세운 흐름을 자연스럽게 엮어 풀이. 더 길어지면 안 됨.\",\n");
        sb.append("  \"monthlyTojeong\": [\n");
        sb.append("    { \"month\": 1, \"idiomHanja\": \"四字 한자 4자\", \"idiomHangul\": \"한글 사자성어\", \"interpretation\": \"한 문장 풀이 (30~60자)\", \"fortune\": \"평길|길|주의|긴급\" }\n");
        sb.append("  ],\n");
        sb.append("  \"overallComment\": \"토정비결 종합 코멘트 **정확히 3문장** (약 150~220자). 한 해의 큰 흐름 + 12개월 중 특히 주의해야 할 시기 1~2개월 강조. 더 길어지면 안 됨.\"\n");
        sb.append("}\n");
        sb.append("\n");

        sb.append("[작성 규칙]\n");
        sb.append("1. 한자 사용 권장: 본괘 hanja / 사자성어 idiomHanja 는 반드시 한자 4자. 본문에도 핵심 키워드는 한자 병기 가능.\n");
        sb.append("2. monthlyTojeong 는 정확히 12개 (1월~12월). 각 사자성어는 정통 토정비결 사자성어가 있으면 그것 사용 (예: 春信初動/淵深魚遊/春風滿園/林木茂盛/火氣方旺/親恩當報/秋穀漸熟/落葉歸根/井泉不渴/換衣節候/星輝指路/歲暮充倉 같은 절기·계절 키워드).\n");
        sb.append("3. fortune 라벨 4종 — 평길(平吉, 보통), 길(吉, 좋음), 주의(注意, 조심), 긴급(緊急, 큰 주의). 한 해에 적절히 분포 — 주의/긴급은 2~3개월 정도로 제한.\n");
        sb.append("4. 톤: 따뜻하고 긍정적, 과도한 경고 자제. \"여생/평생/죽음\" 같은 무거운 표현 금지.\n");
        sb.append("5. 의학·재무 직접 권고 금지. \"건강검진 권장\", \"세금 정리\", \"가족 모임\" 같은 부드러운 권고만.\n");
        sb.append("6. 이름은 자연스럽게 1~2번만 호명. 너무 자주 쓰지 말 것.\n");
        sb.append("\n");
        sb.append("응답은 JSON만. 다른 설명·머리말·코드블록 마크 금지.\n");
        return sb.toString();
    }

    /**
     * Phase D — 사자성어 7 + 음양오행 3-card 요약 별도 호출 프롬프트.
     * 일간 기반 자동 매칭 (성향 설문 데이터 없음 — 무시).
     */
    public String buildIdiomsAndYinyang(SajuPromptContext ctx,
                                        SajuPillarCalculator.Pillars pillars,
                                        SajuFiveElementCalculator.Distribution distribution) {
        SajuPromptContext.Customer customer = ctx.getCustomer() != null
                ? ctx.getCustomer()
                : new SajuPromptContext.Customer();
        String name = orDash(customer.getName());

        String pillarStr = pillars.yearGanji() + " / " + pillars.monthGanji()
                + " / " + pillars.dayGanji()
                + " / " + (pillars.hourGanji() != null ? pillars.hourGanji() : "—");
        String dayStem = pillars.dayStem();
        String dayElement = elementOfStem(dayStem);

        Map<String, Integer> percentiles = distribution.elementPercentiles();

        StringBuilder sb = new StringBuilder();
        sb.append("당신은 한국 사주명리학 전문가입니다. ").append(name).append(" 님의 일간(日干) 특성을 바탕으로 ");
        sb.append("어울리는 사자성어 5개를 자동 매칭하고, 음양오행 3-card 요약을 작성합니다.\n");
        sb.append("\n");

        sb.append("[고객]\n");
        sb.append("- 이름: ").append(name).append("\n");
        sb.append("- 사주 4기둥: ").append(pillarStr).append("\n");
        sb.append("- 일간: ").append(dayStem).append(" (").append(dayElement).append(")\n");
        sb.append("\n");

        sb.append("[오행 분포 — 이미 산출된 deterministic 값]\n");
        for (var entry : percentiles.entrySet()) {
            sb.append("- ").append(entry.getKey()).append(": ").append(entry.getValue()).append("분위\n");
        }
        sb.append("- 가장 강한 오행: ").append(distribution.strongest()).append("\n");
        sb.append("- 가장 약한 오행: ").append(distribution.weakest()).append("\n");
        sb.append("- 음양 비율: 양 ").append(distribution.yangPercentile()).append("% / 음 ").append(distribution.yinPercentile()).append("%\n");
        sb.append("\n");

        sb.append("응답 형식 (반드시 유효한 JSON, 다른 텍스트·코드블록 금지):\n");
        sb.append("{\n");
        sb.append("  \"idioms\": [\n");
        sb.append("    { \"number\": 1, \"hanja\": \"四字 한자 4자 (예: 一以貫之)\", \"hangul\": \"한글 (예: 일이관지)\", \"meaning\": \"뜻 한 줄 (예: '한 가지 이치로 만물을 꿰뚫는다')\", \"application\": \"고객 적용 설명 — **정확히 2문장**(60~100자). 일간 특성 + 보장/생활 연결. 길어지면 안 됨.\" }\n");
        sb.append("  ],\n");
        sb.append("  \"ilgan\": {\n");
        sb.append("    \"headline\": \"일간 한자 (예: 甲木).\",\n");
        sb.append("    \"subtitle\": \"일간 핵심 키워드 (예: '큰 나무'). 5~10자.\",\n");
        sb.append("    \"description\": \"한 줄 성격 평 (예: '리더형 신중한 성향'). 5~15자.\"\n");
        sb.append("  },\n");
        sb.append("  \"balance\": {\n");
        sb.append("    \"headline\": \"강한 오행 / 약한 오행 표기 (예: '水 旺 / 土 弱').\",\n");
        sb.append("    \"subtitle\": \"\",\n");
        sb.append("    \"description\": \"한 줄 균형 평 (예: '지혜는 풍부, 안정 보강 필요'). 12~20자.\"\n");
        sb.append("  },\n");
        sb.append("  \"heesin\": {\n");
        sb.append("    \"headline\": \"희신 오행 한자 (예: '土 · 火'). 보강해야 할 오행 1~2개.\",\n");
        sb.append("    \"subtitle\": \"\",\n");
        sb.append("    \"description\": \"한 줄 보강 권고 (예: '안정과 활력의 보강'). 8~15자.\"\n");
        sb.append("  }\n");
        sb.append("}\n");
        sb.append("\n");

        sb.append("[작성 규칙]\n");
        sb.append("1. idioms 는 정확히 5개. 일간 ").append(dayStem).append(" (").append(dayElement).append(")의 정통 사자성어 매핑 자료에 기반. 一以貫之/百折不屈/鎭重如山/家和萬事成/有備無患/積小成大/安分知足 같은 정통 사자성어에서 5개 선별 (일간별 적합도 우선순위).\n");
        sb.append("2. application — **정확히 2문장(60~100자)**, 더 길어지면 안 됨. 고객의 일간 특성 + 보장/생활 연결. 의료·재무 직접 권고는 부드럽게 (\"꾸준한 적립이 자산이 됩니다\" 같은 톤).\n");
        sb.append("3. 한자 사용 권장: idioms hanja / ilgan headline / balance headline / heesin headline 은 한자 표기. application 본문은 한글 위주.\n");
        sb.append("4. 톤: 따뜻하고 긍정적. 과도한 경고 자제.\n");
        sb.append("5. 음양오행 3-card 는 위 오행 분포(가장 강한/약한 오행 + 음양 비율) 그대로 반영.\n");
        sb.append("6. balance/heesin 의 subtitle 은 빈 문자열로 둬도 OK (PDF 카드는 헤드라인 + description 중심).\n");
        sb.append("\n");
        sb.append("응답은 JSON만. 다른 설명·머리말·코드블록 마크 금지.\n");
        return sb.toString();
    }

    /** 오행 분위 → 카테고리 한글 라벨. */
    private static String elementCategoryLabel(int percentile) {
        if (percentile >= 80) return "매우 강함";
        if (percentile >= 60) return "강함";
        if (percentile >= 45) return "균형";
        if (percentile >= 30) return "약함";
        return "매우 약함";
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
