-- =============================================================================
-- FC 오늘의 운세 — Gemini AI 생성, 사원×날짜 1건 (lazy 생성 + 캐시)
-- 흐름: GET 시점에 row 없으면 PENDING 으로 INSERT + 비동기 Gemini 호출 → 완료 시 READY 로 UPDATE
-- UNIQUE(사원, 날짜) — 같은 날 중복 호출 방지
-- =============================================================================

CREATE TABLE FC_운세 (
    일련번호 BIGINT IDENTITY(1,1) NOT NULL,
    사원코드 NVARCHAR(10) NOT NULL,
    운세날짜 CHAR(8) NOT NULL,             -- yyyyMMdd
    상태 CHAR(1) NOT NULL,                 -- 'P'=pending / 'R'=ready / 'F'=failed
    종합운점수 INT NULL,                   -- 0~100
    종합운 NVARCHAR(MAX) NULL,
    영업운 NVARCHAR(MAX) NULL,
    인간관계운 NVARCHAR(MAX) NULL,
    재물운 NVARCHAR(MAX) NULL,
    건강운 NVARCHAR(MAX) NULL,
    오늘의조언 NVARCHAR(500) NULL,
    행운의색명 NVARCHAR(30) NULL,
    행운의색hex VARCHAR(7) NULL,           -- '#RRGGBB'
    행운의숫자 INT NULL,
    행운의방향 NVARCHAR(20) NULL,
    행운의시간 NVARCHAR(20) NULL,
    응답원문 NVARCHAR(MAX) NULL,           -- Gemini 응답 JSON 그대로 (디버깅용)
    실패사유 NVARCHAR(500) NULL,           -- 상태=F 일 때
    등록일시 DATETIME2 NOT NULL,
    수정일시 DATETIME2 NOT NULL,
    CONSTRAINT PK_FC_운세 PRIMARY KEY (일련번호),
    CONSTRAINT UQ_FC_운세_사원_날짜 UNIQUE (사원코드, 운세날짜),
    CONSTRAINT CK_FC_운세_상태 CHECK (상태 IN ('P', 'R', 'F')),
    CONSTRAINT CK_FC_운세_날짜_포맷 CHECK (운세날짜 LIKE '[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]'),
    CONSTRAINT CK_FC_운세_점수범위 CHECK (종합운점수 IS NULL OR (종합운점수 BETWEEN 0 AND 100))
);
