-- =============================================
-- Author:		S.H.J
-- Create date: 2016.08.05
-- Description:	FP수수료 월마감 통계

-- EXEC P_FPMonthlyReport_FP수수료월마감통계 '0000000001', '201510'
-- =============================================
CREATE PROCEDURE [dbo].[P_FPMonthlyReport_FP수수료월마감통계]
@점포코드		AS NVARCHAR(10)
, @업적년월		AS NVARCHAR(6)

AS
BEGIN

	SET NOCOUNT ON;

	-- 0. 집계성 테이블 =================================================================================================================
	CREATE TABLE #tmp_최종(
	
	본부명			VARCHAR(50),
	지사명			VARCHAR(50),
	지점명			VARCHAR(50),
	--점포코드		VARCHAR(10),

	구분			VARCHAR(10),

	모집			NUMERIC(18,0),
	성과			NUMERIC(18,0),
	유지			NUMERIC(18,0),
	정착지원		NUMERIC(18,0),
	도입양성		NUMERIC(18,0),
	표준FP			NUMERIC(18,0),
	일시납			NUMERIC(18,0),
	일반			NUMERIC(18,0),
	자동차			NUMERIC(18,0),
	기타			NUMERIC(18,0),
	계				NUMERIC(18,0),

	순서1			BIGINT,
	순서2			BIGINT,

	)
	-- 0. 끝 ============================================================================================================================

	-- 1. 기초자료 테이블 ===============================================================================================================

	SELECT * INTO #tmp_기초자료 FROM(

	--FP수수료
	SELECT	PD.CD_BRANCH
	,		SUM(CASE WHEN PD.ACCITEMCODE IN ('F0101') THEN PD.PAY_CHARGE ELSE 0 END)										AS F01	--모집
	,		SUM(CASE WHEN PD.ACCITEMCODE IN ('F0104','F3001','F3002') THEN PD.PAY_CHARGE ELSE 0 END)						AS F02	--성과, 환수,환수(수)
	,		SUM(CASE WHEN PD.ACCITEMCODE IN ('F0102','F0103','F0105','F2001','F2002') THEN PD.PAY_CHARGE ELSE 0 END)		AS F03	--계약관리I,II,선지급수수료,부활수수료,부활수수료(수)
	,		0																												AS F04	--리크루팅(정착지원)
	,		0																												AS F05	--리크루팅(도입양성)
	,		0																												AS F06	--표준FP,표준FP환수
	,		SUM(CASE WHEN PD.ACCITEMCODE IN ('F0301') AND PD.BOJONG_CODE <> '일반' THEN PD.PAY_CHARGE ELSE 0 END)			AS F07	--일시납
	,		SUM(CASE WHEN PD.ACCITEMCODE IN ('F0301','F3005') AND PD.BOJONG_CODE = '일반' THEN PD.PAY_CHARGE ELSE 0 END)	AS F08	--일반,일반환수
	,		SUM(CASE WHEN PD.ACCITEMCODE IN ('F0403','F3016') THEN PD.PAY_CHARGE ELSE 0 END)								AS F09	--자동차,자동차환수
	,		0																												AS F10	--기타
	,		0																												AS F99	--송금요청 총액
	--수령인원
	,		COUNT(DISTINCT CASE WHEN PD.ACCITEMCODE IN ('F0101') THEN PD.NO_EMP ELSE NULL END)										AS C01	--모집
	,		COUNT(DISTINCT CASE WHEN PD.ACCITEMCODE IN ('F0104','F3001','F3002') THEN PD.NO_EMP ELSE NULL END)						AS C02	--성과, 환수,환수(수)
	,		COUNT(DISTINCT CASE WHEN PD.ACCITEMCODE IN ('F0102','F0103','F0105','F2001','F2002') THEN PD.NO_EMP ELSE NULL END)		AS C03	--계약관리I,II,선지급수수료,부활수수료,부활수수료(수)
	,		0																														AS C04	--리크루팅(정착지원)
	,		0																														AS C05	--리크루팅(도입양성)
	,		0																														AS C06	--표준FP,표준FP환수
	,		COUNT(DISTINCT CASE WHEN PD.ACCITEMCODE IN ('F0301') AND PD.BOJONG_CODE <> '일반' THEN PD.NO_EMP ELSE NULL END)			AS C07	--일시납
	,		COUNT(DISTINCT CASE WHEN PD.ACCITEMCODE IN ('F0301','F3005') AND PD.BOJONG_CODE = '일반' THEN PD.NO_EMP ELSE NULL END)	AS C08	--일반,일반환수
	,		COUNT(DISTINCT CASE WHEN PD.ACCITEMCODE IN ('F0403','F3016') THEN PD.NO_EMP ELSE NULL END)								AS C09	--자동차,자동차환수
	,		0																														AS C10	--기타
	,		0																														AS C99

	FROM	FAV5_PREMIUM_EACHDATA_RESULT		PD
			INNER JOIN	(
						SELECT	ACCYYMM
						,		NO_EMP
						FROM	FI_FPPREMIUM_TRANSFER
						WHERE	ACCYYMM = @업적년월
						GROUP BY ACCYYMM, NO_EMP
						)						TF	ON	PD.ACCYYMM = TF.ACCYYMM AND PD.NO_EMP = TF.NO_EMP

	WHERE	PD.ACCYYMM = @업적년월
	AND		PD.YN_TARGET = 'T'
		
	GROUP BY PD.CD_BRANCH



	UNION ALL

	SELECT	PD.CD_BRANCH
	,		0																						AS F01	--모집
	,		0																						AS F02	--성과, 환수,환수(수)
	,		0																						AS F03	--계약관리I,II,선지급수수료,부활수수료,부활수수료(수)
	,		SUM(CASE WHEN PD.ACCITEMCODE IN ('F4001') THEN PD.PAY_AMOUNT ELSE 0 END)				AS F04	--리크루팅(정착지원)
	,		SUM(CASE WHEN PD.ACCITEMCODE IN ('F4002') THEN PD.PAY_AMOUNT ELSE 0 END)				AS F05	--리크루팅(도입양성)
	,		SUM(CASE WHEN PD.ACCITEMCODE IN ('F0208','F3015') THEN PD.PAY_AMOUNT ELSE 0 END)		AS F06	--표준FP,표준FP환수
	,		0																						AS F07	--일시납
	,		0																						AS F08	--일반,일반환수
	,		0																						AS F09	--자동차,자동차환수
	,		SUM(	CASE
					WHEN PD.ACCITEMCODE NOT IN ('F0101','F0104','F3001','F3002','F0102','F0103','F0105','F2001','F2002','F0301','F3005','F0403','F3016')
					THEN PD.PAY_AMOUNT ELSE 0 END)													AS F10	--기타
	,		0																						AS F99
	--수령인원
	,		0																							AS C01	--모집
	,		0																							AS C02	--성과, 환수,환수(수)
	,		0																							AS C03	--계약관리I,II,선지급수수료,부활수수료,부활수수료(수)
	,		COUNT(DISTINCT CASE WHEN PD.ACCITEMCODE IN ('F4001') THEN PD.NO_EMP ELSE NULL END)			AS C04	--리크루팅(정착지원)
	,		COUNT(DISTINCT CASE WHEN PD.ACCITEMCODE IN ('F4002') THEN PD.NO_EMP ELSE NULL END)			AS C05	--리크루팅(도입양성)
	,		COUNT(DISTINCT CASE WHEN PD.ACCITEMCODE IN ('F0208','F3015') THEN PD.NO_EMP ELSE NULL END)		AS C06	--표준FP,표준FP환수
	,		0																							AS C07	--일시납
	,		0																							AS C08	--일반,일반환수
	,		0																							AS C09	--자동차,자동차환수
	,		COUNT(DISTINCT	CASE
							WHEN PD.ACCITEMCODE NOT IN ('F0101','F0104','F3001','F3002','F0102','F0103','F0105','F2001','F2002','F0301','F3005','F0403','F3016')
							THEN PD.NO_EMP ELSE NULL END)												AS C10	--기타
	,		COUNT(DISTINCT PD.NO_EMP)																	AS C99

	FROM	FAV5_PREMIUM_ACCITEM_RESULT			PD
			INNER JOIN	(
						SELECT	ACCYYMM
						,		NO_EMP
						FROM	FI_FPPREMIUM_TRANSFER
						WHERE	ACCYYMM = @업적년월
						GROUP BY ACCYYMM, NO_EMP
						)						TF	ON	PD.ACCYYMM = TF.ACCYYMM AND PD.NO_EMP = TF.NO_EMP

	WHERE	PD.ACCYYMM = @업적년월
	AND		PD.USE_YN = 'T'

	GROUP BY PD.CD_BRANCH

	UNION ALL

	--송금요청
	SELECT	PD.CD_DEPT																				AS CD_BRANCH
	,		0																						AS F01	--모집
	,		0																						AS F02	--성과, 환수,환수(수)
	,		0																						AS F03	--계약관리I,II,선지급수수료,부활수수료,부활수수료(수)
	,		0																						AS F04	--리크루팅(정착지원)
	,		0																						AS F05	--리크루팅(도입양성)
	,		0																						AS F06	--표준FP,표준FP환수
	,		0																						AS F07	--일시납
	,		0																						AS F08	--일반,일반환수
	,		0																						AS F09	--자동차,자동차환수
	,		0																						AS F10	--기타
	,		SUM(PD.TRANSFER_AMT)																	AS F99
	--수령인원
	,		0																							AS C01	--모집
	,		0																							AS C02	--성과, 환수,환수(수)
	,		0																							AS C03	--계약관리I,II,선지급수수료,부활수수료,부활수수료(수)
	,		0																							AS C04	--리크루팅(정착지원)
	,		0																							AS C05	--리크루팅(도입양성)
	,		0																							AS C06	--표준FP,표준FP환수
	,		0																							AS C07	--일시납
	,		0																							AS C08	--일반,일반환수
	,		0																							AS C09	--자동차,자동차환수
	,		0																							AS C10	--기타
	,		0																							AS C99

	FROM	FI_FPPREMIUM_TRANSFER		PD	

	WHERE	PD.ACCYYMM = @업적년월

	GROUP BY PD.CD_DEPT

	) DD
	

	-- 1. 끝 ============================================================================================================================

	-- 2. 임시집계 ======================================================================================================================

	SELECT * INTO #tmp_임시집계 FROM(
	
	SELECT A.CD_BRANCH
	,		SUM(A.F01)	AS F01
	,		SUM(A.F02)	AS F02
	,		SUM(A.F03)	AS F03
	,		SUM(A.F04)	AS F04
	,		SUM(A.F05)	AS F05
	,		SUM(A.F06)	AS F06
	,		SUM(A.F07)	AS F07
	,		SUM(A.F08)	AS F08
	,		SUM(A.F09)	AS F09
	,		SUM(A.F99) - (SUM(A.F01) + SUM(A.F02) + SUM(A.F03) + SUM(A.F04) + SUM(A.F05) + SUM(A.F06) + SUM(A.F07) + SUM(A.F08) + SUM(A.F09)) AS F10
	,		SUM(A.F99)	AS F99

	,		SUM(A.C01)	AS C01
	,		SUM(A.C02)	AS C02
	,		SUM(A.C03)	AS C03
	,		SUM(A.C04)	AS C04
	,		SUM(A.C05)	AS C05
	,		SUM(A.C06)	AS C06
	,		SUM(A.C07)	AS C07
	,		SUM(A.C08)	AS C08
	,		SUM(A.C09)	AS C09
	,		SUM(A.C10)	AS C10
	,		SUM(A.C99)	AS C99

	FROM #tmp_기초자료	A

	GROUP BY A.CD_BRANCH

	
	)aa

	-- 2. 끝 ============================================================================================================================
	
	

	-- 3. 임시집계2 ======================================================================================================================

	SELECT * INTO #tmp_임시집계2 FROM(
	SELECT	CT.CD_BRANCH
	,		'FP수수료'		AS GUBUN
	,		1				AS NO_SORT2

	,		CT.F01
	,		CT.F02
	,		CT.F03
	,		CT.F04
	,		CT.F05
	,		CT.F06
	,		CT.F07
	,		CT.F08
	,		CT.F09
	,		CT.F10
	,		CT.F99

	FROM	#tmp_임시집계		CT

	UNION ALL

	SELECT	CT.CD_BRANCH
	,		'수령인원'		AS GUBUN
	,		2				AS NO_SORT2

	,		CT.C01
	,		CT.C02
	,		CT.C03
	,		CT.C04
	,		CT.C05
	,		CT.C06
	,		CT.C07
	,		CT.C08
	,		CT.C09
	,		CT.C10
	,		CT.C99

	FROM	#tmp_임시집계	CT

	UNION ALL

	SELECT	CT.CD_BRANCH
	,		'1인당'			AS GUBUN
	,		3				AS NO_SORT2

	,		CASE WHEN CT.C01 = 0 THEN 0 ELSE CT.F01 / CT.C01 END
	,		CASE WHEN CT.C02 = 0 THEN 0 ELSE CT.F02 / CT.C02 END
	,		CASE WHEN CT.C03 = 0 THEN 0 ELSE CT.F03 / CT.C03 END
	,		CASE WHEN CT.C04 = 0 THEN 0 ELSE CT.F04 / CT.C04 END
	,		CASE WHEN CT.C05 = 0 THEN 0 ELSE CT.F05 / CT.C05 END
	,		CASE WHEN CT.C06 = 0 THEN 0 ELSE CT.F06 / CT.C06 END
	,		CASE WHEN CT.C07 = 0 THEN 0 ELSE CT.F07 / CT.C07 END
	,		CASE WHEN CT.C08 = 0 THEN 0 ELSE CT.F08 / CT.C08 END
	,		CASE WHEN CT.C09 = 0 THEN 0 ELSE CT.F09 / CT.C09 END
	,		CASE WHEN CT.C10 = 0 THEN 0 ELSE CT.F10 / CT.C10 END
	,		CASE WHEN CT.C99 = 0 THEN 0 ELSE CT.F99 / CT.C99 END

	FROM	#tmp_임시집계	CT

	)bb

	-- 3. 끝 ============================================================================================================================
	

	-- 4. 최종집계 ======================================================================================================================
	INSERT INTO #tmp_최종
	SELECT	'합계'				AS NM_REGION
	,		''					AS NM_DIVISION
	,		''					AS NM_BRANCH
	--,		CD.CD_BRANCH
	,		CT.GUBUN		AS GUBUN
	,		CASE WHEN CT.GUBUN = '1인당' THEN AVG(CT.F01) ELSE SUM(CT.F01) END	AS F01
	,		CASE WHEN CT.GUBUN = '1인당' THEN AVG(CT.F02) ELSE SUM(CT.F02) END	AS F02
	,		CASE WHEN CT.GUBUN = '1인당' THEN AVG(CT.F03) ELSE SUM(CT.F03) END	AS F03
	,		CASE WHEN CT.GUBUN = '1인당' THEN AVG(CT.F04) ELSE SUM(CT.F04) END	AS F04
	,		CASE WHEN CT.GUBUN = '1인당' THEN AVG(CT.F05) ELSE SUM(CT.F05) END	AS F05
	,		CASE WHEN CT.GUBUN = '1인당' THEN AVG(CT.F06) ELSE SUM(CT.F06) END	AS F06
	,		CASE WHEN CT.GUBUN = '1인당' THEN AVG(CT.F07) ELSE SUM(CT.F07) END	AS F07
	,		CASE WHEN CT.GUBUN = '1인당' THEN AVG(CT.F08) ELSE SUM(CT.F08) END	AS F08
	,		CASE WHEN CT.GUBUN = '1인당' THEN AVG(CT.F09) ELSE SUM(CT.F09) END	AS F09
	,		CASE WHEN CT.GUBUN = '1인당' THEN AVG(CT.F10) ELSE SUM(CT.F10) END	AS F10
	,		CASE WHEN CT.GUBUN = '1인당' THEN AVG(CT.F99) ELSE SUM(CT.F99) END	AS F99

	,		0				AS NO_SORT1
	,		CT.NO_SORT2		

	FROM	#tmp_임시집계2	CT
			INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) CD ON CT.CD_BRANCH = CD.점포코드

	GROUP BY CT.GUBUN, CT.NO_SORT2

	UNION ALL

	SELECT	CD.본부명	
	,		CD.지사명	
	,		CD.지점명	
	--,		CT.CD_BRANCH
	,		CT.GUBUN
	,		CT.F01
	,		CT.F02
	,		CT.F03
	,		CT.F04
	,		CT.F05
	,		CT.F06
	,		CT.F07
	,		CT.F08
	,		CT.F09
	,		CT.F10
	,		CT.F99

	,		CD.순서3
	,		NO_SORT2

	FROM	#tmp_임시집계2		CT
			INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) CD ON CT.CD_BRANCH = CD.점포코드

	-- 4. 끝 ============================================================================================================================

	SELECT	본부명	
	,		지사명	
	,		지점명	
		
	,		구분	
	
	,		모집	
	,		성과	
	,		유지	
	,		정착지원
	,		도입양성
	,		표준FP	
	,		일시납	
	,		일반	
	,		자동차	
	,		기타	
	,		계		
	
	,		CEILING(ROW_NUMBER()OVER (ORDER BY 순서1, 순서2) * 1.0 / 3) % 2		AS ROW_COLOR


	FROM #tmp_최종 ORDER BY 순서1,순서2


	-- EXEC P_FPMonthlyReport_FP수수료월마감통계 '0000000001', '201510'
	

END

