
-- ==================================================
-- Author:      김진영
-- Create date: 2018-10-12
-- Description: 내근사원 인사이동 조회

-- SELECT * FROM 사원_내근_인사이동
-- DELETE FROM 사원_내근_인사이동
-- INSERT INTO 사원_내근_인사이동(사원코드 ,인사발령일자 ,내용 ,발령전 ,발령후 ,비고 ,등록사원코드 ,등록일자)VALUES('150422' ,'민혜경' ,'test' ,'test' ,'test','test' ,'민혜경' ,GETDATE())
-- EXEC P_사원_내근_인사이동_조회 'TEST12'

-- ==================================================
CREATE PROCEDURE [dbo].[P_사원_내근_인사이동_조회]
    @사원코드     VARCHAR(10) = ''
AS
BEGIN
    SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    SELECT  B.본부명
            ,ISNULL(B.지점명,'') AS 지점명
			,ISNULL(B.팀명,'') AS 팀명
            ,A.사원코드
			,B.사원명
			,B.입사일자
            ,B.직책코드 AS 직책코드
			,B.직책		AS 직책명
            ,A.인사발령일자
			,A.내용
			,A.발령전
			,C.점포명 AS 발령전_지점명
			,A.발령후
			,D.점포명 AS 발령후_지점명
			,A.비고
    FROM    사원_내근_인사이동 AS A
    INNER JOIN
            사원마스터V AS B
    ON      A.사원코드 = B.사원코드
	LEFT OUTER JOIN
			점포마스터 AS C
	ON		A.발령전 = C.점포코드
	LEFT OUTER JOIN
			점포마스터 AS D
	ON		A.발령후 = D.점포코드
    WHERE   A.사원코드 = @사원코드

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END


