-- FC 청구 검토 첨부 파일 — S3 보관. 분석 후에도 모달에서 다운로드 가능.
-- 구분: medical (진료내역서) / policy (가입 약관/보장)
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name='FC_청구검토_첨부' AND xtype='U')
CREATE TABLE FC_청구검토_첨부 (
    일련번호           BIGINT IDENTITY(1,1) PRIMARY KEY,
    청구검토일련번호   BIGINT         NOT NULL,
    구분               NVARCHAR(20)   NOT NULL,        -- medical / policy
    파일명             NVARCHAR(500)  NOT NULL,
    저장파일명         NVARCHAR(500)  NOT NULL,
    파일경로           NVARCHAR(1000) NOT NULL,
    파일크기           BIGINT         NOT NULL,
    MIME               NVARCHAR(100)  NULL,
    순서               INT            NOT NULL DEFAULT 0,
    등록일시           DATETIME2      NOT NULL DEFAULT SYSDATETIME()
);

IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name='idx_FC_청구검토_첨부_검토일련번호')
CREATE INDEX idx_FC_청구검토_첨부_검토일련번호
    ON FC_청구검토_첨부 (청구검토일련번호, 구분, 순서);
