package com.appdoggaebi.megaliferootback.fc.external;

import com.appdoggaebi.megaliferootback.fc.config.FcBizmsgProperties;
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
 * NCP 비즈메세지(알림톡 — Kakao Biz) 클라이언트.
 *
 * <p>API: {@code POST https://sens.apigw.ntruss.com/alimtalk/v2/services/{serviceId}/messages}
 *
 * <p>인증: HMAC-SHA256 (SMS 와 동일 방식, AccessKey/SecretKey 공유)
 * <pre>
 *   signing string = "POST {path}\n{timestamp}\n{accessKey}"
 *   signature = HMAC-SHA256(secretKey, signing_string) → base64
 * </pre>
 * <p>헤더: {@code x-ncp-apigw-timestamp}, {@code x-ncp-iam-access-key}, {@code x-ncp-apigw-signature-v2}
 *
 * <p>응답 판정:
 * <ul>
 *   <li>HTTP statusCode "202" = 발송 요청 접수 (메시지 단위 결과는 별개)
 *   <li>messages[N].requestStatusCode = "A000" 정상, 그 외는 차단/거부/오류
 * </ul>
 *
 * <p>본문 치환: NCP 콘솔에 등록된 템플릿 본문과 글자 단위로 정확히 일치해야 함.
 * 변수(#{고객명}, #{설문링크}) 외 다른 문구 추가 시 발송 거부됨.
 */
@Component
public class NcpAlimTalkClient {

    private static final Logger log = LoggerFactory.getLogger(NcpAlimTalkClient.class);

    /**
     * AI 사전 설문지 템플릿 본문. NCP 콘솔(템플릿 코드 {@code survey01}) 등록 원본과 동일해야 함.
     * 변수 2개: {@code #{고객명}}, {@code #{설문링크}}
     */
    private static final String SURVEY_TEMPLATE_BODY =
            "안녕하세요, #{고객명}님.\n"
            + "신청하신 AI 퍼스널 멘토링 보고서를 위해 사전 설문지를 전달드립니다.\n"
            + "\n"
            + "아래 링크를 통해 상담 전 필요한 정보를 입력해 주세요.\n"
            + "작성해주신 내용은 맞춤 상담을 위해 활용됩니다.\n"
            + "\n"
            + "▶ 설문 작성하기\n"
            + "#{설문링크}\n"
            + "\n"
            + "감사합니다:)";

    private final FcBizmsgProperties props;
    private final HttpClient http = HttpClient.newBuilder()
            .connectTimeout(Duration.ofSeconds(5))
            .build();
    private final ObjectMapper mapper = new ObjectMapper();

    public NcpAlimTalkClient(FcBizmsgProperties props) {
        this.props = props;
    }

    /**
     * 사전 설문지 알림톡 발송.
     *
     * @param toPhone       수신 번호 (숫자만, 예: 01012345678)
     * @param customerName  치환 변수 #{고객명}
     * @param surveyUrl     치환 변수 #{설문링크} — 버튼 URL 도 동일하게 사용
     * @return 발송 결과
     */
    public SendResult sendSurvey(String toPhone, String customerName, String surveyUrl) {
        ensureConfigured();
        String content = SURVEY_TEMPLATE_BODY
                .replace("#{고객명}", customerName)
                .replace("#{설문링크}", surveyUrl);

        Map<String, Object> button = new LinkedHashMap<>();
        button.put("type", "WL");
        button.put("name", "설문 작성하기");
        button.put("linkMobile", surveyUrl);
        button.put("linkPc", surveyUrl);

        Map<String, Object> message = new LinkedHashMap<>();
        message.put("countryCode", "82");
        message.put("to", toPhone);
        message.put("content", content);
        message.put("buttons", List.of(button));

        Map<String, Object> body = new LinkedHashMap<>();
        body.put("plusFriendId", props.getPlusFriendId());
        body.put("templateCode", props.getTemplateCodeSurvey());
        body.put("messages", List.of(message));

        return invoke(toPhone, body);
    }

    /**
     * 사전 설문지 SMS 발송 (임시 — 알림톡 검수 통과 전 fallback).
     * 본문은 알림톡 템플릿과 동일. 80바이트 초과 한글이라 자동 LMS.
     *
     * <p>NCP SENS API: {@code POST /sms/v2/services/{sensServiceId}/messages}
     * <p>인증 헤더·서명은 알림톡과 공통 (같은 IAM 키).
     */
    public SendResult sendSurveyViaSms(String toPhone, String customerName, String surveyUrl) {
        if (props.getAccessKey() == null || props.getSecretKey() == null
                || props.getSensServiceId() == null || props.getSenderPhone() == null) {
            throw new IllegalStateException("NCP SENS 설정 누락 (access/secret/sens-service-id/sender-phone)");
        }
        String content = SURVEY_TEMPLATE_BODY
                .replace("#{고객명}", customerName)
                .replace("#{설문링크}", surveyUrl);

        boolean isLms = content.getBytes(StandardCharsets.UTF_8).length > 80;

        Map<String, Object> body = new LinkedHashMap<>();
        body.put("type", isLms ? "LMS" : "SMS");
        body.put("contentType", "COMM");
        body.put("countryCode", "82");
        body.put("from", props.getSenderPhone());
        body.put("content", content);
        body.put("messages", List.of(Map.of("to", toPhone)));

        String path = "/sms/v2/services/" + props.getSensServiceId() + "/messages";
        String timestamp = String.valueOf(System.currentTimeMillis());
        String signature = makeSignature("POST", path, timestamp);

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
                return SendResult.failure("HTTP " + res.statusCode(), raw, null);
            }
            JsonNode node = mapper.readTree(raw.isBlank() ? "{}" : raw);
            String requestId = node.path("requestId").asText("");
            String statusCode = node.path("statusCode").asText("");
            String statusName = node.path("statusName").asText("");
            boolean success = "202".equals(statusCode);
            log.info("[NCP-SMS] sent to={} requestId={} statusCode={} ({}) type={} success={}",
                    mask(toPhone), requestId, statusCode, statusName, isLms ? "LMS" : "SMS", success);
            if (success) return SendResult.success(requestId, raw);
            return SendResult.failure(statusCode + "/" + statusName, raw, requestId);
        } catch (Exception e) {
            log.error("[NCP-SMS] 발송 실패 to={} : {}", mask(toPhone), e.toString());
            return SendResult.failure("EXCEPTION:" + e.getClass().getSimpleName(), e.getMessage(), null);
        }
    }

    private SendResult invoke(String toPhone, Map<String, Object> body) {
        String path = "/alimtalk/v2/services/" + props.getServiceId() + "/messages";
        String timestamp = String.valueOf(System.currentTimeMillis());
        String signature = makeSignature("POST", path, timestamp);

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
                log.warn("[NCP-AT] HTTP {} body={}", res.statusCode(), raw);
                return SendResult.failure("HTTP " + res.statusCode(), raw, null);
            }

            JsonNode node = mapper.readTree(raw.isBlank() ? "{}" : raw);
            String requestId = node.path("requestId").asText("");
            String topStatus = node.path("statusCode").asText("");
            // 메시지 단위 결과 — 첫 번째 (단건 발송이므로)
            JsonNode messages = node.path("messages");
            String msgStatus = "";
            String msgStatusName = "";
            if (messages.isArray() && messages.size() > 0) {
                msgStatus = messages.get(0).path("requestStatusCode").asText("");
                msgStatusName = messages.get(0).path("requestStatusName").asText("");
            }

            boolean success = "202".equals(topStatus) && "A000".equals(msgStatus);
            log.info("[NCP-AT] sent to={} requestId={} top={} msgStatus={} ({}) success={}",
                    mask(toPhone), requestId, topStatus, msgStatus, msgStatusName, success);

            if (success) {
                return SendResult.success(requestId, raw);
            }
            String reason = msgStatus.isEmpty() ? topStatus : msgStatus + "/" + msgStatusName;
            return SendResult.failure(reason, raw, requestId);
        } catch (Exception e) {
            log.error("[NCP-AT] 발송 실패 to={} : {}", mask(toPhone), e.toString());
            return SendResult.failure("EXCEPTION:" + e.getClass().getSimpleName(), e.getMessage(), null);
        }
    }

    private void ensureConfigured() {
        if (props.getAccessKey() == null || props.getSecretKey() == null
                || props.getServiceId() == null || props.getPlusFriendId() == null
                || props.getTemplateCodeSurvey() == null) {
            throw new IllegalStateException("NCP 비즈메세지 설정 누락 (access/secret/service-id/plus-friend-id/template-code)");
        }
    }

    private String makeSignature(String method, String url, String timestamp) {
        String message = method + " " + url + "\n" + timestamp + "\n" + props.getAccessKey();
        try {
            SecretKeySpec keySpec = new SecretKeySpec(
                    props.getSecretKey().getBytes(StandardCharsets.UTF_8), "HmacSHA256");
            Mac mac = Mac.getInstance("HmacSHA256");
            mac.init(keySpec);
            byte[] rawHmac = mac.doFinal(message.getBytes(StandardCharsets.UTF_8));
            return Base64.getEncoder().encodeToString(rawHmac);
        } catch (Exception e) {
            throw new IllegalStateException("NCP 비즈메세지 HMAC 서명 생성 실패", e);
        }
    }

    private String mask(String phone) {
        if (phone == null || phone.length() < 8) return phone;
        return phone.substring(0, 3) + "****" + phone.substring(phone.length() - 4);
    }

    public record SendResult(boolean success, String requestId, String reason, String rawResponse) {
        public static SendResult success(String requestId, String raw) {
            return new SendResult(true, requestId, "A000", raw);
        }
        public static SendResult failure(String reason, String raw, String requestId) {
            return new SendResult(false, requestId, reason, raw);
        }
    }
}
