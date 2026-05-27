

CREATE PROC [dbo].[P_BuildingRentView_점포임차조회]
/*========================================================*/
-- 작성일	:	2016.05.17
-- 작성자	:	
-- 설명		:	점포-임차현황 조회  
-- 변경이력	:	
-- EXEC P_BuildingRentView_점포임차조회 '0000000001','ISR105','201608'

/*========================================================*/
 @점포코드				AS	NVARCHAR(10)
,@보험사코드			AS	NVARCHAR(10)
,@업적년월				AS	NVARCHAR(6)
AS
DECLARE @CONTACTDT_S	AS	NVARCHAR(8)
,		@CONTACTDT_E	AS	NVARCHAR(8)

,		@CONTACTDT_D1_S	AS	NVARCHAR(8)
,		@CONTACTDT_D1_E	AS	NVARCHAR(8)

,		@CONTACTDT_D2 	AS	NVARCHAR(8)
,		@CONTACTDT_D3 	AS	NVARCHAR(8)

,		@CONTACTDT_D2_S AS	NVARCHAR(8)
,		@CONTACTDT_D2_E AS	NVARCHAR(8)

,		@CONTACTDT_D3_S AS	NVARCHAR(8)
,		@CONTACTDT_D3_E AS	NVARCHAR(8)
;

SET		@CONTACTDT_S = @업적년월 + '01'
SET		@CONTACTDT_E = @업적년월 + '31'

SET		@CONTACTDT_D1_S  =  SUBSTRING(CONVERT(VARCHAR(8),DATEADD(month, -1, @CONTACTDT_S )  , 112), 1, 6 )  + '01'
SET		@CONTACTDT_D1_E  =  SUBSTRING(CONVERT(VARCHAR(8),DATEADD(month, -1, @CONTACTDT_S )  , 112), 1, 6 )  + '31'

SET		@CONTACTDT_D2	 =  SUBSTRING(CONVERT(VARCHAR(8),DATEADD(month, -2, @CONTACTDT_S )  , 112), 1, 6 )   
SET		@CONTACTDT_D3	 =  SUBSTRING(CONVERT(VARCHAR(8),DATEADD(month, -3, @CONTACTDT_S )  , 112), 1, 6 )   

SET		@CONTACTDT_D2_S	 =  @CONTACTDT_D2 + '01'
SET		@CONTACTDT_D2_E	 =  @CONTACTDT_D2 + '31'

SET		@CONTACTDT_D3_S	 =  @CONTACTDT_D3 + '01'
SET		@CONTACTDT_D3_E	 =  @CONTACTDT_D3 + '31'

BEGIN
--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
--SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;

WITH CTE_LEASE	
(	ISRCORPCD
,	NM_ISRCORP
,	CD_LV2
,	NM_LV2		--레벨2
,	CD_LV4
,	NM_LV4		--레벨4
,	CD_LV5
,	NM_LV5		--레벨5

,	DT_RENTSTART
,	DT_RENTEND

,	RENTAL_AREA
,	EXCLUSIVE_AREA

,	DEPOSIT_AMT
,	RENTAL_AMT
,	MAINTN_AMT
,	FURNITURE_AMT
,	INTERIOR_AMT
,	CVTMON_AMT
,	GOAL_TOTAL
,	NEXTMON_AMT
,	MEMO

,	M0_MONP
,	M0_CVTP

,	AVR_3MON
,	PCT_EXPECT

,	M1_MONP
,	M1_CVTP
,	M2_MONP
,	M2_ACCP
,	M3_MONP
,	M3_ACCP

,	BR_SORT
,	DV_SORT
,	RG_SORT
,	ISR_SORT
)
AS
	(	
	SELECT  RT.보험사코드	AS ISRCORPCD
	,		S1.NM_CODE		AS NM_ISRCORP
	,		BB.본부			AS CD_LV2		--본부
	,		BB.본부명		AS NM_LV2
	,		BB.지사			AS CD_LV4		--지사
	,		BB.지사명		AS NM_LV4
	,		BB.지점			AS CD_LV5		--지점
	,		BB.지점명		AS NM_LV5
	
	,		RT.임차개시일		AS DT_RENTSTART
	,		RT.임차종료일		AS DT_RENTEND

	,		CAST(RT.임차면적 AS NUMERIC(10, 0))		AS RENTAL_AREA
	,		CAST(RT.전용면적 AS NUMERIC(10, 0))	AS EXCLUSIVE_AREA

	,		RT.보증금
	,		RT.월임차료
	,		RT.월관리비
	,		RT.집기
	,		RT.인테리어
	,		RT.환산월임차료
	,		RT.목표계
	,		RT.목표계	AS NEXTMON_AMT
	,		RT.비고
	
	,		M0.M0_MONP
	,		M0.M0_CVTP

	,		FLOOR((M1.M1_MONP + M2.M2_MONP + M3.M3_MONP) / 3)	AS AVR_3MON
	,		CASE WHEN RT.목표계 = 0 THEN 0
			ELSE FLOOR(M0.M0_MONP / RT.목표계 * 100)
			END													AS PCT_EXPECT
	
	,		M1.M1_MONP
	,		M1.M1_CVTP
	,		M2.M2_MONP
	,		M2.M2_ACCP
	,		M3.M3_MONP
	,		M3.M3_ACCP
	
	,		BB.순서3		AS BR_SORT
	,		BB.순서3		AS DV_SORT
	,		BB.순서3		AS RG_SORT
	,		S1.NO_SORT		AS ISR_SORT

	FROM	점포_임차정보						RT	 (NOLOCK) --IS_ISRCORPBRANCHLEASE
			--LEFT OUTER JOIN 점포마스터			AC	ON	RT.점포코드 = AC.점포코드		-- 지점 정보IS_ACCCOMPANY  임차한 곳의 본부 정보
			--LEFT OUTER JOIN 점포마스터			BR	ON	AC.점포코드 = BR.점포코드 --AND BR.점포레벨 = '5' --AND BR.점포코드 = AC.점포코드 
			--LEFT OUTER JOIN 점포마스터			DV	ON	BR.직상점포코드 = DV.점포코드 --AND DV.점포레벨 = '4' --AND DV.점포코드 = BR.점포코드 --
			--LEFT OUTER JOIN 점포마스터			RG	ON	DV.직상점포코드 = RG.점포코드 --AND RG.점포레벨 = '2' --AND RG.점포코드 = DV.점포코드 --
			--※선택한 조직으로 조회
	        INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) BB ON RT.점포코드 = BB.점포코드 AND (@업적년월 BETWEEN LEFT(BB.시작일,6) AND LEFT(BB.종료일,6)) 

			LEFT OUTER JOIN SY_HRCODE			S1	 (NOLOCK) ON	S1.CL_CODE = 'IS01' AND RT.보험사코드 = S1.CD_CODE
			
			--당월신계약 (원수사별)
			LEFT OUTER JOIN (
							SELECT	B.점포코드
							,		A.보험사코드
							,		SUM(A.월납P)			AS M0_MONP
							,		SUM(A.월납환산P)		AS M0_CVTP
							FROM	계약마스터	A (NOLOCK) 
									, 사원마스터 B (NOLOCK) 
							WHERE	A.계약일자 BETWEEN @CONTACTDT_S AND @CONTACTDT_E --BETWEEN @CONTACTDT_S AND @CONTACTDT_E // BETWEEN '20160101' AND '20160131'
							AND A.모집사원코드 = B.사원코드
							GROUP BY B.점포코드, A.보험사코드
							) M0
				ON	RT.점포코드 = M0.점포코드 AND RT.보험사코드 = M0.보험사코드
		 
			-- 전월 환산P, 월납P
			LEFT OUTER JOIN (
							SELECT	B.점포코드
							,		A.보험사코드
							,		SUM(A.월납P)			AS M1_MONP
							,		SUM(A.월납환산P)		AS M1_CVTP
							FROM	계약마스터	A (NOLOCK) 
									, 사원마스터 B (NOLOCK) 
							WHERE	A.계약일자 BETWEEN @CONTACTDT_D1_S AND @CONTACTDT_D1_E --BETWEEN @CONTACTDT_D1_S AND @CONTACTDT_D1_E // BETWEEN '20151201' AND '20151231'		--전월				
							GROUP BY B.점포코드, A.보험사코드
							) M1
				ON	RT.점포코드 = M1.점포코드 AND RT.보험사코드 = M1.보험사코드

			-- 전전월 월납P, 정산P
			LEFT OUTER JOIN (
							SELECT	A.CD_COMPANY
							,		A.ISRCORPCD
								
							,		SUM	(
										CASE 
										WHEN	ISRCORPCD = 'ISR101' AND INITEMCD = '102' THEN A.CONTACTAMT
										WHEN	ISRCORPCD = 'ISR102' AND INITEMCD = '102' THEN A.CONTACTAMT
										WHEN	ISRCORPCD = 'ISR103' AND INITEMCD = '102' THEN A.CONTACTAMT
										WHEN	ISRCORPCD = 'ISR104' AND INITEMCD = '104' THEN A.CONTACTAMT
										WHEN	ISRCORPCD = 'ISR105' AND INITEMCD = '102' THEN A.CONTACTAMT
										WHEN	ISRCORPCD = 'ISR106' AND INITEMCD = '118' THEN A.CONTACTAMT
										WHEN	ISRCORPCD = 'ISR107' AND INITEMCD = '116' THEN A.CONTACTAMT
										WHEN	ISRCORPCD = 'ISR108' AND INITEMCD = '102' THEN A.CONTACTAMT
										ELSE	0
										END
										)								AS M2_MONP
							,		SUM	(
										CASE 
										WHEN	ISRCORPCD = 'ISR101' AND INITEMCD = '102' THEN A.CONTACTAMT
										WHEN	ISRCORPCD = 'ISR102' AND INITEMCD = '102' THEN A.CONTACTAMT
										WHEN	ISRCORPCD = 'ISR103' AND INITEMCD = '102' THEN A.CONTACTAMT
										WHEN	ISRCORPCD = 'ISR104' AND INITEMCD = '104' THEN A.CONTACTAMT
										WHEN	ISRCORPCD = 'ISR105' AND INITEMCD = '102' THEN A.CONTACTAMT
										WHEN	ISRCORPCD = 'ISR106' AND INITEMCD = '118' THEN A.CONTACTAMT
										WHEN	ISRCORPCD = 'ISR107' AND INITEMCD = '116' THEN A.CONTACTAMT
										WHEN	ISRCORPCD = 'ISR108' AND INITEMCD = '102' THEN A.CONTACTAMT
										ELSE	0
										END
										)								AS M2_ACCP
							FROM	IS_INCOMERESULT		A  (NOLOCK) 
							WHERE	ACCYYMM		= @CONTACTDT_D2
							AND		INITEMGBCD	= 'C01'
							GROUP BY A.CD_COMPANY, A.ISRCORPCD
							) M2
				ON	RT.점포코드 = M2.CD_COMPANY AND RT.보험사코드 = M2.ISRCORPCD

			-- 전전전월 월납P, 정산P
			LEFT OUTER JOIN (
							SELECT	A.CD_COMPANY
							,		A.ISRCORPCD
								
							,		SUM	(
										CASE 
										WHEN	ISRCORPCD = 'ISR101' AND INITEMCD = '102' THEN A.CONTACTAMT
										WHEN	ISRCORPCD = 'ISR102' AND INITEMCD = '102' THEN A.CONTACTAMT
										WHEN	ISRCORPCD = 'ISR103' AND INITEMCD = '102' THEN A.CONTACTAMT
										WHEN	ISRCORPCD = 'ISR104' AND INITEMCD = '104' THEN A.CONTACTAMT
										WHEN	ISRCORPCD = 'ISR105' AND INITEMCD = '102' THEN A.CONTACTAMT
										WHEN	ISRCORPCD = 'ISR106' AND INITEMCD = '118' THEN A.CONTACTAMT
										WHEN	ISRCORPCD = 'ISR107' AND INITEMCD = '116' THEN A.CONTACTAMT
										WHEN	ISRCORPCD = 'ISR108' AND INITEMCD = '102' THEN A.CONTACTAMT
										ELSE	0
										END
										)								AS M3_MONP
							,		SUM	(
										CASE 
										WHEN	ISRCORPCD = 'ISR101' AND INITEMCD = '102' THEN A.CONTACTAMT
										WHEN	ISRCORPCD = 'ISR102' AND INITEMCD = '102' THEN A.CONTACTAMT
										WHEN	ISRCORPCD = 'ISR103' AND INITEMCD = '102' THEN A.CONTACTAMT
										WHEN	ISRCORPCD = 'ISR104' AND INITEMCD = '104' THEN A.CONTACTAMT
										WHEN	ISRCORPCD = 'ISR105' AND INITEMCD = '102' THEN A.CONTACTAMT
										WHEN	ISRCORPCD = 'ISR106' AND INITEMCD = '118' THEN A.CONTACTAMT
										WHEN	ISRCORPCD = 'ISR107' AND INITEMCD = '116' THEN A.CONTACTAMT
										WHEN	ISRCORPCD = 'ISR108' AND INITEMCD = '102' THEN A.CONTACTAMT
										ELSE	0
										END
										)								AS M3_ACCP
							FROM	IS_INCOMERESULT		A  (NOLOCK) 
							WHERE	ACCYYMM		= @CONTACTDT_D3
							AND		INITEMGBCD	= 'C01'
							GROUP BY A.CD_COMPANY, A.ISRCORPCD
							) M3
				ON	RT.점포코드 = M3.CD_COMPANY AND RT.보험사코드 = M3.ISRCORPCD
	WHERE	1=1
	AND		RT.임차상태 = 'A'	--임차중
	AND		BB.사용여부 = 'T'
	--AND		(len(@점포코드)=0 OR BB.점포코드 = @점포코드)
	AND		(len(@보험사코드)=0 OR RT.보험사코드 = @보험사코드)
	)
	
	------------------------------------------------------------------------------------------------
	--지역별 / 관리지사별 / 지점별 / 증권번호별 소계조회
	-- 4 : 전체계
	-- 3 : 원수사별
	-- 2 : 지역별
	-- 1 : 지사별
	-- 0 : 지점별
	--------------------------------------------------------------------------------------------------
	SELECT	A.*
	FROM	(
			SELECT	NM_ISRCORP	=	CASE (GROUPING(A.ISRCORPCD) + GROUPING(A.CD_LV2) + GROUPING(A.CD_LV4) + GROUPING(A.CD_LV5))	--
									WHEN 0 THEN ''
									WHEN 1 THEN ''
									WHEN 2 THEN ''
									WHEN 3 THEN MAX(A.NM_ISRCORP)
									WHEN 4 THEN '전체'
									END

			,		NM_LV2	=	CASE (GROUPING(A.ISRCORPCD) + GROUPING(A.CD_LV2) + GROUPING(A.CD_LV4) + GROUPING(A.CD_LV5))	--
									WHEN 0 THEN ''
									WHEN 1 THEN ''
									WHEN 2 THEN MAX(A.NM_LV2)
									WHEN 3 THEN ''
									WHEN 4 THEN ''
									END
			,		NM_LV4	=	CASE (GROUPING(A.ISRCORPCD) + GROUPING(A.CD_LV2) + GROUPING(A.CD_LV4) + GROUPING(A.CD_LV5))	--
									WHEN 0 THEN ''
									WHEN 1 THEN MAX(A.NM_LV4)
									WHEN 2 THEN ''
									WHEN 3 THEN ''
									WHEN 4 THEN ''
									END

			,		NM_LV5	=	CASE (GROUPING(A.ISRCORPCD) + GROUPING(A.CD_LV2) + GROUPING(A.CD_LV4) + GROUPING(A.CD_LV5))	--
									WHEN 0 THEN MAX(A.NM_LV5)
									WHEN 1 THEN ''
									WHEN 2 THEN ''
									WHEN 3 THEN ''
									WHEN 4 THEN ''
									END

			,		NO_SORT1	=	MIN(A.ISR_SORT)
			,		NO_SORT2	=	MIN(A.BR_SORT)
			,		NO_SORT3	=	MIN(A.DV_SORT)
			,		ROW_LEVEL	=	CASE (GROUPING(A.ISRCORPCD) + GROUPING(A.CD_LV2) + GROUPING(A.CD_LV4) + GROUPING(A.CD_LV5))	--
									WHEN 0 THEN 5
									WHEN 1 THEN 4
									WHEN 2 THEN 3
									WHEN 3 THEN 2
									WHEN 4 THEN 1
									END
									
			,		DT_RENTSTART	=	MAX(A.DT_RENTSTART)
			,		DT_RENTEND		=	MAX(A.DT_RENTEND)

			,		RENTAL_AREA		=	ISNULL(SUM(A.RENTAL_AREA), 0)
			,		EXCLUSIVE_AREA	=	ISNULL(SUM(A.EXCLUSIVE_AREA), 0)
			
			,		DEPOSIT_AMT		=	ISNULL(SUM(A.DEPOSIT_AMT), 0)
			,		RENTAL_AMT		=	ISNULL(SUM(A.RENTAL_AMT), 0)
			,		MAINTN_AMT		=	ISNULL(SUM(A.MAINTN_AMT), 0)
			,		FURNITURE_AMT	=	ISNULL(SUM(A.FURNITURE_AMT), 0)
			,		INTERIOR_AMT	=	ISNULL(SUM(A.INTERIOR_AMT), 0)
			,		CVTMON_AMT		=	ISNULL(SUM(A.CVTMON_AMT), 0)
			,		GOAL_TOTAL		=	ISNULL(SUM(A.GOAL_TOTAL), 0)
			,		NEXTMON_AMT		=	ISNULL(SUM(A.NEXTMON_AMT), 0)
			,		MEMO			=	CASE (GROUPING(A.ISRCORPCD) + GROUPING(A.CD_LV2) + GROUPING(A.CD_LV4) + GROUPING(A.CD_LV5))	--
										WHEN 0 THEN MAX(A.MEMO)
										WHEN 1 THEN ''
										WHEN 2 THEN ''
										WHEN 3 THEN ''
										WHEN 4 THEN ''
										END

			,		M0_MONP			=	ISNULL(SUM(A.M0_MONP), 0)
			,		M0_CVTP			=	ISNULL(SUM(A.M0_CVTP), 0)

			,		AVR_3MON		=	ISNULL(SUM(A.AVR_3MON), 0)
			,		PCT_EXPECT		=	ISNULL(SUM(A.PCT_EXPECT), 0)

			,		M1_MONP			=	ISNULL(SUM(A.M1_MONP), 0)
			,		M1_CVTP			=	ISNULL(SUM(A.M1_CVTP), 0)
			,		M2_MONP			=	ISNULL(SUM(A.M2_MONP), 0)
			,		M2_ACCP			=	ISNULL(SUM(A.M2_ACCP), 0)
			,		M3_MONP			=	ISNULL(SUM(A.M3_MONP), 0)
			,		M3_ACCP			=	ISNULL(SUM(A.M3_ACCP), 0)
			
			FROM	CTE_LEASE	A
			WHERE	1=1
			AND		A.NM_ISRCORP IS NOT NULL
			GROUP BY A.ISRCORPCD, A.CD_LV2, A.CD_LV4, A.CD_LV5		--
			WITH  ROLLUP
			) A
	ORDER BY A.NO_SORT1, A.NO_SORT2, A.ROW_LEVEL
	;

END

