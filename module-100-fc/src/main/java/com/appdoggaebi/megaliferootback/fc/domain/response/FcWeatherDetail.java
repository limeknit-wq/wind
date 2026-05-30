package com.appdoggaebi.megaliferootback.fc.domain.response;

/**
 * 대시보드 날씨 카드 응답 + 상세 모달.
 *
 * <p>좌표 → OpenWeather (current + forecast + air_pollution) + Kakao reverse 1회씩 호출 후
 * 정규화. PM 등급은 한국 환경부 기준 4단계 (좋음/보통/나쁨/매우나쁨).
 *
 * <p>카드 표시: location/temperature/description/iconCode/min·maxTemp/pm10·pm25Grade.
 * 모달 추가 표시: feelsLike/humidity/windSpeed/windDirection/pressure/clouds/visibilityKm/sunriseAt/sunsetAt.
 */
public record FcWeatherDetail(
        String location,              // "서울특별시 중구 명동" (행정동까지)
        Double temperature,           // 현재 기온 °C
        String description,           // 한국어 — "맑음" / "흐림" / "비"
        String iconCode,              // OpenWeather icon code (예: "01d")
        Double minTemp,               // 오늘 최저 °C (forecast 슬롯 기반)
        Double maxTemp,               // 오늘 최고 °C
        Double pm10,                  // ug/m^3
        String pm10Grade,             // "좋음" / "보통" / "나쁨" / "매우나쁨"
        Double pm25,
        String pm25Grade,
        // ── 상세 모달용 추가 필드 ──
        Double feelsLike,             // 체감 온도 °C
        Integer humidity,             // 습도 %
        Double windSpeed,             // 풍속 m/s
        String windDirection,         // 풍향 한글 8방위 ("북"/"북동"/"동"/...)
        Integer pressure,             // 기압 hPa
        Integer clouds,               // 운량 %
        Double visibilityKm,          // 가시거리 km (raw m → km)
        String sunriseAt,             // 일출 "HH:mm" (KST)
        String sunsetAt,              // 일몰 "HH:mm" (KST)
        String observedAt             // yyyy-MM-dd HH:mm (KST)
) {}
