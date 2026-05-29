-- =============================================================================
-- FC 월간 목표 — FC 사원이 매월 직접 설정하는 수수료/계약건수 목표
-- (실 달성치 카운트는 별도 — 본 테이블은 목표값만 보관)
--
-- UNIQUE(사원코드, 목표월도) — 사원당 월 1개. 같은 월 재등록은 UPSERT(UPDATE).
-- 소프트 삭제 컬럼 없음. 화면상 DELETE 동작도 없음.
-- =============================================================================

CREATE TABLE FC_월간목표 (
    일련번호 BIGINT IDENTITY(1,1) NOT NULL,
    사원코드 NVARCHAR(10) NOT NULL,        -- JWT noEmp 기준 본인 데이터
    목표월도 CHAR(6) NOT NULL,             -- yyyyMM (예: '202605')
    목표수수료 BIGINT NOT NULL,            -- 원 단위. >= 0
    목표계약건수 INT NOT NULL,             -- >= 0
    등록일시 DATETIME2 NOT NULL,
    수정일시 DATETIME2 NOT NULL,
    CONSTRAINT PK_FC_월간목표 PRIMARY KEY (일련번호),
    CONSTRAINT UQ_FC_월간목표_사원_월도 UNIQUE (사원코드, 목표월도),
    CONSTRAINT CK_FC_월간목표_수수료_양수 CHECK (목표수수료 >= 0),
    CONSTRAINT CK_FC_월간목표_건수_양수 CHECK (목표계약건수 >= 0),
    CONSTRAINT CK_FC_월간목표_월도_포맷 CHECK (목표월도 LIKE '[0-9][0-9][0-9][0-9][0-9][0-9]')
);

-- 사원 + 월 lookup 빠르게 — UNIQUE 가 자동 인덱스이므로 추가 인덱스 불필요
