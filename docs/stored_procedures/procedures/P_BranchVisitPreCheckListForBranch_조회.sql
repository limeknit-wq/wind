

CREATE PROC [dbo].[P_BranchVisitPreCheckListForBranch_조회]
/*========================================================*/
-- 작성일	:	2016.06.29
-- 작성자	:	
-- 설명		:	점포방문체크리스트(지사용) - 조회
-- 변경이력	:	2015.12.09
--
-- EXEC P_BranchVisitPreCheckList_조회 ''
/*========================================================*/
 @점포코드				AS  NVARCHAR(10)
-- @CD_REGION			AS	NVARCHAR(10)
--,@CD_DIVISION			AS	NVARCHAR(10)
--,@CD_BRANCH			AS	NVARCHAR(10)
AS

BEGIN
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;

	/*--소속정보 재구성
	IF NOT (@지점코드 = '' AND @지점코드 = '%')
		SELECT @지사코드 = 지사코드 FROM OG_DEPT WHERE CD_DEPT = @지점코드;

	IF NOT (@지사코드 = '' OR @지사코드 = '%')
		SELECT @본부코드 = 지사코드 FROM OG_DEPT WHERE CD_DEPT = @지사코드;

	--*/

	DECLARE @본부코드 NVARCHAR(10)	=	''
	DECLARE @지사코드 NVARCHAR(10)	=	''
	DECLARE @지점코드 NVARCHAR(10)	=	''
	DECLARE @점포레벨 NVARCHAR(1)	=	''


	SELECT @점포레벨 = 점포레벨 FROM 점포마스터 WHERE 점포코드 = @점포코드

	IF @점포레벨 = '2'
		BEGIN
			SET @본부코드 = @점포코드
			SET @지사코드 = ''
			SET @지점코드 = ''
		END
	ELSE IF @점포레벨 = '4'
		BEGIN
			SELECT @본부코드 = 직상점포코드 FROM 점포마스터 WHERE 점포코드 = @점포코드
			SET @지사코드 = @점포코드
			SET @지점코드 = ''
		END
	ELSE IF @점포레벨 = '5'
		BEGIN
			SELECT @지사코드 = 직상점포코드 FROM 점포마스터 WHERE 점포코드 = @점포코드
			SELECT @본부코드 = 직상점포코드 FROM 점포마스터 WHERE 점포코드 = @지사코드
			SET @지점코드 = @점포코드
		END

;WITH CTE_VISIT_PRECHECK_A
(	CD_REGION
,	CD_DIVISION
,	CD_BRANCH
,	NO_SORT

--,		RD.지점코드
,	GB_COMPANY
,	OUT_COMPANY
,	DT_BIRTH
,	SALES_MON
,	DT_OPEN
,	CD_RISKTYPE

,	AD_F01
,	AD_F02
,	AD_F03
,	AD_F04
,	AF_01
,	AF_02
,	BF_01
,	BF_02
,	CF_01
,	DF_01
,	DF_02
,	DF_03
,	EF_01
,	EF_02
,	EF_03
,	EF_04
,	EF_05
,	FF_01
,	FF_02
,	FF_03
,	GF_01
,	GF_02
,	GF_03
,	HF_01
,	HF_02
,	HF_03
,	HF_04
,	HF_05
,	HF_06
,	IF_01
,	IF_02
,	IF_03
,	JF_01
,	JF_02
)
AS
	(
	SELECT	RG.점포코드			AS CD_REGION
	,		DV.점포코드			AS CD_DIVISION
	,		BR.점포코드			AS CD_BRANCH
	,		BR.순서1

	--,		RD.지점코드
	,		RD.GB_COMPANY
	,		RD.OUT_COMPANY
	,		RD.DT_BIRTH
	,		RD.SALES_MON
	,		RD.DT_OPEN
	,		RD.CD_RISKTYPE

	,		RD.AD_F01
	,		RD.AD_F02
	,		RD.AD_F03
	,		RD.AD_F04
	,		RD.AF_01
	,		RD.AF_02
	,		RD.BF_01
	,		RD.BF_02
	,		RD.CF_01
	,		RD.DF_01
	,		RD.DF_02
	,		RD.DF_03
	,		RD.EF_01
	,		RD.EF_02
	,		RD.EF_03
	,		RD.EF_04
	,		RD.EF_05
	,		RD.FF_01
	,		RD.FF_02
	,		RD.FF_03
	,		RD.GF_01
	,		RD.GF_02
	,		RD.GF_03
	,		RD.HF_01
	,		RD.HF_02
	,		RD.HF_03
	,		RD.HF_04
	,		RD.HF_05
	,		RD.HF_06
	,		RD.IF_01
	,		RD.IF_02
	,		RD.IF_03
	,		RD.JF_01
	,		RD.JF_02

	FROM	RK_VISIT_PRECHECK					RD
			LEFT OUTER JOIN 점포마스터			BR	ON	RD.CD_BRANCH = BR.점포코드		--지점
			LEFT OUTER JOIN 점포마스터			DV	ON	BR.직상점포코드 = DV.점포코드	--지사
			LEFT OUTER JOIN 점포마스터			RG	ON	DV.직상점포코드 = RG.점포코드	--본부

	WHERE	1=1
	
	AND		(len(@본부코드)=0 OR RG.점포코드 = @본부코드)

	AND		(len(@지사코드)=0 OR DV.점포코드 = @지사코드)

	AND		(len(@지점코드)=0 OR BR.점포코드 = @지점코드)
	)

,CTE_VISIT_PRECHECK_B
(	NM_REGION
,	CD_REGION
,	NM_DIVISION
,	CD_DIVISION
,	NM_BRANCH
,	CD_BRANCH

,	NO_SORT1
,	NO_SORT2
,	ROW_LEVEL
,	ROW_NUM

,	GB_COMPANY
,	OUT_COMPANY
,	DT_BIRTH
,	SALES_MON
,	DT_OPEN
,	CD_RISKTYPE

,	AD_F01
,	AD_F02
,	AD_F03
,	AD_F04
,	AF_01
,	AF_02
,	BF_01
,	BF_02
,	CF_01
,	DF_01
,	DF_02
,	DF_03
,	EF_01
,	EF_02
,	EF_03
,	EF_04
,	EF_05
,	FF_01
,	FF_02
,	FF_03
,	GF_01
,	GF_02
,	GF_03
,	HF_01
,	HF_02
,	HF_03
,	HF_04
,	HF_05
,	HF_06
,	IF_01
,	IF_02
,	IF_03
,	JF_01
,	JF_02
)
AS	(
	SELECT	NM_REGION		=	CASE (GROUPING(RG.점포코드) + GROUPING(DV.점포코드) + GROUPING(BR.점포코드))
								WHEN 0 THEN ''
								WHEN 1 THEN ''
								WHEN 2 THEN CASE WHEN MAX(RG.점포명_단축) = '본사' THEN '본사' ELSE MAX(RG.점포명_단축) END		--	select * from 점포마스터
								WHEN 3 THEN '회사계'
								END
	,		CD_REGION		=	RG.점포코드
	,		NM_DIVISION		=	CASE (GROUPING(RG.점포코드) + GROUPING(DV.점포코드) + GROUPING(BR.점포코드))
								WHEN 0 THEN ''
								WHEN 1 THEN MAX(DV.점포명)
								WHEN 2 THEN CAST(COUNT(DISTINCT DV.점포코드) AS VARCHAR(5))
								WHEN 3 THEN CAST(COUNT(DISTINCT DV.점포코드) AS VARCHAR(5))
								END
	,		CD_DIVISION		=	DV.점포코드
	,		NM_BRANCH		=	CASE (GROUPING(RG.점포코드) + GROUPING(DV.점포코드) + GROUPING(BR.점포코드))
								WHEN 0 THEN MAX(BR.점포명)		
								WHEN 1 THEN CAST(COUNT(DISTINCT BR.점포코드) AS VARCHAR(5))
								WHEN 2 THEN CAST(COUNT(DISTINCT BR.점포코드) AS VARCHAR(5))
								WHEN 3 THEN CAST(COUNT(DISTINCT BR.점포코드) AS VARCHAR(5))
								END
	,		CD_BRANCH		=	BR.점포코드

	,		NO_SORT1		=	CASE WHEN RG.점포코드 = '0000000010' THEN 999999 ELSE MIN(BR.순서1) END		-- select * from 점포마스터 where 과거조직코드 = 'A000101'
	,		NO_SORT2		=	MIN(DV.순서1)
	,		ROW_LEVEL		=	CASE (GROUPING(RG.점포코드) + GROUPING(DV.점포코드) + GROUPING(BR.점포코드))
								WHEN 0 THEN '4'
								WHEN 1 THEN '3'
								WHEN 2 THEN '2'
								WHEN 3 THEN '1'
								END
	,		ROW_NUM			=	CASE (GROUPING(RG.점포코드) + GROUPING(DV.점포코드) + GROUPING(BR.점포코드))
								WHEN 0 THEN ''
								WHEN 1 THEN MIN(SS.ROW_NUM)
								WHEN 2 THEN ''
								WHEN 3 THEN ''
								END

	,		GB_COMPANY		=	CASE (GROUPING(RG.점포코드) + GROUPING(DV.점포코드) + GROUPING(BR.점포코드))
								WHEN 0 THEN MIN(CT.GB_COMPANY)
								WHEN 1 THEN ''
								WHEN 2 THEN ''
								WHEN 3 THEN ''
								END
	,		OUT_COMPANY		=	CASE (GROUPING(RG.점포코드) + GROUPING(DV.점포코드) + GROUPING(BR.점포코드))
								WHEN 0 THEN MIN(CT.OUT_COMPANY)
								WHEN 1 THEN ''
								WHEN 2 THEN ''
								WHEN 3 THEN ''
								END
	,		DT_BIRTH		=	CASE (GROUPING(RG.점포코드) + GROUPING(DV.점포코드) + GROUPING(BR.점포코드))
								WHEN 0 THEN MIN(CT.DT_BIRTH)
								WHEN 1 THEN ''
								WHEN 2 THEN ''
								WHEN 3 THEN ''
								END
	,		SALES_MON		=	CASE (GROUPING(RG.점포코드) + GROUPING(DV.점포코드) + GROUPING(BR.점포코드))
								WHEN 0 THEN MIN(CT.SALES_MON)
								WHEN 1 THEN ''
								WHEN 2 THEN ''
								WHEN 3 THEN ''
								END
	,		DT_OPEN			=	CASE (GROUPING(RG.점포코드) + GROUPING(DV.점포코드) + GROUPING(BR.점포코드))
								WHEN 0 THEN MIN(CT.DT_OPEN)
								WHEN 1 THEN ''
								WHEN 2 THEN ''
								WHEN 3 THEN ''
								END
	,		CD_RISKTYPE		=	CASE (GROUPING(RG.점포코드) + GROUPING(DV.점포코드) + GROUPING(BR.점포코드))
								WHEN 0 THEN MIN(CT.CD_RISKTYPE)
								WHEN 1 THEN ''
								WHEN 2 THEN ''
								WHEN 3 THEN ''
								END

	,		AD_F01			=	CASE (GROUPING(RG.점포코드) + GROUPING(DV.점포코드) + GROUPING(BR.점포코드))
								WHEN 0 THEN MIN(CT.AD_F01)
								WHEN 1 THEN ''
								WHEN 2 THEN ''
								WHEN 3 THEN ''
								END
	,		AD_F02			=	CASE (GROUPING(RG.점포코드) + GROUPING(DV.점포코드) + GROUPING(BR.점포코드))
								WHEN 0 THEN MIN(CT.AD_F02)
								WHEN 1 THEN ''
								WHEN 2 THEN ''
								WHEN 3 THEN ''
								END
	,		AD_F03			=	CASE (GROUPING(RG.점포코드) + GROUPING(DV.점포코드) + GROUPING(BR.점포코드))
								WHEN 0 THEN MAX(CT.AD_F03)
								WHEN 1 THEN ''
								WHEN 2 THEN ''
								WHEN 3 THEN ''
								END
	,		AD_F04			=	CASE (GROUPING(RG.점포코드) + GROUPING(DV.점포코드) + GROUPING(BR.점포코드))
								WHEN 0 THEN MAX(CT.AD_F04)
								WHEN 1 THEN ''
								WHEN 2 THEN ''
								WHEN 3 THEN ''
								END

	,		AF_01			=	ISNULL(SUM(CT.AF_01), 0)
	,		AF_02			=	ISNULL(SUM(CT.AF_02), 0)

	,		BF_01			=	CASE (GROUPING(RG.점포코드) + GROUPING(DV.점포코드) + GROUPING(BR.점포코드))
								WHEN 0 THEN MIN(CT.BF_01)
								WHEN 1 THEN ''
								WHEN 2 THEN ''
								WHEN 3 THEN ''
								END
	,		BF_02			=	CASE (GROUPING(RG.점포코드) + GROUPING(DV.점포코드) + GROUPING(BR.점포코드))
								WHEN 0 THEN MIN(CT.BF_02)
								WHEN 1 THEN ''
								WHEN 2 THEN ''
								WHEN 3 THEN ''
								END
	,		CF_01			=	CASE (GROUPING(RG.점포코드) + GROUPING(DV.점포코드) + GROUPING(BR.점포코드))
								WHEN 0 THEN MIN(CT.CF_01)
								WHEN 1 THEN ''
								WHEN 2 THEN ''
								WHEN 3 THEN ''
								END

	,		DF_01			=	ISNULL(SUM(CT.DF_01), 0)
	,		DF_02			=	ISNULL(SUM(CT.DF_02), 0)
	,		DF_03			=	ISNULL(SUM(CT.DF_03), 0)

	,		EF_01			=	ISNULL(SUM(CT.EF_01), 0)
	,		EF_02			=	ISNULL(SUM(CT.EF_02), 0)
	,		EF_03			=	ISNULL(SUM(CT.EF_03), 0)
	,		EF_04			=	ISNULL(SUM(CT.EF_04), 0)
	,		EF_05			=	ISNULL(SUM(CT.EF_05), 0)

	,		FF_01			=	ISNULL(SUM(CT.FF_01), 0)
	,		FF_02			=	ISNULL(SUM(CT.FF_02), 0)
	,		FF_03			=	ISNULL(SUM(CT.FF_03), 0)

	,		GF_01			=	ISNULL(SUM(CT.GF_01), 0)
	,		GF_02			=	ISNULL(SUM(CT.GF_02), 0)
	,		GF_03			=	ISNULL(SUM(CT.GF_03), 0)

	,		HF_01			=	ISNULL(SUM(CT.HF_01), 0)
	,		HF_02			=	ISNULL(SUM(CT.HF_02), 0)
	,		HF_03			=	CASE (GROUPING(RG.점포코드) + GROUPING(DV.점포코드) + GROUPING(BR.점포코드))
								WHEN 0 THEN ISNULL(SUM(CT.HF_03), 0)
								WHEN 1 THEN ISNULL(AVG(CT.HF_03), 0)
								WHEN 2 THEN ISNULL(AVG(CT.HF_03), 0)
								WHEN 3 THEN ISNULL(AVG(CT.HF_03), 0)
								END
	,		HF_04			=	CASE (GROUPING(RG.점포코드) + GROUPING(DV.점포코드) + GROUPING(BR.점포코드))
								WHEN 0 THEN ISNULL(SUM(CT.HF_04), 0)
								WHEN 1 THEN ISNULL(AVG(CT.HF_04), 0)
								WHEN 2 THEN ISNULL(AVG(CT.HF_04), 0)
								WHEN 3 THEN ISNULL(AVG(CT.HF_04), 0)
								END

	,		HF_05			=	ISNULL(SUM(CT.HF_05), 0)
	,		HF_06			=	CASE (GROUPING(RG.점포코드) + GROUPING(DV.점포코드) + GROUPING(BR.점포코드))
								WHEN 0 THEN ISNULL(SUM(CT.HF_06), 0)
								WHEN 1 THEN ISNULL(AVG(CT.HF_06), 0)
								WHEN 2 THEN ISNULL(AVG(CT.HF_06), 0)
								WHEN 3 THEN ISNULL(AVG(CT.HF_06), 0)
								END

	,		IF_01			=	ISNULL(SUM(CT.IF_01), 0)
	,		IF_02			=	ISNULL(SUM(CT.IF_02), 0)
	,		IF_03			=	ISNULL(SUM(CT.IF_03), 0)

	,		JF_01			=	ISNULL(SUM(CT.JF_01), 0)
	,		JF_02			=	ISNULL(SUM(CT.JF_02), 0)

	FROM	CTE_VISIT_PRECHECK_A			CT
			
			LEFT OUTER JOIN 점포마스터			BR	ON	CT.CD_BRANCH = BR.점포코드
			LEFT OUTER JOIN 점포마스터			DV	ON	BR.직상점포코드 = DV.점포코드
			LEFT OUTER JOIN 점포마스터			RG	ON	DV.직상점포코드 = RG.점포코드
			LEFT OUTER JOIN (
							--점포 건제순
							SELECT	DV.점포코드
							,		CAST(ROW_NUMBER()OVER (ORDER BY MIN(DV.순서1)) AS NVARCHAR(5))	AS ROW_NUM
							FROM	점포마스터					AC
									LEFT OUTER JOIN 점포마스터		BR	ON	AC.점포코드 = BR.점포코드
									LEFT OUTER JOIN 점포마스터		DV	ON	BR.직상점포코드 = DV.점포코드
							WHERE	1=1
							--AND		BR.YN_VIEW = 'T'
							--AND		AC.YN_USE = 'T'
							--영업중인 점포만 보이게 2012.11.14	박종규 차장님
							--AND		AC.YN_LEASEDISPLAY = 'T'
							AND		AC.점포코드 NOT IN ('0000000001','0000000010','0000000271','0000000896','0000000897','0000000915','0000000916','0000000920') -- select * from 점포마스터 where 과거점포코드 IN ('AAAA','AAKG','AAKH','ECTA','ECTB','ECTC','ECTD','ECTE')
							AND		BR.점포코드 IS NOT NULL
							AND		DV.점포코드 <> '0000000070'	--사무국	-- select * from 점포마스터 where 과거조직코드 = 'A690000'
							GROUP BY DV.점포코드
							)						SS	ON	DV.점포코드 = SS.점포코드

			LEFT OUTER JOIN SY_HRCODE		SY	ON	SY.CL_CODE = 'IS21' AND CT.GB_COMPANY = SY.CD_CODE
	
	WHERE	ISNULL(BR.점포코드, '') <> ''
	GROUP BY RG.점포코드, DV.점포코드, BR.점포코드
	WITH  ROLLUP
	--HAVING (GROUPING(RG.CD_DEPT) + GROUPING(DV.CD_DEPT) + GROUPING(BR.CD_DEPT) + GROUPING(TG.BR_TEAMCODE)) > 0
	)

	SELECT	AA.*
	FROM	(
			SELECT	*
			FROM	CTE_VISIT_PRECHECK_B
			WHERE	1=1
			AND		ROW_LEVEL = '1'
			--AND		YN_DISPLAY = 'T'
			OR		(
							ROW_LEVEL = '2'
					--AND		YN_DISPLAY = 'T'
					AND		(CASE WHEN @본부코드 = '' OR @본부코드 = '%' THEN '1' ELSE CD_REGION END)
						=	(CASE WHEN @본부코드 = '' OR @본부코드 = '%' THEN '1' ELSE @본부코드 END) 
					)
			OR		(
							ROW_LEVEL = '3'
					--AND		YN_DISPLAY = 'T'
					AND		(CASE WHEN @본부코드 = '' OR @본부코드 = '%' THEN '1' ELSE CD_REGION END)
						=	(CASE WHEN @본부코드 = '' OR @본부코드 = '%' THEN '1' ELSE @본부코드 END) 

					AND		(CASE WHEN @지사코드 = '' OR @지사코드 = '%' THEN '1' ELSE CD_DIVISION END)
						=	(CASE WHEN @지사코드 = '' OR @지사코드 = '%' THEN '1' ELSE @지사코드 END) 
					)
			OR		(
							ROW_LEVEL = '4'
					--AND		YN_DISPLAY = 'T'
					AND		(CASE WHEN @본부코드 = '' OR @본부코드 = '%' THEN '1' ELSE CD_REGION END)
						=	(CASE WHEN @본부코드 = '' OR @본부코드 = '%' THEN '1' ELSE @본부코드 END) 

					AND		(CASE WHEN @지사코드 = '' OR @지사코드 = '%' THEN '1' ELSE CD_DIVISION END)
						=	(CASE WHEN @지사코드 = '' OR @지사코드 = '%' THEN '1' ELSE @지사코드 END) 

					AND		(CASE WHEN @지점코드 = '' OR @지점코드 = '%' THEN '1' ELSE CD_BRANCH END)
						=	(CASE WHEN @지점코드 = '' OR @지점코드 = '%' THEN '1' ELSE @지점코드 END) 
					)
			) AA
	ORDER BY AA.NO_SORT1, AA.NO_SORT2
	;

/*
	--생성조건
	SELECT	ENTRY_DATE	= REPLACE((SUBSTRING(ENTRY_DATE,1,4) + '-' + SUBSTRING(ENTRY_DATE,5,2) + '-' + SUBSTRING(ENTRY_DATE,7,2)),'--','')
	,		B_EACCYYMM	= REPLACE((SUBSTRING(B_EACCYYMM,1,4) + '-' + SUBSTRING(B_EACCYYMM,5,2)),'--','')
	,		J_EDATE		= REPLACE((SUBSTRING(J_EDATE,1,4) + '-' + SUBSTRING(J_EDATE,5,2) + '-' + SUBSTRING(J_EDATE,7,2)),'--','')
	,		U_SDATE		= REPLACE((SUBSTRING(U_SDATE,1,4) + '-' + SUBSTRING(U_SDATE,5,2) + '-' + SUBSTRING(U_SDATE,7,2)),'--','')
	,		U_EDATE		= REPLACE((SUBSTRING(U_EDATE,1,4) + '-' + SUBSTRING(U_EDATE,5,2) + '-' + SUBSTRING(U_EDATE,7,2)),'--','')
	,		S_SACCYYMM	= REPLACE((SUBSTRING(S_SACCYYMM,1,4) + '-' + SUBSTRING(S_SACCYYMM,5,2)),'--','')
	,		S_EACCYYMM	= REPLACE((SUBSTRING(S_EACCYYMM,1,4) + '-' + SUBSTRING(S_EACCYYMM,5,2)),'--','')
	,		R_EACCYYMM	= REPLACE((SUBSTRING(R_EACCYYMM,1,4) + '-' + SUBSTRING(R_EACCYYMM,5,2)),'--','')
	,		C_EACCYYMM	= REPLACE((SUBSTRING(C_EACCYYMM,1,4) + '-' + SUBSTRING(C_EACCYYMM,5,2)),'--','')
	,		RECEIVE_STS

	FROM	RK_VISIT_PRECHECK_PARAM
	;
*/

END


