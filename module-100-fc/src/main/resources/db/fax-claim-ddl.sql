-- FC 팩스 전송 이력 + 첨부파일
-- 흐름: 프론트 multipart 업로드 → S3 저장 → PDF 병합 → 외부 팩스 API(팝빌) 발송 → 이력 INSERT.
-- 격리: 담당자코드 = JWT noEmp.

CREATE TABLE FC_팩스전송이력 (
    일련번호       BIGINT IDENTITY(1,1) PRIMARY KEY,
    담당자코드     NVARCHAR(10)  NOT NULL,
    수신처         NVARCHAR(100) NOT NULL,  -- 보험사명 (전송 시점 스냅샷)
    수신팩스번호   NVARCHAR(20)  NOT NULL,  -- 숫자만, FC_보험사번호 조회 결과 스냅샷
    발신팩스번호   NVARCHAR(20)  NULL,      -- 발송 시 사용한 발신번호 (FC_팩스_발신번호 풀에서 본인 소유 검증)
    고객명         NVARCHAR(50)  NOT NULL,  -- 자유 텍스트
    고객일련번호   BIGINT        NULL,      -- FC_고객 FK (자동완성에서 선택 시), 자유 입력은 NULL
    전송상태       NVARCHAR(10)  NOT NULL DEFAULT '대기',  -- 대기/전송중/성공/실패
    외부전송ID     NVARCHAR(100) NULL,      -- 팝빌 receiptNum
    페이지수       INT           NULL,      -- 발송 PDF 총 페이지
    실패사유       NVARCHAR(MAX) NULL,
    -- 병합된 발송용 PDF (S3) — 재발송/이력 다운로드용
    병합PDF경로    NVARCHAR(1000) NULL,
    병합PDF크기    BIGINT         NULL,
    등록일시       DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    완료일시       DATETIME2 NULL,
    삭제여부       NCHAR(1)  NOT NULL DEFAULT 'F'
);

-- 기존 베타 RDS에 컬럼만 추가하는 마이그레이션 (테이블 이미 존재 시):
-- ALTER TABLE FC_팩스전송이력 ADD 발신팩스번호 NVARCHAR(20) NULL;

CREATE INDEX idx_FC_팩스전송이력_담당자_등록일시
    ON FC_팩스전송이력 (담당자코드, 등록일시 DESC)
    WHERE 삭제여부 = 'F';

CREATE INDEX idx_FC_팩스전송이력_상태
    ON FC_팩스전송이력 (전송상태, 외부전송ID)
    WHERE 삭제여부 = 'F';


-- 사용자가 업로드한 원본 파일들 (이미지/PDF). 병합 전 원본 보관.
CREATE TABLE FC_팩스전송_첨부 (
    일련번호           BIGINT IDENTITY(1,1) PRIMARY KEY,
    팩스전송일련번호   BIGINT       NOT NULL,
    파일명             NVARCHAR(500) NOT NULL,
    저장파일명         NVARCHAR(500) NOT NULL,
    파일경로           NVARCHAR(1000) NOT NULL,  -- S3 key
    파일크기           BIGINT        NOT NULL,
    MIME              NVARCHAR(100) NULL,
    페이지순서         INT           NOT NULL DEFAULT 0,
    등록일시           DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT FK_FC_팩스전송_첨부_이력
        FOREIGN KEY (팩스전송일련번호) REFERENCES FC_팩스전송이력 (일련번호)
);

CREATE INDEX idx_FC_팩스전송_첨부_이력
    ON FC_팩스전송_첨부 (팩스전송일련번호, 페이지순서);
