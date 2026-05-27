-- =============================================
-- Author: 임준용
-- Create date: 2019.06.04
-- Description:	일일리포트 FP용 조회

-- exec P_M_Home_업적조회 'admin'
-- =============================================
CREATE PROCEDURE [dbo].[P_M_Home_업적조회]
    @사원코드 AS VARCHAR(10)
 
AS
BEGIN
    SET NOCOUNT ON;
    --SET ANSI_WARNINGS OFF; -- '경고: 집계 또는 다른 SET 작업에 의해 Null 값이 제거되었습니다.' 처리

    DECLARE
        @DATE_S        as nvarchar(8)
        ,@DATE_E       as nvarchar(8)
        ,@조직권한명   as varchar(20)
        ,@조직권한레벨 as varchar(20)
        ,@본부         as varchar(10)
        ,@지사         as varchar(10)
        ,@지점         as varchar(10)
        ,@팀           as varchar(10)
        ,@점포코드     as varchar(10)


    select  @조직권한명 = 조직권한명
            ,@조직권한레벨 = 조직권한레벨
            ,@본부 = isnull(본부,'')
            ,@지사 = isnull(지사,'')
            ,@지점 = isnull(지점,'')
            ,@팀   = isnull(팀,'')
            ,@점포코드 = case 조직권한명
                            when '회사' then '0000000001'
                            when '본부' then 본부
                            when '지사' then 지사
                            when '지점' then 지점
                            when '팀'   then 팀
                            when 'FC'   then 본부
                            else ''
                         end
     from   사원마스터v (nolock)
     where  사원코드 = @사원코드 

    /************************************************************************************************************************************************************************************
        0.집계성 테이블
    *************************************************************************************************************************************************************************************/
    create table #tamp_신계약실적(
        생보_건수       int default 0
        ,생보_금액      numeric(18, 0) default 0
        ,손보_건수      int default 0
        ,손보_금액      numeric(18, 0) default 0
        ,일반화재_건수  int default 0
        ,일반화재_금액  numeric(18, 0) default 0
        ,자동차_건수    int default 0
        ,자동차_금액    numeric(18, 0) default 0
        ,매칭           varchar(1)
    )

    create table #tamp_자동차(
        자동차_건수  int default 0
        ,자동차_금액 numeric(18, 0) default 0
        ,매칭        varchar(1)
    )

    create table #tamp_일반화재(
        일반화재_건수  int default 0
        ,일반화재_금액 numeric(18, 0) default 0
        ,매칭          varchar(1)
    )
 
    -- 02.신계약 건수, 금액 =============================================================================================================================================================
    SET	@DATE_S = CONVERT(VARCHAR(6), GETDATE(), 112)+'01'				-- 당월 1일
    SET	@DATE_E = CONVERT(VARCHAR(8), GETDATE(), 112)					-- 당일

    -- 생보,손보 건수, 금액

    --/// FC 설계사인경우
    if @조직권한명 = 'FC'
    begin
        -- 신계약 실적 집계
        INSERT INTO #TAMP_신계약실적
        SELECT  ISNULL(COUNT(DISTINCT(CASE WHEN LEFT(A.보험사코드,4) = 'ISR1' THEN A.증권번호 ELSE NULL          END)), 0) AS 생보건수  
                ,SUM(CASE WHEN LEFT(A.보험사코드,4) = 'ISR1' THEN ISNULL(A.원보험료,0) ELSE 0 END) AS 생보_금액
                ,ISNULL(COUNT(DISTINCT(CASE WHEN LEFT(A.보험사코드,4) = 'ISR2' THEN A.증권번호 ELSE NULL END)), 0) AS 손보건수
                ,SUM(CASE WHEN LEFT(A.보험사코드,4) = 'ISR2' THEN ISNULL(A.원보험료,0) ELSE 0 END) AS 손보_금액
                ,0 AS 일반화재_건수
                ,0 AS 일반화재_금액
                ,0 AS 자동차_건수
                ,0 AS 자동차_금액
                ,'A' AS 매칭
        FROM    신계약마스터_시점별조직V a WITH(NOLOCK)
                INNER JOIN 사원마스터v b
        ON      A.모집인사원코드 = B.사원코드
        WHERE   A.계약일자 BETWEEN  @DATE_S AND @DATE_E
        --and     A.납입방법 = '월납'
        AND		B.사원코드 = @사원코드
        AND    ISNULL(A.보종코드,'') <> '자차'
        -- and    A.접수상태 = '접수'

        -- 자동차 건수, 금액
        INSERT INTO #TAMP_자동차
        SELECT  COUNT(*) AS 자동차_건수, SUM(A.원보험료) AS 자동차_금액 , 'A' AS 매칭
        FROM    계약마스터_보유계약V A WITH(NOLOCK)
        INNER JOIN 사원마스터v B
        ON      A.모집_사원코드 = B.사원코드
        WHERE   A.계약일자 BETWEEN   @DATE_S AND @DATE_E
        AND     B.사원코드 = @사원코드
        AND     A.보종코드 = '자차'

        -- 자동차 건수 셋팅
        UPDATE	A
        SET     A.자동차_건수	= B.자동차_건수
                ,A.자동차_금액	= B.자동차_금액 
        FROM    #TAMP_신계약실적	A
        INNER JOIN
                #TAMP_자동차 B
        ON      A.매칭 = B.매칭
   end
   else  --// 설계사 외....
   begin
        if @조직권한명 = '회사'
        begin
            -- 신계약 실적 집계
            INSERT INTO #TAMP_신계약실적
            SELECT  ISNULL(COUNT(DISTINCT(CASE WHEN LEFT(A.보험사코드,4) = 'ISR1' THEN A.증권번호 ELSE NULL END)), 0) AS 생보건수  
                    ,SUM(CASE WHEN LEFT(A.보험사코드,4) = 'ISR1' THEN ISNULL(A.월납P,0) ELSE 0 END) AS 생보_금액
                    ,ISNULL(COUNT(DISTINCT(CASE WHEN LEFT(A.보험사코드,4) = 'ISR2' THEN A.증권번호 ELSE NULL END)), 0) AS 손보건수
                    ,SUM(CASE WHEN LEFT(A.보험사코드,4) = 'ISR2' THEN ISNULL(A.월납P,0) ELSE 0 END) AS 손보_금액
                    ,0 AS 일반화재_건수
                    ,0 AS 일반화재_금액
                    ,0 AS 자동차_건수
                    ,0 AS 자동차_금액
                    ,'A' AS 매칭
            FROM    신계약마스터_시점별조직V A WITH(NOLOCK)
            --INNER JOIN 사원마스터v B ON A.모집인사원코드 = B.사원코드
            --inner join F_ORG_TopDown_현시점(@점포코드) C on B.직상점포코드 = C.점포코드
            WHERE	A.계약일자 BETWEEN  @DATE_S AND @DATE_E
            -- and     A.납입방법 = '월납'
            and    A.접수상태 = '접수'
            and  ISNULL(A.계약상태,'') in ('','C01')
            AND    ISNULL(A.보종코드,'') <> '자차'
            
            -- 자동차 건수, 금액
            INSERT INTO #TAMP_자동차
            select count(*) as 자동차_건수, sum(원보험료) as 자동차_금액, 'A' as 매칭
            from 계약마스터_보유계약V WITH(NOLOCK)
            where 계약일자  BETWEEN  @DATE_S AND @DATE_E
            AND   보종코드 = '자차'

            /*
            SELECT	COUNT(*) AS 자동차_건수, SUM(A.보험료) AS 자동차_금액 , 'A' AS 매칭
                
            FROM	계약_자동차신계약업로드		A
                    --INNER JOIN 사원마스터v				B ON A.모집사원코드 = B.사원코드
                    --inner join F_ORG_TopDown_현시점(@점포코드) C on B.직상점포코드 = C.점포코드
            WHERE	A.영수일자 BETWEEN  @DATE_S AND @DATE_E
            --AND		B.사원코드 = @사원코드
            */
            -- 자동차 건수 셋팅
            UPDATE  A
            SET     A.자동차_건수	= B.자동차_건수
                    ,A.자동차_금액	= B.자동차_금액 
            FROM    #TAMP_신계약실적	A
            INNER JOIN
                    #TAMP_자동차 B
            ON      A.매칭 = B.매칭
        end
        else
        begin
            -- 신계약 실적 집계
            INSERT INTO #TAMP_신계약실적
            SELECT  ISNULL(COUNT(DISTINCT(CASE WHEN LEFT(A.보험사코드,4) = 'ISR1' THEN A.증권번호 ELSE NULL END)), 0) AS 생보건수  
                    ,SUM(CASE WHEN LEFT(A.보험사코드,4) = 'ISR1' THEN ISNULL(A.월납P,0) ELSE 0 END) AS 생보_금액
                    ,ISNULL(COUNT(DISTINCT(CASE WHEN LEFT(A.보험사코드,4) = 'ISR2' THEN A.증권번호 ELSE NULL END)), 0) AS 손보건수
                    ,SUM(CASE WHEN LEFT(A.보험사코드,4) = 'ISR2' THEN ISNULL(A.월납P,0) ELSE 0 END) AS 손보_금액
                    ,0 AS 일반화재_건수
                    ,0 AS 일반화재_금액
                    ,0 AS 자동차_건수
                    ,0 AS 자동차_금액
                    ,'A' AS 매칭
            FROM    신계약마스터_시점별조직V A(nolock)   --계약_장기신계약업로드 A WITH(NOLOCK)
            INNER JOIN 사원마스터v B ON A.모집인사원코드 = B.사원코드
            inner join F_ORG_TopDown_현시점(@점포코드) C on B.직상점포코드 = C.점포코드
            WHERE   A.계약일자 BETWEEN  @DATE_S AND @DATE_E
            and     A.납입방법 = '월납'
            --and    A.접수상태 = '접수'
            AND    ISNULL(A.보종코드,'') <> '자차'

            -- 자동차 건수, 금액
            INSERT INTO #TAMP_자동차
            SELECT	COUNT(*) AS 자동차_건수, SUM(A.원보험료) AS 자동차_금액 , 'A' AS 매칭
            FROM	계약마스터_보유계약V A(nolock) 
            INNER JOIN 사원마스터v				B ON A.모집_사원코드 = B.사원코드
            inner join F_ORG_TopDown(@점포코드) C on B.직상점포코드 = C.점포코드
            WHERE	A.계약일자 BETWEEN  @DATE_S AND @DATE_E
            --AND		B.사원코드 = @사원코드
            AND     A.보종코드 = '자차'

            -- 자동차 건수 셋팅
            UPDATE	A
            SET     A.자동차_건수	= B.자동차_건수
                    ,A.자동차_금액	= B.자동차_금액 
            FROM	#TAMP_신계약실적	A
            INNER JOIN
                    #TAMP_자동차 B
            ON      A.매칭 = B.매칭
        end -- End of if-else
   end -- End of if-else
    -- 02.최종 쿼리 =====================================================================================================================================================================

    SELECT	ISNULL(생보_건수,0)			AS 생보_건수
            , ISNULL(생보_금액,0)		AS 생보_금액
            , ISNULL(손보_건수,0)		AS 손보_건수
            , ISNULL(손보_금액,0)		AS 손보_금액
            , ISNULL(일반화재_건수,0)	AS 일반화재_건수
            , ISNULL(일반화재_금액,0)	AS 일반화재_금액
            , ISNULL(자동차_건수,0)		AS 자동차_건수
            , ISNULL(자동차_금액,0)		AS 자동차_금액

            , ISNULL(생보_건수,0) + ISNULL(손보_건수,0) as 생손보_건수
            , ISNULL(생보_금액,0) +  ISNULL(손보_금액,0) as 생손보_금액
    FROM    #TAMP_신계약실적
 END
