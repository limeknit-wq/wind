-- FC_고객 테이블에 통신사 컬럼 추가
-- 보고서 출력에서 CODEF 본인인증 시 사용한 통신사를 보고서 생성 성공 시 upsert.
-- 다음 인증 시 고객 검색으로 폼 자동 채움.
-- 값: 'SKT' / 'KT' / 'LG U+' / '알뜰폰' / NULL

ALTER TABLE FC_고객
    ADD 통신사 NVARCHAR(10) NULL;
