-- =============================================================================
-- FC 영업궁합 — Gemini AI 생성, 담당자×생성일자 1건 (lazy 생성 + 변경 시 UPDATE)
-- 흐름: GET /match/today 시 row 없으면 selector 가 1등 고객 뽑아 PENDING INSERT
--       → 비동기 Gemini → READY/FAILED.
-- 변경 버튼: 다른 고객 선택 시 같은 row UPDATE (이력 안 남김, 당일 분석 1건만 유지)
-- =============================================================================

CREATE TABLE FC_영업궁합 (
    일련번호 BIGINT IDENTITY(1,1) NOT NULL,
    담당자코드 NVARCHAR(10) NOT NULL,
    생성일자 CHAR(8) NOT NULL,                 -- yyyyMMdd
    상태 CHAR(1) NOT NULL,                     -- 'P'=pending / 'R'=ready / 'F'=failed
    고객일련번호 BIGINT NULL,                  -- FC_고객.일련번호 (PENDING 시점부터 채워짐)
    예상성사율 INT NULL,                       -- 0~100 (Gemini)
    영업궁합점수 INT NULL,                     -- 0~100 (Gemini)
    고객성향 NVARCHAR(200) NULL,               -- 콤마 구분 traits (예: "데이터 중심,신중형")
    추천상품군 NVARCHAR(200) NULL,             -- 콤마 구분 (예: "건강보험,종신보험")
    추천전략 NVARCHAR(500) NULL,
    주의포인트 NVARCHAR(500) NULL,
    응답원문 NVARCHAR(MAX) NULL,               -- Gemini 응답 JSON 그대로 (디버깅용)
    실패사유 NVARCHAR(500) NULL,               -- 상태=F 일 때
    등록일시 DATETIME2 NOT NULL,
    수정일시 DATETIME2 NOT NULL,
    CONSTRAINT PK_FC_영업궁합 PRIMARY KEY (일련번호),
    CONSTRAINT UQ_FC_영업궁합_담당자_일자 UNIQUE (담당자코드, 생성일자),
    CONSTRAINT CK_FC_영업궁합_상태 CHECK (상태 IN ('P', 'R', 'F')),
    CONSTRAINT CK_FC_영업궁합_일자_포맷 CHECK (생성일자 LIKE '[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]'),
    CONSTRAINT CK_FC_영업궁합_성사율범위 CHECK (예상성사율 IS NULL OR (예상성사율 BETWEEN 0 AND 100)),
    CONSTRAINT CK_FC_영업궁합_매칭범위 CHECK (영업궁합점수 IS NULL OR (영업궁합점수 BETWEEN 0 AND 100))
);
