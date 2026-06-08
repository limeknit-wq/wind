-- AI 보험 분석 보고서 보관소. 고객 상세 페이지에서 본인 보고서 목록 조회.
-- 매칭: customerId(FC_고객 FK, nullable) OR (고객명 + 휴대전화 숫자만) 보조 매칭.
-- 격리: 담당자코드 = JWT noEmp.

CREATE TABLE FC_보고서이력 (
    일련번호       BIGINT IDENTITY(1,1) PRIMARY KEY,
    담당자코드     NVARCHAR(10)  NOT NULL,
    고객일련번호   BIGINT        NULL,        -- FC_고객 FK (자동완성 선택 시), 직접입력은 NULL
    고객명         NVARCHAR(50)  NOT NULL,    -- 스냅샷 — 매칭 fallback 용
    휴대전화       NVARCHAR(20)  NOT NULL,    -- 숫자만 스냅샷 — 매칭 fallback 용
    보고서종류     NVARCHAR(20)  NOT NULL,    -- 'AI보험분석' 등 향후 확장
    S3경로         NVARCHAR(1000) NOT NULL,
    파일크기       BIGINT        NOT NULL,
    페이지수       INT           NULL,
    발급일시       DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    삭제여부       NCHAR(1)  NOT NULL DEFAULT 'F'
);

CREATE INDEX idx_FC_보고서이력_담당자_고객
    ON FC_보고서이력 (담당자코드, 고객일련번호, 발급일시 DESC)
    WHERE 삭제여부 = 'F';

-- 휴대전화 매칭 보조 인덱스 (담당자 + 휴대전화)
CREATE INDEX idx_FC_보고서이력_담당자_휴대전화
    ON FC_보고서이력 (담당자코드, 휴대전화)
    WHERE 삭제여부 = 'F';
