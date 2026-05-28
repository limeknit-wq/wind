package com.appdoggaebi.megaliferootback.fc.external;

import com.appdoggaebi.megaliferootback.fc.config.FcCodefProperties;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Component;
import org.springframework.web.reactive.function.BodyInserters;
import org.springframework.web.reactive.function.client.WebClient;
import reactor.netty.http.client.HttpClient;
import org.springframework.http.client.reactive.ReactorClientHttpConnector;

import java.net.URLDecoder;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.util.Base64;
import java.util.Map;
import java.util.concurrent.atomic.AtomicReference;

/**
 * CODEF API 통합 클라이언트.
 * - OAuth 토큰 인메모리 캐시 (만료 60s 전 갱신)
 * - 응답 본문은 URL-encoded JSON 으로 내려오므로 디코드 후 파싱
 *
 * 외부 호출 동시성은 토큰 발급 외에는 stateless. 발급 경합 시 한 번 더 발급되는 정도는 허용.
 */
@Component
public class CodefClient {

    private static final Logger log = LoggerFactory.getLogger(CodefClient.class);

    private final FcCodefProperties props;
    private final WebClient oauthClient;
    private final WebClient apiClient;
    private final ObjectMapper mapper = new ObjectMapper();
    private final AtomicReference<TokenCache> cache = new AtomicReference<>(null);

    public CodefClient(FcCodefProperties props) {
        this.props = props;
        HttpClient http = HttpClient.create().responseTimeout(Duration.ofSeconds(props.getTimeoutSeconds()));
        this.oauthClient = WebClient.builder()
                .baseUrl(props.getBaseUrl().getOauth())
                .clientConnector(new ReactorClientHttpConnector(http))
                .build();
        this.apiClient = WebClient.builder()
                .baseUrl(props.getBaseUrl().getApi())
                .clientConnector(new ReactorClientHttpConnector(http))
                .codecs(c -> c.defaultCodecs().maxInMemorySize(16 * 1024 * 1024))
                .build();
    }

    /**
     * 토큰 인메모리 캐시를 미리 채워 둠.
     *
     * 다건요청 등 두 호출을 거의 동시에 보내야 하는 경우에 호출.
     * warm up 안 하면 두 호출 스레드가 각각 캐시 미스 → 동시 OAuth 인증 → 인증 끝나는 시점에
     * 두 실제 API 송신이 같은 ms 에 발송되어 가이드의 0.5초 간격이 무력화됨.
     */
    public void ensureToken() {
        getAccessToken();
    }

    public Map<String, Object> post(String path, Map<String, Object> payload) {
        String token = getAccessToken();
        String body;
        try {
            body = mapper.writeValueAsString(payload);
        } catch (Exception e) {
            throw new IllegalStateException("CODEF 요청 직렬화 실패", e);
        }
        long sentAt = System.currentTimeMillis();
        ResponseEntity<String> entity = apiClient.post()
                .uri(path)
                .header("Authorization", "Bearer " + token)
                .contentType(MediaType.APPLICATION_JSON)
                .bodyValue(body)
                .retrieve()
                .toEntity(String.class)
                .block(Duration.ofSeconds(props.getTimeoutSeconds()));
        long elapsed = System.currentTimeMillis() - sentAt;
        String raw = entity == null ? null : entity.getBody();
        String txId = entity == null ? null : firstNonBlank(
                entity.getHeaders().getFirst("X-Transaction-Id"),
                entity.getHeaders().getFirst("x-transaction-id"),
                entity.getHeaders().getFirst("transactionId"));
        log.info("[CODEF] POST {} sentAt={} elapsed={}ms txId={}", path, sentAt, elapsed, txId);
        if (entity != null && txId == null) {
            // txId 가 null 이면 CODEF 가 다른 헤더명 사용 중 — 전체 출력해서 확인
            log.info("[CODEF] response headers: {}", entity.getHeaders());
        }
        return parseCodefBody(raw);
    }

    private static String firstNonBlank(String... values) {
        if (values == null) return null;
        for (String v : values) {
            if (v != null && !v.isBlank()) return v;
        }
        return null;
    }

    private String getAccessToken() {
        TokenCache current = cache.get();
        long now = System.currentTimeMillis();
        if (current != null && current.expiresAt > now + 60_000L) {
            return current.value;
        }
        String basic = Base64.getEncoder().encodeToString(
                (props.getClientId() + ":" + props.getClientSecret()).getBytes(StandardCharsets.UTF_8));
        String raw = oauthClient.post()
                .uri("/oauth/token")
                .header("Authorization", "Basic " + basic)
                .contentType(MediaType.APPLICATION_FORM_URLENCODED)
                .body(BodyInserters.fromFormData("grant_type", "client_credentials")
                        .with("scope", "read"))
                .retrieve()
                .bodyToMono(String.class)
                .block(Duration.ofSeconds(props.getTimeoutSeconds()));
        Map<String, Object> body = parseCodefBody(raw);
        Object accessToken = body.get("access_token");
        if (accessToken == null) {
            throw new IllegalStateException("CODEF 토큰 응답 비정상: " + body);
        }
        Object expiresIn = body.get("expires_in");
        long ttlSec = expiresIn instanceof Number ? ((Number) expiresIn).longValue() : 86400L;
        cache.set(new TokenCache(accessToken.toString(), now + ttlSec * 1000L));
        return accessToken.toString();
    }

    private Map<String, Object> parseCodefBody(String text) {
        if (text == null || text.isBlank()) {
            return Map.of();
        }
        String decoded;
        try {
            decoded = URLDecoder.decode(text, StandardCharsets.UTF_8);
        } catch (Exception e) {
            decoded = text;
        }
        try {
            return mapper.readValue(decoded, new TypeReference<Map<String, Object>>() {});
        } catch (Exception primary) {
            try {
                return mapper.readValue(text, new TypeReference<Map<String, Object>>() {});
            } catch (Exception secondary) {
                throw new IllegalStateException("CODEF 응답 파싱 실패: " + text, secondary);
            }
        }
    }

    private static final class TokenCache {
        final String value;
        final long expiresAt;
        TokenCache(String value, long expiresAt) { this.value = value; this.expiresAt = expiresAt; }
    }
}
