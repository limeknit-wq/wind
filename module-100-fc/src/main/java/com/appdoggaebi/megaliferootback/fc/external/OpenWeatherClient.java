package com.appdoggaebi.megaliferootback.fc.external;

import com.appdoggaebi.megaliferootback.fc.config.FcOpenWeatherProperties;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.http.client.reactive.ReactorClientHttpConnector;
import org.springframework.stereotype.Component;
import org.springframework.web.reactive.function.client.WebClient;
import reactor.netty.http.client.HttpClient;

import java.time.Duration;
import java.util.Map;

/**
 * OpenWeatherMap REST 클라이언트 — Current / Forecast(5-day) / Air Pollution.
 *
 * <p>모두 v2.5 무료 plan. 한국어 description {@code lang=kr}, 섭씨 {@code units=metric}.
 * <p>응답은 raw {@code Map} 으로 반환 — 호출 측에서 필요한 필드만 파싱.
 */
@Component
public class OpenWeatherClient {

    private static final String CURRENT_PATH = "/data/2.5/weather";
    private static final String FORECAST_PATH = "/data/2.5/forecast";
    private static final String AIR_POLLUTION_PATH = "/data/2.5/air_pollution";

    private final FcOpenWeatherProperties props;
    private final WebClient webClient;
    private final ObjectMapper mapper = new ObjectMapper();

    public OpenWeatherClient(FcOpenWeatherProperties props) {
        this.props = props;
        HttpClient http = HttpClient.create().responseTimeout(Duration.ofSeconds(8));
        this.webClient = WebClient.builder()
                .baseUrl(props.getBaseUrl())
                .clientConnector(new ReactorClientHttpConnector(http))
                .codecs(c -> c.defaultCodecs().maxInMemorySize(2 * 1024 * 1024))
                .build();
    }

    public Map<String, Object> currentWeather(double lat, double lon) {
        return call(CURRENT_PATH, lat, lon, true);
    }

    /** 5-day / 3-hour forecast — list[].main.temp_min/max 슬롯들에서 오늘 min/max 추출용. */
    public Map<String, Object> forecast(double lat, double lon) {
        return call(FORECAST_PATH, lat, lon, true);
    }

    public Map<String, Object> airPollution(double lat, double lon) {
        return call(AIR_POLLUTION_PATH, lat, lon, false);
    }

    private Map<String, Object> call(String path, double lat, double lon, boolean withMetricLang) {
        ensureKey();
        String raw = webClient.get()
                .uri(uri -> {
                    var b = uri.path(path)
                            .queryParam("lat", lat)
                            .queryParam("lon", lon)
                            .queryParam("appid", props.getApiKey());
                    if (withMetricLang) {
                        b.queryParam("units", "metric").queryParam("lang", "kr");
                    }
                    return b.build();
                })
                .retrieve()
                .bodyToMono(String.class)
                .block(Duration.ofSeconds(10));
        try {
            return mapper.readValue(raw, new TypeReference<Map<String, Object>>() {});
        } catch (Exception e) {
            throw new IllegalStateException("OpenWeather 응답 파싱 실패 (" + path + "): " + raw, e);
        }
    }

    private void ensureKey() {
        if (props.getApiKey() == null || props.getApiKey().isBlank()) {
            throw new IllegalStateException("fc.openweather.api-key 미설정");
        }
    }
}
