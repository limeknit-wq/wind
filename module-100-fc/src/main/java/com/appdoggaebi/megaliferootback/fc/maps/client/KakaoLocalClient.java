package com.appdoggaebi.megaliferootback.fc.maps.client;

import com.appdoggaebi.megaliferootback.fc.config.FcMapsProperties;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.http.client.reactive.ReactorClientHttpConnector;
import org.springframework.stereotype.Component;
import org.springframework.web.reactive.function.client.WebClient;
import reactor.netty.http.client.HttpClient;

import java.time.Duration;
import java.util.Map;

/**
 * 카카오 로컬 API — 주소 → 좌표(WGS84 lng/lat) 지오코딩.
 * 인증: Authorization: KakaoAK {REST_KEY}
 */
@Component
public class KakaoLocalClient {

    private static final String GEOCODE_PATH = "/v2/local/search/address.json";

    private final FcMapsProperties.Kakao props;
    private final WebClient webClient;
    private final ObjectMapper mapper = new ObjectMapper();

    public KakaoLocalClient(FcMapsProperties props) {
        this.props = props.getKakao();
        HttpClient http = HttpClient.create().responseTimeout(Duration.ofSeconds(10));
        this.webClient = WebClient.builder()
                .baseUrl(this.props.getBaseUrl())
                .clientConnector(new ReactorClientHttpConnector(http))
                .build();
    }

    public Map<String, Object> geocode(String address) {
        if (props.getRestApiKey() == null || props.getRestApiKey().isBlank()) {
            throw new IllegalStateException("fc.maps.kakao.rest-api-key 미설정");
        }
        String raw = webClient.get()
                .uri(uri -> uri.path(GEOCODE_PATH).queryParam("query", address).build())
                .header("Authorization", "KakaoAK " + props.getRestApiKey())
                .retrieve()
                .bodyToMono(String.class)
                .block(Duration.ofSeconds(10));
        try {
            return mapper.readValue(raw, new TypeReference<Map<String, Object>>() {});
        } catch (Exception e) {
            throw new IllegalStateException("kakao 응답 파싱 실패: " + raw, e);
        }
    }
}
