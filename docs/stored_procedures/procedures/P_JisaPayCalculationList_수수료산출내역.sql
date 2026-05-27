

CREATE PROC [dbo].[P_JisaPayCalculationList_수수료산출내역]
/***************************************************************************
-- 작성일	:	2016.06.21
-- 작성자	:	S.H.J
-- 설명		:	수수료산출내역(총괄-경비공제전) - 조회
-- 변경이력	:  MetLife -> 조직구성 : 본부(level=1) / 지사(없음) / 지점(level=2) / 팀(level=3)
               --> 지사 조직 업음.

-- EXEC [P_JisaPayCalculationList_수수료산출내역] '0000000001','201810'
**************************************************************************/

@점포코드				AS	VARCHAR(10) = ''
,@ACCYYMM				AS	VARCHAR(6)  = ''
AS

BEGIN

SET NOCOUNT ON;

	 ----####################################################################################
	 --IF EXISTS(	SELECT	'1'
	--			FROM	SY_마감관리_지사수수료_정산마감
	--			WHERE	업적년월 = @ACCYYMM
	--			AND		수수료정산_지사오픈 = 'F'
	--			AND		업적년월 > '201612'
	 --)
	 --BEGIN
	--			RAISERROR('수수료 원장 업로드가 마감되지 않았습니다. 조회 할 수 없습니다.', 16, -1);
	--			RETURN;
	 --END
	 --####################################################################################


	/************************************************************************************************************************************************************************************
	  0.집계성 테이블
	*************************************************************************************************************************************************************************************/
	CREATE TABLE #TMP_최종결과(
	    본부                varchar(10),
		본부명              varchar(100),
		지사                varchar(10),
		지사명              varchar(100),
		지점                varchar(10), 
		지점명              varchar(100),
		팀                  varchar(10), 
		팀명                varchar(100),

		레벨                int 
	,   순서                bigint 
	,	TOTAL_PAY           numeric(18,0)  --전체
	,	LIFE_TOT_PAY		numeric(18,0)  --생보전체
	,	FIRE_TOT_PAY		numeric(18,0)  --손보전체
	,	CARE_TOT_PAY		numeric(18,0)  --자동차전체
							 
	,	ISR101_PAY			numeric(18,0)  --교보생명
	,	ISR102_PAY			numeric(18,0)  --DB생명
	,	ISR103_PAY			numeric(18,0)  --동양생명
	,	ISR104_PAY			numeric(18,0)  --흥국생명
	,	ISR105_PAY			numeric(18,0)  --KDB생명
	,	ISR106_PAY			numeric(18,0)  --미래에셋
	,	ISR107_PAY			numeric(18,0)  --한화생명
	,	ISR108_PAY			numeric(18,0)  --삼성생명
	,	ISR109_PAY			numeric(18,0)  --AIA생명
	,	ISR110_PAY			numeric(18,0)  --ABL생명
	,	ISR111_PAY			numeric(18,0)  --신한생명
	,	ISR112_PAY			numeric(18,0)  --메트라이프생명
	,	ISR113_PAY			numeric(18,0)  --DGB생명
	,	ISR114_PAY			numeric(18,0)  --라이나생명
	,	ISR115_PAY			numeric(18,0)  --PCA생명
	,	ISR116_PAY			numeric(18,0)  --농협생명
	,	ISR117_PAY			numeric(18,0)  --현대라이프	
	,	ISR118_PAY			numeric(18,0)  --오렌지생명(ING생
	,	ISR119_PAY			numeric(18,0)  --KB생명
	,	ISR120_PAY			numeric(18,0)  --처브라이프
	,	ISR121_PAY			numeric(18,0)  --푸르덴셜생명
	,	ISR122_PAY			numeric(18,0)  --IBK연금

	,	ISR201_PAY			numeric(18,0)  --KB손보
	,	ISR202_PAY			numeric(18,0)  --DB손보
	,	ISR203_PAY			numeric(18,0)  --MG손보
	,	ISR204_PAY			numeric(18,0)  --AIG손보
	,	ISR205_PAY			numeric(18,0)  --메리츠화재
	,	ISR206_PAY			numeric(18,0)  --한화손보
	,	ISR207_PAY			numeric(18,0)  --현대해상
	,	ISR208_PAY			numeric(18,0)  --흥국화재
	,	ISR209_PAY			numeric(18,0)  --롯데손보
	,	ISR210_PAY			numeric(18,0)  --삼성화재
	,	ISR211_PAY			numeric(18,0)  --더케이손보 	
	,	ISR212_PAY			numeric(18,0)  --농협손보
	  )
	 CREATE CLUSTERED INDEX 결과_IDX ON #tmp_최종결과(본부,지사,지점,팀,레벨)
	 
		  
	/************************************************************************************************************************************************************************************
	  1. 기본자료 집계....
	*************************************************************************************************************************************************************************************/	
	SELECT	AC.본부,     MAX(AC.본부명) AS 본부명, 
	        '' AS 지사,  '' AS 지사명, --AC.지사,     MAX(AC.지사명) AS 지사명, 
			AC.지점,     MAX(AC.지점명) AS 지점명,
			AC.팀,       MAX(AC.팀명)   AS 팀명,
			AC.점포코드, MAX(AC.점포명) AS 점포명, 
			3 레벨, MAX(AC.순서3) 순서
	,		ISNULL(SUM(ISNULL(CT.PAYTOTAL, 0)), 0)																AS TOTAL_PAY
	
	,		ISNULL(SUM(CASE WHEN LEFT(CT.ISRCORPCD, 4) = 'ISR1' THEN ISNULL(CT.PAYTOTAL,0) ELSE 0 END), 0)		AS LIFE_TOT_PAY  --생보전체
	,		ISNULL(SUM(CASE WHEN LEFT(CT.ISRCORPCD, 4) = 'ISR2' THEN ISNULL(CT.PAYTOTAL,0) ELSE 0 END), 0)		AS FIRE_TOT_PAY  --손보전체
	,		0                                                                                             		AS CARE_TOT_PAY  --자동차전체

	,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR101' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR101_PAY  --교보생명
	,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR102' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR102_PAY  --DB생명
	,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR103' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR103_PAY  --동양생명
	,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR104' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR104_PAY  --흥국생명
	,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR105' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR105_PAY  --KDB생명
	,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR106' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR106_PAY  --미래에셋
	,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR107' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR107_PAY  --한화생명
	,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR108' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR108_PAY  --삼성생명
	,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR109' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR109_PAY  --AIA생명
	,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR110' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR110_PAY  --ABL생명
	,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR111' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR111_PAY  --신한생명
	,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR112' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR112_PAY  --메트라이프생명
	,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR113' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR113_PAY  --DGB생명
	,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR114' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR114_PAY  --라이나생명
	,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR115' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR115_PAY  --PCA생명
	,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR116' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR116_PAY  --농협생명
	,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR117' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR117_PAY  --현대라이프
	,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR118' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR118_PAY  --오렌지생명(ING생명)
	,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR119' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR119_PAY  --KB생명
	,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR120' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR120_PAY  --처브라이프
	,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR121' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR121_PAY  --푸르덴셜생명
	,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR122' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR122_PAY  --IBK연금

	,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR201' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR201_PAY  --KB손보
	,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR202' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR202_PAY  --DB손보
	,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR203' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR203_PAY  --MG손보
	,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR204' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR204_PAY  --AIG손보
	,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR205' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR205_PAY  --메리츠화재
	,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR206' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR206_PAY  --한화손보
	,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR207' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR207_PAY  --현대해상
	,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR208' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR208_PAY  --흥국화재
	,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR209' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR209_PAY  --롯데손보
	,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR210' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR210_PAY  --삼성화재
	,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR211' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR211_PAY  --더케이손보
	,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR212' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR212_PAY  --농협손보
	
	INTO	#tmp_상세
	FROM	IS_INCOMETOTAL	CT	WITH (NOLOCK)
			LEFT OUTER JOIN F_ORG_TopDown_과거시점조직연동('0000000001', @ACCYYMM)	AC	ON	CT.CD_COMPANY = AC.점포코드
	WHERE	CT.ACCYYMM = @ACCYYMM
	AND		isnull(CT.CD_COMPANY,'') <> '0000000001'
	GROUP BY AC.본부,AC.지사,AC.지점,AC.팀,AC.점포코드
	
	CREATE CLUSTERED INDEX idx_tmp_상세 ON #tmp_상세(점포코드,본부,지사,지점,팀);

	/************************************************************************************************************************************************************************************
	  2. 회사계,  순서=0, 레벨=0
	*************************************************************************************************************************************************************************************/	
	INSERT INTO #TMP_최종결과(본부,본부명,지사,지사명,지점,지점명,팀,팀명,레벨,순서
                             ,TOTAL_PAY,LIFE_TOT_PAY,FIRE_TOT_PAY,CARE_TOT_PAY
                             							 
                             ,ISR101_PAY,ISR102_PAY,ISR103_PAY,ISR104_PAY,ISR105_PAY,ISR106_PAY,ISR107_PAY,ISR108_PAY,ISR109_PAY,ISR110_PAY
                             ,ISR111_PAY,ISR112_PAY,ISR113_PAY,ISR114_PAY,ISR115_PAY,ISR116_PAY,ISR117_PAY,ISR118_PAY,ISR119_PAY,ISR120_PAY
                             ,ISR121_PAY,ISR122_PAY
                             ,ISR201_PAY,ISR202_PAY,ISR203_PAY,ISR204_PAY,ISR205_PAY,ISR206_PAY,ISR207_PAY,ISR208_PAY,ISR209_PAY,ISR210_PAY
                             ,ISR211_PAY,ISR212_PAY)
	SELECT	'' AS 본부, '회사계' AS 본부명,'' AS 지사, '' AS 지사명, '' AS 지점,'' AS 지점명, '' AS 팀,'' AS 팀명, 0 AS 레벨, 0 AS 순서
		,		ISNULL(SUM(ISNULL(CT.PAYTOTAL, 0)), 0)																AS TOTAL_PAY
		
		,		ISNULL(SUM(CASE WHEN LEFT(CT.ISRCORPCD, 4) = 'ISR1' THEN ISNULL(CT.PAYTOTAL,0) ELSE 0 END), 0)		AS LIFE_TOT_PAY
		,		ISNULL(SUM(CASE WHEN LEFT(CT.ISRCORPCD, 4) = 'ISR2' THEN ISNULL(CT.PAYTOTAL,0) ELSE 0 END), 0)		AS FIRE_TOT_PAY
		,		ISNULL(SUM(CASE WHEN LEFT(CT.ISRCORPCD, 3) = 'CAR'  THEN ISNULL(CT.PAYTOTAL,0) ELSE 0 END), 0)		AS CARE_TOT_PAY

		,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR101' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR101_PAY
		,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR102' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR102_PAY
		,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR103' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR103_PAY
		,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR104' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR104_PAY
		,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR105' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR105_PAY
		,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR106' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR106_PAY
		,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR107' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR107_PAY
		,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR108' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR108_PAY
		,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR109' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR109_PAY
		,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR110' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR110_PAY
		,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR111' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR111_PAY
		,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR112' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR112_PAY
		,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR113' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR113_PAY
		,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR114' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR114_PAY
		,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR115' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR115_PAY
		,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR116' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR116_PAY
		,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR117' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR117_PAY
		,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR118' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR118_PAY
		,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR119' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR119_PAY
		,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR120' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR120_PAY
		,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR121' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR121_PAY
		,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR122' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR122_PAY

		,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR201' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR201_PAY
		,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR202' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR202_PAY
		,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR203' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR203_PAY
		,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR204' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR204_PAY
		,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR205' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR205_PAY
		,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR206' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR206_PAY
		,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR207' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR207_PAY
		,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR208' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR208_PAY
		,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR209' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR209_PAY
		,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR210' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR210_PAY
		,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR211' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR211_PAY
		,		ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR212' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)			AS ISR212_PAY

	FROM	IS_INCOMETOTAL CT (NOLOCK)
	WHERE	CT.ACCYYMM		= @ACCYYMM
	AND		ISNULL(CT.CD_COMPANY,'')	= '0000000001'
	
	/************************************************************************************************************************************************************************************
	  3. 지점계(구.지사계)    순서=1, 레벨=0
	*************************************************************************************************************************************************************************************/	
	INSERT INTO #TMP_최종결과(본부,본부명,지사,지사명,지점,지점명,팀,팀명,레벨,순서
                             ,TOTAL_PAY,LIFE_TOT_PAY,FIRE_TOT_PAY,CARE_TOT_PAY
                             							 
                             ,ISR101_PAY,ISR102_PAY,ISR103_PAY,ISR104_PAY,ISR105_PAY,ISR106_PAY,ISR107_PAY,ISR108_PAY,ISR109_PAY,ISR110_PAY
                             ,ISR111_PAY,ISR112_PAY,ISR113_PAY,ISR114_PAY,ISR115_PAY,ISR116_PAY,ISR117_PAY,ISR118_PAY,ISR119_PAY,ISR120_PAY
                             ,ISR121_PAY,ISR122_PAY
                             ,ISR201_PAY,ISR202_PAY,ISR203_PAY,ISR204_PAY,ISR205_PAY,ISR206_PAY,ISR207_PAY,ISR208_PAY,ISR209_PAY,ISR210_PAY
                             ,ISR211_PAY,ISR212_PAY)
	SELECT	'' AS 본부, '지점계' AS 본부명, '' AS 지사, '' AS 지사명, '' AS 지점,'' AS 지점명, '' AS 팀,'' AS 팀명, 0 AS 레벨, 1 AS 순서 
	,		TOTAL_PAY		=	ISNULL(SUM(CT.TOTAL_PAY), 0)
	
	,		LIFE_TOT_PAY	=	ISNULL(SUM(CT.LIFE_TOT_PAY), 0)
	,		FIRE_TOT_PAY	=	ISNULL(SUM(CT.FIRE_TOT_PAY), 0)
	,		CARE_TOT_PAY	=	ISNULL(SUM(CT.CARE_TOT_PAY), 0)
	
	,		ISR101_PAY		=	ISNULL(SUM(CT.ISR101_PAY), 0)
	,		ISR102_PAY		=	ISNULL(SUM(CT.ISR102_PAY), 0)
	,		ISR103_PAY		=	ISNULL(SUM(CT.ISR103_PAY), 0)
	,		ISR104_PAY		=	ISNULL(SUM(CT.ISR104_PAY), 0)
	,		ISR105_PAY		=	ISNULL(SUM(CT.ISR105_PAY), 0)
	,		ISR106_PAY		=	ISNULL(SUM(CT.ISR106_PAY), 0)
	,		ISR107_PAY		=	ISNULL(SUM(CT.ISR107_PAY), 0)
	,		ISR108_PAY		=	ISNULL(SUM(CT.ISR108_PAY), 0)
	,		ISR109_PAY		=	ISNULL(SUM(CT.ISR109_PAY), 0)
	,		ISR110_PAY		=	ISNULL(SUM(CT.ISR110_PAY), 0)
	,		ISR111_PAY		=	ISNULL(SUM(CT.ISR111_PAY), 0)
	,		ISR112_PAY		=	ISNULL(SUM(CT.ISR112_PAY), 0)
	,		ISR113_PAY		=	ISNULL(SUM(CT.ISR113_PAY), 0)
	,		ISR114_PAY		=	ISNULL(SUM(CT.ISR114_PAY), 0)
	,		ISR115_PAY		=	ISNULL(SUM(CT.ISR115_PAY), 0)
	,		ISR116_PAY		=	ISNULL(SUM(CT.ISR116_PAY), 0)
	,		ISR117_PAY		=	ISNULL(SUM(CT.ISR117_PAY), 0)
	,		ISR118_PAY		=	ISNULL(SUM(CT.ISR118_PAY), 0)
	,		ISR119_PAY		=	ISNULL(SUM(CT.ISR119_PAY), 0)
	,		ISR120_PAY		=	ISNULL(SUM(CT.ISR120_PAY), 0)
	,		ISR121_PAY		=	ISNULL(SUM(CT.ISR121_PAY), 0)
	,		ISR122_PAY		=	ISNULL(SUM(CT.ISR122_PAY), 0)
	,		ISR201_PAY		=	ISNULL(SUM(CT.ISR201_PAY), 0)
	,		ISR202_PAY		=	ISNULL(SUM(CT.ISR202_PAY), 0)
	,		ISR203_PAY		=	ISNULL(SUM(CT.ISR203_PAY), 0)
	,		ISR204_PAY		=	ISNULL(SUM(CT.ISR204_PAY), 0)
	,		ISR205_PAY		=	ISNULL(SUM(CT.ISR205_PAY), 0)
	,		ISR206_PAY		=	ISNULL(SUM(CT.ISR206_PAY), 0)
	,		ISR207_PAY		=	ISNULL(SUM(CT.ISR207_PAY), 0)
	,		ISR208_PAY		=	ISNULL(SUM(CT.ISR208_PAY), 0)
	,		ISR209_PAY		=	ISNULL(SUM(CT.ISR209_PAY), 0)
	,		ISR210_PAY		=	ISNULL(SUM(CT.ISR210_PAY), 0)
	,		ISR211_PAY		=	ISNULL(SUM(CT.ISR211_PAY), 0)
	,		ISR212_PAY		=	ISNULL(SUM(CT.ISR212_PAY), 0)

	FROM	#tmp_상세 CT	WITH (NOLOCK)
			--LEFT OUTER JOIN 점포마스터	CM  (NOLOCK) ON CT.점포코드 = CM.점포코드
	WHERE	ISNULL(CT.점포코드,'') <> '0000000001'
	--AND		CM.점포코드 IS NOT NULL


	/************************************************************************************************************************************************************************************
	  4. 본부레벨 집계 (레벨 = 1, 순서 = 0)
	*************************************************************************************************************************************************************************************/	
	INSERT INTO #TMP_최종결과(본부,본부명,지사,지사명,지점,지점명,팀,팀명,레벨,순서
                             ,TOTAL_PAY,LIFE_TOT_PAY,FIRE_TOT_PAY,CARE_TOT_PAY
                             							 
                             ,ISR101_PAY,ISR102_PAY,ISR103_PAY,ISR104_PAY,ISR105_PAY,ISR106_PAY,ISR107_PAY,ISR108_PAY,ISR109_PAY,ISR110_PAY
                             ,ISR111_PAY,ISR112_PAY,ISR113_PAY,ISR114_PAY,ISR115_PAY,ISR116_PAY,ISR117_PAY,ISR118_PAY,ISR119_PAY,ISR120_PAY
                             ,ISR121_PAY,ISR122_PAY
                             ,ISR201_PAY,ISR202_PAY,ISR203_PAY,ISR204_PAY,ISR205_PAY,ISR206_PAY,ISR207_PAY,ISR208_PAY,ISR209_PAY,ISR210_PAY
                             ,ISR211_PAY,ISR212_PAY)
	SELECT	본부, MAX(본부명) AS 본부명,'' AS 지사, '' AS 지사명, '' AS 지점,'' AS 지점명, '' AS 팀,'' AS 팀명, 1 AS 레벨, 0 AS 순서 
	,	isnull(sum(TOTAL_PAY),0)
	,	isnull(sum(LIFE_TOT_PAY),0)
	,	isnull(sum(FIRE_TOT_PAY),0)
	,	isnull(sum(CARE_TOT_PAY),0) 
	,	isnull(sum(ISR101_PAY),0)
	,	isnull(sum(ISR102_PAY),0)
	,	isnull(sum(ISR103_PAY),0)
	,	isnull(sum(ISR104_PAY),0)
	,	isnull(sum(ISR105_PAY),0)
	,	isnull(sum(ISR106_PAY),0)
	,	isnull(sum(ISR107_PAY),0)
	,	isnull(sum(ISR108_PAY),0)
	,	isnull(sum(ISR109_PAY),0)
	,	isnull(sum(ISR110_PAY),0)
	,	isnull(sum(ISR111_PAY),0)
	,	isnull(sum(ISR112_PAY),0)
	,	isnull(sum(ISR113_PAY),0)
	,	isnull(sum(ISR114_PAY),0)
	,	isnull(sum(ISR115_PAY),0)
	,	isnull(sum(ISR116_PAY),0)
	,	isnull(sum(ISR117_PAY),0)
	
	,	isnull(sum(ISR118_PAY),0)
	,	isnull(sum(ISR119_PAY),0)
	,	isnull(sum(ISR120_PAY),0)
	,	isnull(sum(ISR121_PAY),0)
	,	isnull(sum(ISR122_PAY),0)

	,	isnull(sum(ISR201_PAY),0)
	,	isnull(sum(ISR202_PAY),0)
	,	isnull(sum(ISR203_PAY),0)
	,	isnull(sum(ISR204_PAY),0)
	,	isnull(sum(ISR205_PAY),0)
	,	isnull(sum(ISR206_PAY),0)
	,	isnull(sum(ISR207_PAY),0)
	,	isnull(sum(ISR208_PAY),0)
	,	isnull(sum(ISR209_PAY),0)
	,	isnull(sum(ISR210_PAY),0)
	,	isnull(sum(ISR211_PAY),0)
	,	isnull(sum(ISR212_PAY),0)
	
  FROM #tmp_상세										 
  WHERE 본부  LIKE (CASE WHEN @점포코드 = '0000000001' THEN '' ELSE (SELECT 본부 FROM 점포마스터  (NOLOCK) WHERE 점포코드 = @점포코드) END) +'%'
  GROUP BY 본부
	

  -- 합계로 만든 본부 순서값 셋팅
  UPDATE A 
     SET A.순서 = B.순서3 
    FROM #TMP_최종결과 A
         INNER JOIN 점포마스터 B(NOLOCK) ON A.본부 = B.점포코드 
    where A.지사 = '' AND A.지점 = '' AND A.팀 = '' AND 순서 = 0
		

	/************************************************************************************************************************************************************************************
	  5. 지사레벨 집계 --> MetLife GA  사용하지 않는 조직 (※2019.01.28 백성흠)
	*************************************************************************************************************************************************************************************/	
	/*
	INSERT INTO #TMP_최종결과(본부,본부명,지사,지사명,지점,지점명,팀,팀명,레벨,순서
                             ,TOTAL_PAY,LIFE_TOT_PAY,FIRE_TOT_PAY,CARE_TOT_PAY
                             							 
                             ,ISR101_PAY,ISR102_PAY,ISR103_PAY,ISR104_PAY,ISR105_PAY,ISR106_PAY,ISR107_PAY,ISR108_PAY,ISR109_PAY,ISR110_PAY
                             ,ISR111_PAY,ISR112_PAY,ISR113_PAY,ISR114_PAY,ISR115_PAY,ISR116_PAY,ISR117_PAY,ISR118_PAY,ISR119_PAY,ISR120_PAY
                             ,ISR121_PAY,ISR122_PAY
                             ,ISR201_PAY,ISR202_PAY,ISR203_PAY,ISR204_PAY,ISR205_PAY,ISR206_PAY,ISR207_PAY,ISR208_PAY,ISR209_PAY,ISR210_PAY
                             ,ISR211_PAY,ISR212_PAY)
	SELECT	A.본부, MAX(A.본부명) AS 본부명, A.지사, MAX(A.지사명) AS 지사명, '' AS 지점,'' AS 지점명, '' AS 팀,'' AS 팀명, 2 AS 레벨, 0 AS 순서 	
	,		isnull(sum(TOTAL_PAY),0)
	,		isnull(sum(LIFE_TOT_PAY),0)
	,		isnull(sum(FIRE_TOT_PAY),0)
	,		isnull(sum(CARE_TOT_PAY),0) 
	,		isnull(sum(ISR101_PAY),0)
	,		isnull(sum(ISR102_PAY),0)
	,		isnull(sum(ISR103_PAY),0)
	,		isnull(sum(ISR104_PAY),0)
	,		isnull(sum(ISR105_PAY),0)
	,		isnull(sum(ISR106_PAY),0)
	,		isnull(sum(ISR107_PAY),0)
	,		isnull(sum(ISR108_PAY),0)
	,		isnull(sum(ISR109_PAY),0)
	,		isnull(sum(ISR110_PAY),0)
	,		isnull(sum(ISR111_PAY),0)
	,		isnull(sum(ISR112_PAY),0)
	,		isnull(sum(ISR113_PAY),0)
	,		isnull(sum(ISR114_PAY),0)
	,		isnull(sum(ISR115_PAY),0)
	,		isnull(sum(ISR116_PAY),0)
	,		isnull(sum(ISR117_PAY),0)
	,		isnull(sum(ISR118_PAY),0)
	,		isnull(sum(ISR119_PAY),0)
	,		isnull(sum(ISR120_PAY),0)
	,		isnull(sum(ISR121_PAY),0)
	,		isnull(sum(ISR122_PAY),0)

	,		isnull(sum(ISR201_PAY),0)
	,		isnull(sum(ISR202_PAY),0)
	,		isnull(sum(ISR203_PAY),0)
	,		isnull(sum(ISR204_PAY),0)
	,		isnull(sum(ISR205_PAY),0)
	,		isnull(sum(ISR206_PAY),0)
	,		isnull(sum(ISR207_PAY),0)
	,		isnull(sum(ISR208_PAY),0)
	,		isnull(sum(ISR209_PAY),0)
	,		isnull(sum(ISR210_PAY),0)
	,		isnull(sum(ISR211_PAY),0)  
	,		isnull(sum(ISR212_PAY),0)
	
	FROM	#TMP_상세 A	
	GROUP BY A.본부, A.지사

	-- 합계로 만든 지사 순서값 셋팅
	UPDATE A 
	   SET A.순서 = B.순서3 
	  FROM #TMP_최종결과 A
	       INNER JOIN 점포마스터 B(NOLOCK) ON A.지사 = B.점포코드 
	 WHERE A.지점 = '' AND A.팀 = '' AND 순서 = 0
	 */
	 
	/************************************************************************************************************************************************************************************
	  6. 지점레벨 집계 (레벨 = 2, 순서 = 0)
	*************************************************************************************************************************************************************************************/
	INSERT INTO #TMP_최종결과(본부,본부명,지사,지사명,지점,지점명,팀,팀명,레벨,순서
                             ,TOTAL_PAY,LIFE_TOT_PAY,FIRE_TOT_PAY,CARE_TOT_PAY
                             							 
                             ,ISR101_PAY,ISR102_PAY,ISR103_PAY,ISR104_PAY,ISR105_PAY,ISR106_PAY,ISR107_PAY,ISR108_PAY,ISR109_PAY,ISR110_PAY
                             ,ISR111_PAY,ISR112_PAY,ISR113_PAY,ISR114_PAY,ISR115_PAY,ISR116_PAY,ISR117_PAY,ISR118_PAY,ISR119_PAY,ISR120_PAY
                             ,ISR121_PAY,ISR122_PAY
                             ,ISR201_PAY,ISR202_PAY,ISR203_PAY,ISR204_PAY,ISR205_PAY,ISR206_PAY,ISR207_PAY,ISR208_PAY,ISR209_PAY,ISR210_PAY
                             ,ISR211_PAY,ISR212_PAY)
	SELECT	A.본부, MAX(A.본부명) AS 본부명, A.지사, MAX(A.지사명) AS 지사명, A.지점,MAX(A.지점명) AS 지점명, '' AS 팀,'' AS 팀명, 2 AS 레벨, 0 AS 순서 	
	,		isnull(sum(TOTAL_PAY),0)
	,		isnull(sum(LIFE_TOT_PAY),0)
	,		isnull(sum(FIRE_TOT_PAY),0)
	,		isnull(sum(CARE_TOT_PAY),0) 
	,		isnull(sum(ISR101_PAY),0)
	,		isnull(sum(ISR102_PAY),0)
	,		isnull(sum(ISR103_PAY),0)
	,		isnull(sum(ISR104_PAY),0)
	,		isnull(sum(ISR105_PAY),0)
	,		isnull(sum(ISR106_PAY),0)
	,		isnull(sum(ISR107_PAY),0)
	,		isnull(sum(ISR108_PAY),0)
	,		isnull(sum(ISR109_PAY),0)
	,		isnull(sum(ISR110_PAY),0)
	,		isnull(sum(ISR111_PAY),0)
	,		isnull(sum(ISR112_PAY),0)
	,		isnull(sum(ISR113_PAY),0)
	,		isnull(sum(ISR114_PAY),0)
	,		isnull(sum(ISR115_PAY),0)
	,		isnull(sum(ISR116_PAY),0)
	,		isnull(sum(ISR117_PAY),0)
	,		isnull(sum(ISR118_PAY),0)
	,		isnull(sum(ISR119_PAY),0)
	,		isnull(sum(ISR120_PAY),0)
	,		isnull(sum(ISR121_PAY),0)
	,		isnull(sum(ISR122_PAY),0)

	,		isnull(sum(ISR201_PAY),0)
	,		isnull(sum(ISR202_PAY),0)
	,		isnull(sum(ISR203_PAY),0)
	,		isnull(sum(ISR204_PAY),0)
	,		isnull(sum(ISR205_PAY),0)
	,		isnull(sum(ISR206_PAY),0)
	,		isnull(sum(ISR207_PAY),0)
	,		isnull(sum(ISR208_PAY),0)
	,		isnull(sum(ISR209_PAY),0)
	,		isnull(sum(ISR210_PAY),0)
	,		isnull(sum(ISR211_PAY),0)  
	,		isnull(sum(ISR212_PAY),0)
	
	FROM	#TMP_상세 A	
	GROUP BY A.본부, A.지사,A.지점

	-- 합계로 만든 지점 순서값 셋팅
	UPDATE A 
	   SET A.순서 = B.순서3 
	  FROM #TMP_최종결과 A
	       INNER JOIN 점포마스터 B(NOLOCK) ON A.지점 = B.점포코드 
	 WHERE A.팀 = '' AND 순서 = 0
		 	

	/************************************************************************************************************************************************************************************
	  7. 팀레벨 집계 (레벨 = 3, 순서 = 0)
	*************************************************************************************************************************************************************************************/
	INSERT INTO #TMP_최종결과(본부,본부명,지사,지사명,지점,지점명,팀,팀명,레벨,순서
                             ,TOTAL_PAY,LIFE_TOT_PAY,FIRE_TOT_PAY,CARE_TOT_PAY
                             							 
                             ,ISR101_PAY,ISR102_PAY,ISR103_PAY,ISR104_PAY,ISR105_PAY,ISR106_PAY,ISR107_PAY,ISR108_PAY,ISR109_PAY,ISR110_PAY
                             ,ISR111_PAY,ISR112_PAY,ISR113_PAY,ISR114_PAY,ISR115_PAY,ISR116_PAY,ISR117_PAY,ISR118_PAY,ISR119_PAY,ISR120_PAY
                             ,ISR121_PAY,ISR122_PAY
                             ,ISR201_PAY,ISR202_PAY,ISR203_PAY,ISR204_PAY,ISR205_PAY,ISR206_PAY,ISR207_PAY,ISR208_PAY,ISR209_PAY,ISR210_PAY
                             ,ISR211_PAY,ISR212_PAY)
	select A.본부,A.본부명,A.지사,A.지사명,A.지점,A.지점명,A.팀,A.팀명,A.레벨,A.순서
          ,A.TOTAL_PAY,A.LIFE_TOT_PAY,A.FIRE_TOT_PAY,A.CARE_TOT_PAY
          							 
          ,ISR101_PAY,ISR102_PAY,ISR103_PAY,ISR104_PAY,ISR105_PAY,ISR106_PAY,ISR107_PAY,ISR108_PAY,ISR109_PAY,ISR110_PAY
          ,ISR111_PAY,ISR112_PAY,ISR113_PAY,ISR114_PAY,ISR115_PAY,ISR116_PAY,ISR117_PAY,ISR118_PAY,ISR119_PAY,ISR120_PAY
          ,ISR121_PAY,ISR122_PAY
          ,ISR201_PAY,ISR202_PAY,ISR203_PAY,ISR204_PAY,ISR205_PAY,ISR206_PAY,ISR207_PAY,ISR208_PAY,ISR209_PAY,ISR210_PAY
          ,ISR211_PAY,ISR212_PAY
	from #tmp_상세 A 
	     INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드, @ACCYYMM) B ON A.점포코드 = B.점포코드


	/************************************************************************************************************************************************************************************
	  9. 최종 결과
	*************************************************************************************************************************************************************************************/
	SELECT * 
	FROM  #tmp_최종결과
	ORDER BY 순서--,본부,지사,지점,팀
 
	
 END
