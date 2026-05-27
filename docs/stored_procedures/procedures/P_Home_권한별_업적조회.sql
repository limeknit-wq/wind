-- =============================================
-- Author:		S.H.J
-- Create date: 2016.10.11
-- Description:	일일리포트 FP용 조회

-- 2020-06-18, 임준용, 신메가형식으로 변경

-- exec P_Home_권한별_업적조회 'admin'
-- =============================================
CREATE PROCEDURE [dbo].[P_Home_권한별_업적조회]
    @사원코드	AS VARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @DATE_S         AS VARCHAR(8)
        ,@DATE_E        AS VARCHAR(8)
        ,@조직권한명    AS VARCHAR(20)
        ,@조직권한코드  AS VARCHAR(20)
        -- ,@사업단        AS VARCHAR(10)
        -- ,@본부          AS VARCHAR(10)
        -- ,@지사          AS VARCHAR(10)
        -- ,@지점          AS VARCHAR(10)
        -- ,@센터          AS VARCHAR(10)
        -- ,@팀            AS VARCHAR(10)
        ,@점포코드      AS VARCHAR(10)

    SELECT  @조직권한명 = 조직권한명
            ,@조직권한코드 = 조직권한코드
            /*
            ,@사업단 = ISNULL(사업단,'')
            ,@본부 = ISNULL(본부,'')
            ,@지점 = ISNULL(지점,'')
            ,@센터 = ISNULL(센터,'')
            ,@팀   = ISNULL(팀,'')
            */
            ,@점포코드 = (CASE @조직권한코드
                            WHEN '00' THEN '0000000000' --'회사'
                            WHEN '01' THEN 사업단 -- 사업단
                            WHEN '02' THEN 본부 --'본부'
                            WHEN '04' THEN 지점 --'지점
                            WHEN '05' THEN 센터 --'센터
                            WHEN '06' THEN 팀 --'팀'  
                            WHEN '99' THEN 직상점포코드 --'FC'  
                            ELSE ''
                         END)
     FROM   사원마스터V (NOLOCK)
    WHERE  사원코드 = @사원코드


    /************************************************************************************************************************************************************************************
        0.집계성 테이블
    *************************************************************************************************************************************************************************************/
    CREATE TABLE #TAMP_신계약실적 (  
        생보_건수       INT DEFAULT 0
        ,생보_금액      NUMERIC(18, 0) DEFAULT 0
        ,손보_건수      INT DEFAULT 0
        ,손보_금액      NUMERIC(18, 0) DEFAULT 0
        ,일반화재_건수  INT DEFAULT 0
        ,일반화재_금액  NUMERIC(18, 0) DEFAULT 0
        ,자동차_건수    INT DEFAULT 0
        ,자동차_금액    NUMERIC(18, 0) DEFAULT 0
        ,매칭           VARCHAR(1)
    )

	--CREATE TABLE #TAMP_자동차 (  
	--	 자동차_건수 INT DEFAULT 0
	--	,자동차_금액 NUMERIC(18, 0)	DEFAULT 0
	--	,매칭		 VARCHAR(1)
	--)
	
	--CREATE TABLE #TAMP_일반화재(  
	--	 일반화재_건수 INT DEFAULT 0
	--	,일반화재_금액 NUMERIC(18, 0) DEFAULT 0
	--	,매칭			VARCHAR(1)
	--)  

    -- 02.신계약 건수, 금액 =============================================================================================================================================================
    SET @DATE_S = CONVERT(VARCHAR(6),GETDATE(),112);

    -- 생보,손보 건수, 금액
    --/// FP 설계사인경우
    IF @조직권한코드 = '99' 
    BEGIN
        -- 신계약 실적 집계
        INSERT INTO #TAMP_신계약실적 (
            생보_건수,생보_금액,손보_건수,손보_금액,일반화재_건수,일반화재_금액,자동차_건수,자동차_금액,매칭			
        )


        SELECT  SUM(CASE WHEN LEFT(A.보험사코드,4) = 'ISR1' AND A.계약구분 NOT IN ('자동차','일반') THEN 1 ELSE 0 END) AS 생보건수  
                ,SUM(CASE WHEN LEFT(A.보험사코드,4) = 'ISR1' AND A.계약구분 NOT IN ('자동차','일반') THEN ISNULL(A.월납P ,0) ELSE 0 END) AS 생보_금액
                ,SUM(CASE WHEN LEFT(A.보험사코드,4) = 'ISR2' AND A.계약구분 NOT IN ('자동차','일반') THEN 1 ELSE 0 END) AS 손보건수
                ,SUM(CASE WHEN LEFT(A.보험사코드,4) = 'ISR2' AND A.계약구분 NOT IN ('자동차','일반') THEN ISNULL(A.월납P ,0) ELSE 0 END) AS 손보_금액
                ,SUM(CASE WHEN A.계약구분 = '일반' THEN 1 ELSE 0 END) AS 일반화재_건수
                ,SUM(CASE WHEN A.계약구분 = '일반' THEN A.월납P ELSE 0 END) AS 일반화재_금액
                ,0--,SUM(CASE WHEN X.계약구분 = '자동차' THEN 1 ELSE 0 END) AS 자동차_건수
                ,0--,SUM(CASE WHEN X.계약구분 = '자동차' THEN X.최종보험료 ELSE 0 END)AS 자동차_금액
                ,'A' AS 매칭
        FROM    계약마스터_통계V AS A WITH (NOLOCK)
        INNER JOIN 
                사원마스터v AS B (NOLOCK)
        ON      A.수금사원코드 = B.사원코드
        WHERE	LEFT(A.계약일자,6) = @DATE_S 
        AND		B.사원코드 = @사원코드
        AND		A.계약상태 = 'C01'

        --자동차
        UPDATE  A
        SET     A.자동차_건수 = X.자동차_건수
                ,A.자동차_금액 = X.자동차_금액
        FROM    #TAMP_신계약실적 AS A
        INNER JOIN (
            SELECT  COUNT(*) AS 자동차_건수, SUM(A.최종보험료) AS 자동차_금액 , 'A' AS 매칭
            FROM    자동차_계약마스터 AS A WITH (NOLOCK)
            WHERE   LEFT(A.계약일자,6) = @DATE_S 
            AND     A.수금사원코드 = @사원코드
        ) AS X 
        ON  A.매칭 = X.매칭
   END
   ELSE
   BEGIN 
        IF @조직권한코드 = '00' 
        BEGIN
            INSERT INTO #TAMP_신계약실적 (
                생보_건수,생보_금액,손보_건수,손보_금액,일반화재_건수,일반화재_금액,자동차_건수,자동차_금액,매칭			
            )
            SELECT  SUM(CASE WHEN LEFT(A.보험사코드,4) = 'ISR1' AND A.계약구분 NOT IN ('자동차','일반') THEN 1 ELSE 0 END) AS 생보건수  
                    ,SUM(CASE WHEN LEFT(A.보험사코드,4) = 'ISR1' AND A.계약구분 NOT IN ('자동차','일반') THEN ISNULL(A.월납P ,0) ELSE 0 END) AS 생보_금액
                    ,SUM(CASE WHEN LEFT(A.보험사코드,4) = 'ISR2' AND A.계약구분 NOT IN ('자동차','일반') THEN 1 ELSE 0 END) AS 손보건수
                    ,SUM(CASE WHEN LEFT(A.보험사코드,4) = 'ISR2' AND A.계약구분 NOT IN ('자동차','일반') THEN ISNULL(A.월납P ,0) ELSE 0 END) AS 손보_금액
                    ,SUM(CASE WHEN A.계약구분 = '일반' THEN 1 ELSE 0 END) AS 일반화재_건수
                    ,SUM(CASE WHEN A.계약구분 = '일반' THEN A.월납P ELSE 0 END) AS 일반화재_금액
                    ,(SELECT COUNT(증권번호) FROM 자동차_계약마스터 WITH (NOLOCK) WHERE LEFT(계약일자,6) = @DATE_S) AS 자동차_건수
                    ,(SELECT SUM(최종보험료) FROM 자동차_계약마스터 WITH (NOLOCK) WHERE LEFT(계약일자,6) = @DATE_S) AS 자동차_금액
                    ,'A' AS 매칭
            FROM    계약마스터_통계V AS A WITH (NOLOCK)
            WHERE   LEFT(A.계약일자,6) = @DATE_S 
            AND		A.계약상태 = 'C01'
        END -- END OF IF @조직권한 :회사
        ELSE
        BEGIN 
            -- 신계약 실적 집계
            INSERT INTO #TAMP_신계약실적 (
                생보_건수,생보_금액,손보_건수,손보_금액,일반화재_건수,일반화재_금액,자동차_건수,자동차_금액,매칭			
            )
            SELECT  SUM(CASE WHEN LEFT(A.보험사코드,4) = 'ISR1' AND A.계약구분 NOT IN ('자동차','일반') THEN 1 ELSE 0 END) AS 생보건수  
                    ,SUM(CASE WHEN LEFT(A.보험사코드,4) = 'ISR1' AND A.계약구분 NOT IN ('자동차','일반') THEN ISNULL(A.월납P ,0) ELSE 0 END) AS 생보_금액
                    ,SUM(CASE WHEN LEFT(A.보험사코드,4) = 'ISR2' AND A.계약구분 NOT IN ('자동차','일반') THEN 1 ELSE 0 END) AS 손보건수
                    ,SUM(CASE WHEN LEFT(A.보험사코드,4) = 'ISR2' AND A.계약구분 NOT IN ('자동차','일반') THEN ISNULL(A.월납P ,0) ELSE 0 END) AS 손보_금액
                    ,SUM(CASE WHEN A.계약구분 = '일반' THEN 1 ELSE 0 END) AS 일반화재_건수
                    ,SUM(CASE WHEN A.계약구분 = '일반' THEN A.월납P ELSE 0 END) AS 일반화재_금액
                    ,0--,SUM(CASE WHEN X.계약구분 = '자동차' THEN 1 ELSE 0 END) AS 자동차_건수
                    ,0--,SUM(CASE WHEN X.계약구분 = '자동차' THEN X.최종보험료 ELSE 0 END)AS 자동차_금액
                    ,'A' AS 매칭
            FROM    계약마스터_통계V AS A WITH (NOLOCK)
            INNER JOIN 
                    사원마스터v AS B (NOLOCK)
            ON      A.수금사원코드 = B.사원코드
            INNER JOIN 
                    F_ORG_TopDown(@점포코드) AS C
            ON      B.직상점포코드 = C.점포코드
            WHERE   LEFT(A.계약일자,6) = @DATE_S 
            AND     A.계약상태 = 'C01'

            UPDATE  A
            SET     A.자동차_건수 = X.자동차_건수
                    ,A.자동차_금액 = X.자동차_금액
            FROM    #TAMP_신계약실적 AS A
            INNER JOIN (
                SELECT  COUNT(*) AS 자동차_건수, SUM(A.최종보험료) AS 자동차_금액 , 'A' AS 매칭
                FROM    자동차_계약마스터 AS A WITH (NOLOCK)
                INNER JOIN 
                        사원마스터V AS B (NOLOCK)
                ON      A.수금사원코드 = B.사원코드
                INNER JOIN 
                        F_ORG_TopDown(@점포코드) AS C 
                ON      B.직상점포코드 = C.점포코드
                WHERE   LEFT(A.계약일자,6) = @DATE_S 
            ) AS X 
            ON  A.매칭 = X.매칭 
        END
    END

    -- 02.최종 쿼리 =====================================================================================================================================================================
    SELECT  ISNULL(생보_건수,0) AS 생보_건수
            ,ISNULL(생보_금액,0) AS 생보_금액
            ,ISNULL(손보_건수,0) AS 손보_건수
            ,ISNULL(손보_금액,0) AS 손보_금액
            ,ISNULL(일반화재_건수,0) AS 일반화재_건수
            ,ISNULL(일반화재_금액,0) AS 일반화재_금액
            ,ISNULL(자동차_건수,0) AS 자동차_건수
            ,ISNULL(자동차_금액,0) AS 자동차_금액
            ,ISNULL(생보_건수,0) + ISNULL(손보_건수,0) AS 생손보_건수
            ,ISNULL(생보_금액,0) + ISNULL(손보_금액,0) AS 생손보_금액
    FROM    #TAMP_신계약실적

    --DROP TABLE #TAMP_자동차
    --DROP TABLE #TAMP_일반화재
    DROP TABLE #TAMP_신계약실적

END
