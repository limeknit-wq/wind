package com.appdoggaebi.megaliferootback.fc.external;

import com.appdoggaebi.megaliferootback.fc.domain.response.KniaCleanAgentInfo;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import io.netty.channel.ChannelOption;
import io.netty.handler.timeout.ReadTimeoutHandler;
import io.netty.handler.timeout.WriteTimeoutHandler;
import org.jsoup.Jsoup;
import org.jsoup.nodes.Document;
import org.jsoup.nodes.Element;
import org.jsoup.select.Elements;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.HttpStatusCode;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Component;
import org.springframework.util.LinkedMultiValueMap;
import org.springframework.util.MultiValueMap;
import org.springframework.web.reactive.function.BodyInserters;
import org.springframework.web.reactive.function.client.WebClient;
import org.springframework.web.server.ResponseStatusException;
import reactor.netty.http.client.HttpClient;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

/**
 * e-클린 보험서비스(eclean.knia.or.kr) 보험설계사 정보 스크래핑.
 *
 * <p>3 + 1 단계 호출 시퀀스 (한 lookup 안에서 모두 처리):
 * <ol>
 *   <li>{@code GET /eclean/recr010m} — JSESSIONID 발급</li>
 *   <li>{@code POST /eclean/recr010m/auth} (form) — 이름/고유번호 인증 → assCorpNm, msgStrDt JSON</li>
 *   <li>{@code POST /eclean/recr011m} (form) — 기본정보 HTML (Jsoup 파싱)</li>
 *   <li>{@code POST /eclean/recr011m/select002} (form) — 신뢰도 JSON (불완전판매율/유지율/업계평균)</li>
 * </ol>
 *
 * <p>세션 쿠키는 {@link #captureCookies}로 응답 헤더에서 추출해 후속 요청에 재주입. WebClient
 * 자체엔 cookie store가 없어서 명시 관리.
 *
 * <p>모든 요청에 {@code X-Requested-With: XMLHttpRequest} + 데스크탑 User-Agent 헤더 유지.
 */
@Component
public class KniaCleanClient {

    private static final Logger log = LoggerFactory.getLogger(KniaCleanClient.class);
    private static final String BASE_URL = "https://eclean.knia.or.kr";
    private static final String USER_AGENT =
            "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0.0.0 Safari/537.36";

    private final WebClient webClient;
    private final ObjectMapper mapper = new ObjectMapper();

    public KniaCleanClient() {
        HttpClient httpClient = HttpClient.create()
                .option(ChannelOption.CONNECT_TIMEOUT_MILLIS, 10_000)
                .doOnConnected(c -> c
                        .addHandlerLast(new ReadTimeoutHandler(15))
                        .addHandlerLast(new WriteTimeoutHandler(15)));
        this.webClient = WebClient.builder()
                .baseUrl(BASE_URL)
                .clientConnector(new org.springframework.http.client.reactive.ReactorClientHttpConnector(httpClient))
                .codecs(c -> c.defaultCodecs().maxInMemorySize(2 * 1024 * 1024))
                .defaultHeader(HttpHeaders.USER_AGENT, USER_AGENT)
                .defaultHeader(HttpHeaders.ACCEPT_LANGUAGE, "ko-KR,ko;q=0.9,en;q=0.8")
                .build();
    }

    /** 메인 진입점 — 이름과 고유번호로 e-클린 정보를 조회해 한 DTO 로 반환. */
    public KniaCleanAgentInfo lookup(String name, String uno) {
        if (name == null || name.isBlank() || uno == null || uno.isBlank()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "이름과 고유번호는 필수입니다");
        }

        Map<String, String> cookies = new HashMap<>();

        // Step 1: GET /eclean/recr010m → 세션 쿠키
        ResponseEntity<String> step1 = webClient.get().uri("/eclean/recr010m")
                .retrieve()
                .onStatus(HttpStatusCode::isError, this::throwUpstream)
                .toEntity(String.class)
                .block();
        captureCookies(step1, cookies);

        // Step 2: POST /eclean/recr010m/auth (form) → 인증 JSON
        MultiValueMap<String, String> authForm = new LinkedMultiValueMap<>();
        authForm.add("iplnNm", name);
        authForm.add("iplnUno", uno);
        authForm.add("sysClasCd", "H");
        ResponseEntity<String> step2 = webClient.post().uri("/eclean/recr010m/auth")
                .headers(h -> applyCommon(h, cookies, true, "/eclean/recr010m"))
                .contentType(MediaType.APPLICATION_FORM_URLENCODED)
                .body(BodyInserters.fromFormData(authForm))
                .retrieve()
                .onStatus(HttpStatusCode::isError, this::throwUpstream)
                .toEntity(String.class)
                .block();
        captureCookies(step2, cookies);
        JsonNode authJson;
        try { authJson = mapper.readTree(step2 == null ? "{}" : step2.getBody()); }
        catch (Exception e) {
            throw new ResponseStatusException(HttpStatus.BAD_GATEWAY, "인증 응답 파싱 실패");
        }
        String resultCode = authJson.path("resultCode").asText("");
        if (!"000".equals(resultCode)) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND,
                    "조회된 설계사가 없습니다 (이름·고유번호 확인 필요)");
        }
        String corpName = authJson.path("ass_corp_nm").asText("");
        String msgStrDt = authJson.path("msg_str_dt").asText(
                LocalDate.now().format(DateTimeFormatter.ofPattern("yyyyMMdd")));

        // Step 3: POST /eclean/recr011m (form) → 기본정보 HTML
        MultiValueMap<String, String> mainForm = new LinkedMultiValueMap<>();
        mainForm.add("iplnUno", uno);
        mainForm.add("iplnNm", name);
        mainForm.add("msgStrDt", msgStrDt);
        mainForm.add("assCorpNm", corpName);
        ResponseEntity<String> step3 = webClient.post().uri("/eclean/recr011m")
                .headers(h -> applyCommon(h, cookies, false, "/eclean/recr010m"))
                .contentType(MediaType.APPLICATION_FORM_URLENCODED)
                .body(BodyInserters.fromFormData(mainForm))
                .retrieve()
                .onStatus(HttpStatusCode::isError, this::throwUpstream)
                .toEntity(String.class)
                .block();
        captureCookies(step3, cookies);
        String basicHtml = step3 == null ? "" : step3.getBody();

        // Step 4: POST /eclean/recr011m/select002 (form) → 신뢰도 JSON
        MultiValueMap<String, String> statForm = new LinkedMultiValueMap<>();
        statForm.add("ipln_uno", uno);
        ResponseEntity<String> step4 = webClient.post().uri("/eclean/recr011m/select002")
                .headers(h -> applyCommon(h, cookies, true, "/eclean/recr011m"))
                .contentType(MediaType.APPLICATION_FORM_URLENCODED)
                .body(BodyInserters.fromFormData(statForm))
                .retrieve()
                .onStatus(HttpStatusCode::isError, this::throwUpstream)
                .toEntity(String.class)
                .block();
        JsonNode statJson;
        try { statJson = mapper.readTree(step4 == null ? "{}" : step4.getBody()); }
        catch (Exception e) {
            statJson = mapper.createObjectNode();
            log.warn("[knia.eclean] select002 응답 파싱 실패 — 신뢰도 정보 비움");
        }

        // 파싱 + DTO 합성
        ParsedBasic basic = parseBasicHtml(basicHtml);
        boolean infOpenY = "Y".equalsIgnoreCase(statJson.path("infOpenYn").asText(""));
        List<KniaCleanAgentInfo.RatioRow> badSales = new ArrayList<>();
        List<KniaCleanAgentInfo.RatioRow> retention = new ArrayList<>();
        if (infOpenY) {
            JsonNode list1 = statJson.path("list1");
            if (list1.isArray()) {
                for (JsonNode r : list1) {
                    badSales.add(toBadSalesRow(r));
                    retention.add(toRetentionRow(r));
                }
            }
        }
        List<KniaCleanAgentInfo.IndustryAverage> averages = new ArrayList<>();
        JsonNode avgList = statJson.path("avglist");
        if (avgList.isArray()) {
            for (JsonNode r : avgList) averages.add(toAverage(r));
        }

        return new KniaCleanAgentInfo(
                basic.name == null || basic.name.isBlank() ? name : basic.name,
                uno,
                basic.corpName == null || basic.corpName.isBlank() ? corpName : basic.corpName,
                formatMsgStrDt(msgStrDt),
                basic.careers,
                basic.sanctions,
                basic.fraudSanctions,
                basic.excellences,
                infOpenY,
                badSales,
                retention,
                averages
        );
    }

    /** Set-Cookie 응답 헤더의 name=value 쌍을 다음 요청용 store 에 적재. */
    private void captureCookies(ResponseEntity<?> resp, Map<String, String> store) {
        if (resp == null) return;
        List<String> setCookies = resp.getHeaders().get(HttpHeaders.SET_COOKIE);
        if (setCookies == null) return;
        for (String raw : setCookies) {
            int semi = raw.indexOf(';');
            String pair = semi < 0 ? raw : raw.substring(0, semi);
            int eq = pair.indexOf('=');
            if (eq <= 0) continue;
            store.put(pair.substring(0, eq).trim(), pair.substring(eq + 1).trim());
        }
    }

    private void applyCommon(HttpHeaders h, Map<String, String> cookies, boolean ajax, String referer) {
        if (!cookies.isEmpty()) {
            String c = cookies.entrySet().stream()
                    .map(e -> e.getKey() + "=" + e.getValue())
                    .collect(Collectors.joining("; "));
            h.set(HttpHeaders.COOKIE, c);
        }
        h.set(HttpHeaders.REFERER, BASE_URL + referer);
        if (ajax) h.set("X-Requested-With", "XMLHttpRequest");
    }

    private reactor.core.publisher.Mono<? extends Throwable> throwUpstream(
            org.springframework.web.reactive.function.client.ClientResponse r) {
        return r.bodyToMono(String.class).defaultIfEmpty("")
                .map(body -> new ResponseStatusException(
                        HttpStatus.BAD_GATEWAY,
                        "e-클린 상류 오류: status=" + r.statusCode() + " body=" + abbreviate(body, 200)));
    }

    private static String abbreviate(String s, int max) {
        if (s == null) return "";
        return s.length() <= max ? s : s.substring(0, max) + "...";
    }

    /** "20260617" → "2026.06.17". */
    private static String formatMsgStrDt(String yyyymmdd) {
        if (yyyymmdd == null || yyyymmdd.length() < 8) return "";
        return yyyymmdd.substring(0, 4) + "." + yyyymmdd.substring(4, 6) + "." + yyyymmdd.substring(6, 8);
    }

    // ── HTML 파싱 ───────────────────────────────────────────────────────

    private record ParsedBasic(
            String name, String corpName,
            List<KniaCleanAgentInfo.Career> careers,
            List<KniaCleanAgentInfo.Sanction> sanctions,
            List<KniaCleanAgentInfo.FraudSanction> fraudSanctions,
            List<KniaCleanAgentInfo.Excellence> excellences
    ) {}

    private ParsedBasic parseBasicHtml(String html) {
        if (html == null || html.isBlank()) {
            return new ParsedBasic(null, null, List.of(), List.of(), List.of(), List.of());
        }
        Document doc = Jsoup.parse(html);

        String name = null, corpName = null;
        List<KniaCleanAgentInfo.Career> careers = new ArrayList<>();
        List<KniaCleanAgentInfo.Sanction> sanctions = new ArrayList<>();
        List<KniaCleanAgentInfo.FraudSanction> fraudSanctions = new ArrayList<>();
        List<KniaCleanAgentInfo.Excellence> excellences = new ArrayList<>();

        // 섹션 타이틀(<h3 class="contentsTit">) 기준으로 인접 .formTable 매칭
        Elements titles = doc.select("h3.contentsTit");
        for (Element title : titles) {
            String label = title.text().trim();
            Element area = title.closest(".cont_gridArea");
            if (area == null) continue;
            Element table = area.selectFirst("table.formTable");
            if (table == null) continue;

            switch (label) {
                case "기본정보" -> {
                    for (Element tr : table.select("tbody tr")) {
                        Element th = tr.selectFirst("th");
                        Element td = tr.selectFirst("td");
                        if (th == null || td == null) continue;
                        String key = th.text().trim();
                        String val = td.text().trim();
                        if (key.contains("성명")) name = val;
                        else if (key.contains("현소속사")) corpName = val;
                    }
                }
                case "경력" -> careers.addAll(parseTwoCol(table,
                        empty -> new KniaCleanAgentInfo.Career(null, null),
                        (a, b) -> new KniaCleanAgentInfo.Career(a, b)));
                case "제재이력" -> sanctions.addAll(parseTwoColWithEmpty(table,
                        msg -> new KniaCleanAgentInfo.Sanction(null, null, msg),
                        (a, b) -> new KniaCleanAgentInfo.Sanction(a, b, null)));
                case "보험사기 관련 소속사 자체제재이력" -> {
                    fraudSanctions.addAll(parseFraud(table));
                }
                case "우수보험설계사 여부", "우수설계사인증" -> excellences.addAll(parseExcellence(table));
                default -> { /* skip */ }
            }
        }

        // 보험사기 섹션이 HTML 에 아예 안 보이는 경우(빈 케이스) — 명시적으로 "제재이력 없음" 한 줄 추가
        if (fraudSanctions.isEmpty()) {
            fraudSanctions.add(new KniaCleanAgentInfo.FraudSanction(null, null, null, null, null, null, "제재이력 없음"));
        }

        return new ParsedBasic(name, corpName, careers, sanctions, fraudSanctions, excellences);
    }

    private <T> List<T> parseTwoCol(Element table,
                                    java.util.function.Function<String, T> empty,
                                    java.util.function.BiFunction<String, String, T> row) {
        List<T> out = new ArrayList<>();
        Elements rows = table.select("tbody tr");
        for (int i = 0; i < rows.size(); i++) {
            Element tr = rows.get(i);
            if (!tr.select("th").isEmpty()) continue; // 헤더 행
            Elements tds = tr.select("td");
            if (tds.size() == 1) continue; // 빈 메시지 행
            if (tds.size() >= 2) out.add(row.apply(tds.get(0).text().trim(), tds.get(1).text().trim()));
        }
        return out;
    }

    /** 데이터 없으면 "{empty 메시지}" 한 행 — Sanction 패턴용. */
    private <T> List<T> parseTwoColWithEmpty(Element table,
                                             java.util.function.Function<String, T> empty,
                                             java.util.function.BiFunction<String, String, T> row) {
        List<T> out = new ArrayList<>();
        Elements rows = table.select("tbody tr");
        boolean hasData = false;
        for (Element tr : rows) {
            if (!tr.select("th").isEmpty()) continue;
            Elements tds = tr.select("td");
            if (tds.size() == 1) {
                out.add(empty.apply(tds.get(0).text().trim()));
                hasData = true;
            } else if (tds.size() >= 2) {
                out.add(row.apply(tds.get(0).text().trim(), tds.get(1).text().trim()));
                hasData = true;
            }
        }
        if (!hasData) out.add(empty.apply("제재이력 없음"));
        return out;
    }

    private List<KniaCleanAgentInfo.FraudSanction> parseFraud(Element table) {
        List<KniaCleanAgentInfo.FraudSanction> out = new ArrayList<>();
        boolean hasData = false;
        for (Element tr : table.select("tbody tr")) {
            if (!tr.select("th").isEmpty()) continue;
            Elements tds = tr.select("td");
            if (tds.size() == 1) {
                out.add(new KniaCleanAgentInfo.FraudSanction(null, null, null, null, null, null,
                        tds.get(0).text().trim()));
                hasData = true;
            } else if (tds.size() >= 6) {
                out.add(new KniaCleanAgentInfo.FraudSanction(
                        tds.get(0).text().trim(), tds.get(1).text().trim(),
                        tds.get(2).text().trim(), tds.get(3).text().trim(),
                        tds.get(4).text().trim(), tds.get(5).text().trim(), null));
                hasData = true;
            }
        }
        if (!hasData) {
            out.add(new KniaCleanAgentInfo.FraudSanction(null, null, null, null, null, null, "제재이력 없음"));
        }
        return out;
    }

    private List<KniaCleanAgentInfo.Excellence> parseExcellence(Element table) {
        List<KniaCleanAgentInfo.Excellence> out = new ArrayList<>();
        boolean hasData = false;
        for (Element tr : table.select("tbody tr")) {
            if (!tr.select("th").isEmpty()) continue;
            Elements tds = tr.select("td");
            if (tds.size() == 1) {
                out.add(new KniaCleanAgentInfo.Excellence(null, null, null, null, tds.get(0).text().trim()));
                hasData = true;
            } else if (tds.size() >= 3) {
                String cert = tds.size() >= 4 ? tds.get(3).text().trim() : "";
                out.add(new KniaCleanAgentInfo.Excellence(
                        tds.get(0).text().trim(), tds.get(1).text().trim(),
                        tds.get(2).text().trim(), cert, null));
                hasData = true;
            }
        }
        if (!hasData) out.add(new KniaCleanAgentInfo.Excellence(null, null, null, null, "당해년도 미해당"));
        return out;
    }

    // ── JSON 행 매핑 ────────────────────────────────────────────────────

    /** "2024" + "12" → "2024.12월", "2024" + "합계" → "2024.합계". */
    private static String labelOf(String pefoYm) {
        if (pefoYm == null || pefoYm.length() < 6) return pefoYm == null ? "" : pefoYm;
        String yyyy = pefoYm.substring(0, 4);
        String mm = pefoYm.substring(4);
        if ("합계".equals(mm)) return yyyy + ".합계";
        try { return yyyy + "." + (Integer.parseInt(mm)) + "월"; }
        catch (NumberFormatException nfe) { return yyyy + "." + mm; }
    }

    private static String fmtRate(JsonNode node, String key) {
        JsonNode v = node.path(key);
        if (v.isMissingNode() || v.isNull()) return "-";
        // 999.99 는 사이트 JS 가 "결측 표시" 로 쓰는 sentinel (li_newc_cnt=0 등)
        double d = v.asDouble(-1);
        if (d < 0) return "-";
        if (d >= 999) return "-";
        return String.format("%.2f", d);
    }

    private KniaCleanAgentInfo.RatioRow toBadSalesRow(JsonNode r) {
        String pefoYm = r.path("pefo_ym").asText("");
        String label = labelOf(pefoYm);
        boolean total = pefoYm.endsWith("합계");
        return new KniaCleanAgentInfo.RatioRow(
                label,
                fmtRate(r, "li_isal_rat"),
                fmtRate(r, "ni_isal_rat"),
                null, null,
                fmtRate(r, "isal_rat"),
                total
        );
    }

    private KniaCleanAgentInfo.RatioRow toRetentionRow(JsonNode r) {
        String pefoYm = r.path("pefo_ym").asText("");
        String label = labelOf(pefoYm);
        boolean total = pefoYm.endsWith("합계");
        return new KniaCleanAgentInfo.RatioRow(
                label,
                fmtRate(r, "li_manc_13rat"),
                fmtRate(r, "ni_manc_13rat"),
                fmtRate(r, "li_manc_25rat"),
                fmtRate(r, "ni_manc_25rat"),
                null,
                total
        );
    }

    private KniaCleanAgentInfo.IndustryAverage toAverage(JsonNode r) {
        return new KniaCleanAgentInfo.IndustryAverage(
                r.path("base_year").asText(""),
                fmtRate(r, "l_avg_isal_rat"),
                fmtRate(r, "n_avg_isal_rat"),
                fmtRate(r, "l_avg_manc_13rat"),
                fmtRate(r, "n_avg_manc_13rat"),
                fmtRate(r, "l_avg_manc_25rat"),
                fmtRate(r, "n_avg_manc_25rat")
        );
    }
}
