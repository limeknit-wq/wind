

-- =============================================
-- Author:	임준용
-- Create date: 2020-11-24
-- Description: 수입수수료 작업현황 확인

-- EXEC P_Pay_증권번호별수수료집계_작업현황_조회 '202010',''
-- EXEC P_Pay_증권번호별수수료집계_작업현황_조회 '202010','ISR103'
-- =============================================
CREATE PROCEDURE [dbo].[P_Pay_증권번호별수수료집계_작업현황_조회](
    @업적년월    VARCHAR(10) = ''
    ,@보험사코드 VARCHAR(10) = ''
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @S보험사코드      VARCHAR(10)
        ,@S보험사명       VARCHAR(50)
        ,@S보험사구분     VARCHAR(10)
        ,@S수수료보험사명 VARCHAR(50)
        ,@S쿼리           VARCHAR(MAX)

    CREATE TABLE #TMP_집계현황(
        보험사코드         VARCHAR(10)
        ,보험사명          VARCHAR(50)
        ,보험사구분        VARCHAR(10)
        ,수수료보험사명    VARCHAR(50)
        ,정산최종일시      DATETIME
        ,수입집계최종일시  DATETIME
    )

    DECLARE
        C보험사 CURSOR FOR
            SELECT  CD_CODE AS 보험사코드
                    ,NM_CODE AS 보험사명
                    ,(CASE STR_RELATION2
                        WHEN 'L' THEN '생보'
                        WHEN 'N' THEN '손보'
                        ELSE ''
                    END) AS 보험사구분
                    ,STR_RELATION5 AS 수수료보험사명
            FROM    SY_HRCODE (NOLOCK)
            WHERE   CL_CODE = 'IS01'
            AND     YN_USE = 'T'
            AND     CD_CODE <> '*'
            AND     CD_CODE LIKE @보험사코드+'%'
            ORDER BY 보험사구분,보험사명

    -- 보험사별 수입 건별 생성일시 정보 INSERT
    OPEN C보험사
    FETCH NEXT FROM C보험사 INTO @S보험사코드,@S보험사명,@S보험사구분,@S수수료보험사명
    WHILE @@FETCH_STATUS = 0
    BEGIN
        SET @S쿼리 = ''
        SET @S쿼리 = @S쿼리+CHAR(13)+' INSERT INTO #TMP_집계현황('
        SET @S쿼리 = @S쿼리+CHAR(13)+'      보험사코드,보험사명,보험사구분,수수료보험사명,정산최종일시'
        SET @S쿼리 = @S쿼리+CHAR(13)+' ) SELECT '''+@S보험사코드+''','''+@S보험사명+''','''+@S보험사구분+''','''+@S수수료보험사명+''''
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,( SELECT MAX(시스템일자)'
        SET @S쿼리 = @S쿼리+CHAR(13)+'             FROM ( '
        SET @S쿼리 = @S쿼리+CHAR(13)+'                 SELECT   시스템일자'
        SET @S쿼리 = @S쿼리+CHAR(13)+'                 FROM     PAY_'+@S보험사명+'(NOLOCK)'
        SET @S쿼리 = @S쿼리+CHAR(13)+'                 WHERE    업적년월 = '''+@업적년월+''''
        SET @S쿼리 = @S쿼리+CHAR(13)+'                 GROUP BY 시스템일자'
        SET @S쿼리 = @S쿼리+CHAR(13)+'             ) AS S1'
        SET @S쿼리 = @S쿼리+CHAR(13)+'           ) AS 정산최종일시'

        BEGIN TRY
            -- PRINT(@S쿼리)
            EXEC(@S쿼리)
        END TRY
        BEGIN CATCH
            -- 테이블 없는 보험사는 무시
        END CATCH

        FETCH NEXT FROM C보험사 INTO @S보험사코드,@S보험사명,@S보험사구분,@S수수료보험사명
    END -- END OF WHILE
    CLOSE C보험사
    DEALLOCATE C보험사

    -- 증번별 수수료 집계 최종일시 설정
    UPDATE  A
    SET     A.수입집계최종일시 = (
                                    SELECT  MAX(S1.시스템일자)
                                    FROM (
                                        SELECT  SS1.시스템일자
                                        FROM    Pay_증권번호별수수료 (NOLOCK) AS SS1
                                        WHERE   업적년월 = @업적년월
                                        AND     SS1.제휴사 = A.보험사코드
                                        GROUP BY SS1.시스템일자
                                    ) AS S1
                                 )
    FROM    #TMP_집계현황 AS A

    SELECT  @업적년월 AS 업적년월
            ,보험사코드,보험사명,보험사구분,수수료보험사명
            ,CONVERT(VARCHAR(30),정산최종일시,20) AS 정산최종일시
            ,CONVERT(VARCHAR(30),수입집계최종일시,20) AS 수입집계최종일시
    FROM    #TMP_집계현황

    DROP TABLE #TMP_집계현황
END
