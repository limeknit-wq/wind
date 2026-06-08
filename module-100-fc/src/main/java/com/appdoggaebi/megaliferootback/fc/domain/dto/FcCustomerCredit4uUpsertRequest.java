package com.appdoggaebi.megaliferootback.fc.domain.dto;

/**
 * 크레딧포유 자격증명 upsert 요청 — 보험계약 인증 성공 직후 호출.
 *
 * 매칭 키: 담당자(JWT) + 이름 + 휴대전화(숫자만 추출 후 비교).
 * 다중 매칭 시 birthDate 로 추가 매칭 → 그래도 다중이면 skip.
 *
 * id/password 는 평문 전송 — 백엔드가 AES-256-GCM 으로 암호화해서 DB 저장.
 * fire-and-forget — 실패해도 클라이언트 진행에 영향 없음.
 */
public record FcCustomerCredit4uUpsertRequest(
        /** 고객 이름 */
        String name,
        /** 휴대전화 — 형식 무관, 서버에서 숫자만 추출 */
        String phone,
        /** YYYY-MM-DD. 1차 매칭이 2건 이상일 때만 추가 매칭에 사용 */
        String birthDate,
        /** 크레딧포유 사이트 ID (평문) */
        String credit4uId,
        /** 크레딧포유 사이트 비밀번호 (평문, 서버에서 즉시 AES 암호화) */
        String credit4uPassword,
        /** 본인인증 방식 — 'SMS' / 'PASS' (라벨 평문). 잘못된 값은 무시 (null 저장). */
        String credit4uAuthMethod
) {}
