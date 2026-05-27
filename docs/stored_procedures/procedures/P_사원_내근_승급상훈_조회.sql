
-- ==================================================
-- Author:      임준용
-- Create date: 2018-06-19
-- Description: 내근사원 승급 및 상훈 내역 조회

-- SELECT * FROM 사원_내근_승급상훈
-- ==================================================
CREATE PROCEDURE [dbo].[P_사원_내근_승급상훈_조회]
    @사원코드     VARCHAR(10) = ''
AS
BEGIN
    SET NOCOUNT ON;

    SELECT  B.본부명
            ,ISNULL(B.지사명,'') AS 지사명
            ,ISNULL(B.지점명,'') AS 지점명
            ,A.사원코드,B.사원명,B.입사일자
            ,B.직책 AS 직책명
			,B.재직구분
            ,A.인사발령일자,A.내용,A.발령전,A.발령후,A.비고
    FROM    사원_내근_승급상훈 AS A (NOLOCK)
    INNER JOIN
            사원마스터V AS B (NOLOCK)
    ON      A.사원코드 = B.사원코드
    WHERE   A.사원코드 = @사원코드
END
