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
 * 정부주소 API 좌표검색 (addrCoordApi).
 * 입력: 행정구역코드 / 도로명코드 / 지하여부 / 건물본번 / 건물부번 (모두 addrLinkApi 응답에 있음)
 * 출력: entX/entY (EPSG:5179 GRS80 TM)
 */
@Component
public class JusoCoordClient {

    private static final String COORD_PATH = "/addrlink/addrCoordApi.do";

    private final FcMapsProperties.Juso props;
    private final WebClient webClient;
    private final ObjectMapper mapper = new ObjectMapper();

    public JusoCoordClient(FcMapsProperties props) {
        this.props = props.getJuso();
        HttpClient http = HttpClient.create().responseTimeout(Duration.ofSeconds(15));
        this.webClient = WebClient.builder()
                .baseUrl(this.props.getBaseUrl())
                .clientConnector(new ReactorClientHttpConnector(http))
                .build();
    }

    public Map<String, Object> searchCoord(String admCd,
                                           String rnMgtSn,
                                           String udrtYn,
                                           String buldMnnm,
                                           String buldSlno) {
        if (props.getCoordConfmKey() == null || props.getCoordConfmKey().isBlank()) {
            throw new IllegalStateException("fc.maps.juso.coord-confm-key 미설정");
        }
        String raw = webClient.get()
                .uri(uri -> uri.path(COORD_PATH)
                        .queryParam("confmKey", props.getCoordConfmKey())
                        .queryParam("admCd", n(admCd))
                        .queryParam("rnMgtSn", n(rnMgtSn))
                        .queryParam("udrtYn", n(udrtYn))
                        .queryParam("buldMnnm", n(buldMnnm))
                        .queryParam("buldSlno", n(buldSlno))
                        .queryParam("resultType", "json")
                        .build())
                .retrieve()
                .bodyToMono(String.class)
                .block(Duration.ofSeconds(15));
        try {
            return mapper.readValue(raw, new TypeReference<Map<String, Object>>() {});
        } catch (Exception e) {
            throw new IllegalStateException("juso 좌표검색 응답 파싱 실패: " + raw, e);
        }
    }

    private static String n(String s) { return s == null ? "" : s; }
}
