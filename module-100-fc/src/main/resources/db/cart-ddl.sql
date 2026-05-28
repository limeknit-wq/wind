-- ============================================================================
-- module-100-fc 장바구니 도메인 DDL
-- 대상 DB: beta-mssql-web (mega2014)
-- 적용: SSMS 또는 sqlcmd 로 수동 실행 (ddl-auto: none)
--
-- 설계 메모:
-- - 상품유형(DB_PURCHASE/EDU_PURCHASE/...) + 상품키(slug 또는 강의ID) 로 카테고리·확장성 양쪽 확보
-- - 지역그룹 NOT NULL DEFAULT 'ALL' — MSSQL UNIQUE 가 NULL 을 단일 값으로 취급해서 DB 라인 두 개 들어가는 문제 회피.
--   EDU 같이 지역 무관 상품은 자동 'ALL' 로 저장.
-- - 옵션JSON 자리 미리 마련 — 향후 강의 옵션/할인쿠폰 등 컬럼 추가 부담 없이 확장
-- - UNIQUE(담당자코드, 상품유형, 상품키, 지역그룹) — 동일 조합이면 수량 합산 (upsert 패턴)
-- ============================================================================

CREATE TABLE FC_장바구니 (
    일련번호        BIGINT IDENTITY(1,1) PRIMARY KEY,
    담당자코드      NVARCHAR(10)         NOT NULL,
    상품유형        NVARCHAR(20)         NOT NULL,                       -- DB_PURCHASE / EDU_PURCHASE / ...
    상품키          NVARCHAR(100)        NOT NULL,                       -- DB: slug(charge/megacare/...), EDU: 강의 일련번호
    수량            INT                  NOT NULL CONSTRAINT df_FC_장바구니_수량 DEFAULT 1,
    지역그룹        NVARCHAR(20)         NOT NULL CONSTRAINT df_FC_장바구니_지역그룹 DEFAULT N'ALL', -- ALL/SUDOGWON/CHUNGCHEONG/YEONGNAM/HONAM/GANGWON_JEJU
    옵션JSON        NVARCHAR(MAX)        NULL,                           -- 향후 옵션 자리 (강의 자료집 포함/쿠폰/할인 등)
    등록일시        DATETIME2            NOT NULL CONSTRAINT df_FC_장바구니_등록일시 DEFAULT SYSDATETIME(),
    수정일시        DATETIME2            NOT NULL CONSTRAINT df_FC_장바구니_수정일시 DEFAULT SYSDATETIME(),
    CONSTRAINT uq_FC_장바구니_담당자_상품 UNIQUE (담당자코드, 상품유형, 상품키, 지역그룹)
);

CREATE INDEX idx_FC_장바구니_담당자_등록일시 ON FC_장바구니 (담당자코드, 등록일시 DESC);
