package com.appdoggaebi.megaliferootback.commission.service;

import lombok.extern.slf4j.Slf4j;
import org.springframework.core.io.ClassPathResource;
import org.springframework.stereotype.Component;

import java.io.*;
import java.net.HttpURLConnection;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.util.*;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * MegaNet 서버(mega.megafn.com:4050)에 PayJungSanF_s(이전자금명세서)를 직접 요청하여
 * 정확한 요약 데이터를 반환하는 클라이언트.
 *
 * SAZ 캡처된 바이너리 요청 템플릿을 사용하며, 업적년월/본부코드 파라미터만 교체.
 */
@Slf4j
@Component
public class MegaNetTransferFundClient {

    private static final String MEGANET_URL = "http://mega.megafn.com:4050/fsp/XMain";
    private static final String REFERER = "http://mega.megafn.com/mega/MegaNet/Pay/PayJungSanF.xfdl";
    private static final String USER_AGENT = "XPLATFORM/9.2.2 Runtmie (compatible; Mozilla/4.0; MSIE7.0; System=Win64; Device=; OS=Windows 10; Screen=1920*1080*16M)";

    // 템플릿 내 파라미터 위치 (XPLATFORM SSV 포맷)
    // 업적년월: offset 349, 6바이트 UTF-8
    private static final int PERF_MONTH_OFFSET = 349;
    private static final int PERF_MONTH_LEN = 6;
    // 본부코드: offset 359, 10바이트 UTF-8 (빈값=전체조회 시 길이 변경 필요)
    private static final int STORE_CODE_OFFSET = 359;
    private static final int STORE_CODE_LEN = 10;

    private final byte[] templateBody;

    public MegaNetTransferFundClient() {
        try {
            ClassPathResource res = new ClassPathResource("meganet/PayJungSanF_template.bin");
            this.templateBody = res.getInputStream().readAllBytes();
            log.info("PayJungSanF 바이너리 템플릿 로드 완료 ({}bytes)", templateBody.length);
        } catch (IOException e) {
            throw new IllegalStateException("PayJungSanF_template.bin 로드 실패", e);
        }
    }

    /**
     * MegaNet 이전자금명세서 조회.
     * @param performanceMonth 업적년월 (YYYYMM, 6자리)
     * @param storeCode 본부코드 (10자리, null이면 "0000000010" = 메가라이프 전체)
     * @return 15행 요약 데이터 (항목명, 항목상세, 금액, 구분)
     */
    public List<Map<String, String>> fetchTransferFundSummary(String performanceMonth, String storeCode) {
        if (performanceMonth == null || performanceMonth.length() != 6) {
            throw new IllegalArgumentException("업적년월은 6자리(YYYYMM) 필수: " + performanceMonth);
        }
        String effectiveStore = (storeCode != null && !storeCode.isBlank()) ? storeCode : "0000000010";

        byte[] requestBody = buildRequestBody(performanceMonth, effectiveStore);
        byte[] responseBytes = postToMegaNet(requestBody);
        return parseResponse(responseBytes);
    }

    private byte[] buildRequestBody(String performanceMonth, String storeCode) {
        byte[] body = templateBody.clone();

        // 업적년월 교체 (같은 길이 6바이트)
        byte[] monthBytes = performanceMonth.getBytes(StandardCharsets.UTF_8);
        System.arraycopy(monthBytes, 0, body, PERF_MONTH_OFFSET, PERF_MONTH_LEN);

        // 본부코드 교체 (같은 길이 10바이트)
        byte[] storeBytes = storeCode.getBytes(StandardCharsets.UTF_8);
        if (storeBytes.length == STORE_CODE_LEN) {
            System.arraycopy(storeBytes, 0, body, STORE_CODE_OFFSET, STORE_CODE_LEN);
        }

        return body;
    }

    private byte[] postToMegaNet(byte[] requestBody) {
        try {
            HttpURLConnection conn = (HttpURLConnection) new URL(MEGANET_URL).openConnection();
            conn.setRequestMethod("POST");
            conn.setDoOutput(true);
            conn.setConnectTimeout(30_000);
            conn.setReadTimeout(60_000);
            conn.setRequestProperty("Content-Type", "application/octet-stream");
            conn.setRequestProperty("Referer", REFERER);
            conn.setRequestProperty("User-Agent", USER_AGENT);

            try (OutputStream os = conn.getOutputStream()) {
                os.write(requestBody);
            }

            int status = conn.getResponseCode();
            if (status != 200) {
                throw new IOException("MegaNet 응답 에러: HTTP " + status);
            }

            try (InputStream is = conn.getInputStream()) {
                return is.readAllBytes();
            }
        } catch (IOException e) {
            log.error("MegaNet PayJungSanF_s 요청 실패", e);
            throw new RuntimeException("MegaNet 서버 통신 실패: " + e.getMessage(), e);
        }
    }

    private List<Map<String, String>> parseResponse(byte[] responseBytes) {
        // chunked encoding 마커 제거
        String raw = new String(responseBytes, StandardCharsets.UTF_8);
        String cleaned = raw.replaceAll("\\r\\n[0-9a-fA-F]+\\r\\n", "");

        List<Map<String, String>> results = new ArrayList<>();

        // <Row>...</Row> 파싱
        Pattern rowPattern = Pattern.compile("<Row>(.*?)</Row>", Pattern.DOTALL);
        Pattern colPattern = Pattern.compile("<Col id=\"([^\"]+)\"(?:/>|>(.*?)</Col>)");

        Matcher rowMatcher = rowPattern.matcher(cleaned);
        while (rowMatcher.find()) {
            String rowContent = rowMatcher.group(1);
            Map<String, String> record = new LinkedHashMap<>();

            Matcher colMatcher = colPattern.matcher(rowContent);
            while (colMatcher.find()) {
                String colId = colMatcher.group(1);
                String value = colMatcher.group(2) != null ? colMatcher.group(2) : "";
                // &#32; → 공백
                value = value.replace("&#32;", " ");
                record.put(colId, value);
            }

            // 메타데이터 Row 제외 (EXEC_CNT 포함하면 메타데이터)
            if (record.containsKey("EXEC_CNT")) {
                log.info("MegaNet PayJungSanF_s EXEC_CNT={}", record.get("EXEC_CNT"));
                continue;
            }

            results.add(record);
        }

        log.info("MegaNet PayJungSanF_s 파싱 완료: {}건", results.size());
        return results;
    }
}
