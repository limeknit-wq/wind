

CREATE PROC [dbo].[P_CommissionNetGainYear_수수료순증현황_연간]
/*========================================================*/
-- 작성일	:	2012.05.29
-- 작성자	:	OH.J.S
-- 설명		:	수수료순증현황 II - 조회(지점단위)
-- 변경이력	:	SELECT * FROM OG_DEPT
-- EXEC USP_BRPremiumNetIncrease_Sel02 '201312', '', '', ''
-- EXEC USP_BRPremiumNetIncrease_Sel02 '201304', '', ''
-- 현재 반영되어 있지 않음 필요 시 반영할 것 

-- EXEC P_CommissionNetGainYear_수수료순증현황_연간 'S','0000000001','201611'
-- EXEC P_CommissionNetGainYear_수수료순증현황_연간 'C','0000000001','201611'
/*========================================================*/
  @GBN					AS NVARCHAR(1)	-- 조회 S: 데이터조회, C: 컬럼조회
, @점포코드				AS NVARCHAR(10)
, @업적년월				AS NVARCHAR(6)
AS
DECLARE	@P01_MON		AS NVARCHAR(6)
,		@P02_MON		AS NVARCHAR(6)
,		@P03_MON		AS NVARCHAR(6)
,		@P04_MON		AS NVARCHAR(6)
,		@P05_MON		AS NVARCHAR(6)
,		@P06_MON		AS NVARCHAR(6)
,		@P07_MON		AS NVARCHAR(6)
,		@P08_MON		AS NVARCHAR(6)
,		@P09_MON		AS NVARCHAR(6)
,		@P10_MON		AS NVARCHAR(6)
,		@P11_MON		AS NVARCHAR(6)
,		@P12_MON		AS NVARCHAR(6)
,		@CD_REGION		AS NVARCHAR(10)
,		@CD_DIVISION	AS NVARCHAR(10)
,		@CD_BRANCH		AS NVARCHAR(10)

;

BEGIN

SET NOCOUNT ON

	SET @P01_MON = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -1, CONVERT(DATETIME, @업적년월 + '01')), 112), 1, 6);
	SET @P02_MON = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -2, CONVERT(DATETIME, @업적년월 + '01')), 112), 1, 6);
	SET @P03_MON = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -3, CONVERT(DATETIME, @업적년월 + '01')), 112), 1, 6);
	SET @P04_MON = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -4, CONVERT(DATETIME, @업적년월 + '01')), 112), 1, 6);
	SET @P05_MON = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -5, CONVERT(DATETIME, @업적년월 + '01')), 112), 1, 6);
	SET @P06_MON = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -6, CONVERT(DATETIME, @업적년월 + '01')), 112), 1, 6);
	SET @P07_MON = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -7, CONVERT(DATETIME, @업적년월 + '01')), 112), 1, 6);
	SET @P08_MON = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -8, CONVERT(DATETIME, @업적년월 + '01')), 112), 1, 6);
	SET @P09_MON = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -9, CONVERT(DATETIME, @업적년월 + '01')), 112), 1, 6);
	SET @P10_MON = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -10, CONVERT(DATETIME, @업적년월 + '01')), 112), 1, 6);
	SET @P11_MON = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -11, CONVERT(DATETIME, @업적년월 + '01')), 112), 1, 6);
	SET @P12_MON = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -12, CONVERT(DATETIME, @업적년월 + '01')), 112), 1, 6);

	IF @GBN = 'S'
	BEGIN

		SET @CD_REGION		= ISNULL((SELECT 본부 FROM 점포마스터 WHERE 점포코드 = @점포코드),'');
		SET @CD_DIVISION	= ISNULL((SELECT 지사 FROM 점포마스터 WHERE 점포코드 = @점포코드),'');
		SET @CD_BRANCH		= ISNULL((SELECT 지점 FROM 점포마스터 WHERE 점포코드 = @점포코드),'');
		 
		WITH CTE_RECORD
		(	CD_REGION
		,	NM_REGION
		,	CD_DIVISION
		,	NM_DIVISION
		,	CD_BRANCH
		,	NM_BRANCH
		,	NO_SORT
		--직3개월평균
		,	TOT_AVG03
		,	LIF_AVG03
		,	FIR_AVG03
		,	CAR_AVG03
		--년간평균
		,	TOT_AVG12
		,	LIF_AVG12
		,	FIR_AVG12
		,	CAR_AVG12

		,	TOT_12
		,	LIF_12
		,	FIR_12
		,	CAR_12

		,	TOT_11
		,	LIF_11
		,	FIR_11
		,	CAR_11

		,	TOT_10
		,	LIF_10
		,	FIR_10
		,	CAR_10

		,	TOT_09
		,	LIF_09
		,	FIR_09
		,	CAR_09

		,	TOT_08
		,	LIF_08
		,	FIR_08
		,	CAR_08

		,	TOT_07
		,	LIF_07
		,	FIR_07
		,	CAR_07

		,	TOT_06
		,	LIF_06
		,	FIR_06
		,	CAR_06

		,	TOT_05
		,	LIF_05
		,	FIR_05
		,	CAR_05

		,	TOT_04
		,	LIF_04
		,	FIR_04
		,	CAR_04

		,	TOT_03
		,	LIF_03
		,	FIR_03
		,	CAR_03

		,	TOT_02
		,	LIF_02
		,	FIR_02
		,	CAR_02

		,	TOT_01
		,	LIF_01
		,	FIR_01
		,	CAR_01
		)
		AS
			(
			--회사전체
			SELECT	B1.CD_REGION
			,		B1.NM_REGION
			,		B1.CD_DIVISION
			,		B1.NM_DIVISION
			,		B1.CD_BRANCH
			,		B1.NM_BRANCH
			,		B1.NO_SORT
			--직3개월평균
			,		FLOOR((ISNULL(SUM(P01.TOT_AMT), 0) + ISNULL(SUM(P02.TOT_AMT), 0) + ISNULL(SUM(P03.TOT_AMT), 0)) / 3)		AS TOT_AVG03
			,		FLOOR((ISNULL(SUM(P01.LIF_AMT), 0) + ISNULL(SUM(P02.LIF_AMT), 0) + ISNULL(SUM(P03.LIF_AMT), 0)) / 3)		AS LIF_AVG03
			,		FLOOR((ISNULL(SUM(P01.FIR_AMT), 0) + ISNULL(SUM(P02.FIR_AMT), 0) + ISNULL(SUM(P03.FIR_AMT), 0)) / 3)		AS FIR_AVG03
			,		FLOOR((ISNULL(SUM(P01.CAR_AMT), 0) + ISNULL(SUM(P02.CAR_AMT), 0) + ISNULL(SUM(P03.CAR_AMT), 0)) / 3)		AS CAR_AVG03
			--년간평균
			,		FLOOR(
							(
								ISNULL(SUM(P01.TOT_AMT), 0) + ISNULL(SUM(P02.TOT_AMT), 0) + ISNULL(SUM(P03.TOT_AMT), 0) + ISNULL(SUM(P04.TOT_AMT), 0) + ISNULL(SUM(P05.TOT_AMT), 0) + ISNULL(SUM(P06.TOT_AMT), 0)
							+	ISNULL(SUM(P07.TOT_AMT), 0) + ISNULL(SUM(P08.TOT_AMT), 0) + ISNULL(SUM(P09.TOT_AMT), 0) + ISNULL(SUM(P10.TOT_AMT), 0) + ISNULL(SUM(P11.TOT_AMT), 0) + ISNULL(SUM(P12.TOT_AMT), 0)
							)
					/ 12)						AS TOT_AVG12
			,		FLOOR(
							(
								ISNULL(SUM(P01.LIF_AMT), 0) + ISNULL(SUM(P02.LIF_AMT), 0) + ISNULL(SUM(P03.LIF_AMT), 0) + ISNULL(SUM(P04.LIF_AMT), 0) + ISNULL(SUM(P05.LIF_AMT), 0) + ISNULL(SUM(P06.LIF_AMT), 0)
							+	ISNULL(SUM(P07.LIF_AMT), 0) + ISNULL(SUM(P08.LIF_AMT), 0) + ISNULL(SUM(P09.LIF_AMT), 0) + ISNULL(SUM(P10.LIF_AMT), 0) + ISNULL(SUM(P11.LIF_AMT), 0) + ISNULL(SUM(P12.LIF_AMT), 0)
							)
					/ 12)						AS LIF_AVG12
			,		FLOOR(
							(
								ISNULL(SUM(P01.FIR_AMT), 0) + ISNULL(SUM(P02.FIR_AMT), 0) + ISNULL(SUM(P03.FIR_AMT), 0) + ISNULL(SUM(P04.FIR_AMT), 0) + ISNULL(SUM(P05.FIR_AMT), 0) + ISNULL(SUM(P06.FIR_AMT), 0)
							+	ISNULL(SUM(P07.FIR_AMT), 0) + ISNULL(SUM(P08.FIR_AMT), 0) + ISNULL(SUM(P09.FIR_AMT), 0) + ISNULL(SUM(P10.FIR_AMT), 0) + ISNULL(SUM(P11.FIR_AMT), 0) + ISNULL(SUM(P12.FIR_AMT), 0)
							)
					/ 12)						AS FIR_AVG12
			,		FLOOR(
							(
								ISNULL(SUM(P01.CAR_AMT), 0) + ISNULL(SUM(P02.CAR_AMT), 0) + ISNULL(SUM(P03.CAR_AMT), 0) + ISNULL(SUM(P04.CAR_AMT), 0) + ISNULL(SUM(P05.CAR_AMT), 0) + ISNULL(SUM(P06.CAR_AMT), 0)
							+	ISNULL(SUM(P07.CAR_AMT), 0) + ISNULL(SUM(P08.CAR_AMT), 0) + ISNULL(SUM(P09.CAR_AMT), 0) + ISNULL(SUM(P10.CAR_AMT), 0) + ISNULL(SUM(P11.CAR_AMT), 0) + ISNULL(SUM(P12.CAR_AMT), 0)
							)
					/ 12)						AS CAR_AVG12
			--월별평균
			,		ISNULL(SUM(P12.TOT_AMT), 0)		AS TOT_12
			,		ISNULL(SUM(P12.LIF_AMT), 0)		AS LIF_12
			,		ISNULL(SUM(P12.FIR_AMT), 0)		AS FIR_12
			,		ISNULL(SUM(P12.CAR_AMT), 0)		AS CAR_12

			,		ISNULL(SUM(P11.TOT_AMT), 0)		AS TOT_11
			,		ISNULL(SUM(P11.LIF_AMT), 0)		AS LIF_11
			,		ISNULL(SUM(P11.FIR_AMT), 0)		AS FIR_11
			,		ISNULL(SUM(P11.CAR_AMT), 0)		AS CAR_11

			,		ISNULL(SUM(P10.TOT_AMT), 0)		AS TOT_10
			,		ISNULL(SUM(P10.LIF_AMT), 0)		AS LIF_10
			,		ISNULL(SUM(P10.FIR_AMT), 0)		AS FIR_10
			,		ISNULL(SUM(P10.CAR_AMT), 0)		AS CAR_10

			,		ISNULL(SUM(P09.TOT_AMT), 0)		AS TOT_09
			,		ISNULL(SUM(P09.LIF_AMT), 0)		AS LIF_09
			,		ISNULL(SUM(P09.FIR_AMT), 0)		AS FIR_09
			,		ISNULL(SUM(P09.CAR_AMT), 0)		AS CAR_09

			,		ISNULL(SUM(P08.TOT_AMT), 0)		AS TOT_08
			,		ISNULL(SUM(P08.LIF_AMT), 0)		AS LIF_08
			,		ISNULL(SUM(P08.FIR_AMT), 0)		AS FIR_08
			,		ISNULL(SUM(P08.CAR_AMT), 0)		AS CAR_08

			,		ISNULL(SUM(P07.TOT_AMT), 0)		AS TOT_07
			,		ISNULL(SUM(P07.LIF_AMT), 0)		AS LIF_07
			,		ISNULL(SUM(P07.FIR_AMT), 0)		AS FIR_07
			,		ISNULL(SUM(P07.CAR_AMT), 0)		AS CAR_07

			,		ISNULL(SUM(P06.TOT_AMT), 0)		AS TOT_06
			,		ISNULL(SUM(P06.LIF_AMT), 0)		AS LIF_06
			,		ISNULL(SUM(P06.FIR_AMT), 0)		AS FIR_06
			,		ISNULL(SUM(P06.CAR_AMT), 0)		AS CAR_06

			,		ISNULL(SUM(P05.TOT_AMT), 0)		AS TOT_05
			,		ISNULL(SUM(P05.LIF_AMT), 0)		AS LIF_05
			,		ISNULL(SUM(P05.FIR_AMT), 0)		AS FIR_05
			,		ISNULL(SUM(P05.CAR_AMT), 0)		AS CAR_05

			,		ISNULL(SUM(P04.TOT_AMT), 0)		AS TOT_04
			,		ISNULL(SUM(P04.LIF_AMT), 0)		AS LIF_04
			,		ISNULL(SUM(P04.FIR_AMT), 0)		AS FIR_04
			,		ISNULL(SUM(P04.CAR_AMT), 0)		AS CAR_04

			,		ISNULL(SUM(P03.TOT_AMT), 0)		AS TOT_03
			,		ISNULL(SUM(P03.LIF_AMT), 0)		AS LIF_03
			,		ISNULL(SUM(P03.FIR_AMT), 0)		AS FIR_03
			,		ISNULL(SUM(P03.CAR_AMT), 0)		AS CAR_03

			,		ISNULL(SUM(P02.TOT_AMT), 0)		AS TOT_02
			,		ISNULL(SUM(P02.LIF_AMT), 0)		AS LIF_02
			,		ISNULL(SUM(P02.FIR_AMT), 0)		AS FIR_02
			,		ISNULL(SUM(P02.CAR_AMT), 0)		AS CAR_02

			,		ISNULL(SUM(P01.TOT_AMT), 0)		AS TOT_01
			,		ISNULL(SUM(P01.LIF_AMT), 0)		AS LIF_01
			,		ISNULL(SUM(P01.FIR_AMT), 0)		AS FIR_01
			,		ISNULL(SUM(P01.CAR_AMT), 0)		AS CAR_01

			FROM	(
					--지사 대상
					SELECT	BR.점포코드		AS CD_REGION
					,		'회사계'		AS NM_REGION
					,		''				AS CD_DIVISION
					,		''				AS NM_DIVISION
					,		BR.점포코드		AS CD_BRANCH
					,		''				AS NM_BRANCH
					,		BR.순서3		AS NO_SORT
					FROM	점포마스터				BR
					
					WHERE	1=1
					AND		BR.점포코드 = '0000000001'
					) B1
					LEFT OUTER JOIN	(
									--1개월전 수수료
									SELECT	C.점포코드								AS CD_DEPT
									,		SUM(A.PAYTOTAL)							AS TOT_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 4) = 'ISR1' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS LIF_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 4) = 'ISR2' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS FIR_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 3) = 'CAR' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS CAR_AMT
									FROM	IS_INCOMETOTAL					A (NOLOCK) 
											LEFT OUTER JOIN 점포마스터		C (NOLOCK) ON	A.CD_COMPANY = C.점포코드
									WHERE	A.ACCYYMM = @P01_MON
									AND		A.CD_COMPANY = '0000000001'
									GROUP BY C.점포코드
									) P01
						ON	B1.CD_BRANCH = P01.CD_DEPT
					LEFT OUTER JOIN	(
									--2개월전 수수료
									SELECT	C.점포코드								AS CD_DEPT
									,		SUM(A.PAYTOTAL)							AS TOT_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 4) = 'ISR1' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS LIF_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 4) = 'ISR2' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS FIR_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 3) = 'CAR' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS CAR_AMT
									FROM	IS_INCOMETOTAL					A (NOLOCK) 
											LEFT OUTER JOIN 점포마스터		C (NOLOCK) 	ON	A.CD_COMPANY = C.점포코드
									WHERE	A.ACCYYMM = @P02_MON
									AND		A.CD_COMPANY = '0000000001'
									GROUP BY C.점포코드
									) P02
						ON	B1.CD_BRANCH = P02.CD_DEPT
					LEFT OUTER JOIN	(
									--3개월전 수수료
									SELECT	C.점포코드								AS CD_DEPT
									,		SUM(A.PAYTOTAL)							AS TOT_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 4) = 'ISR1' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS LIF_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 4) = 'ISR2' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS FIR_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 3) = 'CAR' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS CAR_AMT
									FROM	IS_INCOMETOTAL					A (NOLOCK) 
											LEFT OUTER JOIN 점포마스터		C (NOLOCK) 	ON	A.CD_COMPANY = C.점포코드
									WHERE	A.ACCYYMM = @P03_MON
									AND		A.CD_COMPANY = '0000000001'
									GROUP BY C.점포코드
									) P03
						ON	B1.CD_BRANCH = P03.CD_DEPT
					LEFT OUTER JOIN	(
									--4개월전 수수료
									SELECT	C.점포코드								AS CD_DEPT
									,		SUM(A.PAYTOTAL)							AS TOT_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 4) = 'ISR1' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS LIF_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 4) = 'ISR2' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS FIR_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 3) = 'CAR' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS CAR_AMT
									FROM	IS_INCOMETOTAL					A (NOLOCK) 
											LEFT OUTER JOIN 점포마스터		C (NOLOCK) 	ON	A.CD_COMPANY = C.점포코드
									WHERE	A.ACCYYMM = @P04_MON
									AND		A.CD_COMPANY = '0000000001'
									GROUP BY C.점포코드
									) P04
						ON	B1.CD_BRANCH = P04.CD_DEPT
					LEFT OUTER JOIN	(
									--5개월전 수수료
									SELECT	C.점포코드								AS CD_DEPT
									,		SUM(A.PAYTOTAL)							AS TOT_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 4) = 'ISR1' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS LIF_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 4) = 'ISR2' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS FIR_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 3) = 'CAR' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS CAR_AMT
									FROM	IS_INCOMETOTAL					A (NOLOCK) 
											LEFT OUTER JOIN 점포마스터		C (NOLOCK) 	ON	A.CD_COMPANY = C.점포코드
									WHERE	A.ACCYYMM = @P05_MON
									AND		A.CD_COMPANY = '0000000001'
									GROUP BY C.점포코드
									) P05
						ON	B1.CD_BRANCH = P05.CD_DEPT
					LEFT OUTER JOIN	(
									--6개월전 수수료
									SELECT	C.점포코드								AS CD_DEPT
									,		SUM(A.PAYTOTAL)							AS TOT_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 4) = 'ISR1' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS LIF_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 4) = 'ISR2' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS FIR_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 3) = 'CAR' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS CAR_AMT
									FROM	IS_INCOMETOTAL					A (NOLOCK) 
											LEFT OUTER JOIN 점포마스터		C (NOLOCK) 	ON	A.CD_COMPANY = C.점포코드
									WHERE	A.ACCYYMM = @P06_MON
									AND		A.CD_COMPANY = '0000000001'
									GROUP BY C.점포코드
									) P06
						ON	B1.CD_BRANCH = P06.CD_DEPT
					LEFT OUTER JOIN	(
									--7개월전 수수료
									SELECT	C.점포코드								AS CD_DEPT
									,		SUM(A.PAYTOTAL)							AS TOT_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 4) = 'ISR1' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS LIF_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 4) = 'ISR2' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS FIR_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 3) = 'CAR' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS CAR_AMT
									FROM	IS_INCOMETOTAL					A (NOLOCK) 
											LEFT OUTER JOIN 점포마스터		C (NOLOCK) 	ON	A.CD_COMPANY = C.점포코드
									WHERE	A.ACCYYMM = @P07_MON
									AND		A.CD_COMPANY = '0000000001'
									GROUP BY C.점포코드
									) P07
						ON	B1.CD_BRANCH = P07.CD_DEPT
					LEFT OUTER JOIN	(
									--8개월전 수수료
									SELECT	C.점포코드								AS CD_DEPT
									,		SUM(A.PAYTOTAL)							AS TOT_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 4) = 'ISR1' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS LIF_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 4) = 'ISR2' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS FIR_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 3) = 'CAR' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS CAR_AMT
									FROM	IS_INCOMETOTAL					A (NOLOCK) 
											LEFT OUTER JOIN 점포마스터		C (NOLOCK) 	ON	A.CD_COMPANY = C.점포코드
									WHERE	A.ACCYYMM = @P08_MON
									AND		A.CD_COMPANY = '0000000001'
									GROUP BY C.점포코드
									) P08
						ON	B1.CD_BRANCH = P08.CD_DEPT
					LEFT OUTER JOIN	(
									--9개월전 수수료
									SELECT	C.점포코드								AS CD_DEPT
									,		SUM(A.PAYTOTAL)							AS TOT_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 4) = 'ISR1' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS LIF_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 4) = 'ISR2' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS FIR_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 3) = 'CAR' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS CAR_AMT
									FROM	IS_INCOMETOTAL					A (NOLOCK) 
											LEFT OUTER JOIN 점포마스터		C (NOLOCK) 	ON	A.CD_COMPANY = C.점포코드
									WHERE	A.ACCYYMM = @P09_MON
									AND		A.CD_COMPANY = '0000000001'
									GROUP BY C.점포코드
									) P09
						ON	B1.CD_BRANCH = P09.CD_DEPT
					LEFT OUTER JOIN	(
									--10개월전 수수료
									SELECT	C.점포코드								AS CD_DEPT
									,		SUM(A.PAYTOTAL)							AS TOT_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 4) = 'ISR1' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS LIF_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 4) = 'ISR2' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS FIR_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 3) = 'CAR' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS CAR_AMT
									FROM	IS_INCOMETOTAL					A (NOLOCK) 
											LEFT OUTER JOIN 점포마스터		C (NOLOCK) 	ON	A.CD_COMPANY = C.점포코드
									WHERE	A.ACCYYMM = @P10_MON
									AND		A.CD_COMPANY = '0000000001'
									GROUP BY C.점포코드
									) P10
						ON	B1.CD_BRANCH = P10.CD_DEPT
					LEFT OUTER JOIN	(
									--11개월전 수수료
									SELECT	C.점포코드								AS CD_DEPT
									,		SUM(A.PAYTOTAL)							AS TOT_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 4) = 'ISR1' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS LIF_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 4) = 'ISR2' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS FIR_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 3) = 'CAR' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS CAR_AMT
									FROM	IS_INCOMETOTAL					A (NOLOCK) 
											LEFT OUTER JOIN 점포마스터		C (NOLOCK) 	ON	A.CD_COMPANY = C.점포코드
									WHERE	A.ACCYYMM = @P11_MON
									AND		A.CD_COMPANY = '0000000001'
									GROUP BY C.점포코드
									) P11
						ON	B1.CD_BRANCH = P11.CD_DEPT
					LEFT OUTER JOIN	(
									--12개월전 수수료
									SELECT	C.점포코드								AS CD_DEPT
									,		SUM(A.PAYTOTAL)							AS TOT_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 4) = 'ISR1' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS LIF_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 4) = 'ISR2' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS FIR_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 3) = 'CAR' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS CAR_AMT
									FROM	IS_INCOMETOTAL					A (NOLOCK) 
											LEFT OUTER JOIN 점포마스터		C (NOLOCK) 	ON	A.CD_COMPANY = C.점포코드
									WHERE	A.ACCYYMM = @P12_MON
									AND		A.CD_COMPANY = '0000000001'
									GROUP BY C.점포코드
									) P12
						ON	B1.CD_BRANCH = P12.CD_DEPT
			WHERE	1=1
			GROUP BY B1.CD_REGION, B1.NM_REGION, B1.CD_DIVISION, B1.NM_DIVISION, B1.CD_BRANCH, B1.NM_BRANCH, B1.NO_SORT
			
			UNION ALL
			--지사별
			SELECT	B1.CD_REGION
			,		B1.NM_REGION
			,		B1.CD_DIVISION
			,		B1.NM_DIVISION
			,		B1.CD_BRANCH
			,		B1.NM_BRANCH
			,		B1.NO_SORT
			--직3개월평균
			,		FLOOR((ISNULL(P01.TOT_AMT, 0) + ISNULL(P02.TOT_AMT, 0) + ISNULL(P03.TOT_AMT, 0)) / 3)		AS TOT_AVG03
			,		FLOOR((ISNULL(P01.LIF_AMT, 0) + ISNULL(P02.LIF_AMT, 0) + ISNULL(P03.LIF_AMT, 0)) / 3)		AS LIF_AVG03
			,		FLOOR((ISNULL(P01.FIR_AMT, 0) + ISNULL(P02.FIR_AMT, 0) + ISNULL(P03.FIR_AMT, 0)) / 3)		AS FIR_AVG03
			,		FLOOR((ISNULL(P01.CAR_AMT, 0) + ISNULL(P02.CAR_AMT, 0) + ISNULL(P03.CAR_AMT, 0)) / 3)		AS CAR_AVG03
			--년간평균
			,		FLOOR(
							(
								ISNULL(P01.TOT_AMT, 0) + ISNULL(P02.TOT_AMT, 0) + ISNULL(P03.TOT_AMT, 0) + ISNULL(P04.TOT_AMT, 0) + ISNULL(P05.TOT_AMT, 0) + ISNULL(P06.TOT_AMT, 0)
							+	ISNULL(P07.TOT_AMT, 0) + ISNULL(P08.TOT_AMT, 0) + ISNULL(P09.TOT_AMT, 0) + ISNULL(P10.TOT_AMT, 0) + ISNULL(P11.TOT_AMT, 0) + ISNULL(P12.TOT_AMT, 0)
							)
					/ 12)						AS TOT_AVG12
			,		FLOOR(
							(
								ISNULL(P01.LIF_AMT, 0) + ISNULL(P02.LIF_AMT, 0) + ISNULL(P03.LIF_AMT, 0) + ISNULL(P04.LIF_AMT, 0) + ISNULL(P05.LIF_AMT, 0) + ISNULL(P06.LIF_AMT, 0)
							+	ISNULL(P07.LIF_AMT, 0) + ISNULL(P08.LIF_AMT, 0) + ISNULL(P09.LIF_AMT, 0) + ISNULL(P10.LIF_AMT, 0) + ISNULL(P11.LIF_AMT, 0) + ISNULL(P12.LIF_AMT, 0)
							)
					/ 12)						AS LIF_AVG12
			,		FLOOR(
							(
								ISNULL(P01.FIR_AMT, 0) + ISNULL(P02.FIR_AMT, 0) + ISNULL(P03.FIR_AMT, 0) + ISNULL(P04.FIR_AMT, 0) + ISNULL(P05.FIR_AMT, 0) + ISNULL(P06.FIR_AMT, 0)
							+	ISNULL(P07.FIR_AMT, 0) + ISNULL(P08.FIR_AMT, 0) + ISNULL(P09.FIR_AMT, 0) + ISNULL(P10.FIR_AMT, 0) + ISNULL(P11.FIR_AMT, 0) + ISNULL(P12.FIR_AMT, 0)
							)
					/ 12)						AS FIR_AVG12
			,		FLOOR(
							(
								ISNULL(P01.CAR_AMT, 0) + ISNULL(P02.CAR_AMT, 0) + ISNULL(P03.CAR_AMT, 0) + ISNULL(P04.CAR_AMT, 0) + ISNULL(P05.CAR_AMT, 0) + ISNULL(P06.CAR_AMT, 0)
							+	ISNULL(P07.CAR_AMT, 0) + ISNULL(P08.CAR_AMT, 0) + ISNULL(P09.CAR_AMT, 0) + ISNULL(P10.CAR_AMT, 0) + ISNULL(P11.CAR_AMT, 0) + ISNULL(P12.CAR_AMT, 0)
							)
					/ 12)						AS CAR_AVG12
			--월별평균
			,		ISNULL(P12.TOT_AMT, 0)		AS TOT_12
			,		ISNULL(P12.LIF_AMT, 0)		AS LIF_12
			,		ISNULL(P12.FIR_AMT, 0)		AS FIR_12
			,		ISNULL(P12.CAR_AMT, 0)		AS CAR_12

			,		ISNULL(P11.TOT_AMT, 0)		AS TOT_11
			,		ISNULL(P11.LIF_AMT, 0)		AS LIF_11
			,		ISNULL(P11.FIR_AMT, 0)		AS FIR_11
			,		ISNULL(P11.CAR_AMT, 0)		AS CAR_11

			,		ISNULL(P10.TOT_AMT, 0)		AS TOT_10
			,		ISNULL(P10.LIF_AMT, 0)		AS LIF_10
			,		ISNULL(P10.FIR_AMT, 0)		AS FIR_10
			,		ISNULL(P10.CAR_AMT, 0)		AS CAR_10

			,		ISNULL(P09.TOT_AMT, 0)		AS TOT_09
			,		ISNULL(P09.LIF_AMT, 0)		AS LIF_09
			,		ISNULL(P09.FIR_AMT, 0)		AS FIR_09
			,		ISNULL(P09.CAR_AMT, 0)		AS CAR_09

			,		ISNULL(P08.TOT_AMT, 0)		AS TOT_08
			,		ISNULL(P08.LIF_AMT, 0)		AS LIF_08
			,		ISNULL(P08.FIR_AMT, 0)		AS FIR_08
			,		ISNULL(P08.CAR_AMT, 0)		AS CAR_08

			,		ISNULL(P07.TOT_AMT, 0)		AS TOT_07
			,		ISNULL(P07.LIF_AMT, 0)		AS LIF_07
			,		ISNULL(P07.FIR_AMT, 0)		AS FIR_07
			,		ISNULL(P07.CAR_AMT, 0)		AS CAR_07

			,		ISNULL(P06.TOT_AMT, 0)		AS TOT_06
			,		ISNULL(P06.LIF_AMT, 0)		AS LIF_06
			,		ISNULL(P06.FIR_AMT, 0)		AS FIR_06
			,		ISNULL(P06.CAR_AMT, 0)		AS CAR_06

			,		ISNULL(P05.TOT_AMT, 0)		AS TOT_05
			,		ISNULL(P05.LIF_AMT, 0)		AS LIF_05
			,		ISNULL(P05.FIR_AMT, 0)		AS FIR_05
			,		ISNULL(P05.CAR_AMT, 0)		AS CAR_05

			,		ISNULL(P04.TOT_AMT, 0)		AS TOT_04
			,		ISNULL(P04.LIF_AMT, 0)		AS LIF_04
			,		ISNULL(P04.FIR_AMT, 0)		AS FIR_04
			,		ISNULL(P04.CAR_AMT, 0)		AS CAR_04

			,		ISNULL(P03.TOT_AMT, 0)		AS TOT_03
			,		ISNULL(P03.LIF_AMT, 0)		AS LIF_03
			,		ISNULL(P03.FIR_AMT, 0)		AS FIR_03
			,		ISNULL(P03.CAR_AMT, 0)		AS CAR_03

			,		ISNULL(P02.TOT_AMT, 0)		AS TOT_02
			,		ISNULL(P02.LIF_AMT, 0)		AS LIF_02
			,		ISNULL(P02.FIR_AMT, 0)		AS FIR_02
			,		ISNULL(P02.CAR_AMT, 0)		AS CAR_02

			,		ISNULL(P01.TOT_AMT, 0)		AS TOT_01
			,		ISNULL(P01.LIF_AMT, 0)		AS LIF_01
			,		ISNULL(P01.FIR_AMT, 0)		AS FIR_01
			,		ISNULL(P01.CAR_AMT, 0)		AS CAR_01

			FROM	(
					--지사 대상
					SELECT	AC.본부			AS CD_REGION
					,		AC.단축본부명	AS NM_REGION
					,		AC.지사			AS CD_DIVISION
					,		AC.지사명		AS NM_DIVISION
					,		AC.지점			AS CD_BRANCH
					,		AC.지점명		AS NM_BRANCH
					,		AC.순서3		AS NO_SORT
					FROM	점포마스터V				AC
 
					WHERE	 
					--AND		AC.YN_USE = 'T'
					--AND		AC.YN_LEASEDISPLAY = 'T'
					 		AC.점포코드 <> '0000000001'
					--AND		LEFT(BR.CD_DEPT, 3) NOT IN ('A00','A90')
					AND		LEFT(AC.과거조직코드, 3) <> 'A00'
					AND		LEFT(AC.과거조직코드, 4) NOT IN ('A902','A904')
					--AND		SUBSTRING(BR.CD_DEPT, 6, 7) = '01'
					AND		AC.점포분류 = '05'

					) B1
					LEFT OUTER JOIN	(
									--1개월전 수수료
									SELECT	C.점포코드								AS CD_DEPT
									,		SUM(A.PAYTOTAL)							AS TOT_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 4) = 'ISR1' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS LIF_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 4) = 'ISR2' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS FIR_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 3) = 'CAR' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS CAR_AMT
									FROM	IS_INCOMETOTAL					A (NOLOCK) 
											LEFT OUTER JOIN 점포마스터		C (NOLOCK) 	ON	A.CD_COMPANY = C.점포코드
									WHERE	A.ACCYYMM = @P01_MON
									--AND		A.CD_COMPANY NOT IN ('AAAA','AAKG')
									AND		A.CD_COMPANY <> '0000000001'
									GROUP BY C.점포코드
									) P01
						ON	B1.CD_BRANCH = P01.CD_DEPT
					LEFT OUTER JOIN	(
									--2개월전 수수료
									SELECT	C.점포코드								AS CD_DEPT
									,		SUM(A.PAYTOTAL)							AS TOT_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 4) = 'ISR1' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS LIF_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 4) = 'ISR2' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS FIR_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 3) = 'CAR' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS CAR_AMT
									FROM	IS_INCOMETOTAL					A (NOLOCK) 
											LEFT OUTER JOIN 점포마스터		C (NOLOCK) 	ON	A.CD_COMPANY = C.점포코드
									WHERE	A.ACCYYMM = @P02_MON
									--AND		A.CD_COMPANY NOT IN ('AAAA','AAKG')
									AND		A.CD_COMPANY <> '0000000001'
									GROUP BY C.점포코드
									) P02
						ON	B1.CD_BRANCH = P02.CD_DEPT
					LEFT OUTER JOIN	(
									--3개월전 수수료
									SELECT	C.점포코드								AS CD_DEPT
									,		SUM(A.PAYTOTAL)							AS TOT_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 4) = 'ISR1' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS LIF_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 4) = 'ISR2' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS FIR_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 3) = 'CAR' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS CAR_AMT
									FROM	IS_INCOMETOTAL					A (NOLOCK) 
											LEFT OUTER JOIN 점포마스터		C (NOLOCK) 	ON	A.CD_COMPANY = C.점포코드
									WHERE	A.ACCYYMM = @P03_MON
									--AND		A.CD_COMPANY NOT IN ('AAAA','AAKG')
									AND		A.CD_COMPANY <> '0000000001'
									GROUP BY C.점포코드
									) P03
						ON	B1.CD_BRANCH = P03.CD_DEPT
					LEFT OUTER JOIN	(
									--4개월전 수수료
									SELECT	C.점포코드								AS CD_DEPT
									,		SUM(A.PAYTOTAL)							AS TOT_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 4) = 'ISR1' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS LIF_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 4) = 'ISR2' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS FIR_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 3) = 'CAR' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS CAR_AMT
									FROM	IS_INCOMETOTAL					A (NOLOCK) 
											LEFT OUTER JOIN 점포마스터		C (NOLOCK) 	ON	A.CD_COMPANY = C.점포코드
									WHERE	A.ACCYYMM = @P04_MON
									--AND		A.CD_COMPANY NOT IN ('AAAA','AAKG')
									AND		A.CD_COMPANY <> '0000000001'
									GROUP BY C.점포코드
									) P04
						ON	B1.CD_BRANCH = P04.CD_DEPT
					LEFT OUTER JOIN	(
									--5개월전 수수료
									SELECT	C.점포코드								AS CD_DEPT
									,		SUM(A.PAYTOTAL)							AS TOT_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 4) = 'ISR1' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS LIF_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 4) = 'ISR2' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS FIR_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 3) = 'CAR' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS CAR_AMT
									FROM	IS_INCOMETOTAL					A (NOLOCK) 
											LEFT OUTER JOIN 점포마스터		C (NOLOCK) 	ON	A.CD_COMPANY = C.점포코드
									WHERE	A.ACCYYMM = @P05_MON
									--AND		A.CD_COMPANY NOT IN ('AAAA','AAKG')
									AND		A.CD_COMPANY <> '0000000001'
									GROUP BY C.점포코드
									) P05
						ON	B1.CD_BRANCH = P05.CD_DEPT
					LEFT OUTER JOIN	(
									--6개월전 수수료
									SELECT	C.점포코드								AS CD_DEPT
									,		SUM(A.PAYTOTAL)							AS TOT_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 4) = 'ISR1' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS LIF_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 4) = 'ISR2' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS FIR_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 3) = 'CAR' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS CAR_AMT
									FROM	IS_INCOMETOTAL					A (NOLOCK) 
											LEFT OUTER JOIN 점포마스터		C (NOLOCK) 	ON	A.CD_COMPANY = C.점포코드
									WHERE	A.ACCYYMM = @P06_MON
									--AND		A.CD_COMPANY NOT IN ('AAAA','AAKG')
									AND		A.CD_COMPANY <> '0000000001'
									GROUP BY C.점포코드
									) P06
						ON	B1.CD_BRANCH = P06.CD_DEPT
					LEFT OUTER JOIN	(
									--7개월전 수수료
									SELECT	C.점포코드								AS CD_DEPT
									,		SUM(A.PAYTOTAL)							AS TOT_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 4) = 'ISR1' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS LIF_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 4) = 'ISR2' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS FIR_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 3) = 'CAR' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS CAR_AMT
									FROM	IS_INCOMETOTAL					A (NOLOCK) 
											LEFT OUTER JOIN 점포마스터		C (NOLOCK) 	ON	A.CD_COMPANY = C.점포코드
									WHERE	A.ACCYYMM = @P07_MON
									--AND		A.CD_COMPANY NOT IN ('AAAA','AAKG')
									AND		A.CD_COMPANY <> '0000000001'
									GROUP BY C.점포코드
									) P07
						ON	B1.CD_BRANCH = P07.CD_DEPT
					LEFT OUTER JOIN	(
									--8개월전 수수료
									SELECT	C.점포코드								AS CD_DEPT
									,		SUM(A.PAYTOTAL)							AS TOT_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 4) = 'ISR1' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS LIF_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 4) = 'ISR2' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS FIR_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 3) = 'CAR' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS CAR_AMT
									FROM	IS_INCOMETOTAL					A (NOLOCK) 
											LEFT OUTER JOIN 점포마스터		C (NOLOCK) 	ON	A.CD_COMPANY = C.점포코드
									WHERE	A.ACCYYMM = @P08_MON
									--AND		A.CD_COMPANY NOT IN ('AAAA','AAKG')
									AND		A.CD_COMPANY <> '0000000001'
									GROUP BY C.점포코드
									) P08
						ON	B1.CD_BRANCH = P08.CD_DEPT
					LEFT OUTER JOIN	(
									--9개월전 수수료
									SELECT	C.점포코드								AS CD_DEPT
									,		SUM(A.PAYTOTAL)							AS TOT_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 4) = 'ISR1' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS LIF_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 4) = 'ISR2' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS FIR_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 3) = 'CAR' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS CAR_AMT
									FROM	IS_INCOMETOTAL					A (NOLOCK) 
											LEFT OUTER JOIN 점포마스터		C (NOLOCK) 	ON	A.CD_COMPANY = C.점포코드
									WHERE	A.ACCYYMM = @P09_MON
									--AND		A.CD_COMPANY NOT IN ('AAAA','AAKG')
									AND		A.CD_COMPANY <> '0000000001'
									GROUP BY C.점포코드
									) P09
						ON	B1.CD_BRANCH = P09.CD_DEPT
					LEFT OUTER JOIN	(
									--10개월전 수수료
									SELECT	C.점포코드								AS CD_DEPT
									,		SUM(A.PAYTOTAL)							AS TOT_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 4) = 'ISR1' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS LIF_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 4) = 'ISR2' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS FIR_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 3) = 'CAR' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS CAR_AMT
									FROM	IS_INCOMETOTAL					A (NOLOCK) 
											LEFT OUTER JOIN 점포마스터		C (NOLOCK) 	ON	A.CD_COMPANY = C.점포코드
									WHERE	A.ACCYYMM = @P10_MON
									--AND		A.CD_COMPANY NOT IN ('AAAA','AAKG')
									AND		A.CD_COMPANY <> '0000000001'
									GROUP BY C.점포코드
									) P10
						ON	B1.CD_BRANCH = P10.CD_DEPT
					LEFT OUTER JOIN	(
									--11개월전 수수료
									SELECT	C.점포코드								AS CD_DEPT
									,		SUM(A.PAYTOTAL)							AS TOT_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 4) = 'ISR1' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS LIF_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 4) = 'ISR2' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS FIR_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 3) = 'CAR' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS CAR_AMT
									FROM	IS_INCOMETOTAL					A (NOLOCK) 
											LEFT OUTER JOIN 점포마스터		C (NOLOCK) 	ON	A.CD_COMPANY = C.점포코드
									WHERE	A.ACCYYMM = @P11_MON
									--AND		A.CD_COMPANY NOT IN ('AAAA','AAKG')
									AND		A.CD_COMPANY <> '0000000001'
									GROUP BY C.점포코드
									) P11
						ON	B1.CD_BRANCH = P11.CD_DEPT
					LEFT OUTER JOIN	(
									--12개월전 수수료
									SELECT	C.점포코드								AS CD_DEPT
									,		SUM(A.PAYTOTAL)							AS TOT_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 4) = 'ISR1' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS LIF_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 4) = 'ISR2' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS FIR_AMT
									,		SUM(CASE 
												WHEN LEFT(A.ISRCORPCD, 3) = 'CAR' 
												THEN A.PAYTOTAL
												ELSE 0
												END)								AS CAR_AMT
									FROM	IS_INCOMETOTAL					A (NOLOCK) 
											LEFT OUTER JOIN 점포마스터		C (NOLOCK) 	ON	A.CD_COMPANY = C.점포코드
									WHERE	A.ACCYYMM = @P12_MON
									--AND		A.CD_COMPANY NOT IN ('AAAA','AAKG')
									AND		A.CD_COMPANY <> '0000000001'
									GROUP BY C.점포코드
									) P12
						ON	B1.CD_BRANCH = P12.CD_DEPT

			--자동차
					--LEFT OUTER JOIN	(
					--				--보증보험
					--				SELECT	CD_DIVISION
					--				,		SUM(QRT_AMOUNT) AS QRT_AMOUNT
					--				FROM	BR_EFFECTIVE_GUARANTEE
					--				WHERE	CD_QUARANTEE = 'S01'
					--				AND		YN_EXPIRE = 'F'
					--				GROUP BY CD_DIVISION
					--				) G1
					--	ON	B1.CD_DIVISION = G1.CD_DIVISION
			)

			--최종쿼리
			SELECT	AA.NM_REGION
			,		AA.NM_DIVISION
			,		AA.NM_BRANCH

			,		AA.NO_SORT
			,		AA.ROW_LEVEL

			--직3개월평균
			,		AA.TOT_AVG03
			,		AA.LIF_AVG03
			,		AA.FIR_AVG03
			,		AA.CAR_AVG03
			--년간평균
			,		AA.TOT_AVG12
			,		AA.LIF_AVG12
			,		AA.FIR_AVG12
			,		AA.CAR_AVG12
			--월별
			,		AA.TOT_12
			,		AA.LIF_12
			,		AA.FIR_12
			,		AA.CAR_12

			,		AA.TOT_11
			,		AA.LIF_11
			,		AA.FIR_11
			,		AA.CAR_11

			,		AA.TOT_10
			,		AA.LIF_10
			,		AA.FIR_10
			,		AA.CAR_10

			,		AA.TOT_09
			,		AA.LIF_09
			,		AA.FIR_09
			,		AA.CAR_09

			,		AA.TOT_08
			,		AA.LIF_08
			,		AA.FIR_08
			,		AA.CAR_08

			,		AA.TOT_07
			,		AA.LIF_07
			,		AA.FIR_07
			,		AA.CAR_07

			,		AA.TOT_06
			,		AA.LIF_06
			,		AA.FIR_06
			,		AA.CAR_06

			,		AA.TOT_05
			,		AA.LIF_05
			,		AA.FIR_05
			,		AA.CAR_05

			,		AA.TOT_04
			,		AA.LIF_04
			,		AA.FIR_04
			,		AA.CAR_04

			,		AA.TOT_03
			,		AA.LIF_03
			,		AA.FIR_03
			,		AA.CAR_03

			,		AA.TOT_02
			,		AA.LIF_02
			,		AA.FIR_02
			,		AA.CAR_02

			,		AA.TOT_01
			,		AA.LIF_01
			,		AA.FIR_01
			,		AA.CAR_01
			FROM	(
					SELECT	CT.NM_REGION
					,		CT.CD_REGION
					,		CT.NM_DIVISION
					,		CT.CD_DIVISION
					,		CT.NM_BRANCH
					,		CT.CD_BRANCH

					,		CT.NO_SORT
					,		ROW_LEVEL	= '0'

					--직3개월평균
					,		CT.TOT_AVG03
					,		CT.LIF_AVG03
					,		CT.FIR_AVG03
					,		CT.CAR_AVG03
					--년간평균
					,		CT.TOT_AVG12
					,		CT.LIF_AVG12
					,		CT.FIR_AVG12
					,		CT.CAR_AVG12
					--월별
					,		CT.TOT_12
					,		CT.LIF_12
					,		CT.FIR_12
					,		CT.CAR_12

					,		CT.TOT_11
					,		CT.LIF_11
					,		CT.FIR_11
					,		CT.CAR_11

					,		CT.TOT_10
					,		CT.LIF_10
					,		CT.FIR_10
					,		CT.CAR_10

					,		CT.TOT_09
					,		CT.LIF_09
					,		CT.FIR_09
					,		CT.CAR_09

					,		CT.TOT_08
					,		CT.LIF_08
					,		CT.FIR_08
					,		CT.CAR_08

					,		CT.TOT_07
					,		CT.LIF_07
					,		CT.FIR_07
					,		CT.CAR_07

					,		CT.TOT_06
					,		CT.LIF_06
					,		CT.FIR_06
					,		CT.CAR_06

					,		CT.TOT_05
					,		CT.LIF_05
					,		CT.FIR_05
					,		CT.CAR_05

					,		CT.TOT_04
					,		CT.LIF_04
					,		CT.FIR_04
					,		CT.CAR_04

					,		CT.TOT_03
					,		CT.LIF_03
					,		CT.FIR_03
					,		CT.CAR_03

					,		CT.TOT_02
					,		CT.LIF_02
					,		CT.FIR_02
					,		CT.CAR_02

					,		CT.TOT_01
					,		CT.LIF_01
					,		CT.FIR_01
					,		CT.CAR_01
					
					FROM	CTE_RECORD CT
					WHERE	CD_REGION = '0000000001'
					
					UNION ALL				
					
					SELECT	CASE GROUPING(CT.NM_REGION) + GROUPING(CT.NM_DIVISION) + GROUPING(CT.NM_BRANCH)
							WHEN 0 THEN ''
							WHEN 1 THEN ''
							WHEN 2 THEN CT.NM_REGION + '계'
							WHEN 3 THEN '지사계'
							END								AS NM_REGION
					,		MIN(CT.CD_REGION)				AS CD_REGION
					,		CASE GROUPING(CT.NM_REGION) + GROUPING(CT.NM_DIVISION) + GROUPING(CT.NM_BRANCH)
							WHEN 0 THEN ''
							WHEN 1 THEN CT.NM_DIVISION
							WHEN 2 THEN ''
							WHEN 3 THEN ''
							END								AS NM_DIVISION
					,		MIN(CT.CD_DIVISION)				AS CD_DIVISION
					,		CASE GROUPING(CT.NM_REGION) + GROUPING(CT.NM_DIVISION) + GROUPING(CT.NM_BRANCH)
							WHEN 0 THEN CT.NM_BRANCH
							WHEN 1 THEN ''
							WHEN 2 THEN ''
							WHEN 3 THEN ''
							END								AS NM_BRANCH
					,		MIN(CT.CD_BRANCH)				AS CD_BRANCH

					,		NO_SORT		= MIN(CT.NO_SORT)
					,		ROW_LEVEL	=	CASE (GROUPING(CT.NM_REGION) + GROUPING(CT.NM_DIVISION) + GROUPING(CT.NM_BRANCH))
											WHEN 0 THEN '4'
											WHEN 1 THEN '3'
											WHEN 2 THEN '2'
											WHEN 3 THEN '1'
											END

					--직3개월평균
					,		TOT_AVG03 = SUM(CT.TOT_AVG03)
					,		LIF_AVG03 = SUM(CT.LIF_AVG03)
					,		FIR_AVG03 = SUM(CT.FIR_AVG03)
					,		CAR_AVG03 = SUM(CT.CAR_AVG03)
					--년간평균
					,		TOT_AVG12 = SUM(CT.TOT_AVG12)
					,		LIF_AVG12 = SUM(CT.LIF_AVG12)
					,		FIR_AVG12 = SUM(CT.FIR_AVG12)
					,		CAR_AVG12 = SUM(CT.CAR_AVG12)
					--월별
					,		TOT_12 = SUM(CT.TOT_12)
					,		LIF_12 = SUM(CT.LIF_12)
					,		FIR_12 = SUM(CT.FIR_12)
					,		CAR_12 = SUM(CT.CAR_12)

					,		TOT_11 = SUM(CT.TOT_11)
					,		LIF_11 = SUM(CT.LIF_11)
					,		FIR_11 = SUM(CT.FIR_11)
					,		CAR_11 = SUM(CT.CAR_11)

					,		TOT_10 = SUM(CT.TOT_10)
					,		LIF_10 = SUM(CT.LIF_10)
					,		FIR_10 = SUM(CT.FIR_10)
					,		CAR_10 = SUM(CT.CAR_10)

					,		TOT_09 = SUM(CT.TOT_09)
					,		LIF_09 = SUM(CT.LIF_09)
					,		FIR_09 = SUM(CT.FIR_09)
					,		CAR_09 = SUM(CT.CAR_09)

					,		TOT_08 = SUM(CT.TOT_08)
					,		LIF_08 = SUM(CT.LIF_08)
					,		FIR_08 = SUM(CT.FIR_08)
					,		CAR_08 = SUM(CT.CAR_08)

					,		TOT_07 = SUM(CT.TOT_07)
					,		LIF_07 = SUM(CT.LIF_07)
					,		FIR_07 = SUM(CT.FIR_07)
					,		CAR_07 = SUM(CT.CAR_07)

					,		TOT_06 = SUM(CT.TOT_06)
					,		LIF_06 = SUM(CT.LIF_06)
					,		FIR_06 = SUM(CT.FIR_06)
					,		CAR_06 = SUM(CT.CAR_06)

					,		TOT_05 = SUM(CT.TOT_05)
					,		LIF_05 = SUM(CT.LIF_05)
					,		FIR_05 = SUM(CT.FIR_05)
					,		CAR_05 = SUM(CT.CAR_05)

					,		TOT_04 = SUM(CT.TOT_04)
					,		LIF_04 = SUM(CT.LIF_04)
					,		FIR_04 = SUM(CT.FIR_04)
					,		CAR_04 = SUM(CT.CAR_04)

					,		TOT_03 = SUM(CT.TOT_03)
					,		LIF_03 = SUM(CT.LIF_03)
					,		FIR_03 = SUM(CT.FIR_03)
					,		CAR_03 = SUM(CT.CAR_03)

					,		TOT_02 = SUM(CT.TOT_02)
					,		LIF_02 = SUM(CT.LIF_02)
					,		FIR_02 = SUM(CT.FIR_02)
					,		CAR_02 = SUM(CT.CAR_02)

					,		TOT_01 = SUM(CT.TOT_01)
					,		LIF_01 = SUM(CT.LIF_01)
					,		FIR_01 = SUM(CT.FIR_01)
					,		CAR_01 = SUM(CT.CAR_01)
					
					FROM	CTE_RECORD CT
					WHERE	CD_REGION <> '0000000001'
					AND		TOT_AVG03 <> 0
					GROUP BY CT.NM_REGION, CT.NM_DIVISION, CT.NM_BRANCH
					WITH ROLLUP
					) AA

			WHERE	1 = 1
			
			AND		( CASE WHEN @CD_REGION = '' OR @CD_REGION = '%' THEN '1' ELSE AA.CD_REGION END )
				=	( CASE WHEN @CD_REGION = '' OR @CD_REGION = '%' THEN '1' ELSE @CD_REGION END )

			AND		( CASE WHEN @CD_DIVISION = '' OR @CD_DIVISION = '%' THEN '1' ELSE AA.CD_DIVISION END )
				=	( CASE WHEN @CD_DIVISION = '' OR @CD_DIVISION = '%' THEN '1' ELSE @CD_DIVISION END )

			AND		( CASE WHEN @CD_BRANCH = '' OR @CD_BRANCH = '%' THEN '1' ELSE AA.CD_BRANCH END )
				=	( CASE WHEN @CD_BRANCH = '' OR @CD_BRANCH = '%' THEN '1' ELSE @CD_BRANCH END )

			--소속에 따라 회사계, 지역본부계 표시 여부
			AND		( CASE WHEN @CD_REGION = '' OR @CD_REGION = '%' THEN '1' ELSE AA.ROW_LEVEL END )
				IN	( CASE WHEN @CD_REGION = '' OR @CD_REGION = '%' THEN '1' ELSE '3' END
					, CASE WHEN @CD_REGION = '' OR @CD_REGION = '%' THEN '1' ELSE '4' END )

			AND		( CASE WHEN @CD_DIVISION = '' OR @CD_DIVISION = '%' THEN '1' ELSE AA.ROW_LEVEL END )
				=	( CASE WHEN @CD_DIVISION = '' OR @CD_DIVISION = '%' THEN '1' ELSE '4' END )

			ORDER BY AA.NO_SORT ASC, AA.ROW_LEVEL ASC
			;
	END
	ELSE
	BEGIN
		--년월 표기는 수령년월로		
		SET @P01_MON = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, 1, CONVERT(DATETIME, @P01_MON + '01')), 112), 1, 6);
		SET @P02_MON = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, 1, CONVERT(DATETIME, @P02_MON + '01')), 112), 1, 6);
		SET @P03_MON = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, 1, CONVERT(DATETIME, @P03_MON + '01')), 112), 1, 6);
		SET @P04_MON = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, 1, CONVERT(DATETIME, @P04_MON + '01')), 112), 1, 6);
		SET @P05_MON = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, 1, CONVERT(DATETIME, @P05_MON + '01')), 112), 1, 6);
		SET @P06_MON = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, 1, CONVERT(DATETIME, @P06_MON + '01')), 112), 1, 6);
		SET @P07_MON = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, 1, CONVERT(DATETIME, @P07_MON + '01')), 112), 1, 6);
		SET @P08_MON = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, 1, CONVERT(DATETIME, @P08_MON + '01')), 112), 1, 6);
		SET @P09_MON = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, 1, CONVERT(DATETIME, @P09_MON + '01')), 112), 1, 6);
		SET @P10_MON = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, 1, CONVERT(DATETIME, @P10_MON + '01')), 112), 1, 6);
		SET @P11_MON = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, 1, CONVERT(DATETIME, @P11_MON + '01')), 112), 1, 6);
		SET @P12_MON = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, 1, CONVERT(DATETIME, @P12_MON + '01')), 112), 1, 6);

		--조회기간월

		SELECT '직3개월 평균 수수료('+SUBSTRING(@P01_MON, 1, 4) + '-'	+ SUBSTRING(@P01_MON, 5, 2)+')'														AS [1]
		   ,'년간평균('+SUBSTRING(@P01_MON, 1, 4) + '-'	+ SUBSTRING(@P01_MON, 5, 2)+' ~ '+SUBSTRING(@P12_MON, 1, 4) + '-'	+ SUBSTRING(@P12_MON, 5, 2)+')'	AS [2]
		   , SUBSTRING(@P01_MON, 1, 4) + '-'	+ SUBSTRING(@P01_MON, 5, 2)																					AS [3]	
		   , SUBSTRING(@P02_MON, 1, 4) + '-'	+ SUBSTRING(@P02_MON, 5, 2)																					AS [4]
		   , SUBSTRING(@P03_MON, 1, 4) + '-'	+ SUBSTRING(@P03_MON, 5, 2)																					AS [5]
		   , SUBSTRING(@P04_MON, 1, 4) + '-'	+ SUBSTRING(@P04_MON, 5, 2)																					AS [6]
		   , SUBSTRING(@P05_MON, 1, 4) + '-'	+ SUBSTRING(@P05_MON, 5, 2)																					AS [7]
		   , SUBSTRING(@P06_MON, 1, 4) + '-'	+ SUBSTRING(@P06_MON, 5, 2)																					AS [8]
		   , SUBSTRING(@P07_MON, 1, 4) + '-'	+ SUBSTRING(@P07_MON, 5, 2)																					AS [9]
		   , SUBSTRING(@P08_MON, 1, 4) + '-'	+ SUBSTRING(@P08_MON, 5, 2)																					AS [10]
		   , SUBSTRING(@P09_MON, 1, 4) + '-'	+ SUBSTRING(@P09_MON, 5, 2)																					AS [11]
		   , SUBSTRING(@P10_MON, 1, 4) + '-'	+ SUBSTRING(@P10_MON, 5, 2)																					AS [12]
		   , SUBSTRING(@P11_MON, 1, 4) + '-'	+ SUBSTRING(@P11_MON, 5, 2)																					AS [13]
		   , SUBSTRING(@P12_MON, 1, 4) + '-'	+ SUBSTRING(@P12_MON, 5, 2)																					AS [14]

		/*SELECT	SUBSTRING(@P01_MON, 1, 4) + '-'	+ SUBSTRING(@P01_MON, 5, 2)	AS P01_MON
		,		SUBSTRING(@P02_MON, 1, 4) + '-'	+ SUBSTRING(@P02_MON, 5, 2)	AS P02_MON
		,		SUBSTRING(@P03_MON, 1, 4) + '-'	+ SUBSTRING(@P03_MON, 5, 2)	AS P03_MON
		,		SUBSTRING(@P04_MON, 1, 4) + '-'	+ SUBSTRING(@P04_MON, 5, 2)	AS P04_MON
		,		SUBSTRING(@P05_MON, 1, 4) + '-'	+ SUBSTRING(@P05_MON, 5, 2)	AS P05_MON
		,		SUBSTRING(@P06_MON, 1, 4) + '-'	+ SUBSTRING(@P06_MON, 5, 2)	AS P06_MON
		,		SUBSTRING(@P07_MON, 1, 4) + '-'	+ SUBSTRING(@P07_MON, 5, 2)	AS P07_MON
		,		SUBSTRING(@P08_MON, 1, 4) + '-'	+ SUBSTRING(@P08_MON, 5, 2)	AS P08_MON
		,		SUBSTRING(@P09_MON, 1, 4) + '-'	+ SUBSTRING(@P09_MON, 5, 2)	AS P09_MON
		,		SUBSTRING(@P10_MON, 1, 4) + '-'	+ SUBSTRING(@P10_MON, 5, 2)	AS P10_MON
		,		SUBSTRING(@P11_MON, 1, 4) + '-'	+ SUBSTRING(@P11_MON, 5, 2)	AS P11_MON
		,		SUBSTRING(@P12_MON, 1, 4) + '-'	+ SUBSTRING(@P12_MON, 5, 2)	AS P12_MON
		*/
		;
	END	
END

