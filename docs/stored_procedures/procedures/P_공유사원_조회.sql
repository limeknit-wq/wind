
-- ==================================================
-- Author:		임준용
-- Create date: 2018-02-21
-- Description:

-- EXEC P_공유사원_조회 '0000000001',''
-- ==================================================
CREATE PROCEDURE [dbo].[P_공유사원_조회]
    @점포코드 VARCHAR(20) = ''
    ,@사원코드 VARCHAR(20) = ''
AS
BEGIN
    SET NOCOUNT ON;
    
    -- 1. 대상사원 산출
    SELECT  A.사원코드
    INTO    #TMP_대상사원
    FROM    사원마스터V AS A (NOLOCK)
    INNER JOIN
            F_ORG_TopDown(@점포코드) AS B
    ON      A.직상점포코드 = B.점포코드

    -- 특정사원이 있는 경우
    IF @사원코드 <> ''
    BEGIN
        DELETE  A
        FROM    #TMP_대상사원 AS A
        WHERE   A.사원코드 <> @사원코드
    END -- END OF IF : @사원코드 <> ''

    -- 2. 결과
    SELECT  B.보험사명,B.증권번호
            
            -- 관리사원
            ,B.관리사원코드,B.관리_사원명,B.관리_본부명,B.관리_지사명,B.관리_지점명
            ,B.관리_팀명

            -- 공유사원
            ,A.사원코드 AS 공유사원코드
            ,D.사원명 AS 공유_사원명
            ,D.본부명 AS 공유_본부명
            ,D.지사명 AS 공유_지사명
            ,D.지점명 AS 공유_지점명
            ,D.팀명 AS 공유_팀명
            ,A.공유율
    FROM    수수료공유자 AS A (NOLOCK)
    INNER JOIN
            계약마스터2V AS B (NOLOCK)
    ON      A.증권번호 = B.증권번호
    AND     A.보험사코드 = B.보험사코드
    INNER JOIN
            #TMP_대상사원 AS C
    ON      B.관리사원코드 = C.사원코드
    INNER JOIN
            사원마스터V AS D (NOLOCK)
    ON      A.사원코드 = D.사원코드
END
