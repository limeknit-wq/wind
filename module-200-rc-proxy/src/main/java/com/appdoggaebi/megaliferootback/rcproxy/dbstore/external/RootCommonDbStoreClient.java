package com.appdoggaebi.megaliferootback.rcproxy.dbstore.external;

import com.appdoggaebi.megaliferootback.rcproxy.common.RootCommonProperties;
import com.appdoggaebi.megaliferootback.rcproxy.dbstore.external.dto.RcDbStoreReserveResponse;
import com.appdoggaebi.megaliferootback.rcproxy.dbstore.external.dto.RcDbStoreStockCount;
import org.springframework.http.MediaType;
import org.springframework.http.client.reactive.ReactorClientHttpConnector;
import org.springframework.stereotype.Component;
import org.springframework.web.reactive.function.client.WebClient;
import reactor.netty.http.client.HttpClient;

import java.time.Duration;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;

/**
 * root-common-back /api/v1/dbstore 호출.
 *
 * <p>회사 백엔드(megalife)가 결제 흐름에서 사용:
 * <ul>
 *   <li>{@link #stockCount} — 결제 진입/지역 변경 시 잔여 카운트 조회</li>
 *   <li>{@link #reserve} — 결제 prepare 시 N건 예약 (F→R)</li>
 *   <li>{@link #extendReservation} — 가상계좌 confirm 시 입금기한까지 연장</li>
 *   <li>{@link #releaseReservation} — 결제 abandon 시 예약 해제</li>
 *   <li>{@link #purchase} — confirm 성공 시 각 건별 R→T 확정 (이미 팔리면 409)</li>
 * </ul>
 */
@Component
public class RootCommonDbStoreClient {

    private final WebClient client;

    public RootCommonDbStoreClient(RootCommonProperties props) {
        HttpClient http = HttpClient.create()
                .responseTimeout(Duration.ofSeconds(props.getTimeoutSeconds()));
        this.client = WebClient.builder()
                .baseUrl(props.getBaseUrl())
                .clientConnector(new ReactorClientHttpConnector(http))
                .build();
    }

    /** 잔여 카운트. regionGroup null/blank/ALL = 전국. */
    public long stockCount(String dbTypeCode, String regionGroup) {
        RcDbStoreStockCount res = client.get()
                .uri(uriBuilder -> {
                    var b = uriBuilder.path("/api/v1/dbstore/stock-count");
                    if (dbTypeCode != null && !dbTypeCode.isBlank()) b.queryParam("dbTypeCode", dbTypeCode);
                    if (regionGroup != null && !regionGroup.isBlank()) b.queryParam("regionGroup", regionGroup);
                    return b.build();
                })
                .retrieve()
                .bodyToMono(RcDbStoreStockCount.class)
                .block();
        return res == null ? 0L : res.count();
    }

    /** N건 예약. expiry = 예약 만료시각. */
    public RcDbStoreReserveResponse reserve(String dbTypeCode, String regionGroup, int quantity,
                                            String company, String employee, LocalDateTime expiry) {
        Map<String, Object> body = new java.util.LinkedHashMap<>();
        body.put("dbTypeCode", dbTypeCode);
        body.put("regionGroup", regionGroup);
        body.put("quantity", quantity);
        body.put("company", company);
        body.put("employee", employee);
        body.put("expireAt", expiry == null ? null : expiry.toString());
        return client.post()
                .uri("/api/v1/dbstore/reserve")
                .contentType(MediaType.APPLICATION_JSON)
                .bodyValue(body)
                .retrieve()
                .bodyToMono(RcDbStoreReserveResponse.class)
                .block();
    }

    /** 예약 해제 — 결제 abandon. 본인 예약만 해제됨. */
    public int releaseReservation(List<Long> itemIds, String company, String employee) {
        if (itemIds == null || itemIds.isEmpty()) return 0;
        Map<String, Object> body = Map.of("itemIds", itemIds, "company", company, "employee", employee);
        @SuppressWarnings("unchecked")
        Map<String, Object> res = client.post()
                .uri("/api/v1/dbstore/reserve/release")
                .contentType(MediaType.APPLICATION_JSON)
                .bodyValue(body)
                .retrieve()
                .bodyToMono(Map.class)
                .block();
        if (res == null) return 0;
        Object n = res.get("released");
        return n instanceof Number ? ((Number) n).intValue() : 0;
    }

    /** 예약 만료 연장 — 가상계좌 입금기한 동기화 등. */
    public int extendReservation(List<Long> itemIds, String company, String employee, LocalDateTime newExpiry) {
        if (itemIds == null || itemIds.isEmpty()) return 0;
        Map<String, Object> body = Map.of(
                "itemIds", itemIds,
                "company", company,
                "employee", employee,
                "expireAt", newExpiry.toString());
        @SuppressWarnings("unchecked")
        Map<String, Object> res = client.post()
                .uri("/api/v1/dbstore/reserve/extend")
                .contentType(MediaType.APPLICATION_JSON)
                .bodyValue(body)
                .retrieve()
                .bodyToMono(Map.class)
                .block();
        if (res == null) return 0;
        Object n = res.get("extended");
        return n instanceof Number ? ((Number) n).intValue() : 0;
    }

    /**
     * 구매 확정 (R → T). 이미 팔렸거나 예약자 불일치면 409 — false 반환.
     * 호출자는 N건에 대해 N번 호출.
     */
    public boolean purchase(Long itemId, String company, String employee, long price) {
        Boolean ok = client.post()
                .uri(uriBuilder -> uriBuilder
                        .path("/api/v1/dbstore/{id}/purchase")
                        .queryParam("company", company)
                        .queryParam("employee", employee)
                        .queryParam("price", price)
                        .build(itemId))
                .retrieve()
                .toBodilessEntity()
                .map(r -> r.getStatusCode().is2xxSuccessful())
                .onErrorReturn(false)
                .block();
        return Boolean.TRUE.equals(ok);
    }
}
