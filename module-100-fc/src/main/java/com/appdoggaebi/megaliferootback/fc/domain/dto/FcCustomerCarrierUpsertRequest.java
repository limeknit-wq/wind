package com.appdoggaebi.megaliferootback.fc.domain.dto;

/**
 * 통신사 upsert 요청 — 보고서 출력에서 CODEF 본인인증 성공 직후 호출.
 *
 * 매칭 키: 담당자(JWT) + 이름 + 휴대전화(숫자만 추출 후 비교).
 * 다중 매칭 시 birthDate 로 추가 매칭 → 그래도 다중이면 skip.
 *
 * 클라이언트는 결과 불관여 (fire-and-forget) — 보고서 생성 흐름과 분리.
 */
public record FcCustomerCarrierUpsertRequest(
        /** 고객 이름 */
        String name,
        /** 휴대전화 — 형식 무관(010-1234-5678 / 01012345678 둘 다 OK), 서버에서 숫자만 추출 */
        String phone,
        /** YYYY-MM-DD. 1차 매칭이 2건 이상일 때만 추가 매칭에 사용 */
        String birthDate,
        /** 'SKT' / 'KT' / 'LG U+' / '알뜰폰' 중 하나 */
        String mobileCarrier
) {}
