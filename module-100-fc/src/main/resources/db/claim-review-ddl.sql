-- FC 청구 검토 (AI 보험금 청구 가능성 분석)
-- 진료내역서 + 가입 약관을 Gemini multimodal 에 보내 약관/판례/의학적 관점으로 분석.
-- 파일 자체는 휘발성(분석 후 미보관). 분석 결과 JSON 만 영구 저장.
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name='FC_청구검토' AND xtype='U')
CREATE TABLE FC_청구검토 (
    일련번호           BIGINT IDENTITY(1,1) PRIMARY KEY,
    담당자코드         NVARCHAR(10)   NOT NULL,
    청구상황           NVARCHAR(MAX)  NOT NULL,
    분석결과JSON       NVARCHAR(MAX)  NULL,        -- 응답 JSON 전체 (verdict/probability/summary/grounds/recommendations)
    판정               NVARCHAR(20)   NULL,        -- likely / risky / unlikely (정렬·필터용)
    확률               INT            NULL,        -- 0-100 (정렬용)
    요약               NVARCHAR(500)  NULL,
    첨부파일수_진료    INT            NOT NULL DEFAULT 0,
    첨부파일수_약관    INT            NOT NULL DEFAULT 0,
    모델사용           NVARCHAR(50)   NULL,        -- gemini-2.5-flash 등
    오류메시지         NVARCHAR(1000) NULL,        -- 실패 시 사유 기록
    등록일시           DATETIME2      NOT NULL DEFAULT SYSDATETIME(),
    수정일시           DATETIME2      NOT NULL DEFAULT SYSDATETIME(),
    삭제여부           CHAR(1)        NOT NULL DEFAULT 'F'
);

IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name='idx_FC_청구검토_담당자_등록일시')
CREATE INDEX idx_FC_청구검토_담당자_등록일시
    ON FC_청구검토 (담당자코드, 삭제여부, 등록일시 DESC);
