-- =============================================
-- Author:		S.H.J
-- Create date: 2016.10.13
-- Description:	신규지사
-- EXEC P_NewJisaRecruitList_신규지사 '0000000012','201510','%',0,999
-- =============================================
CREATE PROCEDURE [dbo].[P_NewJisaRecruitList_신규지사]
@점포코드			AS NVARCHAR(10)
, @업적년월			AS NVARCHAR(6)
, @실적기준			AS NVARCHAR(10)
, @시작차월			AS INT
, @종료차월			AS INT

 
AS

DECLARE	@CUR_MON_S		AS	NVARCHAR(8)
,		@CUR_MON_E		AS	NVARCHAR(8)

,		@P00_MON		AS NVARCHAR(6)
,		@P01_MON		AS NVARCHAR(6)
,		@P02_MON		AS NVARCHAR(6)

,		@P00_FIRSTDAY	AS NVARCHAR(8)
,		@P01_FIRSTDAY	AS NVARCHAR(8)
,		@P02_FIRSTDAY	AS NVARCHAR(8)

,		@P00_LASTDAY	AS NVARCHAR(8)
,		@P01_LASTDAY	AS NVARCHAR(8)
,		@P02_LASTDAY	AS NVARCHAR(8)
;
BEGIN

	SET NOCOUNT ON;

	SET @P00_MON = @업적년월;
	SET @P01_MON = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -1, CONVERT(DATETIME, @업적년월 + '01')), 112), 1, 6);
	SET @P02_MON = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -2, CONVERT(DATETIME, @업적년월 + '01')), 112), 1, 6);
	
	SET @P00_FIRSTDAY = @P00_MON + '01';
	SET @P01_FIRSTDAY = @P01_MON + '01';
	SET @P02_FIRSTDAY = @P02_MON + '01';
	
	SET @P00_LASTDAY = CONVERT(NVARCHAR(8), DATEADD(dd, -1, CAST(CONVERT(NVARCHAR, DATEADD(MM, 1, CONVERT(DATETIME, @업적년월 + '01')), 112) AS DATETIME)), 112);
	SET @P01_LASTDAY = CONVERT(NVARCHAR(8), DATEADD(dd, -1, CAST(@P00_MON + '01' AS DATETIME)), 112);
	SET @P02_LASTDAY = CONVERT(NVARCHAR(8), DATEADD(dd, -1, CAST(@P01_MON + '01' AS DATETIME)), 112);
	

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
	,   순서                BIGINT 
	,	레벨                INT 

	,	점포구분			VARCHAR(10)
	,	개설일자			VARCHAR(8)
	
	,	개설차월			INT

	,	당월_재적			INT
	,	전월_재적			INT
	,	전전월_재적			INT
	,	직3평균_재적		INT

	,	당월_유실적			INT
	,	전월_유실적			INT
	,	전전월_유실적 		INT
	,	직3평균_유실적		INT

	,	당월_총건수 		INT
	,	전월_총건수			INT
	,	전전월_총건수		INT
	,	직3평균_총건수		INT

	,	당월_생보건수 		INT
	,	전월_생보건수		INT
	,	전전월_생보건수		INT
	,	직3평균_생보건수	INT
 
	,	당월_손보건수		INT
	,	전월_손보건수		INT
	,	전전월_손보건수		INT
	,	직3평균_손보건수	INT

	,	당월_총월납P		NUMERIC(18,0)					 
	,	전월_총월납P		NUMERIC(18,0)
	,	전전월_총월납P		NUMERIC(18,0)
	,	직3평균_총월납P		NUMERIC(18,0)
	 
	,	당월_생보월납P		NUMERIC(18,0)					 
	,	전월_생보월납P		NUMERIC(18,0)
	,	전전월_생보월납P	NUMERIC(18,0)
	,	직3평균_생보월납P	NUMERIC(18,0)

	,	당월_손보월납P		NUMERIC(18,0)
	,	전월_손보월납P		NUMERIC(18,0)
	,	전전월_손보월납P	NUMERIC(18,0)
	,	직3평균_손보월납P	NUMERIC(18,0)
	 
	,	당월_총수수료		NUMERIC(18,0)
	,	전월_총수수료		NUMERIC(18,0)
	,	전전월_총수수료		NUMERIC(18,0)
	,	직3평균_총수수료	NUMERIC(18,0)
	 
	
	
	)





	/************************************************************************************************************************************************************************************
	  1. 기본자료 집계....
	*************************************************************************************************************************************************************************************/	

	SELECT	RD.CD_DEPT		AS 점포코드
	,		CD.본부
	,		CD.본부명
	,		CD.지사
	,		CD.지사명
	,		CD.지점
	,		CD.지점명
	,		CD.순서3
	,		3					AS 레벨
	 
	,		MAX(CD.점포구분)		AS 점포구분		
	,		MAX(CD.설립승인일)		AS 개설일자		

	,		개설차월	=	MAX(
							CASE WHEN ISDATE(CD.설립승인일) = 1 
							THEN DATEDIFF(MONTH	, CONVERT(DATETIME, SUBSTRING(CD.설립승인일, 1, 4) + '-' + SUBSTRING(CD.설립승인일, 5, 2) + '-' + SUBSTRING(CD.설립승인일, 7, 2), 120)
												, CONVERT(DATETIME, SUBSTRING(@업적년월, 1, 4) + '-' + SUBSTRING(@업적년월, 5, 2) + '-01', 120)
												) + 1
							ELSE 0
							END)

	,		SUM(RD.P00_JREC)	AS 당월_재적
	,		SUM(RD.P01_JREC)	AS 전월_재적
	,		SUM(RD.P02_JREC)	AS 전전월_재적
									
	,		SUM(RD.P00_UREC)	AS 당월_유실적
	,		SUM(RD.P01_UREC)	AS 전월_유실적
	,		SUM(RD.P02_UREC)	AS 전전월_유실적

	,		SUM(RD.P00_LREC)	AS 당월_생보건수
	,		SUM(RD.P01_LREC)	AS 전월_생보건수
	,		SUM(RD.P02_LREC)	AS 전전월_생보건수

	,		SUM(RD.P00_FREC)	AS 당월_손보건수
	,		SUM(RD.P01_FREC)	AS 전월_손보건수
	,		SUM(RD.P02_FREC)	AS 전전월_손보건수

	,		SUM(RD.P00_LMON)	AS 당월_생보월납P
	,		SUM(RD.P01_LMON)	AS 전월_생보월납P
	,		SUM(RD.P02_LMON)	AS 전전월_생보월납P

	,		SUM(RD.P00_FMON)	AS 당월_손보월납P
	,		SUM(RD.P01_FMON)	AS 전월_손보월납P
	,		SUM(RD.P02_FMON)	AS 전전월_손보월납P
						
	,		SUM(RD.P00_TOTAL)	AS 당월_총수수료
	,		SUM(RD.P01_TOTAL)	AS 전월_총수수료
	,		SUM(RD.P02_TOTAL)	AS 전전월_총수수료

	INTO	#TEMP_기본자료

	FROM	(
			--당월 재적
			SELECT	CD_DEPT
			,		P00_JREC	=	COUNT(DISTINCT NO_EMP)
			,		P01_JREC	=	0
			,		P02_JREC	=	0

			,		P00_UREC	=	0
			,		P00_LREC	=	0
			,		P00_FREC	=	0
			,		P00_LMON	=	0
			,		P00_FMON	=	0

			,		P01_UREC	=	0
			,		P01_LREC	=	0
			,		P01_FREC	=	0
			,		P01_LMON	=	0
			,		P01_FMON	=	0

			,		P02_UREC	=	0
			,		P02_LREC	=	0
			,		P02_FREC	=	0
			,		P02_LMON	=	0
			,		P02_FMON	=	0

			,		P00_TOTAL	=	0
			,		P01_TOTAL	=	0
			,		P02_TOTAL	=	0

			FROM	DBO.[UFN_GET_ENROLLMENT_WITH_사용인코드_ALL](@P00_LASTDAY)
			GROUP BY CD_DEPT

			UNION ALL
			--전월 재적
			SELECT	CD_DEPT
			,		P00_JREC	=	0
			,		P01_JREC	=	COUNT(DISTINCT NO_EMP)
			,		P02_JREC	=	0

			,		P00_UREC	=	0
			,		P00_LREC	=	0
			,		P00_FREC	=	0
			,		P00_LMON	=	0
			,		P00_FMON	=	0

			,		P01_UREC	=	0
			,		P01_LREC	=	0
			,		P01_FREC	=	0
			,		P01_LMON	=	0
			,		P01_FMON	=	0

			,		P02_UREC	=	0
			,		P02_LREC	=	0
			,		P02_FREC	=	0
			,		P02_LMON	=	0
			,		P02_FMON	=	0

			,		P00_TOTAL	=	0
			,		P01_TOTAL	=	0
			,		P02_TOTAL	=	0

			FROM	DBO.[UFN_GET_ENROLLMENT_WITH_사용인코드_ALL](@P01_LASTDAY)
			GROUP BY CD_DEPT

			UNION ALL
			--전전월 재적
			SELECT	CD_DEPT
			,		P00_JREC	=	0
			,		P01_JREC	=	0
			,		P02_JREC	=	COUNT(DISTINCT NO_EMP)

			,		P00_UREC	=	0
			,		P00_LREC	=	0
			,		P00_FREC	=	0
			,		P00_LMON	=	0
			,		P00_FMON	=	0

			,		P01_UREC	=	0
			,		P01_LREC	=	0
			,		P01_FREC	=	0
			,		P01_LMON	=	0
			,		P01_FMON	=	0

			,		P02_UREC	=	0
			,		P02_LREC	=	0
			,		P02_FREC	=	0
			,		P02_LMON	=	0
			,		P02_FMON	=	0

			,		P00_TOTAL	=	0
			,		P01_TOTAL	=	0
			,		P02_TOTAL	=	0

			FROM	DBO.[UFN_GET_ENROLLMENT_WITH_사용인코드_ALL](@P02_LASTDAY)
			GROUP BY CD_DEPT

			UNION ALL
			--당월 유실적
			SELECT	CD_DEPT
			,		P00_JREC	=	0
			,		P01_JREC	=	0
			,		P02_JREC	=	0

			,		P00_UREC	=	COUNT(DISTINCT NO_EMP)
			,		P00_LREC	=	SUM(LIFE_REC)
			,		P00_FREC	=	SUM(FIRE_REC)
			,		P00_LMON	=	SUM(LIFE_MON)
			,		P00_FMON	=	SUM(FIRE_MON)

			,		P01_UREC	=	0
			,		P01_LREC	=	0
			,		P01_FREC	=	0
			,		P01_LMON	=	0
			,		P01_FMON	=	0

			,		P02_UREC	=	0
			,		P02_LREC	=	0
			,		P02_FREC	=	0
			,		P02_LMON	=	0
			,		P02_FMON	=	0

			,		P00_TOTAL	=	0
			,		P01_TOTAL	=	0
			,		P02_TOTAL	=	0

			FROM	DBO.[UFN_GET_SALES_RESULT_ONLYLONG](@P00_FIRSTDAY, @P00_LASTDAY, '')		U1
			GROUP BY CD_DEPT

			UNION ALL
			--전월 유실적
			SELECT	CD_DEPT
			,		P00_JREC	=	0
			,		P01_JREC	=	0
			,		P02_JREC	=	0

			,		P00_UREC	=	0
			,		P00_LREC	=	0
			,		P00_FREC	=	0
			,		P00_LMON	=	0
			,		P00_FMON	=	0

			,		P01_UREC	=	COUNT(DISTINCT NO_EMP)
			,		P01_LREC	=	SUM(LIFE_REC)
			,		P01_FREC	=	SUM(FIRE_REC)
			,		P01_LMON	=	SUM(LIFE_MON)
			,		P01_FMON	=	SUM(FIRE_MON)

			,		P02_UREC	=	0
			,		P02_LREC	=	0
			,		P02_FREC	=	0
			,		P02_LMON	=	0
			,		P02_FMON	=	0

			,		P00_TOTAL	=	0
			,		P01_TOTAL	=	0
			,		P02_TOTAL	=	0

			FROM	DBO.[UFN_GET_SALES_RESULT_ONLYLONG](@P01_FIRSTDAY, @P01_LASTDAY, '')		U1
			GROUP BY CD_DEPT

			UNION ALL
			--전전월 유실적
			SELECT	CD_DEPT
			,		P00_JREC	=	0
			,		P01_JREC	=	0
			,		P02_JREC	=	0

			,		P00_UREC	=	0
			,		P00_LREC	=	0
			,		P00_FREC	=	0
			,		P00_LMON	=	0
			,		P00_FMON	=	0

			,		P01_UREC	=	0
			,		P01_LREC	=	0
			,		P01_FREC	=	0
			,		P01_LMON	=	0
			,		P01_FMON	=	0

			,		P02_UREC	=	COUNT(DISTINCT NO_EMP)
			,		P02_LREC	=	SUM(LIFE_REC)
			,		P02_FREC	=	SUM(FIRE_REC)
			,		P02_LMON	=	SUM(LIFE_MON)
			,		P02_FMON	=	SUM(FIRE_MON)

			,		P00_TOTAL	=	0
			,		P01_TOTAL	=	0
			,		P02_TOTAL	=	0

			FROM	DBO.[UFN_GET_SALES_RESULT_ONLYLONG](@P02_FIRSTDAY, @P02_LASTDAY, '')		U1
			GROUP BY CD_DEPT

			UNION ALL
			--당월 수수료총액
			SELECT	CD_DEPT		=	PA.CD_BRANCH
			,		P00_JREC	=	0
			,		P01_JREC	=	0
			,		P02_JREC	=	0

			,		P00_UREC	=	0
			,		P00_LREC	=	0
			,		P00_FREC	=	0
			,		P00_LMON	=	0
			,		P00_FMON	=	0

			,		P01_UREC	=	0
			,		P01_LREC	=	0
			,		P01_FREC	=	0
			,		P01_LMON	=	0
			,		P01_FMON	=	0

			,		P02_UREC	=	0
			,		P02_LREC	=	0
			,		P02_FREC	=	0
			,		P02_LMON	=	0
			,		P02_FMON	=	0

			,		P00_TOTAL	=	SUM(PA.PREMIUM_TOTAL)
			,		P01_TOTAL	=	0
			,		P02_TOTAL	=	0

			FROM	BR_DIVISION_PREMIUM_ACCOUNT		PA
					LEFT OUTER JOIN	점포마스터		AC	ON	PA.CD_BRANCH = AC.점포코드
			
			WHERE	PA.ACCYYMM = @P00_MON
			AND		PA.CD_BRANCH <> '0000000001'
			AND		AC.점포영업유무 = 'T'
			GROUP BY PA.CD_BRANCH

			UNION ALL
			--전월 수수료총액
			SELECT	CD_DEPT		=	PA.CD_BRANCH
			,		P00_JREC	=	0
			,		P01_JREC	=	0
			,		P02_JREC	=	0

			,		P00_UREC	=	0
			,		P00_LREC	=	0
			,		P00_FREC	=	0
			,		P00_LMON	=	0
			,		P00_FMON	=	0

			,		P01_UREC	=	0
			,		P01_LREC	=	0
			,		P01_FREC	=	0
			,		P01_LMON	=	0
			,		P01_FMON	=	0

			,		P02_UREC	=	0
			,		P02_LREC	=	0
			,		P02_FREC	=	0
			,		P02_LMON	=	0
			,		P02_FMON	=	0

			,		P00_TOTAL	=	0
			,		P01_TOTAL	=	SUM(PA.PREMIUM_TOTAL)
			,		P02_TOTAL	=	0

			FROM	BR_DIVISION_PREMIUM_ACCOUNT		PA
					LEFT OUTER JOIN	점포마스터 AC	ON	PA.CD_BRANCH = AC.점포코드

			WHERE	PA.ACCYYMM = @P01_MON
			AND		PA.CD_BRANCH <> '0000000001'
			AND		AC.점포영업유무 = 'T'
			GROUP BY PA.CD_BRANCH

			UNION ALL
			--전전월 수수료총액
			SELECT	CD_DEPT		=	PA.CD_BRANCH
			,		P00_JREC	=	0
			,		P01_JREC	=	0
			,		P02_JREC	=	0

			,		P00_UREC	=	0
			,		P00_LREC	=	0
			,		P00_FREC	=	0
			,		P00_LMON	=	0
			,		P00_FMON	=	0

			,		P01_UREC	=	0
			,		P01_LREC	=	0
			,		P01_FREC	=	0
			,		P01_LMON	=	0
			,		P01_FMON	=	0

			,		P02_UREC	=	0
			,		P02_LREC	=	0
			,		P02_FREC	=	0
			,		P02_LMON	=	0
			,		P02_FMON	=	0

			,		P00_TOTAL	=	0
			,		P01_TOTAL	=	0
			,		P02_TOTAL	=	SUM(PA.PREMIUM_TOTAL)

			FROM	BR_DIVISION_PREMIUM_ACCOUNT		PA
					LEFT OUTER JOIN	점포마스터 AC	ON	PA.CD_BRANCH = AC.점포코드
			
			WHERE	PA.ACCYYMM = @P02_MON
			AND		PA.CD_BRANCH <> '0000000001'
			AND		AC.점포영업유무 = 'T'
			GROUP BY PA.CD_BRANCH
			)								RD
			
	LEFT OUTER JOIN 점포마스터V			CD ON RD.CD_DEPT = CD.점포코드

	--WHERE	LEFT(RD.CD_DEPT, 4) NOT IN ('A000','A001','A904')
	--AND		AC.YN_LEASEDISPLAY = 'T'

	WHERE RD.CD_DEPT IS NOT NULL --  점포코드 IS NOT NULL 이유: [UFN_GET_SALES_RESULT_ONLYLONG] 테이블함수에서 NULL나옴...
	AND	  CD.본부 <> '0000000010' 

	GROUP BY RD.CD_DEPT, CD.본부, CD.본부명, CD.지사, CD.지사명, CD.지점, CD.지점명, CD.순서3

	/************************************************************************************************************************************************************************************
	  1. 회사계....레벨=0, 순서=0
	*************************************************************************************************************************************************************************************/	
	INSERT INTO #TEMP_최종결과
	SELECT	''											AS 점포코드			
	,		''											AS 본부                
	,		'회사계'									AS 본부명              
	,		''											AS 지사                
	,		CONVERT(varchar(100),COUNT(DISTINCT 지사))  AS 지사명              
	,		''											AS 지점                
	,		CONVERT(varchar(100),COUNT(DISTINCT 지점))  AS 지점명              
	,		0											AS 순서                
	,		0											AS 레벨                
								 
	,		''											AS 점포구분			
	,		''											AS 개설일자			
							 
	,		0											AS 개설차월			
								 
	,		SUM(당월_재적)								AS 당월_재적			
	,		SUM(전월_재적)								AS 전월_재적			
	,		SUM(전전월_재적)							AS 전전월_재적	
	,		FLOOR(CASE	WHEN MAX(개설차월) <= 1 THEN SUM(당월_재적)
						WHEN MAX(개설차월) = 2  THEN SUM(당월_재적 + 전월_재적) / 2
						WHEN MAX(개설차월) >= 3 THEN SUM(당월_재적 + 전월_재적 + 전전월_재적) / 3 END) AS 직3평균_재적
		 					 
	,		SUM(당월_유실적)							AS 당월_유실적			
	,		SUM(전월_유실적)							AS 전월_유실적			
	,		SUM(전전월_유실적) 							AS 전전월_유실적
	,		FLOOR(CASE	WHEN MAX(개설차월) <= 1 THEN SUM(당월_유실적)
						WHEN MAX(개설차월) = 2  THEN SUM(당월_유실적 + 전월_유실적) / 2
						WHEN MAX(개설차월) >= 3 THEN SUM(당월_유실적 + 전월_유실적 + 전전월_유실적) / 3 END) AS 직3평균_유실적 		

	,		SUM(당월_생보건수 + 당월_손보건수)			AS 당월_총건수 		
	,		SUM(전월_생보건수 + 전월_손보건수)			AS 전월_총건수			
	,		SUM(전전월_생보건수 + 전전월_손보건수)		AS 전전월_총건수		
	,		FLOOR(CASE	WHEN MAX(개설차월) <= 1 THEN SUM(당월_생보건수 + 당월_손보건수)
						WHEN MAX(개설차월) = 2  THEN SUM(당월_생보건수 + 당월_손보건수 + 전월_생보건수 + 전월_손보건수) / 2
						WHEN MAX(개설차월) >= 3 THEN SUM(당월_생보건수 + 당월_손보건수 + 전월_생보건수 + 전월_손보건수 + 전전월_생보건수 + 전전월_손보건수) / 3 END) AS 직3평균_총건수
 	
								
	,		SUM(당월_생보건수)	 						AS 당월_생보건수 		
	,		SUM(전월_생보건수)							AS 전월_생보건수		
	,		SUM(전전월_생보건수)						AS 전전월_생보건수	
	,		FLOOR(CASE	WHEN MAX(개설차월) <= 1 THEN SUM(당월_생보건수)
						WHEN MAX(개설차월) = 2  THEN SUM(당월_생보건수 + 전월_생보건수) / 2
						WHEN MAX(개설차월) >= 3 THEN SUM(당월_생보건수 + 전월_생보건수 + 전전월_생보건수) / 3 END) AS 직3평균_생보건수	
	 
	,		SUM(당월_손보건수)							AS 당월_손보건수		
	,		SUM(전월_손보건수)							AS 전월_손보건수		
	,		SUM(전전월_손보건수)						AS 전전월_손보건수	
	,		FLOOR(CASE	WHEN MAX(개설차월) <= 1 THEN SUM(당월_손보건수)
						WHEN MAX(개설차월) = 2  THEN SUM(당월_손보건수 + 전월_손보건수) / 2
						WHEN MAX(개설차월) >= 3 THEN SUM(당월_손보건수 + 전월_손보건수 + 전전월_손보건수) / 3 END) AS 직3평균_손보건수	

	,		SUM(당월_생보월납P + 당월_손보월납P)		AS 당월_총월납P		
	,		SUM(전월_생보월납P + 전월_손보월납P)		AS 전월_총월납P		
	,		SUM(전전월_생보월납P + 전전월_손보월납P)	AS 전전월_총월납P		
	,		FLOOR(CASE	WHEN MAX(개설차월) <= 1 THEN SUM(당월_생보월납P + 당월_손보월납P)
						WHEN MAX(개설차월) = 2  THEN SUM(당월_생보월납P + 당월_손보월납P + 전월_생보월납P + 전월_손보월납P) / 2
						WHEN MAX(개설차월) >= 3 THEN SUM(당월_생보월납P + 당월_손보월납P + 전월_생보월납P + 전월_손보월납P + 전전월_생보월납P + 전전월_손보월납P) / 3 END) AS 직3평균_총월납P
	 						 
	,		SUM(당월_생보월납P)							AS 당월_생보월납P		
	,		SUM(전월_생보월납P)							AS 전월_생보월납P		
	,		SUM(전전월_생보월납P)						AS 전전월_생보월납P	
	,		FLOOR(CASE	WHEN MAX(개설차월) <= 1 THEN SUM(당월_생보월납P)
						WHEN MAX(개설차월) = 2  THEN SUM(당월_생보월납P + 전월_생보월납P) / 2
						WHEN MAX(개설차월) >= 3 THEN SUM(당월_생보월납P + 전월_생보월납P + 전전월_생보월납P) / 3 END) AS 직3평균_생보월납P
	 			 
	,		SUM(당월_손보월납P)							AS 당월_손보월납P		
	,		SUM(전월_손보월납P)							AS 전월_손보월납P		
	,		SUM(전전월_손보월납P)						AS 전전월_손보월납P	
	,		FLOOR(CASE	WHEN MAX(개설차월) <= 1 THEN SUM(당월_손보월납P)
						WHEN MAX(개설차월) = 2  THEN SUM(당월_손보월납P + 전월_손보월납P) / 2
						WHEN MAX(개설차월) >= 3 THEN SUM(당월_손보월납P + 전월_손보월납P + 전전월_손보월납P) / 3 END) AS 직3평균_손보월납P
	 					 
	,		SUM(당월_총수수료)							AS 당월_총수수료		
	,		SUM(전월_총수수료)							AS 전월_총수수료		
	,		SUM(전전월_총수수료)						AS 전전월_총수수료		
	,		FLOOR(CASE	WHEN MAX(개설차월) <= 1 THEN SUM(당월_총수수료)
						WHEN MAX(개설차월) = 2  THEN SUM(당월_총수수료 + 전월_총수수료) / 2
						WHEN MAX(개설차월) >= 3 THEN SUM(당월_총수수료 + 전월_총수수료 + 전전월_총수수료) / 3 END) AS 직3평균_총수수료	
	 

	FROM	#TEMP_기본자료

 
	/************************************************************************************************************************************************************************************
	  2. 본부계....레벨=1
	*************************************************************************************************************************************************************************************/	
	INSERT INTO #TEMP_최종결과
	SELECT	본부										AS 점포코드			
	,		본부										AS 본부                
	,		본부명										AS 본부명              
	,		''											AS 지사                
	,		CONVERT(varchar(100),COUNT(DISTINCT 지사))  AS 지사명              
	,		''										AS 지점                
	,		CONVERT(varchar(100),COUNT(DISTINCT 지점))  AS 지점명              
	,		0											AS 순서                
	,		1											AS 레벨                
								 
	,		''											AS 점포구분			
	,		''											AS 개설일자			
							 
	,		0											AS 개설차월			
								 
	,		SUM(당월_재적)								AS 당월_재적			
	,		SUM(전월_재적)								AS 전월_재적			
	,		SUM(전전월_재적)							AS 전전월_재적	
	,		FLOOR(CASE	WHEN MAX(개설차월) <= 1 THEN SUM(당월_재적)
						WHEN MAX(개설차월) = 2  THEN SUM(당월_재적 + 전월_재적) / 2
						WHEN MAX(개설차월) >= 3 THEN SUM(당월_재적 + 전월_재적 + 전전월_재적) / 3 END) AS 직3평균_재적
		 					 
	,		SUM(당월_유실적)							AS 당월_유실적			
	,		SUM(전월_유실적)							AS 전월_유실적			
	,		SUM(전전월_유실적) 							AS 전전월_유실적
	,		FLOOR(CASE	WHEN MAX(개설차월) <= 1 THEN SUM(당월_유실적)
						WHEN MAX(개설차월) = 2  THEN SUM(당월_유실적 + 전월_유실적) / 2
						WHEN MAX(개설차월) >= 3 THEN SUM(당월_유실적 + 전월_유실적 + 전전월_유실적) / 3 END) AS 직3평균_유실적 		

	,		SUM(당월_생보건수 + 당월_손보건수)			AS 당월_총건수 		
	,		SUM(전월_생보건수 + 전월_손보건수)			AS 전월_총건수			
	,		SUM(전전월_생보건수 + 전전월_손보건수)		AS 전전월_총건수		
	,		FLOOR(CASE	WHEN MAX(개설차월) <= 1 THEN SUM(당월_생보건수 + 당월_손보건수)
						WHEN MAX(개설차월) = 2  THEN SUM(당월_생보건수 + 당월_손보건수 + 전월_생보건수 + 전월_손보건수) / 2
						WHEN MAX(개설차월) >= 3 THEN SUM(당월_생보건수 + 당월_손보건수 + 전월_생보건수 + 전월_손보건수 + 전전월_생보건수 + 전전월_손보건수) / 3 END) AS 직3평균_총건수
 	
								
	,		SUM(당월_생보건수)	 						AS 당월_생보건수 		
	,		SUM(전월_생보건수)							AS 전월_생보건수		
	,		SUM(전전월_생보건수)						AS 전전월_생보건수	
	,		FLOOR(CASE	WHEN MAX(개설차월) <= 1 THEN SUM(당월_생보건수)
						WHEN MAX(개설차월) = 2  THEN SUM(당월_생보건수 + 전월_생보건수) / 2
						WHEN MAX(개설차월) >= 3 THEN SUM(당월_생보건수 + 전월_생보건수 + 전전월_생보건수) / 3 END) AS 직3평균_생보건수	
	 
	,		SUM(당월_손보건수)							AS 당월_손보건수		
	,		SUM(전월_손보건수)							AS 전월_손보건수		
	,		SUM(전전월_손보건수)						AS 전전월_손보건수	
	,		FLOOR(CASE	WHEN MAX(개설차월) <= 1 THEN SUM(당월_손보건수)
						WHEN MAX(개설차월) = 2  THEN SUM(당월_손보건수 + 전월_손보건수) / 2
						WHEN MAX(개설차월) >= 3 THEN SUM(당월_손보건수 + 전월_손보건수 + 전전월_손보건수) / 3 END) AS 직3평균_손보건수	

	,		SUM(당월_생보월납P + 당월_손보월납P)		AS 당월_총월납P		
	,		SUM(전월_생보월납P + 전월_손보월납P)		AS 전월_총월납P		
	,		SUM(전전월_생보월납P + 전전월_손보월납P)	AS 전전월_총월납P		
	,		FLOOR(CASE	WHEN MAX(개설차월) <= 1 THEN SUM(당월_생보월납P + 당월_손보월납P)
						WHEN MAX(개설차월) = 2  THEN SUM(당월_생보월납P + 당월_손보월납P + 전월_생보월납P + 전월_손보월납P) / 2
						WHEN MAX(개설차월) >= 3 THEN SUM(당월_생보월납P + 당월_손보월납P + 전월_생보월납P + 전월_손보월납P + 전전월_생보월납P + 전전월_손보월납P) / 3 END) AS 직3평균_총월납P
	 						 
	,		SUM(당월_생보월납P)							AS 당월_생보월납P		
	,		SUM(전월_생보월납P)							AS 전월_생보월납P		
	,		SUM(전전월_생보월납P)						AS 전전월_생보월납P	
	,		FLOOR(CASE	WHEN MAX(개설차월) <= 1 THEN SUM(당월_생보월납P)
						WHEN MAX(개설차월) = 2  THEN SUM(당월_생보월납P + 전월_생보월납P) / 2
						WHEN MAX(개설차월) >= 3 THEN SUM(당월_생보월납P + 전월_생보월납P + 전전월_생보월납P) / 3 END) AS 직3평균_생보월납P
	 			 
	,		SUM(당월_손보월납P)							AS 당월_손보월납P		
	,		SUM(전월_손보월납P)							AS 전월_손보월납P		
	,		SUM(전전월_손보월납P)						AS 전전월_손보월납P	
	,		FLOOR(CASE	WHEN MAX(개설차월) <= 1 THEN SUM(당월_손보월납P)
						WHEN MAX(개설차월) = 2  THEN SUM(당월_손보월납P + 전월_손보월납P) / 2
						WHEN MAX(개설차월) >= 3 THEN SUM(당월_손보월납P + 전월_손보월납P + 전전월_손보월납P) / 3 END) AS 직3평균_손보월납P
	 					 
	,		SUM(당월_총수수료)							AS 당월_총수수료		
	,		SUM(전월_총수수료)							AS 전월_총수수료		
	,		SUM(전전월_총수수료)						AS 전전월_총수수료		
	,		FLOOR(CASE	WHEN MAX(개설차월) <= 1 THEN SUM(당월_총수수료)
						WHEN MAX(개설차월) = 2  THEN SUM(당월_총수수료 + 전월_총수수료) / 2
						WHEN MAX(개설차월) >= 3 THEN SUM(당월_총수수료 + 전월_총수수료 + 전전월_총수수료) / 3 END) AS 직3평균_총수수료	
	 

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
	SELECT	지사										AS 점포코드			
	,		본부										AS 본부                
	,		본부명										AS 본부명              
	,		지사										AS 지사                
	,		지사명										AS 지사명              
	,		''											AS 지점                
	,		CONVERT(varchar(100),COUNT(DISTINCT 지점))  AS 지점명              
	,		0											AS 순서                
	,		2											AS 레벨                
								 
	,		''											AS 점포구분			
	,		''											AS 개설일자			
							 
	,		0											AS 개설차월			
								 
	,		SUM(당월_재적)								AS 당월_재적			
	,		SUM(전월_재적)								AS 전월_재적			
	,		SUM(전전월_재적)							AS 전전월_재적	
	,		FLOOR(CASE	WHEN MAX(개설차월) <= 1 THEN SUM(당월_재적)
						WHEN MAX(개설차월) = 2  THEN SUM(당월_재적 + 전월_재적) / 2
						WHEN MAX(개설차월) >= 3 THEN SUM(당월_재적 + 전월_재적 + 전전월_재적) / 3 END) AS 직3평균_재적
		 					 
	,		SUM(당월_유실적)							AS 당월_유실적			
	,		SUM(전월_유실적)							AS 전월_유실적			
	,		SUM(전전월_유실적) 							AS 전전월_유실적
	,		FLOOR(CASE	WHEN MAX(개설차월) <= 1 THEN SUM(당월_유실적)
						WHEN MAX(개설차월) = 2  THEN SUM(당월_유실적 + 전월_유실적) / 2
						WHEN MAX(개설차월) >= 3 THEN SUM(당월_유실적 + 전월_유실적 + 전전월_유실적) / 3 END) AS 직3평균_유실적 		

	,		SUM(당월_생보건수 + 당월_손보건수)			AS 당월_총건수 		
	,		SUM(전월_생보건수 + 전월_손보건수)			AS 전월_총건수			
	,		SUM(전전월_생보건수 + 전전월_손보건수)		AS 전전월_총건수		
	,		FLOOR(CASE	WHEN MAX(개설차월) <= 1 THEN SUM(당월_생보건수 + 당월_손보건수)
						WHEN MAX(개설차월) = 2  THEN SUM(당월_생보건수 + 당월_손보건수 + 전월_생보건수 + 전월_손보건수) / 2
						WHEN MAX(개설차월) >= 3 THEN SUM(당월_생보건수 + 당월_손보건수 + 전월_생보건수 + 전월_손보건수 + 전전월_생보건수 + 전전월_손보건수) / 3 END) AS 직3평균_총건수
 	
								
	,		SUM(당월_생보건수)	 						AS 당월_생보건수 		
	,		SUM(전월_생보건수)							AS 전월_생보건수		
	,		SUM(전전월_생보건수)						AS 전전월_생보건수	
	,		FLOOR(CASE	WHEN MAX(개설차월) <= 1 THEN SUM(당월_생보건수)
						WHEN MAX(개설차월) = 2  THEN SUM(당월_생보건수 + 전월_생보건수) / 2
						WHEN MAX(개설차월) >= 3 THEN SUM(당월_생보건수 + 전월_생보건수 + 전전월_생보건수) / 3 END) AS 직3평균_생보건수	
	 
	,		SUM(당월_손보건수)							AS 당월_손보건수		
	,		SUM(전월_손보건수)							AS 전월_손보건수		
	,		SUM(전전월_손보건수)						AS 전전월_손보건수	
	,		FLOOR(CASE	WHEN MAX(개설차월) <= 1 THEN SUM(당월_손보건수)
						WHEN MAX(개설차월) = 2  THEN SUM(당월_손보건수 + 전월_손보건수) / 2
						WHEN MAX(개설차월) >= 3 THEN SUM(당월_손보건수 + 전월_손보건수 + 전전월_손보건수) / 3 END) AS 직3평균_손보건수	

	,		SUM(당월_생보월납P + 당월_손보월납P)		AS 당월_총월납P		
	,		SUM(전월_생보월납P + 전월_손보월납P)		AS 전월_총월납P		
	,		SUM(전전월_생보월납P + 전전월_손보월납P)	AS 전전월_총월납P		
	,		FLOOR(CASE	WHEN MAX(개설차월) <= 1 THEN SUM(당월_생보월납P + 당월_손보월납P)
						WHEN MAX(개설차월) = 2  THEN SUM(당월_생보월납P + 당월_손보월납P + 전월_생보월납P + 전월_손보월납P) / 2
						WHEN MAX(개설차월) >= 3 THEN SUM(당월_생보월납P + 당월_손보월납P + 전월_생보월납P + 전월_손보월납P + 전전월_생보월납P + 전전월_손보월납P) / 3 END) AS 직3평균_총월납P
	 						 
	,		SUM(당월_생보월납P)							AS 당월_생보월납P		
	,		SUM(전월_생보월납P)							AS 전월_생보월납P		
	,		SUM(전전월_생보월납P)						AS 전전월_생보월납P	
	,		FLOOR(CASE	WHEN MAX(개설차월) <= 1 THEN SUM(당월_생보월납P)
						WHEN MAX(개설차월) = 2  THEN SUM(당월_생보월납P + 전월_생보월납P) / 2
						WHEN MAX(개설차월) >= 3 THEN SUM(당월_생보월납P + 전월_생보월납P + 전전월_생보월납P) / 3 END) AS 직3평균_생보월납P
	 			 
	,		SUM(당월_손보월납P)							AS 당월_손보월납P		
	,		SUM(전월_손보월납P)							AS 전월_손보월납P		
	,		SUM(전전월_손보월납P)						AS 전전월_손보월납P	
	,		FLOOR(CASE	WHEN MAX(개설차월) <= 1 THEN SUM(당월_손보월납P)
						WHEN MAX(개설차월) = 2  THEN SUM(당월_손보월납P + 전월_손보월납P) / 2
						WHEN MAX(개설차월) >= 3 THEN SUM(당월_손보월납P + 전월_손보월납P + 전전월_손보월납P) / 3 END) AS 직3평균_손보월납P
	 					 
	,		SUM(당월_총수수료)							AS 당월_총수수료		
	,		SUM(전월_총수수료)							AS 전월_총수수료		
	,		SUM(전전월_총수수료)						AS 전전월_총수수료		
	,		FLOOR(CASE	WHEN MAX(개설차월) <= 1 THEN SUM(당월_총수수료)
						WHEN MAX(개설차월) = 2  THEN SUM(당월_총수수료 + 전월_총수수료) / 2
						WHEN MAX(개설차월) >= 3 THEN SUM(당월_총수수료 + 전월_총수수료 + 전전월_총수수료) / 3 END) AS 직3평균_총수수료	
	 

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
	  4. 지점 레벨=3
	*************************************************************************************************************************************************************************************/	
	INSERT INTO #TEMP_최종결과
	SELECT	A.점포코드							 
	,		A.본부								 
	,		A.본부명								 
	,		A.지사								 
	,		A.지사명								 
	,		A.지점								 
	,		A.지점명								 
	,		MAX(A.순서3)								 
	,		MAX(A.레벨)								 
								 				 
	,		MAX(A.점포구분)							 
	,		MAX(A.개설일자)							 
			 
	,		MAX(A.개설차월)			
				 
	,		MAX(당월_재적)			
	,		MAX(전월_재적)			
	,		MAX(전전월_재적)			
	,		FLOOR(CASE	WHEN MAX(개설차월) <= 1 THEN SUM(당월_재적)
						WHEN MAX(개설차월) = 2  THEN SUM(당월_재적 + 전월_재적) / 2
						WHEN MAX(개설차월) >= 3 THEN SUM(당월_재적 + 전월_재적 + 전전월_재적) / 3 END) AS 직3평균_재적		
	
	,		MAX(당월_유실적)			
	,		MAX(전월_유실적)			
	,		MAX(전전월_유실적) 		
	,		FLOOR(CASE	WHEN MAX(개설차월) <= 1 THEN SUM(당월_유실적)
						WHEN MAX(개설차월) = 2  THEN SUM(당월_유실적 + 전월_유실적) / 2
						WHEN MAX(개설차월) >= 3 THEN SUM(당월_유실적 + 전월_유실적 + 전전월_유실적) / 3 END) AS 직3평균_유실적		
	
	,		SUM(당월_생보건수 + 당월_손보건수)		AS 당월_총건수 		
	,		SUM(전월_생보건수 + 전월_손보건수)		AS 전월_총건수			
	,		SUM(전전월_생보건수 + 전전월_손보건수)	AS 전전월_총건수		
	,		FLOOR(CASE	WHEN MAX(개설차월) <= 1 THEN SUM(당월_생보건수 + 당월_손보건수)
						WHEN MAX(개설차월) = 2  THEN SUM(당월_생보건수 + 당월_손보건수 + 전월_생보건수 + 전월_손보건수) / 2
						WHEN MAX(개설차월) >= 3 THEN SUM(당월_생보건수 + 당월_손보건수 + 전월_생보건수 + 전월_손보건수 + 전전월_생보건수 + 전전월_손보건수) / 3 END) AS 직3평균_총건수		
	
	,		MAX(당월_생보건수) 		
	,		MAX(전월_생보건수)		
	,		MAX(전전월_생보건수)		
	,		FLOOR(CASE	WHEN MAX(개설차월) <= 1 THEN SUM(당월_생보건수)
						WHEN MAX(개설차월) = 2  THEN SUM(당월_생보건수 + 전월_생보건수) / 2
						WHEN MAX(개설차월) >= 3 THEN SUM(당월_생보건수 + 전월_생보건수 + 전전월_생보건수) / 3 END) AS 직3평균_생보건수	
	
	,		MAX(당월_손보건수)		
	,		MAX(전월_손보건수)		
	,		MAX(전전월_손보건수)		
	,		FLOOR(CASE	WHEN MAX(개설차월) <= 1 THEN SUM(당월_손보건수)
						WHEN MAX(개설차월) = 2  THEN SUM(당월_손보건수 + 전월_손보건수) / 2
						WHEN MAX(개설차월) >= 3 THEN SUM(당월_손보건수 + 전월_손보건수 + 전전월_손보건수) / 3 END) AS 직3평균_손보건수	
	
	,		SUM(당월_생보월납P + 당월_손보월납P)		AS 당월_총월납P		
	,		SUM(전월_생보월납P + 전월_손보월납P)		AS 전월_총월납P		
	,		SUM(전전월_생보월납P + 전전월_손보월납P)	AS 전전월_총월납P		
	,		FLOOR(CASE	WHEN MAX(개설차월) <= 1 THEN SUM(당월_생보월납P + 당월_손보월납P)
						WHEN MAX(개설차월) = 2  THEN SUM(당월_생보월납P + 당월_손보월납P + 전월_생보월납P + 전월_손보월납P) / 2
						WHEN MAX(개설차월) >= 3 THEN SUM(당월_생보월납P + 당월_손보월납P + 전월_생보월납P + 전월_손보월납P + 전전월_생보월납P + 전전월_손보월납P) / 3 END) AS 직3평균_총월납P		
	 
	,		MAX(당월_생보월납P)		
	,		MAX(전월_생보월납P)		
	,		MAX(전전월_생보월납P)	
	,		FLOOR(CASE	WHEN MAX(개설차월) <= 1 THEN SUM(당월_생보월납P)
						WHEN MAX(개설차월) = 2  THEN SUM(당월_생보월납P + 전월_생보월납P) / 2
						WHEN MAX(개설차월) >= 3 THEN SUM(당월_생보월납P + 전월_생보월납P + 전전월_생보월납P) / 3 END) AS 직3평균_생보월납P	
	
	,		MAX(당월_손보월납P)		
	,		MAX(전월_손보월납P)		
	,		MAX(전전월_손보월납P)	
	,		FLOOR(CASE	WHEN MAX(개설차월) <= 1 THEN SUM(당월_손보월납P)
						WHEN MAX(개설차월) = 2  THEN SUM(당월_손보월납P + 전월_손보월납P) / 2
						WHEN MAX(개설차월) >= 3 THEN SUM(당월_손보월납P + 전월_손보월납P + 전전월_손보월납P) / 3 END) AS 직3평균_손보월납P	
	 
	,		MAX(당월_총수수료)		
	,		MAX(전월_총수수료)		
	,		MAX(전전월_총수수료)		
	,		FLOOR(CASE	WHEN MAX(개설차월) <= 1 THEN SUM(당월_총수수료)
						WHEN MAX(개설차월) = 2  THEN SUM(당월_총수수료 + 전월_총수수료) / 2
						WHEN MAX(개설차월) >= 3 THEN SUM(당월_총수수료 + 전월_총수수료 + 전전월_총수수료) / 3 END) AS 직3평균_총수수료
	 

	FROM	#TEMP_기본자료 A INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) B ON A.점포코드 = B.점포코드

	WHERE	개설차월 BETWEEN @시작차월 AND @종료차월

	GROUP BY A.점포코드, A.본부, A.본부명, A.지사, A.지사명, A.지점, A.지점명

	/************************************************************************************************************************************************************************************
	  6.최종결과
	*************************************************************************************************************************************************************************************/	

	SELECT	(CASE WHEN A.레벨 = 3 THEN CONVERT(VARCHAR(MAX),(ROW_NUMBER() OVER(PARTITION BY 레벨 ORDER BY 순서))) ELSE '' END) AS [NO]
	,		A.점포코드			
	,		A.본부                
	,		A.본부명              
	,		A.지사                
	,		A.지사명              
	,		A.지점                
	,		A.지점명              
	,		A.순서                
	,		A.레벨                

	,		ISNULL(B.NM_CODE,'') AS 점포구분			
	,		A.개설일자			

	,		A.개설차월			

	,		A.당월_재적			
	,		A.전월_재적			
	,		A.전전월_재적			
	,		A.직3평균_재적		

	,		A.당월_유실적			
	,		A.전월_유실적			
	,		A.전전월_유실적 		
	,		A.직3평균_유실적		

	,		A.당월_총건수 		
	,		A.전월_총건수			
	,		A.전전월_총건수		
	,		A.직3평균_총건수		

	,		A.당월_생보건수 		
	,		A.전월_생보건수		
	,		A.전전월_생보건수		
	,		A.직3평균_생보건수	

	,		A.당월_손보건수		
	,		A.전월_손보건수		
	,		A.전전월_손보건수		
	,		A.직3평균_손보건수	

	,		A.당월_총월납P		
	,		A.전월_총월납P		
	,		A.전전월_총월납P		
	,		A.직3평균_총월납P		
	 
	,		A.당월_생보월납P		
	,		A.전월_생보월납P		
	,		A.전전월_생보월납P	
	,		A.직3평균_생보월납P	

	,		A.당월_손보월납P		
	,		A.전월_손보월납P		
	,		A.전전월_손보월납P	
	,		A.직3평균_손보월납P	
	 
	,		A.당월_총수수료		
	,		A.전월_총수수료		
	,		A.전전월_총수수료		
	,		A.직3평균_총수수료	

	FROM #TEMP_최종결과 A LEFT OUTER JOIN SY_HRCODE B ON B.CL_CODE = 'IS21' AND A.점포구분 = B.CD_CODE
		
	ORDER BY 순서, 레벨
	 		 
END

