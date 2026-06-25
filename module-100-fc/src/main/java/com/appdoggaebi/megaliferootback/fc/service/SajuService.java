package com.appdoggaebi.megaliferootback.fc.service;

import com.appdoggaebi.megaliferootback.fc.external.GeminiClient;
import com.appdoggaebi.megaliferootback.fc.domain.dto.SajuPromptContext;
import com.appdoggaebi.megaliferootback.fc.domain.response.SajuResult;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

import java.time.Instant;
import java.time.LocalDate;
import java.time.Year;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.concurrent.CompletableFuture;

/**
 * 사주풀이 서비스 — Phase A (페이지 ① 종합운세).
 *
 * <ol>
 *   <li>고객 생년월일(+선택 시간) 으로 {@link SajuPillarCalculator} 호출 → 4기둥 + 세운</li>
 *   <li>{@link SajuPromptBuilder#build(SajuPromptContext, SajuPillarCalculator.Pillars)} 로 프롬프트 조립</li>
 *   <li>Gemini Pro 호출 ({@link GeminiClient#generatePro})</li>
 *   <li>응답 JSON → {@link SajuResult} 매핑</li>
 * </ol>
 *
 * <p>실패(컨텍스트 누락 / Gemini null / 파싱 실패) 시 null 반환 — 프론트는 placeholder 처리.
 */
@Service
public class SajuService {

    private static final Logger log = LoggerFactory.getLogger(SajuService.class);
    private static final DateTimeFormatter BIRTH_FMT = DateTimeFormatter.ofPattern("yyyyMMdd");

    private final SajuPromptBuilder promptBuilder;
    private final SajuPillarCalculator pillarCalculator;
    private final SajuFiveElementCalculator fiveElementCalculator;
    private final TojeongCalculator tojeongCalculator;
    private final GeminiClient geminiClient;
    private final ObjectMapper mapper = new ObjectMapper();

    public SajuService(SajuPromptBuilder promptBuilder,
                       SajuPillarCalculator pillarCalculator,
                       SajuFiveElementCalculator fiveElementCalculator,
                       TojeongCalculator tojeongCalculator,
                       GeminiClient geminiClient) {
        this.promptBuilder = promptBuilder;
        this.pillarCalculator = pillarCalculator;
        this.fiveElementCalculator = fiveElementCalculator;
        this.tojeongCalculator = tojeongCalculator;
        this.geminiClient = geminiClient;
    }

    /**
     * 사주풀이 산출.
     *
     * @return Gemini 응답 + pillars 채운 결과. 실패 시 null.
     */
    public SajuResult compute(SajuPromptContext context) {
        if (context == null) {
            throw new IllegalArgumentException("프롬프트 컨텍스트 누락");
        }

        // 1) 4기둥 + 세운 산출 — 생년월일 없으면 사주 자체 불가능 → null
        SajuPillarCalculator.Pillars pillars;
        try {
            pillars = computePillars(context);
        } catch (Exception e) {
            log.warn("[saju] 4기둥 산출 실패: {}", e.getMessage());
            return null;
        }
        if (pillars == null) return null;

        // 2) 오행/음양 100분위 산출 (deterministic) — Phase B
        SajuFiveElementCalculator.Distribution distribution = fiveElementCalculator.calculate(pillars);

        // 3) 토정비결 본괘 산출 (deterministic) — Phase C
        TojeongCalculator.GwaNumber tojeongGwa = null;
        try {
            SajuPromptContext.Customer c = context.getCustomer();
            if (c != null && c.getBirthDate() != null) {
                String birth = c.getBirthDate().trim().replace("-", "").replace(".", "");
                if (birth.length() == 8 && birth.matches("\\d{8}")) {
                    LocalDate date = LocalDate.parse(birth, BIRTH_FMT);
                    tojeongGwa = tojeongCalculator.calculate(date, c.getCalendarType(), c.getBirthHour());
                }
            }
        } catch (Exception e) {
            log.warn("[saju] 토정비결 본괘 산출 실패: {} — 토정비결 페이지는 누락", e.getMessage());
        }

        // 4) Gemini 3-way 병렬 — main(페이지 ①+④) + tojeong(페이지 ②) + idiomsAndYinyang(페이지 ③)
        String mainPrompt = promptBuilder.build(context, pillars, distribution);
        String idiomsPrompt = promptBuilder.buildIdiomsAndYinyang(context, pillars, distribution);
        final TojeongCalculator.GwaNumber capturedGwa = tojeongGwa;

        CompletableFuture<GeminiClient.Result> mainFuture =
                CompletableFuture.supplyAsync(() -> geminiClient.generatePro(mainPrompt));
        CompletableFuture<GeminiClient.Result> tojeongFuture = capturedGwa == null
                ? CompletableFuture.completedFuture(null)
                : CompletableFuture.supplyAsync(() ->
                    geminiClient.generatePro(promptBuilder.buildTojeong(context, pillars, capturedGwa)));
        CompletableFuture<GeminiClient.Result> idiomsFuture =
                CompletableFuture.supplyAsync(() -> geminiClient.generatePro(idiomsPrompt));

        GeminiClient.Result raw;
        GeminiClient.Result tojeongRaw;
        GeminiClient.Result idiomsRaw;
        try {
            raw = mainFuture.join();
            tojeongRaw = tojeongFuture.join();
            idiomsRaw = idiomsFuture.join();
        } catch (Exception e) {
            log.warn("[saju] 병렬 호출 실패: {}", e.getMessage());
            return null;
        }
        if (raw == null) {
            log.warn("[saju] 메인 응답 없음 — 토정비결/사자성어는 별개 처리");
            return null;
        }

        // 3) JSON 파싱 → SajuResult 매핑
        try {
            JsonNode root = mapper.readTree(raw.text);
            SajuResult result = new SajuResult();

            // pillars 채움 — deterministic 값이라 AI 응답과 별개
            result.setPillars(toPillarsDto(pillars));

            // overall
            result.setOverall(textOf(root, "overall"));

            // fortunes
            JsonNode fortunesNode = root.get("fortunes");
            if (fortunesNode != null && fortunesNode.isObject()) {
                SajuResult.Fortunes f = new SajuResult.Fortunes();
                f.setHealth(textOf(fortunesNode, "health"));
                f.setWealth(textOf(fortunesNode, "wealth"));
                f.setFamily(textOf(fortunesNode, "family"));
                f.setCareer(textOf(fortunesNode, "career"));
                result.setFortunes(f);
            }

            // monthlyAlerts
            JsonNode alertsNode = root.get("monthlyAlerts");
            List<SajuResult.MonthlyAlert> alerts = new ArrayList<>();
            if (alertsNode != null && alertsNode.isArray()) {
                for (JsonNode a : alertsNode) {
                    SajuResult.MonthlyAlert item = new SajuResult.MonthlyAlert();
                    item.setMonth(textOf(a, "month"));
                    item.setElement(textOf(a, "element"));
                    item.setPoint(textOf(a, "point"));
                    alerts.add(item);
                }
            }
            result.setMonthlyAlerts(alerts);

            // Phase B — fiveElements (분위 deterministic + AI 해석 합성)
            result.setFiveElements(buildFiveElements(distribution, root.get("fiveElements")));

            // Phase B — yinYang (분위 deterministic + AI 해석 합성)
            result.setYinYang(buildYinYang(distribution, root.get("yinYang")));

            // Phase C — 토정비결 (별도 호출 응답 + deterministic 본괘 번호 합성)
            if (tojeongGwa != null && tojeongRaw != null) {
                try {
                    JsonNode tojeongRoot = mapper.readTree(tojeongRaw.text);
                    SajuResult.Tojeong tj = new SajuResult.Tojeong();

                    JsonNode mainGwaNode = tojeongRoot.get("mainGwa");
                    SajuResult.MainGwa mg = new SajuResult.MainGwa();
                    mg.setNumber(tojeongGwa.number());
                    if (mainGwaNode != null && mainGwaNode.isObject()) {
                        mg.setHanja(textOf(mainGwaNode, "hanja"));
                        mg.setHangul(textOf(mainGwaNode, "hangul"));
                        mg.setOneLineSummary(textOf(mainGwaNode, "oneLineSummary"));
                        mg.setFortuneSummary(textOf(mainGwaNode, "fortuneSummary"));
                    }
                    tj.setMainGwa(mg);
                    tj.setMainGwaInterpretation(textOf(tojeongRoot, "mainGwaInterpretation"));
                    tj.setOverallComment(textOf(tojeongRoot, "overallComment"));

                    JsonNode monthlyNode = tojeongRoot.get("monthlyTojeong");
                    List<SajuResult.MonthlyTojeong> monthly = new ArrayList<>();
                    if (monthlyNode != null && monthlyNode.isArray()) {
                        for (JsonNode m : monthlyNode) {
                            SajuResult.MonthlyTojeong row = new SajuResult.MonthlyTojeong();
                            JsonNode monthVal = m.get("month");
                            row.setMonth(monthVal != null && monthVal.isInt() ? monthVal.asInt() : 0);
                            row.setIdiomHanja(textOf(m, "idiomHanja"));
                            row.setIdiomHangul(textOf(m, "idiomHangul"));
                            row.setInterpretation(textOf(m, "interpretation"));
                            row.setFortune(textOf(m, "fortune"));
                            monthly.add(row);
                        }
                    }
                    tj.setMonthlyTojeong(monthly);
                    result.setTojeong(tj);
                } catch (Exception e) {
                    log.warn("[saju] 토정비결 응답 파싱 실패: {} — 본괘만 노출", e.getMessage());
                    // 본괘 번호라도 보여주도록 fallback
                    SajuResult.Tojeong tj = new SajuResult.Tojeong();
                    SajuResult.MainGwa mg = new SajuResult.MainGwa();
                    mg.setNumber(tojeongGwa.number());
                    tj.setMainGwa(mg);
                    result.setTojeong(tj);
                }
            }

            // Phase D — idiomsAndYinyang (별도 호출, 페이지 ③)
            if (idiomsRaw != null) {
                try {
                    JsonNode iyRoot = mapper.readTree(idiomsRaw.text);
                    SajuResult.IdiomsAndYinyang iy = new SajuResult.IdiomsAndYinyang();

                    JsonNode idiomsNode = iyRoot.get("idioms");
                    List<SajuResult.Idiom> idioms = new ArrayList<>();
                    if (idiomsNode != null && idiomsNode.isArray()) {
                        for (JsonNode in : idiomsNode) {
                            SajuResult.Idiom item = new SajuResult.Idiom();
                            JsonNode numVal = in.get("number");
                            item.setNumber(numVal != null && numVal.isInt() ? numVal.asInt() : 0);
                            item.setHanja(textOf(in, "hanja"));
                            item.setHangul(textOf(in, "hangul"));
                            item.setMeaning(textOf(in, "meaning"));
                            item.setApplication(textOf(in, "application"));
                            idioms.add(item);
                        }
                    }
                    iy.setIdioms(idioms);
                    iy.setIlgan(parseCard(iyRoot.get("ilgan")));
                    iy.setBalance(parseCard(iyRoot.get("balance")));
                    iy.setHeesin(parseCard(iyRoot.get("heesin")));
                    result.setIdiomsAndYinyang(iy);
                } catch (Exception e) {
                    log.warn("[saju] idiomsAndYinyang 파싱 실패: {} — 페이지 ③ 미노출", e.getMessage());
                }
            }

            // Phase B — fiveElementCoaching (전부 AI)
            JsonNode coachingNode = root.get("fiveElementCoaching");
            if (coachingNode != null && coachingNode.isObject()) {
                SajuResult.FiveElementCoaching coaching = new SajuResult.FiveElementCoaching();
                coaching.setHeadline(textOf(coachingNode, "headline"));
                coaching.setBody(textOf(coachingNode, "body"));
                JsonNode recsNode = coachingNode.get("recommendations");
                List<String> recs = new ArrayList<>();
                if (recsNode != null && recsNode.isArray()) {
                    for (JsonNode r : recsNode) {
                        if (!r.isNull()) recs.add(r.asText());
                    }
                }
                coaching.setRecommendations(recs);
                result.setFiveElementCoaching(coaching);
            }

            result.setGeneratedAt(Instant.now().toString());
            result.setModelUsed(raw.modelUsed);
            return result;
        } catch (Exception e) {
            log.warn("[saju] 응답 JSON 파싱 실패: {}", e.getMessage());
            return null;
        }
    }

    /**
     * 편의 기능 단독 사주풀이 (단순화) — 종합분석 + 5운(건강/금전/가족/커리어/연애·결혼)만.
     * 점성술·수비학·명리학을 종합한 풀이. Gemini Pro 단일 호출. 실패 시 null.
     */
    public SajuResult computeSimple(SajuPromptContext context) {
        if (context == null || context.getCustomer() == null) return null;
        SajuPromptContext.Customer c = context.getCustomer();
        String birth = c.getBirthDate() == null ? "" : c.getBirthDate().trim().replace("-", "").replace(".", "");
        if (birth.length() != 8 || !birth.matches("\\d{8}")) return null;

        GeminiClient.Result raw;
        try {
            raw = geminiClient.generatePro(buildSimplePrompt(c));
        } catch (Exception e) {
            log.warn("[saju-simple] Gemini 호출 실패: {}", e.getMessage());
            return null;
        }
        if (raw == null) return null;

        try {
            JsonNode root = mapper.readTree(raw.text);
            SajuResult result = new SajuResult();
            result.setOverall(textOf(root, "overall"));
            JsonNode fNode = root.get("fortunes");
            if (fNode != null && fNode.isObject()) {
                SajuResult.Fortunes f = new SajuResult.Fortunes();
                f.setHealth(textOf(fNode, "health"));
                f.setWealth(textOf(fNode, "wealth"));
                f.setFamily(textOf(fNode, "family"));
                f.setCareer(textOf(fNode, "career"));
                f.setLove(textOf(fNode, "love"));
                result.setFortunes(f);
            }
            result.setGeneratedAt(Instant.now().toString());
            result.setModelUsed(raw.modelUsed);
            return result;
        } catch (Exception e) {
            log.warn("[saju-simple] 응답 JSON 파싱 실패: {}", e.getMessage());
            return null;
        }
    }

    private static String buildSimplePrompt(SajuPromptContext.Customer c) {
        String name = (c.getName() == null || c.getName().isBlank()) ? "고객" : c.getName();
        String gender = c.getGender() == null ? "미상" : c.getGender();
        String birth = c.getBirthDate();
        String cal = c.getCalendarType() == null ? "양력" : c.getCalendarType();
        String hour = c.getBirthHour() == null ? "미상"
                : c.getBirthHour() + "시" + (c.getBirthMinute() == null ? "" : " " + c.getBirthMinute() + "분");
        return """
                당신은 점성술(astrology), 수비학(numerology), 명리학(사주·四柱)에 모두 정통한 운세 상담가입니다.
                아래 사람의 정보를 바탕으로 세 가지 학문(점성술·수비학·명리학)을 종합하여 사주풀이를 작성하세요.

                [대상]
                - 이름: %s
                - 성별: %s
                - 생년월일: %s (%s)
                - 태어난 시각: %s

                [작성 지침]
                - 한국어. 따뜻하고 구체적인 어조로.
                - overall(종합분석): 점성술(별자리)·수비학(생명수)·명리학(일간·오행) 관점을 각각 짚어가며 종합한 총평. 8~12문장(두세 단락 분량)으로 충실하게.
                - fortunes 각 항목: 4~6문장씩, 구체적인 시기·상황·조언을 담아 충실하게.
                - 각 풀이에 근거가 된 관점(예: 별자리/생명수/일간·오행)을 자연스럽게 녹여 설명.
                - 공포 조장·단정적 위협 금지. 의료·법률상 확정 진단 금지.

                반드시 아래 JSON 형식 하나만 출력 (그 외 텍스트·마크다운·코드블록 금지):
                {
                  "overall": "종합분석",
                  "fortunes": {
                    "health": "건강운",
                    "wealth": "금전운",
                    "family": "가족운",
                    "career": "커리어운",
                    "love": "연애/결혼운"
                  }
                }
                """.formatted(name, gender, birth, cal, hour);
    }

    /**
     * 4기둥 산출 — birthDate 가 yyyyMMdd 8자리. 누락/형식오류 시 null.
     * 세운 년도는 현재 시스템 시간 기준 년도 (입춘 전이면 전년).
     */
    private SajuPillarCalculator.Pillars computePillars(SajuPromptContext ctx) {
        SajuPromptContext.Customer c = ctx.getCustomer();
        if (c == null || c.getBirthDate() == null) return null;
        String birth = c.getBirthDate().trim().replace("-", "").replace(".", "");
        if (birth.length() != 8 || !birth.matches("\\d{8}")) return null;
        LocalDate date;
        try {
            date = LocalDate.parse(birth, BIRTH_FMT);
        } catch (Exception e) {
            return null;
        }
        int seunYear = currentSeunYear();
        return pillarCalculator.calculate(date, c.getCalendarType(), c.getBirthHour(), c.getBirthMinute(), seunYear);
    }

    /** 현재 년도 — 입춘(2/4) 이전이면 전년. */
    private static int currentSeunYear() {
        LocalDate now = LocalDate.now();
        int year = now.getYear();
        if (now.isBefore(LocalDate.of(year, 2, 4))) year -= 1;
        // Year.now() 와 동일하지만 입춘 보정 후 반환 (Year import 보호)
        return Year.of(year).getValue();
    }

    private static SajuResult.Pillars toPillarsDto(SajuPillarCalculator.Pillars p) {
        SajuResult.Pillars dto = new SajuResult.Pillars();
        dto.setYearGanji(p.yearGanji());
        dto.setMonthGanji(p.monthGanji());
        dto.setDayGanji(p.dayGanji());
        dto.setHourGanji(p.hourGanji());
        dto.setSeunYear(p.seunYear());
        dto.setSeunGanji(p.seunGanji());
        dto.setSeunElementDesc(p.seunElementDesc());
        return dto;
    }

    /** 분위(deterministic) + AI 해석 합성. AI 해석 누락 시 placeholder. */
    private static SajuResult.FiveElements buildFiveElements(SajuFiveElementCalculator.Distribution dist, JsonNode aiNode) {
        SajuResult.FiveElements fe = new SajuResult.FiveElements();
        Map<String, Integer> percentiles = dist.elementPercentiles();
        fe.setWood(elementOf(percentiles.get("목"), aiText(aiNode, "wood")));
        fe.setFire(elementOf(percentiles.get("화"), aiText(aiNode, "fire")));
        fe.setEarth(elementOf(percentiles.get("토"), aiText(aiNode, "earth")));
        fe.setMetal(elementOf(percentiles.get("금"), aiText(aiNode, "metal")));
        fe.setWater(elementOf(percentiles.get("수"), aiText(aiNode, "water")));
        return fe;
    }

    private static SajuResult.FiveElement elementOf(Integer percentile, String interp) {
        SajuResult.FiveElement el = new SajuResult.FiveElement();
        el.setPercentile(percentile == null ? 50 : percentile);
        el.setInterpretation(interp);
        return el;
    }

    private static SajuResult.YinYang buildYinYang(SajuFiveElementCalculator.Distribution dist, JsonNode aiNode) {
        SajuResult.YinYang yy = new SajuResult.YinYang();
        yy.setYangPercentile(dist.yangPercentile());
        yy.setYinPercentile(dist.yinPercentile());
        yy.setYang(aiText(aiNode, "yang"));
        yy.setYin(aiText(aiNode, "yin"));
        return yy;
    }

    private static String aiText(JsonNode node, String field) {
        if (node == null) return null;
        JsonNode v = node.get(field);
        return v == null || v.isNull() ? null : v.asText();
    }

    private static SajuResult.SummaryCard parseCard(JsonNode node) {
        if (node == null || !node.isObject()) return null;
        SajuResult.SummaryCard c = new SajuResult.SummaryCard();
        c.setHeadline(textOf(node, "headline"));
        c.setSubtitle(textOf(node, "subtitle"));
        c.setDescription(textOf(node, "description"));
        return c;
    }

    private static String textOf(JsonNode node, String field) {
        if (node == null) return null;
        JsonNode v = node.get(field);
        return v == null || v.isNull() ? null : v.asText();
    }
}
