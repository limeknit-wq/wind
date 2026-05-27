

CREATE PROC [dbo].[P_FSSOffSiteSurveillancePlannerReport_상시감시지표_설계사_조회]
/*========================================================*/
-- 작성일	:	2012.05.03
-- 작성자	:	OH.J.S
-- 수정일   :   2016.08.19
-- 수정자   :   BSPARK
-- 설명		:	상시감시지표 설계사 - 조회
-- 변경이력	:	
-- EXEC P_FSSOffSiteSurveillancePlannerReport_상시감시지표_설계사_조회 '2016','1','1'
-- EXEC USP_FSSOffSiteSurveillancePlannerReport_Sel01 '2014','4','1'
/*========================================================*/
 @평가년도			AS	NVARCHAR(4)
,@분기				AS	NVARCHAR(1)

,@탭				AS	NVARCHAR(10)
AS

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

	IF @탭 = '1'
		--분기별
		SELECT	FS.년도
		,		FS.분기
		,		RG.점포코드							AS 본부코드
		,		REPLACE(RG.점포명, '지역본부', '')	AS 본부명
		,		DV.점포코드							AS 지사코드
		,		DV.점포명							AS 지사명
		,		FS.점포코드							AS 지점코드
		,		BR.점포명							AS 지점명

		,		FS.개설월							AS 개설월
		,		S1.NM_CODE							AS 점포구분
		,		FS.개설차월							AS 개설차월
		
		,		FS.등록설계사수1
		,		FS.등록설계사수2
		,		FS.등록설계사수3
		,		FS.등록설계사수계
		,		FS.직전3개월비가동설계사수1
		,		FS.직전3개월비가동설계사수2
		,		FS.직전3개월비가동설계사수3
		,		FS.직전3개월비가동설계사수계
		,		FS.설계사비가동율 * 100				AS 설계사비가동율
		,		FS.전월말기준비가동설계사수1
		,		FS.전월말기준비가동설계사수2
		,		FS.전월말기준비가동설계사수3
		,		FS.전월말기준비가동설계사수계
		,		FS.가동전환설계사수1
		,		FS.가동전환설계사수2
		,		FS.가동전환설계사수3
		,		FS.가동전환설계사수계
		,		FS.비가동설계사전환율 * 100			AS 비가동설계사전환율
		,		FS.전년동월등록설계사수1
		,		FS.전년동월등록설계사수2
		,		FS.전년동월등록설계사수3
		,		FS.전년동월등록설계사수계
		,		FS.등록유지설계사수1
		,		FS.등록유지설계사수2
		,		FS.등록유지설계사수3
		,		FS.등록유지설계사수계
		,		FS.[13회차설계사등록유지율] * 100	AS [13회차설계사등록유지율]

		FROM	FS_OFFSITE_SURVEILLANCE_T02	FS
				LEFT OUTER JOIN 점포마스터		BR	ON	FS.점포코드 = BR.점포코드
				LEFT OUTER JOIN 점포마스터		DV	ON	BR.직상점포코드 = DV.점포코드
				LEFT OUTER JOIN 점포마스터		RG	ON	DV.직상점포코드 = RG.점포코드

				LEFT OUTER JOIN SY_HRCODE	S1	ON	S1.CL_CODE = 'IS21' AND FS.점포구분 = S1.CD_CODE
		WHERE	FS.년도 = @평가년도
		AND		FS.분기 = @분기
		--AND		AC.YN_LEASEDISPLAY = 'T'
		ORDER BY BR.순서1
		;

	--ELSE IF @탭 = '2'
	--	--년간
	--	SELECT	FS.EVAL_YYYY
	--	,		FS.CD_REGION
	--	,		REPLACE(FS.NM_REGION, '지역본부', '')	AS NM_REGION
	--	,		FS.CD_DIVISION
	--	,		FS.NM_DIVISION

	--	,		SUM(FS.B_QUARTER1)	AS B_QUARTER1
	--	,		SUM(FS.B_QUARTER2)	AS B_QUARTER2
	--	,		SUM(FS.B_QUARTER3)	AS B_QUARTER3
	--	,		SUM(FS.B_QUARTER4)	AS B_QUARTER4

	--	,		SUM(FS.U_QUARTER1)	AS U_QUARTER1
	--	,		SUM(FS.U_QUARTER2)	AS U_QUARTER2
	--	,		SUM(FS.U_QUARTER3)	AS U_QUARTER3
	--	,		SUM(FS.U_QUARTER4)	AS U_QUARTER4

	--	,		SUM(FS.M_QUARTER1)	AS M_QUARTER1
	--	,		SUM(FS.M_QUARTER2)	AS M_QUARTER2
	--	,		SUM(FS.M_QUARTER3)	AS M_QUARTER3
	--	,		SUM(FS.M_QUARTER4)	AS M_QUARTER4

	--	,		SUM(FS.S_QUARTER1)	AS S_QUARTER1
	--	,		SUM(FS.S_QUARTER2)	AS S_QUARTER2
	--	,		SUM(FS.S_QUARTER3)	AS S_QUARTER3
	--	,		SUM(FS.S_QUARTER4)	AS S_QUARTER4

	--	,		SUM(FS.C_QUARTER1)	AS C_QUARTER1
	--	,		SUM(FS.C_QUARTER2)	AS C_QUARTER2
	--	,		SUM(FS.C_QUARTER3)	AS C_QUARTER3
	--	,		SUM(FS.C_QUARTER4)	AS C_QUARTER4

	--	,		SUM(FS.R_QUARTER1)	AS R_QUARTER1
	--	,		SUM(FS.R_QUARTER2)	AS R_QUARTER2
	--	,		SUM(FS.R_QUARTER3)	AS R_QUARTER3
	--	,		SUM(FS.R_QUARTER4)	AS R_QUARTER4

	--	,		MAX(FS.Y_QUARTER1)	AS Y_QUARTER1
	--	,		MAX(FS.Y_QUARTER2)	AS Y_QUARTER2
	--	,		MAX(FS.Y_QUARTER3)	AS Y_QUARTER3
	--	,		MAX(FS.Y_QUARTER4)	AS Y_QUARTER4

	--	,		MAX(FS.GRADE1)		AS GRADE1
	--	,		MAX(FS.GRADE2)		AS GRADE2
	--	,		MAX(FS.GRADE3)		AS GRADE3
	--	,		MAX(FS.GRADE4)		AS GRADE4

	--	FROM	(
	--			SELECT	FS.EVAL_YYYY
	--			,		DV.CD_DEPT							AS CD_REGION
	--			,		DV.NM_DEPT							AS NM_REGION
	--			,		FS.CD_DIVISION
	--			,		FS.NM_DIVISION

	--			,		CASE WHEN FS.[QUARTER] = '1' THEN FS.B_AVER ELSE 0 END B_QUARTER1
	--			,		CASE WHEN FS.[QUARTER] = '2' THEN FS.B_AVER ELSE 0 END B_QUARTER2
	--			,		CASE WHEN FS.[QUARTER] = '3' THEN FS.B_AVER ELSE 0 END B_QUARTER3
	--			,		CASE WHEN FS.[QUARTER] = '4' THEN FS.B_AVER ELSE 0 END B_QUARTER4

	--			,		CASE WHEN FS.[QUARTER] = '1' THEN FS.U_AVER ELSE 0 END U_QUARTER1
	--			,		CASE WHEN FS.[QUARTER] = '2' THEN FS.U_AVER ELSE 0 END U_QUARTER2
	--			,		CASE WHEN FS.[QUARTER] = '3' THEN FS.U_AVER ELSE 0 END U_QUARTER3
	--			,		CASE WHEN FS.[QUARTER] = '4' THEN FS.U_AVER ELSE 0 END U_QUARTER4

	--			,		CASE WHEN FS.[QUARTER] = '1' THEN FS.M_AVER ELSE 0 END M_QUARTER1
	--			,		CASE WHEN FS.[QUARTER] = '2' THEN FS.M_AVER ELSE 0 END M_QUARTER2
	--			,		CASE WHEN FS.[QUARTER] = '3' THEN FS.M_AVER ELSE 0 END M_QUARTER3
	--			,		CASE WHEN FS.[QUARTER] = '4' THEN FS.M_AVER ELSE 0 END M_QUARTER4

	--			,		CASE WHEN FS.[QUARTER] = '1' THEN FS.S_AVER ELSE 0 END S_QUARTER1
	--			,		CASE WHEN FS.[QUARTER] = '2' THEN FS.S_AVER ELSE 0 END S_QUARTER2
	--			,		CASE WHEN FS.[QUARTER] = '3' THEN FS.S_AVER ELSE 0 END S_QUARTER3
	--			,		CASE WHEN FS.[QUARTER] = '4' THEN FS.S_AVER ELSE 0 END S_QUARTER4

	--			,		CASE WHEN FS.[QUARTER] = '1' THEN FS.C_AVER ELSE 0 END C_QUARTER1
	--			,		CASE WHEN FS.[QUARTER] = '2' THEN FS.C_AVER ELSE 0 END C_QUARTER2
	--			,		CASE WHEN FS.[QUARTER] = '3' THEN FS.C_AVER ELSE 0 END C_QUARTER3
	--			,		CASE WHEN FS.[QUARTER] = '4' THEN FS.C_AVER ELSE 0 END C_QUARTER4

	--			,		CASE WHEN FS.[QUARTER] = '1' THEN FS.U_RATA ELSE 0 END R_QUARTER1
	--			,		CASE WHEN FS.[QUARTER] = '2' THEN FS.U_RATA ELSE 0 END R_QUARTER2
	--			,		CASE WHEN FS.[QUARTER] = '3' THEN FS.U_RATA ELSE 0 END R_QUARTER3
	--			,		CASE WHEN FS.[QUARTER] = '4' THEN FS.U_RATA ELSE 0 END R_QUARTER4

	--			,		CASE WHEN FS.[QUARTER] = '1' THEN FS.YN_ACHIEVE ELSE '' END Y_QUARTER1
	--			,		CASE WHEN FS.[QUARTER] = '2' THEN FS.YN_ACHIEVE ELSE '' END Y_QUARTER2
	--			,		CASE WHEN FS.[QUARTER] = '3' THEN FS.YN_ACHIEVE ELSE '' END Y_QUARTER3
	--			,		CASE WHEN FS.[QUARTER] = '4' THEN FS.YN_ACHIEVE ELSE '' END Y_QUARTER4

	--			,		CASE WHEN FS.[QUARTER] = '1' THEN FS.CUR_GRADE ELSE '' END GRADE1
	--			,		CASE WHEN FS.[QUARTER] = '2' THEN FS.CUR_GRADE ELSE '' END GRADE2
	--			,		CASE WHEN FS.[QUARTER] = '3' THEN FS.CUR_GRADE ELSE '' END GRADE3
	--			,		CASE WHEN FS.[QUARTER] = '4' THEN FS.CUR_GRADE ELSE '' END GRADE4

	--			FROM	FS_OFFSITE_SURVEILLANCE_T02			A
	--					LEFT OUTER JOIN OG_DEPT		B	ON	FS.CD_DIVISION = BR.CD_DEPT
	--					LEFT OUTER JOIN OG_DEPT		E	ON	BR.CD_DIVISION = DV.CD_DEPT
	--					LEFT OUTER JOIN	(
	--									SELECT	DV.CD_DEPT
	--									,		MAX(AC.YN_LEASEDISPLAY)		AS YN_LEASEDISPLAY
	--									FROM	IS_ACCCOMPANY			AC
	--											LEFT OUTER JOIN OG_DEPT	BR	ON	AC.CD_DEPT = BR.CD_DEPT
	--											LEFT OUTER JOIN OG_DEPT	DV	ON	BR.CD_DIVISION = DV.CD_DEPT
	--									WHERE	1=1
	--									GROUP BY DV.CD_DEPT
	--									)			C	ON	BR.CD_DEPT = AC.CD_DEPT
	--			WHERE	FS.EVAL_YYYY = @평가년도
	--			AND		AC.YN_LEASEDISPLAY = 'T'
	--			) AA
	--			LEFT OUTER JOIN OG_DEPT	BB	ON	FS.CD_DIVISION = BR.CD_DEPT
	--	GROUP BY FS.EVAL_YYYY, FS.CD_REGION, FS.NM_REGION, FS.CD_DIVISION, FS.NM_DIVISION, BR.NO_SORT
	--	ORDER BY BR.NO_SORT
	--	;
		
END

