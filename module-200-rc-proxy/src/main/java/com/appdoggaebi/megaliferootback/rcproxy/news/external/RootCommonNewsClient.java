package com.appdoggaebi.megaliferootback.rcproxy.news.external;

import com.appdoggaebi.megaliferootback.rcproxy.common.RootCommonProperties;
import com.appdoggaebi.megaliferootback.rcproxy.news.external.dto.RcNewsPage;
import org.springframework.http.client.reactive.ReactorClientHttpConnector;
import org.springframework.stereotype.Component;
import org.springframework.web.reactive.function.client.WebClient;
import reactor.netty.http.client.HttpClient;

import java.time.Duration;

/** root-common-back /api/v1/news 호출. */
@Component
public class RootCommonNewsClient {

    private final WebClient client;

    public RootCommonNewsClient(RootCommonProperties props) {
        HttpClient http = HttpClient.create()
                .responseTimeout(Duration.ofSeconds(props.getTimeoutSeconds()));
        this.client = WebClient.builder()
                .baseUrl(props.getBaseUrl())
                .clientConnector(new ReactorClientHttpConnector(http))
                .build();
    }

    public RcNewsPage list(String keyword, int page, int size) {
        return client.get()
                .uri(uriBuilder -> {
                    var b = uriBuilder
                            .path("/api/v1/news")
                            .queryParam("page", page)
                            .queryParam("size", size);
                    if (keyword != null && !keyword.isBlank()) {
                        b.queryParam("keyword", keyword);
                    }
                    return b.build();
                })
                .retrieve()
                .bodyToMono(RcNewsPage.class)
                .block();
    }
}
