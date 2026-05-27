-- =============================================
-- Author:		S.H.J
-- Create date: 2016.10.21
-- Description:	점포별 목표달성 현황

-- EXEC P_NewContactGoalList_점포별목표달성현황 '0000000001','20151001','20151031','201510'
-- =============================================
CREATE PROCEDURE [dbo].[P_NewContactGoalList_점포별목표달성현황]
@점포코드		AS NVARCHAR(10)
, @시작일자		AS NVARCHAR(8)
, @종료일자		AS NVARCHAR(8)
, @목표년월		AS NVARCHAR(6)

AS

DECLARE	@ISRCORPCD		AS NVARCHAR(10)
,		@S_YYMM0		AS NVARCHAR(6)

;
BEGIN

	SET NOCOUNT ON;

	SET @S_YYMM0 = SUBSTRING(@시작일자,1,6)
	
	/************************************************************************************************************************************************************************************
	  0.집계성 테이블
	*************************************************************************************************************************************************************************************/
	CREATE TABLE #TEMP_최종결과(
	 	점포코드					VARCHAR(10)
	,   본부						VARCHAR(10)
	,	본부명						VARCHAR(100)
	,	지사						VARCHAR(10)
	,	지사명						VARCHAR(100)
	,	지점						VARCHAR(10)
	,	지점명						VARCHAR(100)
	,   순서1						INT 
	,	레벨						INT 
	,   순서2						BIGINT
	 
	,	총계_실적					NUMERIC(18,0)
	,	총계_당월목표				NUMERIC(18,0)					 
	,	총계_달성률					NUMERIC(18,2)
 
	,	생보계_실적					NUMERIC(18,0)					 
	,	생보계_당월목표				NUMERIC(18,0)
	,	생보계_달성률				NUMERIC(18,2)

	,	손보계_실적					NUMERIC(18,0)					 
	,	손보계_당월목표				NUMERIC(18,0)
	,	손보계_달성률				NUMERIC(18,2)
	 
	,	교보생명_실적				NUMERIC(18,0)					 
	,	교보생명_당월목표			NUMERIC(18,0)
	,	교보생명_달성률				NUMERIC(18,2)

	,	동부생명_실적				NUMERIC(18,0)					 
	,	동부생명_당월목표			NUMERIC(18,0)
	,	동부생명_달성률				NUMERIC(18,2)

	,	동양생명_실적				NUMERIC(18,0)					 
	,	동양생명_당월목표			NUMERIC(18,0)
	,	동양생명_달성률				NUMERIC(18,2)

	,	흥국생명_실적				NUMERIC(18,0)					 
	,	흥국생명_당월목표			NUMERIC(18,0)
	,	흥국생명_달성률				NUMERIC(18,2)

	,	KDB생명_실적				NUMERIC(18,0)					 
	,	KDB생명_당월목표			NUMERIC(18,0)
	,	KDB생명_달성률				NUMERIC(18,2)

	,	미래에셋_실적				NUMERIC(18,0)					 
	,	미래에셋_당월목표			NUMERIC(18,0)
	,	미래에셋_달성률				NUMERIC(18,2)

	,	한화생명_실적				NUMERIC(18,0)					 
	,	한화생명_당월목표			NUMERIC(18,0)
	,	한화생명_달성률				NUMERIC(18,2)

	,	삼성생명_실적				NUMERIC(18,0)					 
	,	삼성생명_당월목표			NUMERIC(18,0)
	,	삼성생명_달성률				NUMERIC(18,2)

	,	AIA생명_실적				NUMERIC(18,0)					 
	,	AIA생명_당월목표			NUMERIC(18,0)
	,	AIA생명_달성률				NUMERIC(18,2)

	,	알리안츠생명_실적			NUMERIC(18,0)					 
	,	알리안츠생명_당월목표		NUMERIC(18,0)
	,	알리안츠생명_달성률			NUMERIC(18,2)

	,	신한생명_실적				NUMERIC(18,0)					 
	,	신한생명_당월목표			NUMERIC(18,0)
	,	신한생명_달성률				NUMERIC(18,2)

	,	메트라이프생명_실적			NUMERIC(18,0)					 
	,	메트라이프생명_당월목표		NUMERIC(18,0)
	,	메트라이프생명_달성률		NUMERIC(18,2)

	,	DGB생명_실적				NUMERIC(18,0)					 
	,	DGB생명_당월목표			NUMERIC(18,0)
	,	DGB생명_달성률				NUMERIC(18,2)

	,	라이나생명_실적				NUMERIC(18,0)					 
	,	라이나생명_당월목표			NUMERIC(18,0)
	,	라이나생명_달성률			NUMERIC(18,2)

	,	PCA생명_실적				NUMERIC(18,0)					 
	,	PCA생명_당월목표			NUMERIC(18,0)
	,	PCA생명_달성률				NUMERIC(18,2)

	,	농협생명_실적				NUMERIC(18,0)					 
	,	농협생명_당월목표			NUMERIC(18,0)
	,	농협생명_달성률				NUMERIC(18,2)

	,	현대라이프_실적				NUMERIC(18,0)					 
	,	현대라이프_당월목표			NUMERIC(18,0)
	,	현대라이프_달성률			NUMERIC(18,2)

	,	ING생명_실적				NUMERIC(18,0)					 
	,	ING생명_당월목표			NUMERIC(18,0)
	,	ING생명_달성률				NUMERIC(18,2)

	,	KB생명_실적					NUMERIC(18,0)					 
	,	KB생명_당월목표				NUMERIC(18,0)
	,	KB생명_달성률				NUMERIC(18,2)

	,	KB손보_실적					NUMERIC(18,0)					 
	,	KB손보_당월목표				NUMERIC(18,0)
	,	KB손보_달성률				NUMERIC(18,2)

	,	동부화재_실적				NUMERIC(18,0)					 
	,	동부화재_당월목표			NUMERIC(18,0)
	,	동부화재_달성률				NUMERIC(18,2)

	,	MG손보_실적					NUMERIC(18,0)					 
	,	MG손보_당월목표				NUMERIC(18,0)
	,	MG손보_달성률				NUMERIC(18,2)

	,	AIG손보_실적				NUMERIC(18,0)					 
	,	AIG손보_당월목표			NUMERIC(18,0)
	,	AIG손보_달성률				NUMERIC(18,2)

	,	메리츠화재_실적				NUMERIC(18,0)					 
	,	메리츠화재_당월목표			NUMERIC(18,0)
	,	메리츠화재_달성률			NUMERIC(18,2)

	,	한화손보_실적				NUMERIC(18,0)					 
	,	한화손보_당월목표			NUMERIC(18,0)
	,	한화손보_달성률				NUMERIC(18,2)

	,	현대해상_실적				NUMERIC(18,0)					 
	,	현대해상_당월목표			NUMERIC(18,0)
	,	현대해상_달성률				NUMERIC(18,2)

	,	흥국화재_실적				NUMERIC(18,0)					 
	,	흥국화재_당월목표			NUMERIC(18,0)
	,	흥국화재_달성률				NUMERIC(18,2)

	,	롯데손보_실적				NUMERIC(18,0)					 
	,	롯데손보_당월목표			NUMERIC(18,0)
	,	롯데손보_달성률				NUMERIC(18,2)

	,	삼성화재_실적				NUMERIC(18,0)					 
	,	삼성화재_당월목표			NUMERIC(18,0)
	,	삼성화재_달성률				NUMERIC(18,2)

	,	농협손보_실적				NUMERIC(18,0)					 
	,	농협손보_당월목표			NUMERIC(18,0)
	,	농협손보_달성률				NUMERIC(18,2)
 
	)

	 
	/************************************************************************************************************************************************************************************
	  1.기본자료..
	*************************************************************************************************************************************************************************************/

	SELECT	A.CD_DEPT
	,		A.CD_REGION
	,		CASE NO_SORT3 WHEN 3 THEN '회사계'	ELSE C.본부명	END	NM_REGION		-- 지역본부
	,		A.CD_DIVISION
	,		C.지사명			NM_DIVISION		-- 지사	
	,		A.CD_BRANCH
	,		C.지점명			NM_BRANCH		-- 지점

	,		NO_SORT3
	,		ROW_LEVEL
	,		C.순서3				

	,		TOT0_MON0,	ISNULL(F.TOT0_MONP,0) AS TOT0_MONP
	,		CONVERT(NUMERIC(18,4),100*dbo.FN_RATE_REAL2(TOT0_MON0,ISNULL(F.TOT0_MONP,0)) )	TOT0_RATE	--	총계 전달 월납P 신장율		TOT0_RATE21
	,		TOT1_MON0,	ISNULL(F.TOT1_MONP,0) AS TOT1_MONP
	,		CONVERT(NUMERIC(18,4),100*dbo.FN_RATE_REAL2(TOT1_MON0,ISNULL(F.TOT1_MONP,0)) )	TOT1_RATE	--	생보 전달 월납P 신장율		TOT1_RATE21
	,		TOT2_MON0,	ISNULL(F.TOT2_MONP,0) AS TOT2_MONP
	,		CONVERT(NUMERIC(18,4),100*dbo.FN_RATE_REAL2(TOT2_MON0,ISNULL(F.TOT2_MONP,0)) )	TOT2_RATE	--	손보 전달 월납P 신장율		TOT2_RATE21


	,		ISR101_MON0, ISNULL(F.ISR101_MONP,0) AS ISR101_MONP
	,		CONVERT(NUMERIC(18,4),100*dbo.FN_RATE_REAL2(ISR101_MON0,ISNULL(F.ISR101_MONP,0)) )	ISR101_RATE	--	101 전달 월납P 신장율

	,		ISR102_MON0, ISNULL(F.ISR102_MONP,0) AS ISR102_MONP
	,		CONVERT(NUMERIC(18,4),100*dbo.FN_RATE_REAL2(ISR102_MON0,ISNULL(F.ISR102_MONP,0)) )	ISR102_RATE	--	102 전달 월납P 신장율

	,		ISR103_MON0, ISNULL(F.ISR103_MONP,0) AS ISR103_MONP
	,		CONVERT(NUMERIC(18,4),100*dbo.FN_RATE_REAL2(ISR103_MON0,ISNULL(F.ISR103_MONP,0)) )	ISR103_RATE	--	103 전달 월납P 신장율

	,		ISR104_MON0, ISNULL(F.ISR104_MONP,0) AS ISR104_MONP
	,		CONVERT(NUMERIC(18,4),100*dbo.FN_RATE_REAL2(ISR104_MON0,ISNULL(F.ISR104_MONP,0)) )	ISR104_RATE	--	104 전달 월납P 신장율

	,		ISR105_MON0, ISNULL(F.ISR105_MONP,0) AS ISR105_MONP
	,		CONVERT(NUMERIC(18,4),100*dbo.FN_RATE_REAL2(ISR105_MON0,ISNULL(F.ISR105_MONP,0)) )	ISR105_RATE	--	105 전달 월납P 신장율

	,		ISR106_MON0, ISNULL(F.ISR106_MONP,0) AS ISR106_MONP
	,		CONVERT(NUMERIC(18,4),100*dbo.FN_RATE_REAL2(ISR106_MON0,ISNULL(F.ISR106_MONP,0)) )	ISR106_RATE	--	106 전달 월납P 신장율

	,		ISR107_MON0, ISNULL(F.ISR107_MONP,0) AS ISR107_MONP
	,		CONVERT(NUMERIC(18,4),100*dbo.FN_RATE_REAL2(ISR107_MON0,ISNULL(F.ISR107_MONP,0)) )	ISR107_RATE	--	107 전달 월납P 신장율

	,		ISR108_MON0, ISNULL(F.ISR108_MONP,0) AS ISR108_MONP
	,		CONVERT(NUMERIC(18,4),100*dbo.FN_RATE_REAL2(ISR108_MON0,ISNULL(F.ISR108_MONP,0)) )	ISR108_RATE	--	108 전달 월납P 신장율

	,		ISR109_MON0, ISNULL(F.ISR109_MONP,0) AS ISR109_MONP
	,		CONVERT(NUMERIC(18,4),100*dbo.FN_RATE_REAL2(ISR109_MON0,ISNULL(F.ISR109_MONP,0)) )	ISR109_RATE	--	109 전달 월납P 신장율

	,		ISR110_MON0, ISNULL(F.ISR110_MONP,0) AS ISR110_MONP
	,		CONVERT(NUMERIC(18,4),100*dbo.FN_RATE_REAL2(ISR110_MON0,ISNULL(F.ISR110_MONP,0)) )	ISR110_RATE	--	110 전달 월납P 신장율

	,		ISR111_MON0, ISNULL(F.ISR111_MONP,0) AS ISR111_MONP
	,		CONVERT(NUMERIC(18,4),100*dbo.FN_RATE_REAL2(ISR111_MON0,ISNULL(F.ISR111_MONP,0)) )	ISR111_RATE	--	111 전달 월납P 신장율

	,		ISR112_MON0, ISNULL(F.ISR112_MONP,0) AS ISR112_MONP
	,		CONVERT(NUMERIC(18,4),100*dbo.FN_RATE_REAL2(ISR112_MON0,ISNULL(F.ISR112_MONP,0)) )	ISR112_RATE	--	112 전달 월납P 신장율

	,		ISR113_MON0, ISNULL(F.ISR113_MONP,0) AS ISR113_MONP
	,		CONVERT(NUMERIC(18,4),100*dbo.FN_RATE_REAL2(ISR113_MON0,ISNULL(F.ISR113_MONP,0)) )	ISR113_RATE	--	113 전달 월납P 신장율

	,		ISR114_MON0, ISNULL(F.ISR114_MONP,0) AS ISR114_MONP
	,		CONVERT(NUMERIC(18,4),100*dbo.FN_RATE_REAL2(ISR114_MON0,ISNULL(F.ISR114_MONP,0)) )	ISR114_RATE	--	114 전달 월납P 신장율

	,		ISR115_MON0, ISNULL(F.ISR115_MONP,0) AS ISR115_MONP
	,		CONVERT(NUMERIC(18,4),100*dbo.FN_RATE_REAL2(ISR115_MON0,ISNULL(F.ISR115_MONP,0)) )	ISR115_RATE	--	115 전달 월납P 신장율

	,		ISR116_MON0, ISNULL(F.ISR116_MONP,0) AS ISR116_MONP
	,		CONVERT(NUMERIC(18,4),100*dbo.FN_RATE_REAL2(ISR116_MON0,ISNULL(F.ISR116_MONP,0)) )	ISR116_RATE	--	116 전달 월납P 신장율

	,		ISR117_MON0, ISNULL(F.ISR117_MONP,0) AS ISR117_MONP
	,		CONVERT(NUMERIC(18,4),100*dbo.FN_RATE_REAL2(ISR117_MON0,ISNULL(F.ISR117_MONP,0)) )	ISR117_RATE	--	117 전달 월납P 신장율

	,		ISR118_MON0, ISNULL(F.ISR118_MONP,0) AS ISR118_MONP
	,		CONVERT(NUMERIC(18,4),100*dbo.FN_RATE_REAL2(ISR118_MON0,ISNULL(F.ISR118_MONP,0)) )	ISR118_RATE	--	118 전달 월납P 신장율

	,		ISR119_MON0, ISNULL(F.ISR119_MONP,0) AS ISR119_MONP
	,		CONVERT(NUMERIC(18,4),100*dbo.FN_RATE_REAL2(ISR119_MON0,ISNULL(F.ISR119_MONP,0)) )	ISR119_RATE	--	119 전달 월납P 신장율

	,		ISR201_MON0, ISNULL(F.ISR201_MONP,0) AS ISR201_MONP
	,		CONVERT(NUMERIC(18,4),100*dbo.FN_RATE_REAL2(ISR201_MON0,ISNULL(F.ISR201_MONP,0)) )	ISR201_RATE	--	201 전달 월납P 신장율

	,		ISR202_MON0, ISNULL(F.ISR202_MONP,0) AS ISR202_MONP
	,		CONVERT(NUMERIC(18,4),100*dbo.FN_RATE_REAL2(ISR202_MON0,ISNULL(F.ISR202_MONP,0)) )	ISR202_RATE	--	202 전달 월납P 신장율

	,		ISR203_MON0, ISNULL(F.ISR203_MONP,0) AS ISR203_MONP
	,		CONVERT(NUMERIC(18,4),100*dbo.FN_RATE_REAL2(ISR203_MON0,ISNULL(F.ISR203_MONP,0)) )	ISR203_RATE	--	203 전달 월납P 신장율

	,		ISR204_MON0, ISNULL(F.ISR204_MONP,0) AS ISR204_MONP
	,		CONVERT(NUMERIC(18,4),100*dbo.FN_RATE_REAL2(ISR204_MON0,ISNULL(F.ISR204_MONP,0)) )	ISR204_RATE	--	204 전달 월납P 신장율

	,		ISR205_MON0, ISNULL(F.ISR205_MONP,0) AS ISR205_MONP
	,		CONVERT(NUMERIC(18,4),100*dbo.FN_RATE_REAL2(ISR205_MON0,ISNULL(F.ISR205_MONP,0)) )	ISR205_RATE	--	205 전달 월납P 신장율

	,		ISR206_MON0, ISNULL(F.ISR206_MONP,0) AS ISR206_MONP
	,		CONVERT(NUMERIC(18,4),100*dbo.FN_RATE_REAL2(ISR206_MON0,ISNULL(F.ISR206_MONP,0)) )	ISR206_RATE	--	206 전달 월납P 신장율

	,		ISR207_MON0, ISNULL(F.ISR207_MONP,0) AS ISR207_MONP
	,		CONVERT(NUMERIC(18,4),100*dbo.FN_RATE_REAL2(ISR207_MON0,ISNULL(F.ISR207_MONP,0)) )	ISR207_RATE	--	207 전달 월납P 신장율

	,		ISR208_MON0, ISNULL(F.ISR208_MONP,0) AS ISR208_MONP
	,		CONVERT(NUMERIC(18,4),100*dbo.FN_RATE_REAL2(ISR208_MON0,ISNULL(F.ISR208_MONP,0)) )	ISR208_RATE	--	208 전달 월납P 신장율

	,		ISR209_MON0, ISNULL(F.ISR209_MONP,0) AS ISR209_MONP
	,		CONVERT(NUMERIC(18,4),100*dbo.FN_RATE_REAL2(ISR209_MON0,ISNULL(F.ISR209_MONP,0)) )	ISR209_RATE	--	209 전달 월납P 신장율

	,		ISR210_MON0, ISNULL(F.ISR210_MONP,0) AS ISR210_MONP
	,		CONVERT(NUMERIC(18,4),100*dbo.FN_RATE_REAL2(ISR210_MON0,ISNULL(F.ISR210_MONP,0)) )	ISR210_RATE	--	210 전달 월납P 신장율

	,		ISR212_MON0, ISNULL(F.ISR212_MONP,0) AS ISR212_MONP
	,		CONVERT(NUMERIC(18,4),100*dbo.FN_RATE_REAL2(ISR212_MON0,ISNULL(F.ISR212_MONP,0)) )	ISR212_RATE	--	212 전달 월납P 신장율
	
	INTO	#TEMP_기본자료 -- DROP TABLE #TEMP_기본자료

	FROM	(
			SELECT	B.본부			CD_REGION		-- 지역본부
			,		B.지사			CD_DIVISION		-- 지사	
			,		B.지점 			CD_BRANCH		-- 지점

			,		(	GROUPING(B.본부)	+ GROUPING(B.지사) + GROUPING(B.지점)
					)	NO_SORT3

			,		4 - (GROUPING(B.본부)	+ GROUPING(B.지사) + GROUPING(B.지점))	ROW_LEVEL

			--합계/소계/기초데이터구분 (그리드색상구분,상세보기/닫기 구분)
			,		CASE (GROUPING(B.본부)	+ GROUPING(B.지사) + GROUPING(B.지점)) 
					WHEN 0 THEN B.지점
					WHEN 1 THEN B.지사
					WHEN 2 THEN B.본부
					WHEN 3 THEN '0000000001'
					END AS CD_DEPT		--조인용

		 
			--		월납P 총계(당월/목표)
			,		ISNULL(SUM(CASE WHEN A.계약일자 LIKE (@목표년월+'%') and A.보험사코드 LIKE 'ISR%'	THEN 월납P	ELSE 0 END),0)	TOT0_MON0
			--		월납P 생보소계(당월/목표)
			,		ISNULL(SUM(CASE WHEN A.계약일자 LIKE (@목표년월+'%') and A.보험사코드 LIKE 'ISR1%'	THEN 월납P	ELSE 0 END),0)	TOT1_MON0
			--		월납P 손보소계(당월/목표)
			,		ISNULL(SUM(CASE WHEN A.계약일자 LIKE (@목표년월+'%') and A.보험사코드 LIKE 'ISR2%'	THEN 월납P	ELSE 0 END),0)	TOT2_MON0

			,		ISNULL(SUM(CASE WHEN A.계약일자 LIKE (@목표년월+'%') AND A.보험사코드 = 'ISR101'	THEN 월납P	ELSE 0 END),0)	ISR101_MON0
			,		ISNULL(SUM(CASE WHEN A.계약일자 LIKE (@목표년월+'%') AND A.보험사코드 = 'ISR102'	THEN 월납P	ELSE 0 END),0)	ISR102_MON0
			,		ISNULL(SUM(CASE WHEN A.계약일자 LIKE (@목표년월+'%') AND A.보험사코드 = 'ISR103'	THEN 월납P	ELSE 0 END),0)	ISR103_MON0
			,		ISNULL(SUM(CASE WHEN A.계약일자 LIKE (@목표년월+'%') AND A.보험사코드 = 'ISR104'	THEN 월납P	ELSE 0 END),0)	ISR104_MON0
			,		ISNULL(SUM(CASE WHEN A.계약일자 LIKE (@목표년월+'%') AND A.보험사코드 = 'ISR105'	THEN 월납P	ELSE 0 END),0)	ISR105_MON0
			,		ISNULL(SUM(CASE WHEN A.계약일자 LIKE (@목표년월+'%') AND A.보험사코드 = 'ISR106'	THEN 월납P	ELSE 0 END),0)	ISR106_MON0
			,		ISNULL(SUM(CASE WHEN A.계약일자 LIKE (@목표년월+'%') AND A.보험사코드 = 'ISR107'	THEN 월납P	ELSE 0 END),0)	ISR107_MON0
			,		ISNULL(SUM(CASE WHEN A.계약일자 LIKE (@목표년월+'%') AND A.보험사코드 = 'ISR108'	THEN 월납P	ELSE 0 END),0)	ISR108_MON0
			,		ISNULL(SUM(CASE WHEN A.계약일자 LIKE (@목표년월+'%') AND A.보험사코드 = 'ISR109'	THEN 월납P	ELSE 0 END),0)	ISR109_MON0
			,		ISNULL(SUM(CASE WHEN A.계약일자 LIKE (@목표년월+'%') AND A.보험사코드 = 'ISR110'	THEN 월납P	ELSE 0 END),0)	ISR110_MON0
			,		ISNULL(SUM(CASE WHEN A.계약일자 LIKE (@목표년월+'%') AND A.보험사코드 = 'ISR111'	THEN 월납P	ELSE 0 END),0)	ISR111_MON0
			,		ISNULL(SUM(CASE WHEN A.계약일자 LIKE (@목표년월+'%') AND A.보험사코드 = 'ISR112'	THEN 월납P	ELSE 0 END),0)	ISR112_MON0
			,		ISNULL(SUM(CASE WHEN A.계약일자 LIKE (@목표년월+'%') AND A.보험사코드 = 'ISR113'	THEN 월납P	ELSE 0 END),0)	ISR113_MON0
			,		ISNULL(SUM(CASE WHEN A.계약일자 LIKE (@목표년월+'%') AND A.보험사코드 = 'ISR114'	THEN 월납P	ELSE 0 END),0)	ISR114_MON0
			,		ISNULL(SUM(CASE WHEN A.계약일자 LIKE (@목표년월+'%') AND A.보험사코드 = 'ISR115'	THEN 월납P	ELSE 0 END),0)	ISR115_MON0
			,		ISNULL(SUM(CASE WHEN A.계약일자 LIKE (@목표년월+'%') AND A.보험사코드 = 'ISR116'	THEN 월납P	ELSE 0 END),0)	ISR116_MON0
			,		ISNULL(SUM(CASE WHEN A.계약일자 LIKE (@목표년월+'%') AND A.보험사코드 = 'ISR117'	THEN 월납P	ELSE 0 END),0)	ISR117_MON0
			,		ISNULL(SUM(CASE WHEN A.계약일자 LIKE (@목표년월+'%') AND A.보험사코드 = 'ISR118'	THEN 월납P	ELSE 0 END),0)	ISR118_MON0
			,		ISNULL(SUM(CASE WHEN A.계약일자 LIKE (@목표년월+'%') AND A.보험사코드 = 'ISR119'	THEN 월납P	ELSE 0 END),0)	ISR119_MON0
			
			,		ISNULL(SUM(CASE WHEN A.계약일자 LIKE (@목표년월+'%') AND A.보험사코드 = 'ISR201'	THEN 월납P	ELSE 0 END),0)	ISR201_MON0
			,		ISNULL(SUM(CASE WHEN A.계약일자 LIKE (@목표년월+'%') AND A.보험사코드 = 'ISR202'	THEN 월납P	ELSE 0 END),0)	ISR202_MON0
			,		ISNULL(SUM(CASE WHEN A.계약일자 LIKE (@목표년월+'%') AND A.보험사코드 = 'ISR203'	THEN 월납P	ELSE 0 END),0)	ISR203_MON0
			,		ISNULL(SUM(CASE WHEN A.계약일자 LIKE (@목표년월+'%') AND A.보험사코드 = 'ISR204'	THEN 월납P	ELSE 0 END),0)	ISR204_MON0
			,		ISNULL(SUM(CASE WHEN A.계약일자 LIKE (@목표년월+'%') AND A.보험사코드 = 'ISR205'	THEN 월납P	ELSE 0 END),0)	ISR205_MON0
			,		ISNULL(SUM(CASE WHEN A.계약일자 LIKE (@목표년월+'%') AND A.보험사코드 = 'ISR206'	THEN 월납P	ELSE 0 END),0)	ISR206_MON0
			,		ISNULL(SUM(CASE WHEN A.계약일자 LIKE (@목표년월+'%') AND A.보험사코드 = 'ISR207'	THEN 월납P	ELSE 0 END),0)	ISR207_MON0
			,		ISNULL(SUM(CASE WHEN A.계약일자 LIKE (@목표년월+'%') AND A.보험사코드 = 'ISR208'	THEN 월납P	ELSE 0 END),0)	ISR208_MON0
			,		ISNULL(SUM(CASE WHEN A.계약일자 LIKE (@목표년월+'%') AND A.보험사코드 = 'ISR209'	THEN 월납P	ELSE 0 END),0)	ISR209_MON0
			,		ISNULL(SUM(CASE WHEN A.계약일자 LIKE (@목표년월+'%') AND A.보험사코드 = 'ISR210'	THEN 월납P	ELSE 0 END),0)	ISR210_MON0
			,		ISNULL(SUM(CASE WHEN A.계약일자 LIKE (@목표년월+'%') AND A.보험사코드 = 'ISR212'	THEN 월납P	ELSE 0 END),0)	ISR212_MON0

			FROM	계약_장기신계약업로드 A WITH(NOLOCK)
					LEFT OUTER JOIN 사원_사용인코드 G	ON	A.모집인사용인코드 = G.사용인코드
					LEFT OUTER JOIN 사원마스터 B		ON	G.사원코드 = B.사원코드			--팀코드
					LEFT OUTER JOIN 점포마스터 C		ON	B.지점 = C.점포코드			--팀코드
					 

			WHERE	A.계약일자	BETWEEN @시작일자 AND @종료일자	--	기준기간
			AND		A.접수상태	= '접수'
			AND		G.사용인코드 IS NOT NULL
 
			GROUP BY	B.본부
			,			B.지사
			,			B.지점


			WITH ROLLUP
			) A
			LEFT OUTER JOIN (
							SELECT	CD_DEPT

							--		월납P 총계(당월/목표)
							,		ISNULL(SUM(CASE WHEN ISRCORPCD LIKE 'ISR%'	THEN MONTHP	ELSE 0 END),0)	TOT0_MONP
							--		월납P 생보소계(당월/목표)
							,		ISNULL(SUM(CASE WHEN ISRCORPCD LIKE 'ISR1%'	THEN MONTHP	ELSE 0 END),0)	TOT1_MONP
							--		월납P 손보소계(당월/목표)
							,		ISNULL(SUM(CASE WHEN ISRCORPCD LIKE 'ISR2%'	THEN MONTHP	ELSE 0 END),0)	TOT2_MONP

							,		ISNULL(SUM(CASE WHEN ISRCORPCD = 'ISR101'	THEN MONTHP	ELSE 0 END),0)	ISR101_MONP
							,		ISNULL(SUM(CASE WHEN ISRCORPCD = 'ISR102'	THEN MONTHP	ELSE 0 END),0)	ISR102_MONP
							,		ISNULL(SUM(CASE WHEN ISRCORPCD = 'ISR103'	THEN MONTHP	ELSE 0 END),0)	ISR103_MONP
							,		ISNULL(SUM(CASE WHEN ISRCORPCD = 'ISR104'	THEN MONTHP	ELSE 0 END),0)	ISR104_MONP
							,		ISNULL(SUM(CASE WHEN ISRCORPCD = 'ISR105'	THEN MONTHP	ELSE 0 END),0)	ISR105_MONP
							,		ISNULL(SUM(CASE WHEN ISRCORPCD = 'ISR106'	THEN MONTHP	ELSE 0 END),0)	ISR106_MONP
							,		ISNULL(SUM(CASE WHEN ISRCORPCD = 'ISR107'	THEN MONTHP	ELSE 0 END),0)	ISR107_MONP
							,		ISNULL(SUM(CASE WHEN ISRCORPCD = 'ISR108'	THEN MONTHP	ELSE 0 END),0)	ISR108_MONP
							,		ISNULL(SUM(CASE WHEN ISRCORPCD = 'ISR109'	THEN MONTHP	ELSE 0 END),0)	ISR109_MONP
							,		ISNULL(SUM(CASE WHEN ISRCORPCD = 'ISR110'	THEN MONTHP	ELSE 0 END),0)	ISR110_MONP
							,		ISNULL(SUM(CASE WHEN ISRCORPCD = 'ISR111'	THEN MONTHP	ELSE 0 END),0)	ISR111_MONP
							,		ISNULL(SUM(CASE WHEN ISRCORPCD = 'ISR112'	THEN MONTHP	ELSE 0 END),0)	ISR112_MONP
							,		ISNULL(SUM(CASE WHEN ISRCORPCD = 'ISR113'	THEN MONTHP	ELSE 0 END),0)	ISR113_MONP
							,		ISNULL(SUM(CASE WHEN ISRCORPCD = 'ISR114'	THEN MONTHP	ELSE 0 END),0)	ISR114_MONP
							,		ISNULL(SUM(CASE WHEN ISRCORPCD = 'ISR115'	THEN MONTHP	ELSE 0 END),0)	ISR115_MONP
							,		ISNULL(SUM(CASE WHEN ISRCORPCD = 'ISR116'	THEN MONTHP	ELSE 0 END),0)	ISR116_MONP
							,		ISNULL(SUM(CASE WHEN ISRCORPCD = 'ISR117'	THEN MONTHP	ELSE 0 END),0)	ISR117_MONP
							,		ISNULL(SUM(CASE WHEN ISRCORPCD = 'ISR118'	THEN MONTHP	ELSE 0 END),0)	ISR118_MONP
							,		ISNULL(SUM(CASE WHEN ISRCORPCD = 'ISR119'	THEN MONTHP	ELSE 0 END),0)	ISR119_MONP
							
							,		ISNULL(SUM(CASE WHEN ISRCORPCD = 'ISR201'	THEN MONTHP	ELSE 0 END),0)	ISR201_MONP
							,		ISNULL(SUM(CASE WHEN ISRCORPCD = 'ISR202'	THEN MONTHP	ELSE 0 END),0)	ISR202_MONP
							,		ISNULL(SUM(CASE WHEN ISRCORPCD = 'ISR203'	THEN MONTHP	ELSE 0 END),0)	ISR203_MONP
							,		ISNULL(SUM(CASE WHEN ISRCORPCD = 'ISR204'	THEN MONTHP	ELSE 0 END),0)	ISR204_MONP
							,		ISNULL(SUM(CASE WHEN ISRCORPCD = 'ISR205'	THEN MONTHP	ELSE 0 END),0)	ISR205_MONP
							,		ISNULL(SUM(CASE WHEN ISRCORPCD = 'ISR206'	THEN MONTHP	ELSE 0 END),0)	ISR206_MONP
							,		ISNULL(SUM(CASE WHEN ISRCORPCD = 'ISR207'	THEN MONTHP	ELSE 0 END),0)	ISR207_MONP
							,		ISNULL(SUM(CASE WHEN ISRCORPCD = 'ISR208'	THEN MONTHP	ELSE 0 END),0)	ISR208_MONP
							,		ISNULL(SUM(CASE WHEN ISRCORPCD = 'ISR209'	THEN MONTHP	ELSE 0 END),0)	ISR209_MONP
							,		ISNULL(SUM(CASE WHEN ISRCORPCD = 'ISR210'	THEN MONTHP	ELSE 0 END),0)	ISR210_MONP
							,		ISNULL(SUM(CASE WHEN ISRCORPCD = 'ISR212'	THEN MONTHP	ELSE 0 END),0)	ISR212_MONP
							FROM	통계_점포별신계약목표
							WHERE	ACCYYMM = @목표년월
							GROUP BY CD_DEPT
							) F
				ON	A.CD_DEPT = F.CD_DEPT

			LEFT OUTER JOIN 점포마스터V C	ON	A.CD_DEPT = C.점포코드		--지점(부서)
			 
	WHERE	C.실적포함여부 = 'T'

--	ORDER BY C.순서3, NO_SORT3 DESC, ROW_LEVEL 
	; 
 
	/************************************************************************************************************************************************************************************
	  2.회사계
	*************************************************************************************************************************************************************************************/
	
	INSERT INTO #TEMP_최종결과
	SELECT * FROM #TEMP_기본자료
	WHERE	CD_DEPT = '0000000001'

	/************************************************************************************************************************************************************************************
	  3.본부계
	*************************************************************************************************************************************************************************************/
	
	INSERT INTO #TEMP_최종결과
	SELECT * FROM #TEMP_기본자료
	WHERE	CD_DEPT <> '0000000001'
	AND		CD_REGION  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 본부 FROM 점포마스터 WHERE 점포코드 = @점포코드) END +'%'
	AND		ROW_LEVEL = 2
	
	/************************************************************************************************************************************************************************************
	  4.지사계
	*************************************************************************************************************************************************************************************/
	
	INSERT INTO #TEMP_최종결과
	SELECT * FROM #TEMP_기본자료
	WHERE	CD_DEPT <> '0000000001'
	AND		CD_REGION  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 본부 FROM 점포마스터 WHERE 점포코드 = @점포코드) END +'%'
	AND		CD_DIVISION  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 지사 FROM 점포마스터 WHERE 점포코드 = @점포코드) END +'%'
	AND		ROW_LEVEL = 3
	
	/************************************************************************************************************************************************************************************
	  5.지점
	*************************************************************************************************************************************************************************************/
	
	INSERT INTO #TEMP_최종결과
	SELECT * FROM #TEMP_기본자료
	WHERE	CD_DEPT <> '0000000001'
	AND		CD_REGION  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 본부 FROM 점포마스터 WHERE 점포코드 = @점포코드) END +'%'
	AND		CD_DIVISION  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 지사 FROM 점포마스터 WHERE 점포코드 = @점포코드) END +'%'
	AND		CD_BRANCH  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 지점 FROM 점포마스터 WHERE 점포코드 = @점포코드) END +'%'
	AND		ROW_LEVEL = 4
	 
	SELECT * FROM #TEMP_최종결과 ORDER BY 순서2, 순서1 DESC, 레벨
 -- EXEC P_NewContactGoalList_점포별목표달성현황 '0000000001','20161001','20161021','201610'

END

