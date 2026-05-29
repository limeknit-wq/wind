package com.appdoggaebi.megaliferootback.fc.domain.response;

/**
 * 대시보드 날씨 카드 응답.
 *
 * <p>좌표 → OpenWeather (current + forecast + air_pollution) + Kakao reverse 1회씩 호출 후
 * 정규화. PM 등급은 한국 환경부 기준 4단계 (좋음/보통/나쁨/매우나쁨).
 */
public record FcWeatherDetail(
        String location,              // "서울시 가산동" (행정동까지)
        Double temperature,           // 현재 기온 °C
        String description,           // 한국어 — "맑음" / "흐림" / "비"
        String iconCode,              // OpenWeather icon code (예: "01d")
        Double minTemp,               // 오늘 최저 °C (forecast 슬롯 기반)
        Double maxTemp,               // 오늘 최고 °C
        Double pm10,                  // ug/m^3
        String pm10Grade,             // "좋음" / "보통" / "나쁨" / "매우나쁨"
        Double pm25,
        String pm25Grade,
        String observedAt             // yyyy-MM-dd HH:mm (KST)
) {}
