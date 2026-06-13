-- ============================================================================
-- module-100-fc 고객관리 도메인 DDL
-- 대상 DB: beta-mssql-web (mega2014)
-- 적용: SSMS 또는 sqlcmd 로 수동 실행 (ddl-auto: none)
-- ============================================================================

-- 1) FC_고객 ---------------------------------------------------------------
CREATE TABLE FC_고객 (
    일련번호                BIGINT IDENTITY(1,1) PRIMARY KEY,
    담당자코드              NVARCHAR(10)         NOT NULL,            -- FC 사원코드 (JWT noEmp), 본인 데이터 격리 키
    출처구분                NVARCHAR(10)         NOT NULL DEFAULT N'수동', -- '수동' / 'DB스토어'
    DB상품일련번호          BIGINT               NULL,                -- root-common-back의 db스토어상품.일련번호 참조 (cross-DB, FK 아님)
    캠페인명                NVARCHAR(200)        NULL,                -- DB스토어 출처일 때 자동 복사
    이름                    NVARCHAR(50)         NOT NULL,
    휴대전화                NVARCHAR(20)         NOT NULL,            -- 010-XXXX-XXXX 정규화
    생년월일                DATE                 NOT NULL,
    성별                    NVARCHAR(4)          NULL,                -- '남성' / '여성' / NULL(모름)
    직업                    NVARCHAR(50)         NULL,
    이메일                  NVARCHAR(100)        NULL,
    지역                    NVARCHAR(100)        NULL,                -- '서울', '전라북도 익산' 등
    기본주소                NVARCHAR(300)        NULL,                -- 주소검색 도로명
    상세주소                NVARCHAR(200)        NULL,
    DB유형코드              NVARCHAR(50)         NOT NULL,            -- root-common-back의 db유형.코드 (lowercase: 환급금db 등)
    진행상태                NVARCHAR(10)         NOT NULL DEFAULT N'대기', -- '대기'/'진행'/'계약'/'취소'
    상담예정일시            DATETIME2            NULL,
    태그1                   NVARCHAR(50)         NULL,
    태그2                   NVARCHAR(50)         NULL,
    태그3                   NVARCHAR(50)         NULL,
    메모                    NVARCHAR(MAX)        NULL,                -- 단일 메모, 수정 시 덮어쓰기
    오늘추천연락            NVARCHAR(10)         NULL,                -- AI 추천: '전화'/'문자'/'방문'/'-'
    오늘추천계산일자        DATE                 NULL,                -- 계산일자(오늘과 다르면 재계산)
    오늘추천근거            NVARCHAR(MAX)        NULL,                -- AI가 추천한 이유
    등록일시                DATETIME2            NOT NULL DEFAULT SYSDATETIME(),
    수정일시                DATETIME2            NOT NULL DEFAULT SYSDATETIME(),
    삭제여부                NCHAR(1)             NOT NULL DEFAULT 'F' -- 'T'=삭제, 'F'=정상
);
CREATE INDEX idx_FC_고객_담당자_등록일시 ON FC_고객 (담당자코드, 등록일시 DESC);
CREATE INDEX idx_FC_고객_담당자_진행상태 ON FC_고객 (담당자코드, 진행상태);
CREATE INDEX idx_FC_고객_담당자_DB유형   ON FC_고객 (담당자코드, DB유형코드);
CREATE INDEX idx_FC_고객_담당자_태그1    ON FC_고객 (담당자코드, 태그1);
CREATE INDEX idx_FC_고객_담당자_태그2    ON FC_고객 (담당자코드, 태그2);
CREATE INDEX idx_FC_고객_담당자_태그3    ON FC_고객 (담당자코드, 태그3);
CREATE UNIQUE INDEX uq_FC_고객_DB상품 ON FC_고객 (DB상품일련번호) WHERE DB상품일련번호 IS NOT NULL; -- 중복 구매 방지

-- 2) FC_고객_접촉이력 ------------------------------------------------------
CREATE TABLE FC_고객_접촉이력 (
    일련번호                BIGINT IDENTITY(1,1) PRIMARY KEY,
    고객일련번호            BIGINT               NOT NULL,            -- FC_고객.일련번호
    접촉유형                NVARCHAR(10)         NULL,                -- '전화'/'문자'/'방문'/'일정'/'기타'
    내용                    NVARCHAR(MAX)        NOT NULL,
    접촉일시                DATETIME2            NOT NULL,
    첨부파일명              NVARCHAR(500)        NULL,                -- 원본 파일명
    저장파일명              NVARCHAR(500)        NULL,                -- S3 업로드 UUID
    파일경로                NVARCHAR(1000)       NULL,                -- S3 key (customer-contact/{고객ID}/...)
    파일크기                BIGINT               NULL,
    작성자코드              NVARCHAR(10)         NOT NULL,
    등록일시                DATETIME2            NOT NULL DEFAULT SYSDATETIME(),
    삭제여부                NCHAR(1)             NOT NULL DEFAULT 'F'
);
CREATE INDEX idx_FC_고객_접촉이력_고객 ON FC_고객_접촉이력 (고객일련번호, 접촉일시 DESC);

-- 3) FC_고객_음성 ----------------------------------------------------------
-- 분석 흐름: lazy async (2026-06-12, G). analyze 호출 → 분석상태='P' + 백그라운드 Gemini → R/F
-- 프론트는 분석상태='P' 응답 받으면 3초 폴링 (GET /voices/{id}).
-- 분석시작일시 90초 초과 PROCESSING 은 stale 로 판정 (다음 analyze 호출 시 fallback).
CREATE TABLE FC_고객_음성 (
    일련번호                BIGINT IDENTITY(1,1) PRIMARY KEY,
    고객일련번호            BIGINT               NOT NULL,            -- FC_고객.일련번호
    파일명                  NVARCHAR(500)        NOT NULL,
    저장파일명              NVARCHAR(500)        NULL,                -- S3 업로드 UUID
    파일경로                NVARCHAR(1000)       NULL,                -- S3 key (customer-voice/{고객ID}/...)
    파일크기                BIGINT               NULL,
    재생시간초              INT                  NULL,
    AI분석결과              NVARCHAR(MAX)        NULL,                -- 추천 스크립트, NULL=미분석. READY/FAILED 상태에서 채워짐
    분석일시                DATETIME2            NULL,                -- NULL=한 번도 READY 도달 X. 첫 분석 여부 판정에 사용
    분석상태                NCHAR(1)             NOT NULL CONSTRAINT df_FC_고객_음성_분석상태 DEFAULT N'I',  -- I=Idle/P=Processing/R=Ready/F=Failed
    분석시작일시            DATETIME2            NULL,                -- PROCESSING 진입 시각. stale (90초 초과) 판정용
    분석실패사유            NVARCHAR(500)        NULL,                -- FAILED 사유. READY/IDLE/PROCESSING 시 NULL
    작성자코드              NVARCHAR(10)         NOT NULL,
    등록일시                DATETIME2            NOT NULL DEFAULT SYSDATETIME(),
    삭제여부                NCHAR(1)             NOT NULL DEFAULT 'F'
);
CREATE INDEX idx_FC_고객_음성_고객 ON FC_고객_음성 (고객일련번호, 등록일시 DESC);
