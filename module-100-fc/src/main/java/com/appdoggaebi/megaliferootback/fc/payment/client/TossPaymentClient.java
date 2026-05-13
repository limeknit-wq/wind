package com.appdoggaebi.megaliferootback.fc.payment.client;

import com.appdoggaebi.megaliferootback.fc.config.FcTossProperties;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatusCode;
import org.springframework.http.MediaType;
import org.springframework.http.client.reactive.ReactorClientHttpConnector;
import org.springframework.stereotype.Component;
import org.springframework.web.reactive.function.client.WebClient;
import reactor.core.publisher.Mono;
import reactor.netty.http.client.HttpClient;

import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.util.Base64;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.Map;

/**
 * 토스페이먼츠 Core REST API v1 클라이언트.
 *
 * 인증: HTTP Basic Auth — {@code base64(secretKey + ":")}. 콜론 필수.
 * 모든 응답은 JSON. 에러도 JSON body 가짐 ({code, message}).
 * 응답 디코딩은 {@link JsonNode}로 — 결제수단별 응답 구조 다양성을 유연하게 처리.
 */
@Component
public class TossPaymentClient {

    private static final Logger log = LoggerFactory.getLogger(TossPaymentClient.class);

    private final FcTossProperties props;
    private final WebClient client;
    private final ObjectMapper mapper = new ObjectMapper();

    public TossPaymentClient(FcTossProperties props) {
        this.props = props;
        HttpClient http = HttpClient.create().responseTimeout(Duration.ofSeconds(20));
        this.client = WebClient.builder()
                .baseUrl(props.getApiBaseUrl())
                .clientConnector(new ReactorClientHttpConnector(http))
                .codecs(c -> c.defaultCodecs().maxInMemorySize(4 * 1024 * 1024))
                .build();
    }

    /** POST /v1/payments/confirm — 결제 승인. */
    public JsonNode confirm(String paymentKey, String orderId, long amount, String idempotencyKey) {
        Map<String, Object> body = new LinkedHashMap<>();
        body.put("paymentKey", paymentKey);
        body.put("orderId", orderId);
        body.put("amount", amount);
        return post("/v1/payments/confirm", body, idempotencyKey);
    }

    /**
     * POST /v1/payments/{paymentKey}/cancel — 결제 취소.
     *
     * @param cancelAmount null 이면 전체 취소, 값 있으면 부분 취소
     * @param refundAccount 가상계좌 환불 시 필수 (bank/accountNumber/holderName)
     */
    public JsonNode cancel(String paymentKey, String cancelReason, Long cancelAmount,
                           Map<String, String> refundAccount, String idempotencyKey) {
        Map<String, Object> body = new LinkedHashMap<>();
        body.put("cancelReason", cancelReason);
        if (cancelAmount != null) body.put("cancelAmount", cancelAmount);
        if (refundAccount != null && !refundAccount.isEmpty()) body.put("refundReceiveAccount", refundAccount);
        return post("/v1/payments/" + paymentKey + "/cancel", body, idempotencyKey);
    }

    /** GET /v1/payments/{paymentKey} — 결제 단건 조회 (paymentKey 기준). */
    public JsonNode getByPaymentKey(String paymentKey) {
        return get("/v1/payments/" + paymentKey);
    }

    /** GET /v1/payments/orders/{orderId} — 결제 단건 조회 (orderId 기준). */
    public JsonNode getByOrderId(String orderId) {
        return get("/v1/payments/orders/" + orderId);
    }

    // ── 내부 ─────────────────────────────────────────────────────────────

    private JsonNode post(String path, Map<String, Object> body, String idempotencyKey) {
        WebClient.RequestBodySpec req = client.post()
                .uri(path)
                .header(HttpHeaders.AUTHORIZATION, basicAuth())
                .header(HttpHeaders.ACCEPT, MediaType.APPLICATION_JSON_VALUE)
                .contentType(MediaType.APPLICATION_JSON);
        if (idempotencyKey != null && !idempotencyKey.isBlank()) {
            req = (WebClient.RequestBodySpec) req.header("Idempotency-Key", idempotencyKey);
        }
        try {
            String raw = req.bodyValue(serialize(body))
                    .retrieve()
                    .onStatus(HttpStatusCode::isError, this::handleError)
                    .bodyToMono(String.class)
                    .block(Duration.ofSeconds(25));
            return mapper.readTree(raw == null ? "{}" : raw);
        } catch (TossApiException tae) {
            throw tae;
        } catch (Exception e) {
            log.error("Toss POST {} 실패: {}", path, e.toString());
            throw new RuntimeException("Toss API 호출 실패: " + path, e);
        }
    }

    private JsonNode get(String path) {
        try {
            String raw = client.get()
                    .uri(path)
                    .header(HttpHeaders.AUTHORIZATION, basicAuth())
                    .header(HttpHeaders.ACCEPT, MediaType.APPLICATION_JSON_VALUE)
                    .retrieve()
                    .onStatus(HttpStatusCode::isError, this::handleError)
                    .bodyToMono(String.class)
                    .block(Duration.ofSeconds(20));
            return mapper.readTree(raw == null ? "{}" : raw);
        } catch (TossApiException tae) {
            throw tae;
        } catch (Exception e) {
            log.error("Toss GET {} 실패: {}", path, e.toString());
            throw new RuntimeException("Toss API 호출 실패: " + path, e);
        }
    }

    private Mono<? extends Throwable> handleError(org.springframework.web.reactive.function.client.ClientResponse resp) {
        int status = resp.statusCode().value();
        return resp.bodyToMono(String.class).defaultIfEmpty("").map(rawBody -> {
            String code = "UNKNOWN";
            String message = rawBody;
            try {
                JsonNode err = mapper.readTree(rawBody.isBlank() ? "{}" : rawBody);
                if (err.hasNonNull("code")) code = err.get("code").asText();
                if (err.hasNonNull("message")) message = err.get("message").asText();
            } catch (Exception ignore) {}
            log.warn("Toss error HTTP {} code={} message={}", status, code, message);
            return new TossApiException(status, code, message);
        });
    }

    private String basicAuth() {
        // base64(secretKey + ":") — 콜론 필수
        String token = Base64.getEncoder()
                .encodeToString((props.getSecretKey() + ":").getBytes(StandardCharsets.UTF_8));
        return "Basic " + token;
    }

    private String serialize(Map<String, Object> body) {
        try { return mapper.writeValueAsString(body); }
        catch (Exception e) { throw new IllegalStateException("Toss 요청 직렬화 실패", e); }
    }
}
