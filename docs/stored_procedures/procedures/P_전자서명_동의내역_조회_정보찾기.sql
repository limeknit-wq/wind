

-- =============================================
-- Author: 임준용
-- Create date: 2021-05-17
-- Description: 전자서명 데이터 조회

-- EXEC P_전자서명_동의내역_조회_정보찾기 '0000000003','M215641'
-- =============================================
CREATE PROCEDURE [dbo].[P_전자서명_동의내역_조회_정보찾기]
(
    @사업단코드 VARCHAR(15) = ''
    ,@사원코드  VARCHAR(15) = ''
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT  A.사업단코드,A.사원코드,C.사원명,A.TX_SEQ_NO,B.문서구분
    FROM    전자서명 AS A (NOLOCK)
    INNER JOIN
            전자서명_동의내역 AS B (NOLOCK)
    ON      A.사업단코드 = B.사업단코드
    AND     A.사원코드 = B.사원코드
    AND     A.TX_SEQ_NO = B.TX_SEQ_NO
    AND     B.전자서명_완료여부 = 'Y'
    LEFT OUTER JOIN
            사원마스터 AS C (NOLOCK)
    ON      A.사원코드 = C.사원코드
    WHERE   A.사업단코드 = @사업단코드
    AND     A.사원코드 = @사원코드

END
