

-- =============================================
-- Author: 임준용
-- Create date: 2021-05-12
-- Description: 

-- EXEC P_전자서명_동의내역_예외사원_조회 '0000000000','20000101','99991231',''
-- =============================================
CREATE PROCEDURE [dbo].[P_전자서명_동의내역_예외사원_조회]
(
    @점포코드  VARCHAR(15) = ''
    ,@시작일자 VARCHAR(10) = ''
    ,@종료일자 VARCHAR(10) = ''
    ,@사원코드 VARCHAR(15) = ''
)
AS
BEGIN
    SET NOCOUNT ON;

    SET @사원코드 = ISNULL(@사원코드,'')

    SELECT  A.사원코드,A.사원명
            ,A.사업단,A.본부,A.지점,A.센터,A.팀
            ,A.사업단명,A.본부명,A.지점명,A.센터명,A.팀명
    INTO    #TMP_대상사원
    FROM    사원마스터V AS A (NOLOCK)
    INNER JOIN
            dbo.F_ORG_TopDown(@점포코드) AS B
    ON      A.직상점포코드 = B.점포코드
    WHERE   사원코드 LIKE @사원코드+'%'

    SELECT  B.사업단,B.본부,B.지점,B.센터,B.팀
            ,B.사업단명,B.본부명,B.지점명,B.센터명,B.팀명
            ,A.사원코드,B.사원명
            ,A.사업단코드 AS 등록기준사업단코드
            ,C.점포명 AS 등록기준사업단명
            ,A.비고
            ,CONVERT(VARCHAR(8),A.등록일자,112) AS 등록일자
    FROM    전자서명_본인인증예외대상 AS A (NOLOCK)
    INNER JOIN
            #TMP_대상사원 AS B
    ON      A.사원코드 = B.사원코드
    LEFT OUTER JOIN
            점포마스터 AS C (NOLOCK)
    ON      A.사업단코드 = C.점포코드
    WHERE   CONVERT(VARCHAR(8),A.등록일자,112) BETWEEN @시작일자 AND @종료일자
END
