-- =============================================
-- Author:		S.H.J
-- Create date: 2016.10.24
-- Description:	지사별 사업계획 조회

-- EXEC P_BusinessPlanPgm_지사별사업계획_조회 '0000000001','2014'
-- =============================================
CREATE PROCEDURE [dbo].[P_BusinessPlanPgm_지사별사업계획_조회]
@점포코드		AS NVARCHAR(10)
, @사업년도		AS NVARCHAR(4)

AS
BEGIN
	 
	SET NOCOUNT ON;
	
	--사업계획
	SELECT	CD.본부		
	,		cd.본부명			 
	,		CD.지사
	,		BP.CD_DIVISION				 
									 
	,		BP.BIZ_YYYY
	,		BP.BIZ_GUBUN
	,		BP.NM_DIVISION

	,		BP.PYEAR_AVG

	,		BP.MON_01
	,		BP.MON_02
	,		BP.MON_03
	,		ROUND(CASE WHEN BP.BIZ_GUBUN IN ('B01','B02','B03','B04')
			THEN	BP.MON_03
			ELSE	BP.MON_01
				+	BP.MON_02
				+	BP.MON_03 
			END,0)				AS AVG_01

	,		BP.MON_04
	,		BP.MON_05
	,		BP.MON_06
	,		ROUND(CASE WHEN BP.BIZ_GUBUN IN ('B01','B02','B03','B04')
			THEN	BP.MON_06
			ELSE	BP.MON_04
				+	BP.MON_05
				+	BP.MON_06 
			END,0)				AS AVG_02
	,		ROUND(CASE WHEN BP.BIZ_GUBUN IN ('B01','B02','B03','B04')
			THEN	BP.MON_06
			ELSE	(
					BP.MON_01
				+	BP.MON_02
				+	BP.MON_03 
				+	BP.MON_04
				+	BP.MON_05
				+	BP.MON_06
					) / 6
			END,0)				AS HALF_AVG1

	,		BP.MON_07
	,		BP.MON_08
	,		BP.MON_09
	,		ROUND(CASE WHEN BP.BIZ_GUBUN IN ('B01','B02','B03','B04')
			THEN	BP.MON_09
			ELSE	BP.MON_07
				+	BP.MON_08
				+	BP.MON_09 
			END,0)				AS AVG_03

	,		BP.MON_10
	,		BP.MON_11
	,		BP.MON_12
	,		ROUND(CASE WHEN BP.BIZ_GUBUN IN ('B01','B02','B03','B04')
			THEN	BP.MON_12
			ELSE	BP.MON_10
				+	BP.MON_11
				+	BP.MON_12 
			END,0)				AS AVG_04
	,		ROUND(CASE WHEN BP.BIZ_GUBUN IN ('B01','B02','B03','B04')
			THEN	BP.MON_12
			ELSE	(
					BP.MON_07
				+	BP.MON_08
				+	BP.MON_09 
				+	BP.MON_10
				+	BP.MON_11
				+	BP.MON_12
					) / 6 
			END,0)				AS HALF_AVG2

	,		ROUND(CASE WHEN BP.BIZ_GUBUN IN ('B01','B02','B03','B04')
			THEN	BP.MON_12
			ELSE	BP.MON_01
				+	BP.MON_02
				+	BP.MON_03 
				+	BP.MON_04
				+	BP.MON_05
				+	BP.MON_06 
				+	BP.MON_07
				+	BP.MON_08
				+	BP.MON_09 
				+	BP.MON_10
				+	BP.MON_11
				+	BP.MON_12 
			END,0)				AS TOTAL_AMT

	,		ISNULL(CS.YN_CLOSE, 'F')	AS YN_CLOSE
	,		순서3		 
	
	FROM	통계_지사별사업계획							BP
			 
			INNER JOIN F_ORG_TopDown(@점포코드)	CD ON BP.CD_DIVISION = CD.점포코드
			--마감정보
			LEFT OUTER JOIN 통계_지사별사업계획_마감	CS	ON	BP.BIZ_YYYY = CS.BIZ_YYYY AND BP.CD_DIVISION = CS.CD_DIVISION
			LEFT OUTER JOIN SY_HRCODE					S1	ON	S1.CL_CODE = 'IS132' AND BP.BIZ_GUBUN = S1.CD_CODE
			
	WHERE	BP.BIZ_YYYY = @사업년도
 

	ORDER BY CD.순서3
	;

END

