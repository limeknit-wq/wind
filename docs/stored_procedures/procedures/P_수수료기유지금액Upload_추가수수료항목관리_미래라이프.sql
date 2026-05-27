
-- =============================================
-- Author: 임준용
-- Create date: 2023-11-15
-- Description:
-- 미래라이프 전용처리

/*
create table 수수료기유지지급액업로드_추가수수료항목관리_미래라이프(
    SEQ bigint not null identity(1,1) primary key
    ,업적년월 varchar(10)
    ,본부코드 varchar(15)
    ,수수료기준항목 varchar(50)
    ,수수료매칭항목 varchar(50)
    ,사용여부 varchar(1)
    ,비고 varchar(200)
    ,등록자 varchar(15)
    ,등록일자 datetime default getdate()
    ,수정자 varchar(15)
    ,수정일자 datetime
)
*/
-- SELECT * FROM 수수료기유지지급액업로드_추가수수료항목관리_미래라이프

-- EXEC P_수수료기유지금액Upload_추가수수료항목관리_미래라이프 'NEW','202310','admin'
-- EXEC P_수수료기유지금액Upload_추가수수료항목관리_미래라이프 'CP','202310','admin'
-- EXEC P_수수료기유지금액Upload_추가수수료항목관리_미래라이프 'NEW','202310','M611652'


-- EXEC P_수수료기유지금액Upload_추가수수료항목관리_미래라이프 'S','202310','admin'
-- =============================================
CREATE PROCEDURE [dbo].[P_수수료기유지금액Upload_추가수수료항목관리_미래라이프](
    @구분       VARCHAR(10) = ''
    ,@업적년월  VARCHAR(8) = ''
    ,@등록자    VARCHAR(15) = ''

    ,@SEQ            VARCHAR(10) = ''
    ,@수수료매칭항목 VARCHAR(50) = ''
    ,@사용유무       VARCHAR(1) = ''
    ,@비고           VARCHAR(200) = ''
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @S본부코드      VARCHAR(10)
        ,@S직전업적년월 VARCHAR(10)

    SET @업적년월 = LEFT(ISNULL(@업적년월,''),6)

    SET @S본부코드 = ''
    SELECT  @S본부코드 = 사업단
    FROM    사원마스터V (NOLOCK)
    WHERE   사원코드 = @등록자

    IF @구분 = 'S'
    BEGIN
        SELECT  SEQ,업적년월,본부코드,수수료기준항목,수수료매칭항목,사용여부,비고,등록자,등록일자,수정자,수정일자
        FROM    수수료기유지지급액업로드_추가수수료항목관리_미래라이프 (NOLOCK)
        WHERE   업적년월 = @업적년월
        AND     본부코드 = @S본부코드
    END -- END OF IF

    -- 기초설정, 추가수수료항목만처리함
    IF @구분 = 'NEW' AND @업적년월 <> ''
    BEGIN
        DELETE FROM 수수료기유지지급액업로드_추가수수료항목관리_미래라이프 WHERE 업적년월 = @업적년월 AND 본부코드 = @S본부코드

        INSERT INTO 수수료기유지지급액업로드_추가수수료항목관리_미래라이프(
            업적년월,본부코드,수수료기준항목,수수료매칭항목,사용여부,등록자,등록일자
        )
        SELECT  @업적년월 AS 업적년월
                ,@S본부코드 AS 본부코드
                ,B.NAME AS 수수료기준항목
                ,'' AS 수수료매칭항목
                ,'Y' AS 사용여부
                ,@등록자 AS 등록자
                ,GETDATE() AS 등록일자
        FROM    SYS.TABLES AS A (NOLOCK)
        INNER JOIN
                SYS.COLUMNS AS B (NOLOCK)
        ON      A.OBJECT_ID = B.OBJECT_ID
        AND     A.NAME = '수수료기유지지급액업로드_미래라이프'
        WHERE   B.NAME LIKE '추가수수료%'
        AND     B.NAME NOT LIKE '추가수수료코드%'
        ORDER BY B.COLUMN_ID

        RETURN
    END -- END OF IF

    -- 직전항목복사
    IF @구분 = 'CP' AND @업적년월 <> ''
    BEGIN
        SELECT  @S직전업적년월 = ISNULL(MAX(업적년월),'')
        FROM    수수료기유지지급액업로드_추가수수료항목관리_미래라이프 (NOLOCK)
        WHERE   업적년월 <> @업적년월
        AND     본부코드 = @S본부코드

        DELETE FROM 수수료기유지지급액업로드_추가수수료항목관리_미래라이프 WHERE 업적년월 = @업적년월 AND 본부코드 = @S본부코드

        -- 기자료 가져와서 세팅
        IF @S직전업적년월 <> ''
        BEGIN
            INSERT INTO 수수료기유지지급액업로드_추가수수료항목관리_미래라이프(
                업적년월,본부코드,수수료기준항목,수수료매칭항목,사용여부,비고,등록자,등록일자
            )
            SELECT  @업적년월 AS 업적년월
                    ,@S본부코드 AS 본부코드
                    ,수수료기준항목
                    ,수수료매칭항목
                    ,사용여부
                    ,비고
                    ,@등록자 AS 등록자
                    ,GETDATE() AS 등록일자
            FROM    수수료기유지지급액업로드_추가수수료항목관리_미래라이프 (NOLOCK)
            WHERE   업적년월 = @S직전업적년월
            AND     본부코드 = @S본부코드
        END -- END OF IF

        -- 추가된 칼럼이 있는 경우는 추가
        INSERT INTO 수수료기유지지급액업로드_추가수수료항목관리_미래라이프(
            업적년월,본부코드,수수료기준항목,수수료매칭항목,사용여부,등록자,등록일자
        )
        SELECT  @업적년월 AS 업적년월
                ,@S본부코드 AS 본부코드
                ,B.NAME AS 수수료기준항목
                ,'' AS 수수료매칭항목
                ,'Y' AS 사용여부
                ,@등록자 AS 등록자
                ,GETDATE() AS 등록일자
        FROM    SYS.TABLES AS A (NOLOCK)
        INNER JOIN
                SYS.COLUMNS AS B (NOLOCK)
        ON      A.OBJECT_ID = B.OBJECT_ID
        AND     A.NAME = '수수료기유지지급액업로드_미래라이프'
        LEFT OUTER JOIN
                수수료기유지지급액업로드_추가수수료항목관리_미래라이프 AS C (NOLOCK)
        ON      C.수수료기준항목 = B.NAME
        AND     C.업적년월 = @업적년월
        AND     C.본부코드 = @S본부코드
        WHERE   B.NAME LIKE '추가수수료%'
        AND     B.NAME NOT LIKE '추가수수료코드%'
        AND     C.수수료기준항목 IS NULL
        ORDER BY B.COLUMN_ID

        RETURN
    END -- END OF IF

    -- 매칭항목정의
    IF @구분 = 'U' AND @SEQ <> ''
    BEGIN
        UPDATE  A
        SET     A.수수료매칭항목 = @수수료매칭항목
                ,A.비고 = @비고
                ,A.수정자 = @등록자
                ,A.수정일자 = GETDATE()
        FROM    수수료기유지지급액업로드_추가수수료항목관리_미래라이프 AS A
        WHERE   업적년월 = @업적년월
        AND     본부코드 = @S본부코드
        AND     SEQ = @SEQ

        RETURN
    END -- END OF IF
END
