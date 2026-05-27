-- =============================================
-- Author:		S.H.J
-- Create date: 2016.10.11
-- Description:	특별위촉자 관리현황 

-- EXEC P_SpecialFPContractMgtList_특별위촉자관리현황 '0000000001','201510','201510','%','201510','201510','201508','201510'
-- =============================================
CREATE PROCEDURE [dbo].[P_SpecialFPContractMgtList_특별위촉자관리현황]
@점포코드		AS NVARCHAR(10)
,@FP입보계약일  AS NVARCHAR(6)
,@장기계약일    AS NVARCHAR(6)
,@실적기준 		AS NVARCHAR(10)		-- %:접수, S:정산, A:미정산
,@수수료업적월  AS NVARCHAR(6)
,@유지율  	 	AS NVARCHAR(6)
,@원천세업적월  AS NVARCHAR(6)
,@민원접수 		AS NVARCHAR(6)

AS
DECLARE
-- 장기월납P 기준일자
        @2P0YMD_S       AS  NVARCHAR(8)
,       @2P0YMD_E       AS  NVARCHAR(8)
,       @2P1YMD_S       AS  NVARCHAR(8)
,       @2P1YMD_E       AS  NVARCHAR(8)
,       @2P2YMD_S       AS  NVARCHAR(8)
,       @2P2YMD_E       AS  NVARCHAR(8)
,       @2P3YMD_S       AS  NVARCHAR(8)
,       @2P3YMD_E       AS  NVARCHAR(8)
-- 수수료(업적월) 기준일자
,       @3P3YM_S        AS  NVARCHAR(8)
,       @3P1YM_E        AS  NVARCHAR(8)
-- 유지율
,       @4P1YM          AS  NVARCHAR(6)
-- 원천세
,       @5P2YM          AS  NVARCHAR(6)
-- 민원접수 종료일자
,       @6P0YMD_E       AS  NVARCHAR(8)
;

/* 장기월납P */
-- 당월초 당월말 계산
SET @2P0YMD_S   =       CONVERT( VARCHAR(8), ( @장기계약일 + '01'                                             ) , 112 )     ;
SET @2P0YMD_E   =       CONVERT( VARCHAR(8), ( DATEADD( DAY, -1, DATEADD( MONTH, 1, @장기계약일 + '01'    ) ) ) , 112 )     ;
-- 전월초 전월말 계산
SET @2P1YMD_E   =       CONVERT( VARCHAR(8), ( DATEADD( DAY, -1, @2P0YMD_S                                  ) ) , 112 )     ;
SET @2P1YMD_S   =       CONVERT( VARCHAR(8), ( CONVERT( CHAR(6), @2P1YMD_E, 112 ) + '01'                      ) , 112 )     ;
-- 2전월초 2전월말 계산
SET @2P2YMD_E   =       CONVERT( VARCHAR(8), ( DATEADD( DAY, -1, @2P1YMD_S                                  ) ) , 112 )     ;
SET @2P2YMD_S   =       CONVERT( VARCHAR(8), ( CONVERT( CHAR(6), @2P2YMD_E, 112 ) + '01'                      ) , 112 )     ;
-- 3전월초 3전월말 계산
SET @2P3YMD_E   =       CONVERT( VARCHAR(8), ( DATEADD( DAY, -1, @2P2YMD_S                                  ) ) , 112 )     ;
SET @2P3YMD_S   =       CONVERT( VARCHAR(8), ( CONVERT( CHAR(6), @2P3YMD_E, 112 ) + '01'                      ) , 112 )     ;

/* 수수료(업적월) */
-- 전월초 3전월말 계산
SET @3P3YM_S    = LEFT( CONVERT( VARCHAR(8), (                   DATEADD( MONTH, -3, @수수료업적월 + '01'     ) ) , 112 ), 6 );
SET @3P1YM_E    = LEFT( CONVERT( VARCHAR(8), ( DATEADD( DAY, -1, DATEADD( MONTH,  0, @수수료업적월 + '01'   ) ) ) , 112 ), 6 );

/* 유지율 */
SET @4P1YM      = LEFT( CONVERT( VARCHAR(8), ( DATEADD( DAY, -1, DATEADD( MONTH,  0, @유지율 + '01'   ) ) ) , 112 ), 6 );

/* 원천세 */
SET @5P2YM      = LEFT( CONVERT( VARCHAR(8), ( DATEADD( DAY, -2, DATEADD( MONTH,  0, @원천세업적월 + '01'   ) ) ) , 112 ), 6 );

/* 민원접수 종료일자 */
SET @6P0YMD_E   =       CONVERT( VARCHAR(8), ( DATEADD( DAY, -1, DATEADD( MONTH, 1, @민원접수 + '01'    ) ) ) , 112 )     ;

BEGIN

	
	SET NOCOUNT ON;

	/************************************************************************************************************************************************************************************
	  0.집계성 테이블
	*************************************************************************************************************************************************************************************/
	   CREATE TABLE #TEMP_최종결과(
		 	점포코드			VARCHAR(10)
		,   본부                VARCHAR(10)
		,	본부명              VARCHAR(100)
		,	지사                VARCHAR(10)
		,	지사명              VARCHAR(100)
		,	지점                VARCHAR(10)
		,	지점명              VARCHAR(100)
		,	팀					VARCHAR(10)
		,	팀명				VARCHAR(100)
		,	레벨                INT 
		,   순서                BIGINT 


		,	사원코드			VARCHAR(10)
		,	사원명				VARCHAR(30)
		,	입보금액 			NUMERIC(18,0)
		,	입보종류 			VARCHAR(10)


		,	직3평균_장기월납P	NUMERIC(18,2)

		,	당월_장기월납P   	NUMERIC(18,0)
		,	전월_장기월납P   	NUMERIC(18,0)
		,	전전월_장기월납P 	NUMERIC(18,0)


		,	직3평균_수수료      NUMERIC(18,2)


		,	[2_7_유지율] 		NUMERIC(18,2)
		,	[2_13_유지율]		NUMERIC(18,2)
		,	[2_18_유지율]		NUMERIC(18,2)					 
		,	[2_24_유지율]		NUMERIC(18,2)


		,	입사일자			VARCHAR(8)
		,	특별위촉여부		VARCHAR(10)
		,	예금주				VARCHAR(50)
		,	예금주동일여부		VARCHAR(10)
		,	원천신고여부		VARCHAR(10)
		,	위촉계약서여부		VARCHAR(10)
		,	위촉_건수			INT
		,	위촉_최종접수일자	VARCHAR(8)
		,	민원건수			INT
	
	
		)
	 
		  
	/************************************************************************************************************************************************************************************
	  1. 기본자료 집계....
	*************************************************************************************************************************************************************************************/	

	SELECT  HP.점포코드	
	,		HP.본부							
	,		HP.본부명						
	,       HP.지사
	,       HP.지사명							
	,       HP.지점
	,       HP.지점명	
	,       HP.팀
	,       HP.팀명						
	,		5																	AS 레벨 -- 0.회사계, 1.본부계, 2.지사계, 3.지점계, 4.팀계, 5.FP
	,		0																	AS 순서

	,       HP.사원코드															AS 사원코드
	,		HP.사원명
	
	,       ISNULL(SES.총가입금액,0)											AS 입보금액            
	,       ISNULL(SES.가입방식,'')												AS 입보종류        
	
	,       ISNULL(AA1.TOT_MON,0)												AS 직3평균_장기월납P 
	--,       AA1.TOT_MON1														AS AA1_TOT_MON1            -- 장기월납P(직3평균)
	,       ISNULL(AA2.TOT_MON,0)												AS 당월_장기월납P             
	,       ISNULL(AA3.TOT_MON,0)												AS 전월_장기월납P             
	,       ISNULL(AA4.TOT_MON,0)												AS 전전월_장기월납P           
	
	,       ISNULL(BB1.TOT_MON,0)												AS 직3평균_수수료            
	--,       BB1.TOT_MON1														AS BB1_TOT_MON1            -- 수수료(직3평균)
	
	,       ISNULL(CC1.TOT_MON,0)												AS [2_7_유지율]         -- 유지율(2~ 7) | 연체(B), 월납P(A) 기준
	,       ISNULL(CC2.TOT_MON,0)												AS [2_13_유지율]        -- 유지율(2~13) | 연체(B), 월납P(A) 기준
	,       ISNULL(CC3.TOT_MON,0)												AS [2_18_유지율]        -- 유지율(2~18) | 연체(B), 월납P(A) 기준
	,       ISNULL(CC4.TOT_MON,0)												AS [2_24_유지율]        -- 유지율(2~24) | 연체(B), 월납P(A) 기준
	
	,       HP.입사일자                     
	,       (CASE WHEN JA.YN_SPECIAL = 1 THEN 'T' ELSE 'F' END)					AS 특별위촉여부            
	
	,       HP.예금주              

	,       (CASE	WHEN ( ISNULL(HP.예금주, '') <> '' AND ISNULL(HP.사원명, '') <> '' ) AND HP.예금주 =  HP.사원명 THEN '동일'
					WHEN ( ISNULL(HP.예금주, '') <> '' AND ISNULL(HP.사원명, '') <> '' ) AND HP.예금주 <> HP.사원명 THEN '상이'
			 ELSE '없음' END)														AS 예금주동일여부     
	
	,       (CASE WHEN WH.CNT >= 1 THEN 'O' ELSE 'X' END)						AS 원천신고여부         
	
	,       (CASE WHEN ISDATE(HWC.MAX_RECEIVE_DATE) = 1 THEN 'O' ELSE 'X' END)	AS 위촉계약서여부        

	,       ISNULL(HWC.CNT_WEECHOK,0)											AS 위촉_건수
	,		ISNULL(HWC.MAX_RECEIVE_DATE,'')										AS 위촉_최종접수일자
	
	,       ISNULL(RCM.CNT_COMPLAIN,0)											AS 민원건수

	INTO	#TEMP_기본자료

	FROM    --원수사 등록 FP코드로 재적인 검색
	        DBO.[UFN_GET_ENROLLMENT_WITH_사용인코드_ALL]( @2P0YMD_E )   JA  
	        LEFT OUTER JOIN 사원마스터_시점별V		HP	ON	JA.NO_EMP = HP.사원코드  AND @장기계약일 BETWEEN LEFT(HP.시작년월,6) AND LEFT(HP.종료년월,6)

	        -- 입보신청(완료)
	        LEFT OUTER JOIN (
	                        SELECT  AA.사원코드
	                        ,       AA.가입방식
	                        ,       SUM( AA.가입금액 )  AS 총가입금액
	                        FROM    사원_FP입보관리  AA
	                        WHERE	AA.심사상태  = 'S02'     --완료건만
	                        AND     ISNULL( AA.보험종료일, '' ) <> ''
	                        AND     @FP입보계약일     BETWEEN LEFT( AA.보험시작일, 6 ) AND LEFT( AA.보험종료일, 6 )
	                        GROUP BY AA.사원코드
	                        ,       AA.가입방식
	                        )                                           SES ON  JA.NO_EMP = SES.사원코드
	        ---- 입보신청(완료) : 보증보험가입방식 코드
	        --LEFT OUTER JOIN SY_HRCODE                                   SH1 ON  SH1.CL_CODE = 'IS85'
	        --                                                                AND SH1.CD_CODE = SES.ENTRY_METHOD
	
	        -- 장기월납P(직3평균)
	        LEFT OUTER JOIN (
	                        SELECT  AA.NO_EMP
	                        ,       ROUND( SUM( AA.TOT_MON ) / 3, 2)    AS  TOT_MON1
	                        ,       ROUND( SUM( AA.TOT_MON ) * 1.0 / 3 * 1.0, 2)    AS  TOT_MON
	                        FROM    DBO.[F_유실적_장기]( @2P3YMD_E, @2P1YMD_E, @실적기준 )    AA
	                        GROUP BY AA.NO_EMP
	                        )                                       AA1 ON  HP.사원코드 = AA1.NO_EMP
	        -- 장기월납P(당월)
	        LEFT OUTER JOIN (
	                        SELECT  AA.NO_EMP
	                        ,       SUM( AA.TOT_MON )                       AS  TOT_MON
	                        FROM    DBO.[F_유실적_장기]( @2P0YMD_S, @2P0YMD_E, @실적기준 )    AA
	                        GROUP BY AA.NO_EMP
	                        )                                       AA2 ON  HP.사원코드 = AA2.NO_EMP
	        -- 장기월납P(전월)
	        LEFT OUTER JOIN (
	                        SELECT  AA.NO_EMP
	                        ,       SUM( AA.TOT_MON )                       AS  TOT_MON
	                        FROM    DBO.[F_유실적_장기]( @2P1YMD_S, @2P1YMD_E, @실적기준 )    AA
	                        GROUP BY AA.NO_EMP
	                        )                                       AA3 ON  HP.사원코드 = AA3.NO_EMP
	        -- 장기월납P(전전월)
	        LEFT OUTER JOIN (
	                        SELECT  AA.NO_EMP
	                        ,       SUM( AA.TOT_MON )                       AS  TOT_MON
	                                -- 시작일자, 종료일자, 상태(전체:%, 정산:S, 미정산:A)
	                        FROM    DBO.[F_유실적_장기]( @2P3YMD_S, @2P3YMD_E, @실적기준 )    AA
	                        GROUP BY AA.NO_EMP
	                        )                                       AA4 ON  HP.사원코드 = AA4.NO_EMP
	
	        -- 수수료(직3평균)
	        LEFT OUTER JOIN (
	                        SELECT  AA.NO_EMP
	                        ,       ROUND( SUM( AA.SEND_AMOUNT ) / 3, 2)    AS  TOT_MON1
	                        ,       ROUND( SUM( AA.SEND_AMOUNT ) * 1.0 / 3 * 1.0, 2)    AS  TOT_MON
	                        FROM    FP_LONGPREMIUM_ACCOUNT  AA  
	                        WHERE   AA.ACCYYMM BETWEEN @3P3YM_S AND @3P1YM_E
	                        GROUP BY AA.NO_EMP
	                        )                                       BB1 ON  JA.NO_EMP = BB1.NO_EMP
	
	        -- 유지율(2~7) | 연체(B), 월납P(A) 기준
	        LEFT OUTER JOIN (
	                        SELECT  AA.NO_EMP
	                        ,       CASE WHEN SUM( AA.MOJI000_AMT ) = 0 THEN 0
	                                ELSE ROUND( SUM( AA.YUJI000_AMT ) / SUM( AA.MOJI000_AMT ) * 100, 1 )
	                                END                                     AS  TOT_MON
	                                -- 년월, 외차1, 회차2, (당월:A, 연체:B), (월납P:A, 수정P:B)
	                        FROM    DBO.[UFN_GET_CONTRACTCONTINUERATE_FROMTO]( @4P1YM, 2,  7, 'B', 'A' ) AA
	                        GROUP BY AA.NO_EMP
	                        )                                       CC1 ON  JA.NO_EMP = CC1.NO_EMP
	        -- 유지율(2~13) | 연체(B), 월납P(A) 기준
	        LEFT OUTER JOIN (
	                        SELECT  AA.NO_EMP
	                        ,       CASE WHEN SUM( AA.MOJI000_AMT ) = 0 THEN 0
	                                ELSE ROUND( SUM( AA.YUJI000_AMT ) / SUM( AA.MOJI000_AMT ) * 100, 1 )
	                                END                                     AS  TOT_MON
	                                -- 년월, 외차1, 회차2, (당월:A, 연체:B), (월납P:A, 수정P:B)
	                        FROM    DBO.[UFN_GET_CONTRACTCONTINUERATE_FROMTO]( @4P1YM, 2, 13, 'B', 'A' )    AA
	                        GROUP BY AA.NO_EMP
	                        )                                       CC2 ON  JA.NO_EMP = CC2.NO_EMP
	        -- 유지율(2~18) | 연체(B), 월납P(A) 기준
	        LEFT OUTER JOIN (
	                        SELECT  AA.NO_EMP
	                        ,       CASE WHEN SUM( AA.MOJI000_AMT ) = 0 THEN 0
	                                ELSE ROUND( SUM( AA.YUJI000_AMT ) / SUM( AA.MOJI000_AMT ) * 100, 1 )
	                                END                                     AS  TOT_MON
	                                -- 년월, 외차1, 회차2, (당월:A, 연체:B), (월납P:A, 수정P:B)
	                        FROM    DBO.[UFN_GET_CONTRACTCONTINUERATE_FROMTO]( @4P1YM, 2, 18, 'B', 'A' )    AA
	                        GROUP BY AA.NO_EMP
	                        )                                       CC3 ON  JA.NO_EMP = CC3.NO_EMP
	        -- 유지율(2~24) | 연체(B), 월납P(A) 기준
	        LEFT OUTER JOIN (
	                        SELECT  AA.NO_EMP
	                        ,       CASE WHEN SUM( AA.MOJI000_AMT ) = 0 THEN 0
	                                ELSE ROUND( SUM( AA.YUJI000_AMT ) / SUM( AA.MOJI000_AMT ) * 100, 1 )
	                                END                                     AS  TOT_MON
	                                -- 년월, 외차1, 회차2, (당월:A, 연체:B), (월납P:A, 수정P:B)
	                        FROM    DBO.[UFN_GET_CONTRACTCONTINUERATE_FROMTO]( @4P1YM, 2, 24, 'B', 'A' )    AA
	                        GROUP BY AA.NO_EMP
	                        )                                       CC4 ON  JA.NO_EMP = CC4.NO_EMP
	
	        -- 원천신고
	        LEFT OUTER JOIN (
	                        SELECT  NO_EMP
	                        ,       COUNT(NO_EMP)       AS  CNT
	                        FROM    IS_WITHHOLDINGFILE  --WITH(INDEX(IX_IS_WITHHOLDINGFILE))
	                        WHERE   1=1
	                        AND     ACCYYMM = @5P2YM
	                        GROUP BY NO_EMP
	                        )                                       WH  ON  JA.NO_EMP = WH.NO_EMP
	
	        -- 위촉계약서여부
	        LEFT OUTER JOIN (
	                        SELECT  사원코드
	                        ,       COUNT(접수일자) AS  CNT_WEECHOK
	                        ,       MAX(접수일자)   AS  MAX_RECEIVE_DATE
	                        FROM    사원_위촉계약서접수이력
	                        GROUP BY 사원코드
	                        )                                       HWC ON  JA.NO_EMP = HWC.사원코드
	
	        -- 민원현황
	        LEFT OUTER JOIN (
	                        --2015.12.18 민원 테이블 변경
	                        --SELECT  CMP_NOEMP   AS  NO_EMP
	                        --,       COUNT(APP_DATE)     AS  CNT_COMPLAIN
	                        --FROM    RK_COMPLAIN_MGT
	                        --WHERE   1=1
	                        --AND     @민원접수 = LEFT( APP_DATE, 6 )
	                        --GROUP BY CMP_NOEMP
	
	                        SELECT  U.NO_EMP
	                        ,       SUM( BON_CNT ) + SUM( KUM_CNT ) AS  CNT_COMPLAIN
	                        FROM    DBO.[UFN_GET_RK_COMPLAIN_COUNT]( '19000101', @6P0YMD_E )    U
	                        GROUP BY NO_EMP
	                        )                                       RCM ON  JA.NO_EMP = RCM.NO_EMP

	WHERE	ISNULL( JA.YN_SPECIAL, 0 ) = 1

	

	/************************************************************************************************************************************************************************************
	  1. 회사계....레벨=0, 순서=0
	*************************************************************************************************************************************************************************************/	
	INSERT INTO #TEMP_최종결과

	SELECT  ''												AS 점포코드	
	,		''												AS 본부
	,		'회사계'										AS 본부명  
	,		''												AS 지사
	,		CONVERT(varchar(100),COUNT(DISTINCT 지사))		AS 지사명
	,		''												AS 지점	
	,		CONVERT(varchar(100),COUNT(DISTINCT 지점))		AS 지점명
	,		''												AS 팀	
	,		CONVERT(varchar(100),COUNT(DISTINCT 팀))		AS 팀명
	,		0												AS 레벨
	,		0												AS 순서
	
	
	,		''												AS 사원코드
	,		CONVERT(varchar(100),COUNT(사원코드))			AS 사원명

	,		SUM(입보금액)									AS 입보금액			
	,		'' 												AS 입보종류
	
	
	,		SUM(직3평균_장기월납P)							AS 직3평균_장기월납P
	,		SUM(당월_장기월납P)								AS 당월_장기월납P   
	,		SUM(전월_장기월납P)								AS 전월_장기월납P   
	,		SUM(전전월_장기월납P)							AS 전전월_장기월납P 
	
	
	,		SUM(직3평균_수수료)								AS 직3평균_수수료
	
	
	,		SUM([2_7_유지율])								AS [2_7_유지율] 	
	,		SUM([2_13_유지율])								AS [2_13_유지율]	
	,		SUM([2_18_유지율])								AS [2_18_유지율]	
	,		SUM([2_24_유지율])								AS [2_24_유지율]	
	
	
	,		''												AS 입사일자		
	,		''												AS 특별위촉여부	
	,		''												AS 예금주
	,		''												AS 예금주동일여부	
	,		''												AS 원천신고여부	
	,		''												AS 위촉계약서여부	
	,		SUM(위촉_건수)									AS 위촉_건수		
	,		''												AS 위촉_최종접수일자
	,		SUM(민원건수)									AS 민원건수		
	
	FROM	#TEMP_기본자료

	




	/************************************************************************************************************************************************************************************
	  2. 본부계....레벨=1
	*************************************************************************************************************************************************************************************/	
	INSERT INTO #TEMP_최종결과

	SELECT  본부	
	,		본부
	,		본부명  
	,		''												AS 지사
	,		CONVERT(varchar(100),COUNT(DISTINCT 지사))		AS 지사명
	,		''												AS 지점	
	,		CONVERT(varchar(100),COUNT(DISTINCT 지점))		AS 지점명
	,		''												AS 팀	
	,		CONVERT(varchar(100),COUNT(DISTINCT 팀))		AS 팀명
	,		1												AS 레벨
	,		0												AS 순서
	
	
	,		''												AS 사원코드
	,		CONVERT(varchar(100),COUNT( 사원코드))			AS 사원명

	,		SUM(입보금액)									AS 입보금액			
	,		'' 												AS 입보종류
	
	
	,		SUM(직3평균_장기월납P)							AS 직3평균_장기월납P
	,		SUM(당월_장기월납P)								AS 당월_장기월납P   
	,		SUM(전월_장기월납P)								AS 전월_장기월납P   
	,		SUM(전전월_장기월납P)							AS 전전월_장기월납P 
	
	
	,		SUM(직3평균_수수료)								AS 직3평균_수수료
	
	
	,		SUM([2_7_유지율])								AS [2_7_유지율] 	
	,		SUM([2_13_유지율])								AS [2_13_유지율]	
	,		SUM([2_18_유지율])								AS [2_18_유지율]	
	,		SUM([2_24_유지율])								AS [2_24_유지율]	
	
	
	,		''												AS 입사일자		
	,		''												AS 특별위촉여부	
	,		''												AS 예금주
	,		''												AS 예금주동일여부	
	,		''												AS 원천신고여부	
	,		''												AS 위촉계약서여부	
	,		SUM(위촉_건수)									AS 위촉_건수		
	,		''												AS 위촉_최종접수일자
	,		SUM(민원건수)									AS 민원건수	
	
	FROM	#TEMP_기본자료
	WHERE	본부  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 본부 FROM 점포마스터 WHERE 점포코드 = @점포코드) END +'%'
	GROUP BY 본부, 본부명 

	-- 합계로 만든 본부 순서값 셋팅
	UPDATE	A
	SET		A.순서 = B.순서3 
	FROM	#TEMP_최종결과 A, 점포마스터 B
	WHERE	A.본부 = B.점포코드 
	AND		A.지사 = '' AND A.지점 ='' AND A.레벨 = 1 AND A.순서 = 0

	/************************************************************************************************************************************************************************************
	  3. 지사계....레벨=2
	*************************************************************************************************************************************************************************************/	

	INSERT INTO #TEMP_최종결과

	SELECT  지사	
	,		본부
	,		본부명  
	,		지사								 
	,		지사명								 
	,		''											AS 지점	
	,		CONVERT(varchar(100),COUNT(DISTINCT 지점))	AS 지점명
	,		''											AS 팀	
	,		CONVERT(varchar(100),COUNT(DISTINCT 팀))	AS 팀명
	,		2											AS 레벨
	,		0											AS 순서
	
	
	,		''											AS 사원코드
	,		CONVERT(varchar(100),COUNT(사원코드))		AS 사원명

	,		SUM(입보금액)								AS 입보금액			
	,		'' 											AS 입보종류
	
	
	,		SUM(직3평균_장기월납P)						AS 직3평균_장기월납P
	,		SUM(당월_장기월납P)							AS 당월_장기월납P   
	,		SUM(전월_장기월납P)							AS 전월_장기월납P   
	,		SUM(전전월_장기월납P)						AS 전전월_장기월납P 
	
	
	,		SUM(직3평균_수수료)							AS 직3평균_수수료
	
	
	,		SUM([2_7_유지율])							AS [2_7_유지율] 	
	,		SUM([2_13_유지율])							AS [2_13_유지율]	
	,		SUM([2_18_유지율])							AS [2_18_유지율]	
	,		SUM([2_24_유지율])							AS [2_24_유지율]	
	
	
	,		''											AS 입사일자		
	,		''											AS 특별위촉여부	
	,		''											AS 예금주
	,		''											AS 예금주동일여부	
	,		''											AS 원천신고여부	
	,		''											AS 위촉계약서여부	
	,		SUM(위촉_건수)								AS 위촉_건수		
	,		''											AS 위촉_최종접수일자
	,		SUM(민원건수)								AS 민원건수		
	
	FROM	#TEMP_기본자료			
	WHERE	본부  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 본부 FROM 점포마스터 WHERE 점포코드 = @점포코드) END +'%'
	AND		지사  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 지사 FROM 점포마스터 WHERE 점포코드 = @점포코드) END +'%'
	group by 본부, 본부명, 지사, 지사명

	-- 합계로 만든 본부 순서값 셋팅
	UPDATE	A
	SET		A.순서 = B.순서3 
	FROM	#TEMP_최종결과 A, 점포마스터 B
	WHERE	A.지사 = B.점포코드 
	AND		A.지점 ='' AND A.레벨 = 2 AND A.순서 = 0



	/************************************************************************************************************************************************************************************
	  4. 지점계....레벨=3
	*************************************************************************************************************************************************************************************/	

	INSERT INTO #TEMP_최종결과

	SELECT  지점	
	,		본부
	,		본부명  
	,		지사						 
	,		지사명						 
	,		지점						 
	,		지점명						 
	,		''											AS 팀	
	,		CONVERT(varchar(100),COUNT(DISTINCT 팀))	AS 팀명
	,		3											AS 레벨
	,		0											AS 순서
	
	
	,		''											AS 사원코드
	,		CONVERT(varchar(100),COUNT(사원코드))		AS 사원명

	,		SUM(입보금액)								AS 입보금액			
	,		'' 											AS 입보종류
	
	
	,		SUM(직3평균_장기월납P)						AS 직3평균_장기월납P
	,		SUM(당월_장기월납P)							AS 당월_장기월납P   
	,		SUM(전월_장기월납P)							AS 전월_장기월납P   
	,		SUM(전전월_장기월납P)						AS 전전월_장기월납P 
	
	
	,		SUM(직3평균_수수료)							AS 직3평균_수수료
	
	
	,		SUM([2_7_유지율])							AS [2_7_유지율] 	
	,		SUM([2_13_유지율])							AS [2_13_유지율]	
	,		SUM([2_18_유지율])							AS [2_18_유지율]	
	,		SUM([2_24_유지율])							AS [2_24_유지율]	
	
	
	,		''											AS 입사일자		
	,		''											AS 특별위촉여부	
	,		''											AS 예금주
	,		''											AS 예금주동일여부	
	,		''											AS 원천신고여부	
	,		''											AS 위촉계약서여부	
	,		SUM(위촉_건수)								AS 위촉_건수		
	,		''											AS 위촉_최종접수일자
	,		SUM(민원건수)								AS 민원건수
	
	FROM	#TEMP_기본자료			
	WHERE	본부  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 본부 FROM 점포마스터 WHERE 점포코드 = @점포코드) END +'%'
	AND		지사  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 지사 FROM 점포마스터 WHERE 점포코드 = @점포코드) END +'%'
	AND		지점  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 지점 FROM 점포마스터 WHERE 점포코드 = @점포코드) END +'%'

	group by 본부, 본부명, 지사, 지사명, 지점, 지점명

	-- 합계로 만든 본부 순서값 셋팅
	UPDATE	A
	SET		A.순서 = B.순서3 
	FROM	#TEMP_최종결과 A, 점포마스터 B
	WHERE	A.지점 = B.점포코드 
	AND		A.팀 ='' AND A.레벨 = 3 AND A.순서 = 0

	
	/************************************************************************************************************************************************************************************
	  5. 팀계....레벨=4
	*************************************************************************************************************************************************************************************/	

	INSERT INTO #TEMP_최종결과

	SELECT  팀	
	,		본부
	,		본부명  
	,		지사						 
	,		지사명						 
	,		지점						 
	,		지점명						 
	,		팀							 
	,		팀명						 
	,		4										AS 레벨
	,		0										AS 순서
	
	
	,		''										AS 사원코드
	,		CONVERT(varchar(100),COUNT(사원코드))	AS 사원명

	,		SUM(입보금액)							AS 입보금액			
	,		'' 										AS 입보종류
	
	
	,		SUM(직3평균_장기월납P)					AS 직3평균_장기월납P
	,		SUM(당월_장기월납P)						AS 당월_장기월납P   
	,		SUM(전월_장기월납P)						AS 전월_장기월납P   
	,		SUM(전전월_장기월납P)					AS 전전월_장기월납P 
	
	
	,		SUM(직3평균_수수료)						AS 직3평균_수수료
	
	
	,		SUM([2_7_유지율])						AS [2_7_유지율] 	
	,		SUM([2_13_유지율])						AS [2_13_유지율]	
	,		SUM([2_18_유지율])						AS [2_18_유지율]	
	,		SUM([2_24_유지율])						AS [2_24_유지율]	
	
	
	,		''										AS 입사일자		
	,		''										AS 특별위촉여부	
	,		''										AS 예금주
	,		''										AS 예금주동일여부	
	,		''										AS 원천신고여부	
	,		''										AS 위촉계약서여부	
	,		SUM(위촉_건수)							AS 위촉_건수		
	,		''										AS 위촉_최종접수일자
	,		SUM(민원건수)							AS 민원건수	
	
	FROM	#TEMP_기본자료			
	WHERE	본부  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 본부 FROM 점포마스터 WHERE 점포코드 = @점포코드) END +'%'
	AND		지사  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 지사 FROM 점포마스터 WHERE 점포코드 = @점포코드) END +'%'
	AND		지점  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 지점 FROM 점포마스터 WHERE 점포코드 = @점포코드) END +'%'
	AND		팀	  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 팀 FROM 점포마스터 WHERE 점포코드 = @점포코드) END +'%'

	group by 본부, 본부명, 지사, 지사명, 지점, 지점명, 팀, 팀명

	-- 합계로 만든 본부 순서값 셋팅
	UPDATE	A
	SET		A.순서 = B.순서3 
	FROM	#TEMP_최종결과 A, 점포마스터 B
	WHERE	A.팀 = B.점포코드 
	AND		A.레벨 = 4 AND A.순서 = 0

	/************************************************************************************************************************************************************************************
	  5. FP....레벨=5
	*************************************************************************************************************************************************************************************/	

	INSERT INTO #TEMP_최종결과
	SELECT  A.점포코드	
	,		A.본부
	,		A.본부명  
	,		A.지사						 
	,		A.지사명						 
	,		A.지점						 
	,		A.지점명						 
	,		A.팀							 
	,		A.팀명						 
	,		5										AS 레벨
	,		0										AS 순서
	
	
	,		A.사원코드
	,		A.사원명

	,		A.입보금액			
	,		A.입보종류
	
	
	,		A.직3평균_장기월납P
	,		A.당월_장기월납P   
	,		A.전월_장기월납P   
	,		A.전전월_장기월납P 
	
	
	,		A.직3평균_수수료
	
	
	,		A.[2_7_유지율] 	
	,		A.[2_13_유지율]	
	,		A.[2_18_유지율]	
	,		A.[2_24_유지율]	
	
	
	,		A.입사일자		
	,		A.특별위촉여부	
	,		A.예금주
	,		A.예금주동일여부	
	,		A.원천신고여부	
	,		A.위촉계약서여부	
	,		A.위촉_건수		
	,		A.위촉_최종접수일자
	,		A.민원건수	
	
	FROM	#TEMP_기본자료 A --INNER JOIN F_ORG_TopDown_현시점(@점포코드) B ON A.팀 = B.점포코드

	WHERE	본부  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 본부 FROM 점포마스터 WHERE 점포코드 = @점포코드) END +'%'
	AND		지사  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 지사 FROM 점포마스터 WHERE 점포코드 = @점포코드) END +'%'
	AND		지점  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 지점 FROM 점포마스터 WHERE 점포코드 = @점포코드) END +'%'
	AND		팀	  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 팀 FROM 점포마스터 WHERE 점포코드 = @점포코드) END +'%'

	-- 합계로 만든 본부 순서값 셋팅
	UPDATE	A
	SET		A.순서 = B.순서3 
	FROM	#TEMP_최종결과 A, 점포마스터 B
	WHERE	A.팀 = B.점포코드 
	AND		A.레벨 = 5 AND A.순서 = 0
 
	/************************************************************************************************************************************************************************************
	  6.최종결과
	*************************************************************************************************************************************************************************************/	

	SELECT  	(CASE WHEN A.레벨 = 5 THEN CONVERT(VARCHAR(MAX),(ROW_NUMBER() OVER(PARTITION BY 레벨 ORDER BY 순서))) ELSE '' END) AS [NO]
	,			A.점포코드			
	,			A.본부                
	,			A.본부명              
	,			A.지사                
	,			A.지사명              
	,			A.지점                
	,			A.지점명              
	,			A.팀					
	,			A.팀명	
	,			A.순서     			
	,			A.레벨                
	           
	
	
	,			A.사원코드			
	,			A.사원명				
	,			A.입보금액 			
	,			ISNULL(B.NM_CODE,'')			AS 입보종류 			
	
	
	,			(CASE WHEN 레벨 < 5 THEN CEILING(A.직3평균_장기월납P  / CONVERT(INT,A.사원명)) ELSE CEILING(A.직3평균_장기월납P)  END) AS 직3평균_장기월납P	
	,			A.당월_장기월납P   	
	,			A.전월_장기월납P   	
	,			A.전전월_장기월납P 	
	
	
	,			(CASE WHEN 레벨 < 5 THEN CEILING(A.직3평균_수수료  / CONVERT(INT,A.사원명)) ELSE CEILING(A.직3평균_수수료)  END) AS 직3평균_수수료      
	
	
	,			(CASE WHEN 레벨 < 5 THEN ROUND(A.[2_7_유지율]  / CONVERT(INT,A.사원명),2) ELSE A.[2_7_유지율]  END)		AS [2_7_유지율] 
	,			(CASE WHEN 레벨 < 5 THEN ROUND(A.[2_13_유지율] / CONVERT(INT,A.사원명),2) ELSE A.[2_13_유지율] END) 	AS [2_13_유지율]
	,			(CASE WHEN 레벨 < 5 THEN ROUND(A.[2_18_유지율] / CONVERT(INT,A.사원명),2) ELSE A.[2_18_유지율] END) 	AS [2_18_유지율]
	,			(CASE WHEN 레벨 < 5 THEN ROUND(A.[2_24_유지율] / CONVERT(INT,A.사원명),2) ELSE A.[2_24_유지율] END) 	AS [2_24_유지율]
	
	
	,			A.입사일자			
	,			A.특별위촉여부
	,			A.예금주		
	,			A.예금주동일여부		
	,			A.원천신고여부		
	,			A.위촉계약서여부		
	,			A.위촉_건수			
	,			A.위촉_최종접수일자	
	,			A.민원건수			
	
	
	FROM		#TEMP_최종결과	A
				LEFT OUTER JOIN SY_HRCODE B ON B.CL_CODE='IS85' AND A.입보종류 = B.CD_CODE
	
	--WHERE A.점포코드  NOT IN ('0000000001','0000000010','0000000070','0000000271','0000000896','0000000897','0000000915','0000000916','0000000920')
						/* TAMS		 AC.CD_COMPANY NOT IN ('AAAA','AAKG','AAKH','ECTA','ECTB','ECTC','ECTD','ECTE')
                                    AND     BR.CD_DEPT IS NOT NULL
                                    AND     DV.CD_DEPT <> 'A690000' --사무국*/


	ORDER BY A.순서,A.레벨


END		   

