-- ============================================================================
-- module-100-fc 교육 도메인 DDL — 라이센스(구매) + 학습 진도
-- 대상 DB: beta-mssql-web (mega2014)
-- 적용: SSMS 또는 sqlcmd 로 수동 실행 (ddl-auto: none)
--
-- 설계 메모:
-- - 콘텐츠(교육상품/교육강) 자체는 공용 rootcommon DB 에서 관리 — 본 테이블엔 root id 만 참조 (FK 아님, cross-DB)
-- - UNIQUE(담당자코드, 교육상품id) — 같은 사원이 같은 강 중복 구매 차단
-- - 진도는 lazy upsert — 강 1개당 row 강제 INSERT 안 함, 첫 학습 시점에 INSERT
-- ============================================================================

-- 1) FC_교육구매 — 라이센스
CREATE TABLE FC_교육구매 (
    일련번호           BIGINT IDENTITY(1,1) PRIMARY KEY,
    담당자코드         NVARCHAR(10)     NOT NULL,                           -- JWT noEmp
    교육상품id         BIGINT           NOT NULL,                           -- root-common 교육상품.일련번호
    교육상품제목       NVARCHAR(300)    NOT NULL,                           -- 구매 시점 스냅샷 (제목 변경되어도 구매 기록은 유지)
    구매가격           BIGINT           NOT NULL,                           -- 구매 시점 가격 (원)
    구매일시           DATETIME2        NOT NULL CONSTRAINT df_FC_교육구매_구매일시 DEFAULT SYSDATETIME(),
    수강시작일         DATETIME2        NOT NULL CONSTRAINT df_FC_교육구매_수강시작일 DEFAULT SYSDATETIME(),
    수강종료일         DATETIME2        NULL,                               -- NULL = 무제한
    진도율             DECIMAL(5,2)     NOT NULL CONSTRAINT df_FC_교육구매_진도율 DEFAULT 0,   -- 0~100
    마지막학습일시     DATETIME2        NULL,
    결제일련번호       BIGINT           NULL,                               -- FC_결제 FK (single 또는 cart 결제 추적용)
    등록일시           DATETIME2        NOT NULL CONSTRAINT df_FC_교육구매_등록일시 DEFAULT SYSDATETIME(),
    수정일시           DATETIME2        NOT NULL CONSTRAINT df_FC_교육구매_수정일시 DEFAULT SYSDATETIME(),
    CONSTRAINT uq_FC_교육구매_사원_상품 UNIQUE (담당자코드, 교육상품id)
);
CREATE INDEX idx_FC_교육구매_담당자_구매일시 ON FC_교육구매 (담당자코드, 구매일시 DESC);
CREATE INDEX idx_FC_교육구매_결제              ON FC_교육구매 (결제일련번호);

-- 2) FC_교육진도 — 강 단위 완료 플래그 (lazy upsert)
CREATE TABLE FC_교육진도 (
    일련번호           BIGINT IDENTITY(1,1) PRIMARY KEY,
    교육구매id         BIGINT           NOT NULL,
    교육강id           BIGINT           NOT NULL,                           -- root-common 교육강.일련번호
    완료여부           CHAR(1)          NOT NULL CONSTRAINT df_FC_교육진도_완료여부 DEFAULT 'F',
    완료일시           DATETIME2        NULL,
    수정일시           DATETIME2        NOT NULL CONSTRAINT df_FC_교육진도_수정일시 DEFAULT SYSDATETIME(),
    CONSTRAINT fk_FC_교육진도_구매 FOREIGN KEY (교육구매id) REFERENCES FC_교육구매(일련번호),
    CONSTRAINT uq_FC_교육진도_구매_강 UNIQUE (교육구매id, 교육강id)
);
