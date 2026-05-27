

CREATE PROC [dbo].[P_FAPremiumCalculateV5_F0208_표준FP수수료_저장]
/*========================================================*/
-- 작성일	:	2016.07.28
-- 작성자	:	BSPARK
-- 설명		:	FP수수료 정산 - 표준FP수수료 계산
-- 변경이력	:	2015.04.23
--
-- EXEC USP_FAPremiumCalculateV5_Save01_F0208 '201601','','','','', 'ADMIN'
/*========================================================*/
 @업적년월			AS	NVARCHAR(6)
,@점포코드			AS  NVARCHAR(10)
--,@본부코드			AS	NVARCHAR(10)
--,@지사코드			AS	NVARCHAR(10)
--,@지점코드			AS	NVARCHAR(10)
,@사원코드			AS	NVARCHAR(10)

,@등록사원코드			AS	NVARCHAR(10)
AS
/**********************************************************************************************************************/
-- 계산식 설명
/**********************************************************************************************************************/
-- 0. 관련 테이블
--		FAV5_PREMIUM_PAYDATA_LONGSHORT	지급자료
--		FAV5_STANDARD_PAYHIS			표준FP수수수료 대상건 이력
--		FAV5_PREMIUM_ACCITEM_RESULT		인별 정산결과
--		FAV5_ACCOUNT_ITEM_DEFINE		수수료종류
--		FAV5_BRANCH_ETC_CONFIG			일시납/일반화재 지급율

-- 1. 표준FP수수료
--		
/**********************************************************************************************************************/

--기본정보 변수
DECLARE	@FA_DEPTCD			AS	NVARCHAR(10)

,		@수수료항목코드		AS	NVARCHAR(10)		--수수료항목코드
,		@수수료항목명		AS	NVARCHAR(30)		--수수료항목명
;

BEGIN
--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;

DECLARE	@KAPPLY_YYMM	AS	NVARCHAR(6)
;

/**********************************************************************************************************************/
-- 1. 표준FP수수료
/**********************************************************************************************************************/
	SET		@수수료항목코드 = 'F0208';

	SELECT	@수수료항목명 = NM_CODE
	FROM	SY_HRCODE(NOLOCK)
	WHERE	CL_CODE = 'IS71'
	AND		CD_CODE = @수수료항목코드
	;

	DECLARE @지점		AS	NVARCHAR(10)

	SELECT	@지점		= BB.지점
	FROM	사원마스터				HU	WITH(NOLOCK)
			--LEFT OUTER JOIN OG_DEPT	BR	WITH(NOLOCK)	ON	HU.CD_DEPT = BR.CD_DEPT
			--LEFT OUTER JOIN OG_DEPT	DV	WITH(NOLOCK)	ON	BR.CD_DIVISION = DV.CD_DEPT
			--LEFT OUTER JOIN OG_DEPT	RG	WITH(NOLOCK)	ON	DV.CD_DIVISION = RG.CD_DEPT
			--※선택한 조직으로 조회
	        INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) BB ON HU.점포코드 = BB.점포코드
	WHERE	사원코드 = @사원코드

	--지사별 생손보성과수수료 규정
	/*-------------------------------------------------------------------------*/
	--소속지점규정
	IF EXISTS	(
				SELECT	1
				FROM	FAV5_PAYRATE_TABLE_F01(nolock)
				WHERE	CD_DEPT = @지점
				)
		SET @FA_DEPTCD = @지점;
	ELSE
		SET @FA_DEPTCD = '0000000001';
	/*-------------------------------------------------------------------------*/

	--개편년월
	SELECT	@KAPPLY_YYMM = MAX(KAPPLY_YYMM)
	FROM	FAV5_STANDARD_APPLY
	WHERE	YN_USE = 'T'
	;
	
/**********************************************************************************************************************/
-- 2. 생손보성과수수료 인별 등록
/**********************************************************************************************************************/

	--임시테이블 생성
	IF Not EXISTS (SELECT name FROM  sysobjects WHERE  name = '#temp_table' AND type = 'U')
	CREATE TABLE #temp_table (
	 CD_BRANCH			NVARCHAR(10)
	,NO_EMP				NVARCHAR(10)
	,ISRCORPCD			NVARCHAR(10)
	,CONTACTNO			NVARCHAR(20)
	,PAIDTIMES			SMALLINT
	,ACCYYMM			NVARCHAR(6)
	,KAPPLY_YYMM		NVARCHAR(6)
	,ADT_PREMIUM		NUMERIC(18, 0)
	,K_RATE				NUMERIC(10, 4)
	,K_PREMIUM			NUMERIC(18, 0)
	,CONTRACT_ST		NVARCHAR(10)
	)

	--대상건 이력 등록
	INSERT INTO #temp_table
	SELECT	RD.CD_BRANCH
	,		RD.NO_EMP
	,		RD.ISRCORPCD
	,		RD.CONTACTNO
	,		MAX(RD.PAIDTIMES)
	,		MAX(RD.ACCYYMM)
	,		KAPPLY_YYMM	=	@KAPPLY_YYMM

	,		ADT_PREMIUM	=	MAX(ISNULL(RD.ADT_PREMIUM, 0))
	,		K_RATE		=	MAX(ISNULL(FT.K_RATE, 0))
	,		K_PREMIUM	=	MAX(CASE WHEN FT.YN_OVERPREMIUM = 'T'
							THEN FLOOR(ISNULL(FT.K_RATE, 0) * ISNULL(RD.ADT_PREMIUM, 0))
							ELSE
									CASE WHEN FLOOR(ISNULL(FT.K_RATE, 0) * ISNULL(RD.ADT_PREMIUM, 0)) > ISNULL(RD.MON_PREMIUM, 0)
									THEN ISNULL(RD.MON_PREMIUM, 0)
									ELSE FLOOR(ISNULL(FT.K_RATE, 0) * ISNULL(RD.ADT_PREMIUM, 0))
									END
							END)
	,		CONTRACT_ST	=	'유지'

	FROM	FAV5_PREMIUM_PAYDATA_LONGSHORT					RD	WITH(NOLOCK)	
			LEFT OUTER JOIN 사원마스터						HU	WITH(NOLOCK)	ON	RD.NO_EMP = HU.사원코드
			LEFT OUTER JOIN FAV5_PAYRATE_TABLE_F01			FT	WITH(NOLOCK)	ON	FT.CD_DEPT = @FA_DEPTCD AND RD.CD_PAYTYPE = FT.CD_PAYTYPE
			
			--※선택한 조직으로 조회
	        INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) BB ON RD.CD_BRANCH = BB.점포코드

			--수수료정산 항목
			LEFT OUTER JOIN FAV5_ACCOUNT_ITEM_DEFINE		AD	WITH(NOLOCK)	ON	RD.CD_BRANCH = AD.CD_DEPT AND AD.ACCITEMCODE = @수수료항목코드 AND AD.APPLY_YN = 'T'
			--일시납/일반화재 지급율
			--LEFT OUTER JOIN FAV5_BRANCH_ETC_CONFIG		EC	WITH(NOLOCK)	ON	RD.CD_BRANCH = EC.CD_DEPT
			--2015.02.10 정산대상 점포
			LEFT OUTER JOIN FAV5_ACCOUNT_BRANCH_CONFIG	BC	WITH(NOLOCK)	ON	RD.CD_BRANCH = BC.CD_DEPT

	WHERE	RD.ACCYYMM = @업적년월

	--AND		(len(@지점코드)=0 OR BR.점포코드 = @지점코드)

	AND		(len(@사원코드)=0 OR RD.NO_EMP = @사원코드)

	AND		RD.PAIDTIMES = 1
	AND		RD.LONGSHORT_GB = 'S01'
	--2014.12.26
	AND		RD.BOJONG_CODE <> '일시'
	AND		RD.YN_TARGET = 'T'

	AND		ISNULL(HU.활동여부, 'T') = 'T'	--표준활동
	AND		AD.ACCITEMCODE IS NOT NULL
	--2015.02.10
	AND		ISNULL(BC.YN_ACCOUNT, 'T') = 'T'
	
	--AND		(len(@본부코드)=0 OR RG.점포코드 = @본부코드)

	--AND		(len(@지사코드)=0 OR DV.점포코드 = @지사코드)
	
	GROUP BY RD.CD_BRANCH, RD.NO_EMP, RD.ISRCORPCD, RD.CONTACTNO
	;

	CREATE NONCLUSTERED INDEX idx_tmp_011 on #temp_table(CD_BRANCH,NO_EMP,ISRCORPCD,CONTACTNO);

	--기 등록된 대상건 이력 삭제
	DELETE	RD
	FROM	FAV5_STANDARD_PAYHIS			RD	WITH(INDEX=IX_FAV5_STANDARD_PAYHIS1 NOLOCK)
			
			--※선택한 조직으로 조회
	        INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) BB ON RD.CD_BRANCH = BB.점포코드

			--LEFT OUTER JOIN FAV5_ACCOUNT_BRANCH_CONFIG	BC	ON	RD.CD_BRANCH = BC.CD_DEPT

	WHERE	ACCYYMM = @업적년월
	AND		KAPPLY_YYMM = @KAPPLY_YYMM

	--AND		(len(@지점코드)=0 OR BR.점포코드 = @지점코드)

	AND		(len(@사원코드)=0 OR RD.NO_EMP = @사원코드)
	--2015.02.10
	--2015.04.23 주석처리 중복건 발생
	--AND		ISNULL(BC.YN_ACCOUNT, 'T') = 'T'

	--AND		(len(@본부코드)=0 OR RG.점포코드 = @본부코드)

	--AND		(len(@지사코드)=0 OR DV.점포코드 = @지사코드)
	;

	--등록된 데이터가 있는지 한번더 체크
	UPDATE	RD
	SET		RD.PAIDTIMES		= TT.PAIDTIMES
	,		RD.ACCYYMM			= TT.ACCYYMM
	,		RD.KAPPLY_YYMM		= TT.KAPPLY_YYMM
	,		RD.ADT_PREMIUM		= TT.ADT_PREMIUM
	,		RD.K_RATE			= TT.K_RATE
	,		RD.K_PREMIUM		= TT.K_PREMIUM
	,		RD.CONTRACT_ST		= TT.CONTRACT_ST

	,		RD.NO_MODIFY		= @등록사원코드
	,		RD.DT_MODIFY		= GETDATE()

	FROM	FAV5_STANDARD_PAYHIS	RD	WITH(NOLOCK)
			INNER JOIN #temp_table	TT	ON	RD.CD_BRANCH = TT.CD_BRANCH
										AND RD.NO_EMP = TT.NO_EMP
										AND RD.ISRCORPCD = TT.ISRCORPCD
										AND RD.CONTACTNO = TT.CONTACTNO
	;
	--추가건
	INSERT INTO FAV5_STANDARD_PAYHIS
	SELECT	TT.CD_BRANCH
	,		TT.NO_EMP
	,		TT.ISRCORPCD
	,		TT.CONTACTNO
	,		TT.PAIDTIMES
	,		TT.ACCYYMM
	,		TT.KAPPLY_YYMM
	,		TT.ADT_PREMIUM
	,		TT.K_RATE
	,		TT.K_PREMIUM
	,		TT.CONTRACT_ST
	,		NULL				AS RTN_ACCYYMM

	,		@등록사원코드
	,		GETDATE()
	,		@등록사원코드
	,		GETDATE()

	FROM	#temp_table								TT
			LEFT OUTER JOIN FAV5_STANDARD_PAYHIS	RD(NOLOCK)	ON	RD.CD_BRANCH = TT.CD_BRANCH
														AND RD.NO_EMP = TT.NO_EMP
														AND RD.ISRCORPCD = TT.ISRCORPCD
														AND RD.CONTACTNO = TT.CONTACTNO
	WHERE	RD.CONTACTNO IS NULL
	;


	--기 등록된 정산결과 표준FP수수료 삭제
	DELETE	RD
	FROM	FAV5_PREMIUM_ACCITEM_RESULT			RD	WITH(NOLOCK)
			--※선택한 조직으로 조회
	        INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) BB ON RD.CD_BRANCH = BB.점포코드

			--LEFT OUTER JOIN FAV5_ACCOUNT_BRANCH_CONFIG	BC	ON	RD.CD_BRANCH = BC.CD_DEPT

	WHERE	RD.ACCYYMM = @업적년월
	AND		RD.ACCITEMCODE = @수수료항목코드
	AND		(len(@사원코드)=0 OR RD.NO_EMP = @사원코드)
	--2015.02.10
	--AND		ISNULL(BC.YN_ACCOUNT, 'T') = 'T'

	--AND		(len(@본부코드)=0 OR RG.점포코드 = @본부코드)

	--AND		(len(@지사코드)=0 OR DV.점포코드 = @지사코드)

	--AND		(len(@지점코드)=0 OR BR.점포코드 = @지점코드)
	;

	--수수료항목별 정산수수료 등록
	INSERT INTO FAV5_PREMIUM_ACCITEM_RESULT
			(	ACCYYMM
			,	CD_BRANCH
			,	NO_EMP
			,	ACCITEMCODE
			,	ACCITEMNAME
			,	NM_KORNAME

			,	REC_COUNT
			,	CVT_AMOUNT
			,	K_PREMIUM
			,	PAY_RATE
			,	CAL_AMOUNT
			,	ADD_AMOUNT
			,	PAY_AMOUNT

			,	TAX_YN
			,	DDT_YN
			,	CONTRACT_LIST
			,	USE_YN

			,	NO_REGIST
			,	DT_REGIST
			,	NO_MODIFY
			,	DT_MODIFY
			)
	SELECT	RD.ACCYYMM
	,		RD.CD_BRANCH
	,		RD.NO_EMP
	,		@수수료항목코드
	,		@수수료항목명
	,		MAX(HU.사원명)

	,		COUNT(RD.CONTACTNO)
	,		ISNULL(SUM(RD.ADT_PREMIUM), 0)
	,		0
	,		0
	,		FLOOR(ISNULL(DBO.UFN_GET_VALUE_F0208_PREMIUM_SUM_V5(@KAPPLY_YYMM, ISNULL(SUM(ISNULL(RD.K_PREMIUM, 0)), 0), ISNULL(SUM(ISNULL(RD.K_PREMIUM, 0)), 0)), 0))
	,		0
	,		FLOOR(ISNULL(DBO.UFN_GET_VALUE_F0208_PREMIUM_SUM_V5(@KAPPLY_YYMM, ISNULL(SUM(ISNULL(RD.K_PREMIUM, 0)), 0), ISNULL(SUM(ISNULL(RD.K_PREMIUM, 0)), 0)), 0))
	,		'T'
	,		'F'
	,		''
	,		'T'

	,		@등록사원코드
	,		GETDATE()
	,		@등록사원코드
	,		GETDATE()

	FROM	FAV5_STANDARD_PAYHIS							RD	WITH(INDEX=IX_FAV5_STANDARD_PAYHIS1 NOLOCK)	
			LEFT OUTER JOIN 사원마스터						HU	WITH(NOLOCK)	ON	RD.NO_EMP = HU.사원코드
			--※선택한 조직으로 조회
	        INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) BB ON RD.CD_BRANCH = BB.점포코드
			--수수료정산 항목
			LEFT OUTER JOIN FAV5_ACCOUNT_ITEM_DEFINE	AD	WITH(NOLOCK)	ON	RD.CD_BRANCH = AD.CD_DEPT AND AD.ACCITEMCODE = @수수료항목코드 AND AD.APPLY_YN = 'T'
			--일시납/일반화재 지급율
			--LEFT OUTER JOIN FAV5_BRANCH_ETC_CONFIG		EC	WITH(NOLOCK)	ON	RD.CD_BRANCH = EC.CD_DEPT

			LEFT OUTER JOIN FAV5_ACCOUNT_BRANCH_CONFIG	BC(NOLOCK)	ON	RD.CD_BRANCH = BC.CD_DEPT

	WHERE	(len(@사원코드)=0 OR RD.NO_EMP = @사원코드)

	--AND		(len(@지점코드)=0 OR BR.점포코드 = @지점코드)

	AND		RD.PAIDTIMES = 1
	AND		RD.ACCYYMM = @업적년월
	AND		RD.KAPPLY_YYMM = @KAPPLY_YYMM
	AND		RD.CONTRACT_ST IN ('유지','부활')

	AND		ISNULL(HU.활동여부, 'T') = 'T'	--표준활동
	AND		AD.ACCITEMCODE IS NOT NULL
	--2015.02.10
	AND		ISNULL(BC.YN_ACCOUNT, 'T') = 'T'
	
	--AND		(len(@본부코드)=0 OR RG.점포코드 = @본부코드)

	--AND		(len(@지사코드)=0 OR DV.점포코드 = @지사코드)

	GROUP BY RD.ACCYYMM, RD.CD_BRANCH, RD.NO_EMP
	;

	DROP TABLE #temp_table;

END

