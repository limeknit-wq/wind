-- FC_고객 테이블에 크레딧포유(보험계약조회) ID/비밀번호 컬럼 추가.
-- 값은 평문이 아닌 AES-256-GCM 암호문(base64) — 호출 시 AesEncoder 로 복호화.
-- 보험계약 인증 성공(CF-00000) 시 upsert. 고객 검색으로 폼 자동 채움.

ALTER TABLE FC_고객
    ADD 크레딧포유ID_암호 NVARCHAR(200) NULL,
        크레딧포유비번_암호 NVARCHAR(200) NULL;

-- 본인인증 방식 — 평문 라벨 'SMS' / 'PASS' / NULL (CODEF 호출 직전 '0'/'1' 코드로 변환)
ALTER TABLE FC_고객
    ADD 크레딧포유인증방식 NVARCHAR(10) NULL;
