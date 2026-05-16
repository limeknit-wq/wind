package com.appdoggaebi.megaliferootback.auth.sms.client;

import com.appdoggaebi.megaliferootback.config.NcpSensProperties;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Component;

import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.util.Base64;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * NCP SENS 단문/장문 SMS 발송 클라이언트.
 *
 * API: POST https://sens.apigw.ntruss.com/sms/v2/services/{serviceId}/messages
 *
 * 인증: HMAC-SHA256 서명
 *   signing string = "POST {path}\n{timestamp}\n{accessKey}"
 *   signature = HMAC-SHA256(secretKey, signing_string) → base64
 * 헤더: x-ncp-apigw-timestamp, x-ncp-iam-access-key, x-ncp-apigw-signature-v2
 *
 * 응답 statusCode "202" = 정상 접수, 그 외는 실패.
 */
@Component
public class NcpSmsClient {

    private static final Logger log = LoggerFactory.getLogger(NcpSmsClient.class);

    private final NcpSensProperties props;
    private final HttpClient http = HttpClient.newBuilder()
            .connectTimeout(Duration.ofSeconds(5))
            .build();
    private final ObjectMapper mapper = new ObjectMapper();

    public NcpSmsClient(NcpSensProperties props) {
        this.props = props;
    }

    /**
     * SMS/LMS 단건 발송. content 길이 80바이트 초과 시 자동으로 LMS 로 보냄.
     *
     * @param toPhone 수신 번호 (숫자만, 예: 01012345678)
     * @param content 본문 (한글 가능)
     * @return statusCode (예: "202") + 원본 응답
     */
    public SendResult send(String toPhone, String content) {
        if (props.getAccessKey() == null || props.getSecretKey() == null
                || props.getServiceId() == null || props.getSenderPhone() == null) {
            throw new IllegalStateException("NCP SENS 설정 누락 (access-key/secret-key/service-id/sender-phone)");
        }
        String path = "/sms/v2/services/" + props.getServiceId() + "/messages";
        String timestamp = String.valueOf(System.currentTimeMillis());
        String signature = makeSignature("POST", path, timestamp);

        Map<String, Object> body = new LinkedHashMap<>();
        boolean isLms = content.getBytes(StandardCharsets.UTF_8).length > 80;
        body.put("type", isLms ? "LMS" : "SMS");
        body.put("contentType", "COMM");
        body.put("countryCode", "82");
        body.put("from", props.getSenderPhone());
        body.put("content", content);
        body.put("messages", List.of(Map.of("to", toPhone)));

        try {
            String json = mapper.writeValueAsString(body);
            HttpRequest req = HttpRequest.newBuilder()
                    .uri(URI.create(props.getApiBaseUrl() + path))
                    .timeout(Duration.ofSeconds(10))
                    .header("Content-Type", "application/json; charset=UTF-8")
                    .header("x-ncp-apigw-timestamp", timestamp)
                    .header("x-ncp-iam-access-key", props.getAccessKey())
                    .header("x-ncp-apigw-signature-v2", signature)
                    .POST(HttpRequest.BodyPublishers.ofString(json, StandardCharsets.UTF_8))
                    .build();
            HttpResponse<String> res = http.send(req, HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));
            String raw = res.body() == null ? "" : res.body();
            if (res.statusCode() < 200 || res.statusCode() >= 300) {
                log.warn("[NCP-SMS] HTTP {} body={}", res.statusCode(), raw);
                throw new NcpSmsException(res.statusCode(), raw);
            }
            JsonNode node = mapper.readTree(raw.isBlank() ? "{}" : raw);
            String statusCode = node.path("statusCode").asText("");
            String statusName = node.path("statusName").asText("");
            log.info("[NCP-SMS] sent to={} statusCode={} statusName={} type={}",
                    mask(toPhone), statusCode, statusName, isLms ? "LMS" : "SMS");
            return new SendResult(statusCode, statusName, raw);
        } catch (NcpSmsException e) {
            throw e;
        } catch (Exception e) {
            log.error("[NCP-SMS] 발송 실패 to={} : {}", mask(toPhone), e.toString());
            throw new RuntimeException("SMS 발송 실패: " + e.getMessage(), e);
        }
    }

    /** HMAC-SHA256 서명 생성 — signing string = "METHOD path\ntimestamp\naccessKey" */
    private String makeSignature(String method, String url, String timestamp) {
        String space = " ";
        String newLine = "\n";
        String message = method + space + url + newLine + timestamp + newLine + props.getAccessKey();
        try {
            SecretKeySpec keySpec = new SecretKeySpec(
                    props.getSecretKey().getBytes(StandardCharsets.UTF_8), "HmacSHA256");
            Mac mac = Mac.getInstance("HmacSHA256");
            mac.init(keySpec);
            byte[] rawHmac = mac.doFinal(message.getBytes(StandardCharsets.UTF_8));
            return Base64.getEncoder().encodeToString(rawHmac);
        } catch (Exception e) {
            throw new IllegalStateException("NCP SENS HMAC 서명 생성 실패", e);
        }
    }

    /** 로그용 휴대폰 번호 마스킹 */
    private String mask(String phone) {
        if (phone == null || phone.length() < 8) return phone;
        return phone.substring(0, 3) + "****" + phone.substring(phone.length() - 4);
    }

    public record SendResult(String statusCode, String statusName, String rawResponse) {
        public boolean isSuccess() { return "202".equals(statusCode); }
    }

    public static class NcpSmsException extends RuntimeException {
        private final int httpStatus;
        public NcpSmsException(int httpStatus, String body) {
            super("NCP SENS error: HTTP " + httpStatus + " body=" + body);
            this.httpStatus = httpStatus;
        }
        public int httpStatus() { return httpStatus; }
    }
}
