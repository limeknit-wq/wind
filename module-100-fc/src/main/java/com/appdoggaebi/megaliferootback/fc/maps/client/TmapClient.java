package com.appdoggaebi.megaliferootback.fc.maps.client;

import com.appdoggaebi.megaliferootback.fc.config.FcMapsProperties;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.http.MediaType;
import org.springframework.http.client.reactive.ReactorClientHttpConnector;
import org.springframework.stereotype.Component;
import org.springframework.web.reactive.function.client.WebClient;
import reactor.netty.http.client.HttpClient;

import java.time.Duration;
import java.util.Map;

/**
 * T맵 경로 최적화 API.
 * 경유지 수에 따라 endpoint 분기:
 *  - 10개 이하: routeOptimization10
 *  - 11~20개: routeOptimization20
 *  - 20 초과: 에러
 *
 * 인증: appKey 헤더
 */
@Component
public class TmapClient {

    private final FcMapsProperties.Tmap props;
    private final WebClient webClient;
    private final ObjectMapper mapper = new ObjectMapper();

    public TmapClient(FcMapsProperties props) {
        this.props = props.getTmap();
        HttpClient http = HttpClient.create().responseTimeout(Duration.ofSeconds(60));
        this.webClient = WebClient.builder()
                .baseUrl(this.props.getBaseUrl())
                .clientConnector(new ReactorClientHttpConnector(http))
                .codecs(c -> c.defaultCodecs().maxInMemorySize(8 * 1024 * 1024))
                .build();
    }

    public Map<String, Object> optimizeRoute(int waypointCount, Map<String, Object> body) {
        if (props.getAppKey() == null || props.getAppKey().isBlank()) {
            throw new IllegalStateException("fc.maps.tmap.app-key 미설정");
        }
        if (waypointCount < 1 || waypointCount > 20) {
            throw new IllegalArgumentException("경유지는 1~20개만 지원 (현재 " + waypointCount + ")");
        }
        String endpoint = waypointCount <= 10
                ? "/tmap/routes/routeOptimization10"
                : "/tmap/routes/routeOptimization20";

        String raw = webClient.post()
                .uri(uri -> uri.path(endpoint).queryParam("version", "1").build())
                .header("appKey", props.getAppKey())
                .contentType(MediaType.APPLICATION_JSON)
                .bodyValue(body)
                .retrieve()
                .bodyToMono(String.class)
                .block(Duration.ofSeconds(60));
        try {
            return mapper.readValue(raw, new TypeReference<Map<String, Object>>() {});
        } catch (Exception e) {
            throw new IllegalStateException("tmap 응답 파싱 실패: " + raw, e);
        }
    }
}
