package com.appdoggaebi.megaliferootback.rcproxy.education.external;

import com.appdoggaebi.megaliferootback.rcproxy.common.RootCommonProperties;
import com.appdoggaebi.megaliferootback.rcproxy.education.external.dto.RcEducationPage;
import com.appdoggaebi.megaliferootback.rcproxy.education.external.dto.RcEducationProductDetail;
import com.appdoggaebi.megaliferootback.rcproxy.education.external.dto.RcEducationType;
import org.springframework.http.client.reactive.ReactorClientHttpConnector;
import org.springframework.stereotype.Component;
import org.springframework.web.reactive.function.client.WebClient;
import reactor.netty.http.client.HttpClient;

import java.time.Duration;
import java.util.List;

/**
 * root-common-back /api/v1/education 호출 (카탈로그·콘텐츠만 read-only).
 *
 * <p>구매/진도는 회사 백엔드(FC) 자체 DB로 분리됨 — 본 클라이언트는 카탈로그만 노출.
 */
@Component
public class RootCommonEducationClient {

    private final WebClient client;

    public RootCommonEducationClient(RootCommonProperties props) {
        HttpClient http = HttpClient.create()
                .responseTimeout(Duration.ofSeconds(props.getTimeoutSeconds()));
        this.client = WebClient.builder()
                .baseUrl(props.getBaseUrl())
                .clientConnector(new ReactorClientHttpConnector(http))
                .build();
    }

    /** 교육 유형 (DB유형 패턴, 4종 시드). */
    public List<RcEducationType> listTypes() {
        return client.get()
                .uri("/api/v1/education/types")
                .retrieve()
                .bodyToFlux(RcEducationType.class)
                .collectList()
                .block();
    }

    /** 카탈로그 페이지네이션. typeCode/tag/keyword 옵션. */
    public RcEducationPage list(String typeCode, String tag, String keyword, int page, int size) {
        return client.get()
                .uri(uriBuilder -> {
                    var b = uriBuilder.path("/api/v1/education")
                            .queryParam("page", page)
                            .queryParam("size", size);
                    if (typeCode != null && !typeCode.isBlank()) b.queryParam("교육유형코드", typeCode);
                    if (tag != null && !tag.isBlank())          b.queryParam("태그", tag);
                    if (keyword != null && !keyword.isBlank())  b.queryParam("검색어", keyword);
                    return b.build();
                })
                .retrieve()
                .bodyToMono(RcEducationPage.class)
                .block();
    }

    /** 단건 상세 + 강(lesson) 리스트 포함. 비구매자 컨텍스트 — muxPlaybackId 는 preview 강만 노출. */
    public RcEducationProductDetail get(Long id) {
        return client.get()
                .uri("/api/v1/education/{id}", id)
                .retrieve()
                .bodyToMono(RcEducationProductDetail.class)
                .block();
    }

    /**
     * 백엔드 전용 상세 — muxPlaybackId 마스킹 없음.
     * <p>호출자가 구매/권한 검증을 마쳤다는 전제. FC 강의 플레이어 같은 라이센스 확인 후 경로에서만 사용.
     * root-common SG 가 회사 백엔드만 허용해 브라우저 접근 불가.
     */
    public RcEducationProductDetail getInternal(Long id) {
        return client.get()
                .uri("/api/v1/education/internal/{id}", id)
                .retrieve()
                .bodyToMono(RcEducationProductDetail.class)
                .block();
    }
}
