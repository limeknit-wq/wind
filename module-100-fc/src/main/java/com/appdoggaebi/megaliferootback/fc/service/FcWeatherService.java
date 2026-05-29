package com.appdoggaebi.megaliferootback.fc.service;

import com.appdoggaebi.megaliferootback.fc.config.FcOpenWeatherProperties;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcWeatherDetail;
import com.appdoggaebi.megaliferootback.fc.external.KakaoLocalClient;
import com.appdoggaebi.megaliferootback.fc.external.OpenWeatherClient;
import lombok.RequiredArgsConstructor;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.web.server.ResponseStatusException;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

/**
 * 대시보드 날씨 카드 — 좌표 1회 호출에 OpenWeather 3 + Kakao 1 endpoint 조합.
 *
 * <p>캐시: 좌표 2자리 반올림 (~1.1km) + {@code cacheTtlMinutes}. 메모리 내 ConcurrentHashMap.
 * 30분 TTL 가정 시 같은 좌표 반복 요청은 1회만 외부 호출 발생.
 *
 * <p>PM 등급: 한국 환경부 기준 4단계.
 * <pre>
 *   PM10: 0~30 좋음 / 31~80 보통 / 81~150 나쁨 / 151+ 매우나쁨
 *   PM25: 0~15 좋음 / 16~35 보통 / 36~75 나쁨 / 76+ 매우나쁨
 * </pre>
 */
@Service
@RequiredArgsConstructor
public class FcWeatherService {

    private static final Logger log = LoggerFactory.getLogger(FcWeatherService.class);
    private static final DateTimeFormatter DT_FMT = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm");
    private static final ZoneId KST = ZoneId.of("Asia/Seoul");

    private final FcOpenWeatherProperties props;
    private final OpenWeatherClient openWeatherClient;
    private final KakaoLocalClient kakaoLocalClient;

    private final ConcurrentHashMap<String, CacheEntry> cache = new ConcurrentHashMap<>();

    public FcWeatherDetail getWeather(double lat, double lon) {
        if (!isValidLat(lat) || !isValidLon(lon)) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "유효하지 않은 좌표: " + lat + "," + lon);
        }
        String key = cacheKey(lat, lon);
        CacheEntry cached = cache.get(key);
        if (cached != null && cached.isFresh(props.getCacheTtlMinutes())) {
            return cached.detail;
        }
        FcWeatherDetail detail = fetchAndBuild(lat, lon);
        cache.put(key, new CacheEntry(detail, LocalDateTime.now()));
        return detail;
    }

    // ── 내부 ────────────────────────────────────────────────

    private FcWeatherDetail fetchAndBuild(double lat, double lon) {
        Map<String, Object> current = openWeatherClient.currentWeather(lat, lon);
        Map<String, Object> forecast = safeForecast(lat, lon);
        Map<String, Object> pollution = safePollution(lat, lon);
        String location = safeLocation(lat, lon);

        Double temp = extractTemp(current, "temp");
        String description = extractDescription(current);
        String iconCode = extractIcon(current);
        double[] minMax = extractTodayMinMax(forecast, temp);
        Double pm10 = extractPm(pollution, "pm10");
        Double pm25 = extractPm(pollution, "pm2_5");

        return new FcWeatherDetail(
                location,
                temp,
                description,
                iconCode,
                Double.isNaN(minMax[0]) ? null : minMax[0],
                Double.isNaN(minMax[1]) ? null : minMax[1],
                pm10,
                pm10Grade(pm10),
                pm25,
                pm25Grade(pm25),
                DT_FMT.format(LocalDateTime.now(KST))
        );
    }

    private Map<String, Object> safeForecast(double lat, double lon) {
        try { return openWeatherClient.forecast(lat, lon); }
        catch (Exception e) {
            log.warn("[Weather] forecast 실패 ({}, {}) : {}", lat, lon, e.toString());
            return Map.of();
        }
    }

    private Map<String, Object> safePollution(double lat, double lon) {
        try { return openWeatherClient.airPollution(lat, lon); }
        catch (Exception e) {
            log.warn("[Weather] airPollution 실패 ({}, {}) : {}", lat, lon, e.toString());
            return Map.of();
        }
    }

    @SuppressWarnings("unchecked")
    private String safeLocation(double lat, double lon) {
        try {
            // Kakao 는 x=lng, y=lat
            Map<String, Object> resp = kakaoLocalClient.reverseGeocodeRegion(lon, lat);
            List<Map<String, Object>> docs = (List<Map<String, Object>>) resp.get("documents");
            if (docs == null || docs.isEmpty()) return null;
            // 행정동 우선
            Map<String, Object> hAdmin = docs.stream()
                    .filter(d -> "H".equals(d.get("region_type")))
                    .findFirst()
                    .orElse(docs.get(0));
            String region1 = (String) hAdmin.get("region_1depth_name");  // 시도
            String region2 = (String) hAdmin.get("region_2depth_name");  // 시군구
            String region3 = (String) hAdmin.get("region_3depth_name");  // 읍면동
            StringBuilder sb = new StringBuilder();
            if (region1 != null && !region1.isBlank()) sb.append(region1);
            if (region2 != null && !region2.isBlank()) {
                if (sb.length() > 0) sb.append(' ');
                sb.append(region2);
            }
            if (region3 != null && !region3.isBlank()) {
                if (sb.length() > 0) sb.append(' ');
                sb.append(region3);
            }
            return sb.length() == 0 ? null : sb.toString();
        } catch (Exception e) {
            log.warn("[Weather] kakao reverse 실패 ({}, {}) : {}", lat, lon, e.toString());
            return null;
        }
    }

    @SuppressWarnings("unchecked")
    private Double extractTemp(Map<String, Object> current, String key) {
        Object main = current.get("main");
        if (!(main instanceof Map<?, ?> m)) return null;
        Object v = ((Map<String, Object>) m).get(key);
        return v instanceof Number n ? n.doubleValue() : null;
    }

    @SuppressWarnings("unchecked")
    private String extractDescription(Map<String, Object> current) {
        Object w = current.get("weather");
        if (!(w instanceof List<?> list) || list.isEmpty()) return null;
        Object first = list.get(0);
        if (!(first instanceof Map<?, ?> m)) return null;
        Object d = ((Map<String, Object>) m).get("description");
        return d == null ? null : d.toString();
    }

    @SuppressWarnings("unchecked")
    private String extractIcon(Map<String, Object> current) {
        Object w = current.get("weather");
        if (!(w instanceof List<?> list) || list.isEmpty()) return null;
        Object first = list.get(0);
        if (!(first instanceof Map<?, ?> m)) return null;
        Object icon = ((Map<String, Object>) m).get("icon");
        return icon == null ? null : icon.toString();
    }

    /**
     * 5-day forecast list 중 오늘 날짜에 해당하는 슬롯들의 main.temp 에서 min/max.
     * 결과 없으면 current.temp 로 폴백.
     */
    @SuppressWarnings("unchecked")
    private double[] extractTodayMinMax(Map<String, Object> forecast, Double fallback) {
        Object list = forecast.get("list");
        if (!(list instanceof List<?> entries)) {
            return new double[]{ fallback == null ? Double.NaN : fallback, fallback == null ? Double.NaN : fallback };
        }
        String todayPrefix = LocalDate.now(KST).toString();  // yyyy-MM-dd
        double min = Double.POSITIVE_INFINITY, max = Double.NEGATIVE_INFINITY;
        boolean any = false;
        for (Object e : entries) {
            if (!(e instanceof Map<?, ?> entry)) continue;
            Object dtTxt = entry.get("dt_txt");
            if (dtTxt == null || !dtTxt.toString().startsWith(todayPrefix)) continue;
            Object main = entry.get("main");
            if (!(main instanceof Map<?, ?> mm)) continue;
            Object t = ((Map<String, Object>) mm).get("temp");
            if (!(t instanceof Number n)) continue;
            double v = n.doubleValue();
            if (v < min) min = v;
            if (v > max) max = v;
            any = true;
        }
        if (!any) {
            double fb = fallback == null ? Double.NaN : fallback;
            return new double[]{ fb, fb };
        }
        return new double[]{ min, max };
    }

    @SuppressWarnings("unchecked")
    private Double extractPm(Map<String, Object> pollution, String component) {
        Object list = pollution.get("list");
        if (!(list instanceof List<?> entries) || entries.isEmpty()) return null;
        Object first = entries.get(0);
        if (!(first instanceof Map<?, ?> m)) return null;
        Object comps = ((Map<String, Object>) m).get("components");
        if (!(comps instanceof Map<?, ?> c)) return null;
        Object v = ((Map<String, Object>) c).get(component);
        return v instanceof Number n ? n.doubleValue() : null;
    }

    private String pm10Grade(Double v) {
        if (v == null) return null;
        if (v <= 30) return "좋음";
        if (v <= 80) return "보통";
        if (v <= 150) return "나쁨";
        return "매우나쁨";
    }

    private String pm25Grade(Double v) {
        if (v == null) return null;
        if (v <= 15) return "좋음";
        if (v <= 35) return "보통";
        if (v <= 75) return "나쁨";
        return "매우나쁨";
    }

    private boolean isValidLat(double lat) { return lat >= -90 && lat <= 90; }
    private boolean isValidLon(double lon) { return lon >= -180 && lon <= 180; }

    /** 2자리 반올림 → 약 1.1km 정확도. */
    private String cacheKey(double lat, double lon) {
        return String.format("%.2f,%.2f", lat, lon);
    }

    private record CacheEntry(FcWeatherDetail detail, LocalDateTime fetchedAt) {
        boolean isFresh(int ttlMinutes) {
            return fetchedAt.isAfter(LocalDateTime.now().minusMinutes(ttlMinutes));
        }
    }
}
