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
 * 정부주소API (juso.go.kr) — 도로명 주소 검색.
 * 응답은 항상 JSON (resultType=json 강제).
 */
@Component
public class JusoClient {

    private static final String SEARCH_PATH = "/addrlink/addrLinkApi.do";

    private final FcMapsProperties.Juso props;
    private final WebClient webClient;
    private final ObjectMapper mapper = new ObjectMapper();

    public JusoClient(FcMapsProperties props) {
        this.props = props.getJuso();
        HttpClient http = HttpClient.create().responseTimeout(Duration.ofSeconds(15));
        this.webClient = WebClient.builder()
                .baseUrl(this.props.getBaseUrl())
                .clientConnector(new ReactorClientHttpConnector(http))
                .codecs(c -> c.defaultCodecs().maxInMemorySize(4 * 1024 * 1024))
                .build();
    }

    public Map<String, Object> search(String keyword, int currentPage, int countPerPage) {
        if (props.getConfmKey() == null || props.getConfmKey().isBlank()) {
            throw new IllegalStateException("fc.maps.juso.confm-key 미설정");
        }
        String raw = webClient.get()
                .uri(uri -> uri.path(SEARCH_PATH)
                        .queryParam("confmKey", props.getConfmKey())
                        .queryParam("keyword", keyword)
                        .queryParam("currentPage", currentPage)
                        .queryParam("countPerPage", countPerPage)
                        .queryParam("resultType", "json")
                        .build())
                .retrieve()
                .bodyToMono(String.class)
                .block(Duration.ofSeconds(15));
        try {
            return mapper.readValue(raw, new TypeReference<Map<String, Object>>() {});
        } catch (Exception e) {
            throw new IllegalStateException("juso 응답 파싱 실패: " + raw, e);
        }
    }
}
