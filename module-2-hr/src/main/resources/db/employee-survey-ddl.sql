-- 설계사 인성·열정 자가진단 설문 (관리자 인사조직 사원관리에서 등록/조회)
-- 엔티티: com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeSurvey
-- 원본 설문: ROOT_설계사_인성열정_설문지.html (객관식 12 + 주관식 2 + 응답자정보 + 동의)
-- 응답 내용은 응답JSON(NVARCHAR MAX)에 저장하고, 목록/검색용 핵심값만 별도 컬럼으로 추출한다.
-- 점수/모범답안은 저장하지 않음 (원본 방침).

IF OBJECT_ID(N'사원_자가설문', N'U') IS NULL
BEGIN
    CREATE TABLE 사원_자가설문 (
        일련번호     BIGINT IDENTITY(1,1) NOT NULL,
        성명         NVARCHAR(50)  NOT NULL,
        연락처       NVARCHAR(20)  NULL,
        보험경력년   INT           NULL,
        보험경력개월 INT           NULL,
        현전소속     NVARCHAR(100) NULL,
        희망지점     NVARCHAR(100) NULL,
        작성일       NVARCHAR(10)  NULL,
        사원코드     NVARCHAR(10)  NULL,
        응답JSON     NVARCHAR(MAX) NULL,
        동의여부     NCHAR(1)      NOT NULL DEFAULT 'F',
        등록일시     DATETIME2     NOT NULL DEFAULT SYSDATETIME(),
        수정일시     DATETIME2     NOT NULL DEFAULT SYSDATETIME(),
        삭제여부     NCHAR(1)      NOT NULL DEFAULT 'F',
        CONSTRAINT PK_사원_자가설문 PRIMARY KEY (일련번호),
        CONSTRAINT CK_사원_자가설문_동의여부 CHECK (동의여부 IN ('T', 'F')),
        CONSTRAINT CK_사원_자가설문_삭제여부 CHECK (삭제여부 IN ('T', 'F'))
    );

    -- 목록/검색: 미삭제 건을 작성일/성명으로 조회
    CREATE INDEX idx_사원_자가설문_작성일_성명
        ON 사원_자가설문 (작성일 DESC, 성명)
        WHERE 삭제여부 = 'F';
END
GO
