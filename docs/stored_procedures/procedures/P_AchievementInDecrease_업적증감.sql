-- =============================================
-- Author:		S.H.J
-- Create date: 2016.10.18
-- Description:	업적증감

-- EXEC P_AchievementInDecrease_업적증감 '0000000001','201510'
-- =============================================
CREATE PROCEDURE [dbo].[P_AchievementInDecrease_업적증감]
@점포코드		AS NVARCHAR(10)
, @업적년월		AS NVARCHAR(8)


AS
DECLARE	@CUR_MON_S		AS	NVARCHAR(8)
,		@CUR_MON_E		AS	NVARCHAR(8)

,		@P00_MON		AS NVARCHAR(6)
,		@P01_MON		AS NVARCHAR(6)
,		@P02_MON		AS NVARCHAR(6)
,		@P03_MON		AS NVARCHAR(6)

,		@P00_FIRSTDAY	AS NVARCHAR(8)
,		@P01_FIRSTDAY	AS NVARCHAR(8)
,		@P02_FIRSTDAY	AS NVARCHAR(8)
,		@P03_FIRSTDAY	AS NVARCHAR(8)

,		@P00_LASTDAY	AS NVARCHAR(8)
,		@P01_LASTDAY	AS NVARCHAR(8)
,		@P02_LASTDAY	AS NVARCHAR(8)
,		@P03_LASTDAY	AS NVARCHAR(8)
;

BEGIN
	 
	SET NOCOUNT ON;

	
	SET @P00_MON = @업적년월;
	SET @P01_MON = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -1, CONVERT(DATETIME, @업적년월 + '01')), 112), 1, 6);
	SET @P02_MON = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -2, CONVERT(DATETIME, @업적년월 + '01')), 112), 1, 6);
	SET @P03_MON = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -3, CONVERT(DATETIME, @업적년월 + '01')), 112), 1, 6);

	SET @P00_FIRSTDAY = @P00_MON + '01';
	SET @P01_FIRSTDAY = @P01_MON + '01';
	SET @P02_FIRSTDAY = @P02_MON + '01';
	SET @P03_FIRSTDAY = @P03_MON + '01';

	SET @P00_LASTDAY = CONVERT(NVARCHAR(8), DATEADD(dd, -1, CAST(CONVERT(NVARCHAR, DATEADD(MM, 1, CONVERT(DATETIME, @업적년월 + '01')), 112) AS DATETIME)), 112);
	SET @P01_LASTDAY = CONVERT(NVARCHAR(8), DATEADD(dd, -1, CAST(@P00_MON + '01' AS DATETIME)), 112);
	SET @P02_LASTDAY = CONVERT(NVARCHAR(8), DATEADD(dd, -1, CAST(@P01_MON + '01' AS DATETIME)), 112);
	SET @P03_LASTDAY = CONVERT(NVARCHAR(8), DATEADD(dd, -1, CAST(@P02_MON + '01' AS DATETIME)), 112);

	/************************************************************************************************************************************************************************************
	  1.기본자료
	*************************************************************************************************************************************************************************************/

	SELECT	CD.본부명
	,		CD.지사명
	,		CD.지점명
	,		CD.순서3
	,		SALES_MON	=	MAX(
							CASE WHEN ISDATE(CD.설립승인일) = 1 
							THEN DATEDIFF(MONTH	, CONVERT(DATETIME, SUBSTRING(CD.설립승인일, 1, 4) + '-' + SUBSTRING(CD.설립승인일, 5, 2) + '-' + SUBSTRING(CD.설립승인일, 7, 2), 120)
												, CONVERT(DATETIME, SUBSTRING(@업적년월, 1, 4) + '-' + SUBSTRING(@업적년월, 5, 2) + '-01', 120)
												) + 1
							ELSE 0
							END)  
	,		GB_COMPANY	=	MAX(CD.점포구분)
	,		DT_BIRTH	=	MAX(CD.설립승인일)

	,		SUM(RD.P00_LREC)	AS P00_LREC
	,		SUM(RD.P00_FREC)	AS P00_FREC
	,		SUM(RD.P00_LMON)	AS P00_LMON
	,		SUM(RD.P00_FMON)	AS P00_FMON
							 	   		
	,		SUM(RD.P01_LREC)	AS P01_LREC
	,		SUM(RD.P01_FREC)	AS P01_FREC
	,		SUM(RD.P01_LMON)	AS P01_LMON
	,		SUM(RD.P01_FMON)	AS P01_FMON
							 	   		
	,		SUM(RD.P02_LREC)	AS P02_LREC
	,		SUM(RD.P02_FREC)	AS P02_FREC
	,		SUM(RD.P02_LMON)	AS P02_LMON
	,		SUM(RD.P02_FMON)	AS P02_FMON
							 	   		
	,		SUM(RD.P03_LREC)	AS P03_LREC
	,		SUM(RD.P03_FREC)	AS P03_FREC
	,		SUM(RD.P03_LMON)	AS P03_LMON
	,		SUM(RD.P03_FMON)	AS P03_FMON

	INTO #TEMP_기본자료
	FROM	(
			--당월 실적
			SELECT	CD_DEPT
			,		P00_LREC	=	SUM(LIFE_REC)
			,		P00_FREC	=	SUM(FIRE_REC)
			,		P00_LMON	=	SUM(LIFE_MON)
			,		P00_FMON	=	SUM(FIRE_MON)

			,		P01_LREC	=	0
			,		P01_FREC	=	0
			,		P01_LMON	=	0
			,		P01_FMON	=	0

			,		P02_LREC	=	0
			,		P02_FREC	=	0
			,		P02_LMON	=	0
			,		P02_FMON	=	0

			,		P03_LREC	=	0
			,		P03_FREC	=	0
			,		P03_LMON	=	0
			,		P03_FMON	=	0

			FROM	DBO.[UFN_GET_SALES_RESULT_ONLYLONG](@P00_FIRSTDAY, @P00_LASTDAY, '')		U1
			GROUP BY CD_DEPT

			UNION ALL
			--전월 실적
			SELECT	CD_DEPT
			,		P00_LREC	=	0
			,		P00_FREC	=	0
			,		P00_LMON	=	0
			,		P00_FMON	=	0

			,		P01_LREC	=	SUM(LIFE_REC)
			,		P01_FREC	=	SUM(FIRE_REC)
			,		P01_LMON	=	SUM(LIFE_MON)
			,		P01_FMON	=	SUM(FIRE_MON)

			,		P02_LREC	=	0
			,		P02_FREC	=	0
			,		P02_LMON	=	0
			,		P02_FMON	=	0

			,		P03_LREC	=	0
			,		P03_FREC	=	0
			,		P03_LMON	=	0
			,		P03_FMON	=	0

			FROM	DBO.[UFN_GET_SALES_RESULT_ONLYLONG](@P01_FIRSTDAY, @P01_LASTDAY, '정산')		U1
			GROUP BY CD_DEPT

			UNION ALL
			--전전월 실적
			SELECT	CD_DEPT
			,		P00_LREC	=	0
			,		P00_FREC	=	0
			,		P00_LMON	=	0
			,		P00_FMON	=	0

			,		P01_LREC	=	0
			,		P01_FREC	=	0
			,		P01_LMON	=	0
			,		P01_FMON	=	0

			,		P02_LREC	=	SUM(LIFE_REC)
			,		P02_FREC	=	SUM(FIRE_REC)
			,		P02_LMON	=	SUM(LIFE_MON)
			,		P02_FMON	=	SUM(FIRE_MON)

			,		P03_LREC	=	0
			,		P03_FREC	=	0
			,		P03_LMON	=	0
			,		P03_FMON	=	0

			FROM	DBO.[UFN_GET_SALES_RESULT_ONLYLONG](@P02_FIRSTDAY, @P02_LASTDAY, '정산')		U1
			GROUP BY CD_DEPT

			UNION ALL
			--전전월 실적
			SELECT	CD_DEPT
			,		P00_LREC	=	0
			,		P00_FREC	=	0
			,		P00_LMON	=	0
			,		P00_FMON	=	0

			,		P01_LREC	=	0
			,		P01_FREC	=	0
			,		P01_LMON	=	0
			,		P01_FMON	=	0

			,		P02_LREC	=	0
			,		P02_FREC	=	0
			,		P02_LMON	=	0
			,		P02_FMON	=	0

			,		P03_LREC	=	SUM(LIFE_REC)
			,		P03_FREC	=	SUM(FIRE_REC)
			,		P03_LMON	=	SUM(LIFE_MON)
			,		P03_FMON	=	SUM(FIRE_MON)

			FROM	DBO.[UFN_GET_SALES_RESULT_ONLYLONG](@P03_FIRSTDAY, @P03_LASTDAY, '정산')		U1
			GROUP BY CD_DEPT
			)								RD
			INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) CD ON RD.CD_DEPT = CD.점포코드
 
	GROUP BY CD.본부명,	CD.지사명,	CD.지점명,	CD.순서3

	/************************************************************************************************************************************************************************************
	  2.최종결과
	*************************************************************************************************************************************************************************************/
	SELECT	CT.본부명
	,		CT.지사명
	,		CT.지점명
	,		CT.순서3
	--,		CT.SALES_MON
	--,		ISNULL(SY.NM_CODE, '')		AS 점포구분
	--,		ISNULL(CT.DT_BIRTH, '')		AS 설립승인일
	--전체
	,		총계_당월건수 					=	CT.P00_LREC + CT.P00_FREC
	,		총계_당월월납P 					=	CT.P00_LMON + CT.P00_FMON
	,		총계_전월건수 					=	CT.P01_LREC + CT.P01_FREC
	,		총계_전월월납P 					=	CT.P01_LMON + CT.P01_FMON
			
	,		총계_전월대비신장율건수 		=	CASE WHEN CT.P01_LREC + CT.P01_FREC = 0 THEN 100
												ELSE (((CT.P00_LREC + CT.P00_FREC) - (CT.P01_LREC + CT.P01_FREC)) * 1.0) / (CT.P01_LREC + CT.P01_FREC) * 100
												END
	,		총계_전월대비신장율월납P 		=	CASE WHEN CT.P01_LMON + CT.P01_FMON = 0 THEN 100
			 									ELSE (((CT.P00_LMON + CT.P00_FMON) - (CT.P01_LMON + CT.P01_FMON)) * 1.0) / (CT.P01_LMON + CT.P01_FMON) * 100
												END
	,		총계_전분기평균건수 			=	FLOOR((CT.P01_LREC + CT.P01_FREC + CT.P02_LREC + CT.P02_FREC + CT.P03_LREC + CT.P03_FREC) / 3)
	,		총계_전분기평균월납P 			=	FLOOR((CT.P01_LMON + CT.P01_FMON + CT.P02_LMON + CT.P02_FMON + CT.P03_LMON + CT.P03_FMON) / 3)
	,		총계_전분기평균대비신장율건수 	=	CASE WHEN FLOOR((CT.P01_LREC + CT.P01_FREC + CT.P02_LREC + CT.P02_FREC + CT.P03_LREC + CT.P03_FREC) / 3) = 0 THEN 100
												ELSE ((CT.P00_LREC + CT.P00_FREC) - FLOOR((CT.P01_LREC + CT.P01_FREC + CT.P02_LREC + CT.P02_FREC + CT.P03_LREC + CT.P03_FREC) / 3)) * 1.0
													/ FLOOR((CT.P01_LREC + CT.P01_FREC + CT.P02_LREC + CT.P02_FREC + CT.P03_LREC + CT.P03_FREC) / 3) * 100
												END
	,		총계_전분기평균대비신장율월납P 	=	CASE WHEN FLOOR((CT.P01_LMON + CT.P01_FMON + CT.P02_LMON + CT.P02_FMON + CT.P03_LMON + CT.P03_FMON) / 3) = 0 THEN 100
												ELSE ((CT.P00_LMON + CT.P00_FMON) - FLOOR((CT.P01_LMON + CT.P01_FMON + CT.P02_LMON + CT.P02_FMON + CT.P03_LMON + CT.P03_FMON) / 3)) * 1.0
													/ FLOOR((CT.P01_LMON + CT.P01_FMON + CT.P02_LMON + CT.P02_FMON + CT.P03_LMON + CT.P03_FMON) / 3) * 100
												END
	--생보
	,		생보계_당월건수 					=	CT.P00_LREC
	,		생보계_당월월납P 					=	CT.P00_LMON
	,		생보계_전월건수 					=	CT.P01_LREC
	,		생보계_전월월납P 					=	CT.P01_LMON
	
	,		생보계_전월대비신장율건수 			=	CASE WHEN CT.P01_LREC = 0 THEN 100
													ELSE ((CT.P00_LREC - CT.P01_LREC) * 1.0) / (CT.P01_LREC) * 100
													END
	,		생보계_전월대비신장율월납P 			=	CASE WHEN CT.P01_LMON = 0 THEN 100
			 										ELSE ((CT.P00_LMON - CT.P01_LMON) * 1.0) / (CT.P01_LMON) * 100
													END
	,		생보계_전분기평균건수 				=	FLOOR((CT.P01_LREC + CT.P02_LREC + CT.P03_LREC) / 3)
	,		생보계_전분기평균월납P 				=	FLOOR((CT.P01_LMON + CT.P02_LMON + CT.P03_LMON) / 3)
	,		생보계_전분기평균대비신장율건수		=	CASE WHEN FLOOR((CT.P01_LREC + CT.P02_LREC + CT.P03_LREC) / 3) = 0 THEN 100
													ELSE (CT.P00_LREC - FLOOR((CT.P01_LREC + CT.P02_LREC + CT.P03_LREC) / 3)) * 1.0
														/ FLOOR((CT.P01_LREC + CT.P02_LREC + CT.P03_LREC) / 3) * 100
													END
	,		생보계_전분기평균대비신장율월납P 	=	CASE WHEN FLOOR((CT.P01_LMON + CT.P02_LMON + CT.P03_LMON) / 3) = 0 THEN 100
													ELSE (CT.P00_LMON - FLOOR((CT.P01_LMON + CT.P02_LMON + CT.P03_LMON) / 3)) * 1.0
														/ FLOOR((CT.P01_LMON + CT.P02_LMON + CT.P03_LMON) / 3) * 100
													END
	--손보
	,		손보계_당월건수 					=	CT.P00_FREC
	,		손보계_당월월납P 					=	CT.P00_FMON
	,		손보계_전월건수 					=	CT.P01_FREC
	,		손보계_전월월납P 					=	CT.P01_FMON
	
	,		손보계_전월대비신장율건수 			=	CASE WHEN CT.P01_FREC = 0 THEN 100
													ELSE ((CT.P00_FREC - CT.P01_FREC) * 1.0) / (CT.P01_FREC) * 100
													END
	,		손보계_전월대비신장율월납P 			=	CASE WHEN CT.P01_FMON = 0 THEN 100
			 										ELSE ((CT.P00_FMON - CT.P01_FMON) * 1.0) / (CT.P01_FMON) * 100
													END
	,		손보계_전분기평균건수 				=	FLOOR((CT.P01_FREC + CT.P02_FREC + CT.P03_FREC) / 3)
	,		손보계_전분기평균월납P 				=	FLOOR((CT.P01_FMON + CT.P02_FMON + CT.P03_FMON) / 3)
	,		손보계_전분기평균대비신장율건수		=	CASE WHEN FLOOR((CT.P01_FREC + CT.P02_FREC + CT.P03_FREC) / 3) = 0 THEN 100
													ELSE (CT.P00_FREC - FLOOR((CT.P01_FREC + CT.P02_FREC + CT.P03_FREC) / 3)) * 1.0
														/ FLOOR((CT.P01_FREC + CT.P02_FREC + CT.P03_FREC) / 3) * 100
													END
	,		손보계_전분기평균대비신장율월납P 	=	CASE WHEN FLOOR((CT.P01_FMON + CT.P02_FMON + CT.P03_FMON) / 3) = 0 THEN 100
													ELSE (CT.P00_FMON - FLOOR((CT.P01_FMON + CT.P02_FMON + CT.P03_FMON) / 3)) * 1.0
														/ FLOOR((CT.P01_FMON + CT.P02_FMON + CT.P03_FMON) / 3) * 100
													END

	FROM	#TEMP_기본자료				CT
			LEFT OUTER JOIN SY_HRCODE	SY	ON	SY.CL_CODE = 'IS21' AND CT.GB_COMPANY = SY.CD_CODE
	WHERE	CT.지점명 IS NOT NULL
	ORDER BY CT.순서3
 
	 
END

