
-- ==================================================
-- Author:      임준용
-- Create date: 2018-06-19
-- Description: 내근사원 급여관리 내역 조회

-- SELECT * FROM 사원_내근_급여관리

-- EXEC P_사원_내근_급여관리_조회 '41248'
-- ==================================================
CREATE PROCEDURE [dbo].[P_사원_내근_급여관리_조회]
    @사원코드         VARCHAR(10) = ''
AS
BEGIN
    SET NOCOUNT ON;

    SELECT  B.본부명
            ,ISNULL(B.지점명,'') AS 지점명
			,ISNULL(B.팀명,'') AS 팀명
            ,A.사원코드
			,B.사원명
            ,B.직책코드 AS 직책코드
			,B.직책		AS 직책명
			,B.재직구분
            ,A.입사일자,A.근속년수,A.근로계약시작일자
            ,A.근로계약종료일자,A.급여,A.갱신일자,A.비고
			,A.급여일련번호
    FROM    사원_내근_급여관리 AS A (NOLOCK)
    INNER JOIN
            사원마스터V AS B (NOLOCK)
    ON      A.사원코드 = B.사원코드
    WHERE   A.사원코드 = @사원코드
	ORDER BY 근로계약종료일자 DESC
END
