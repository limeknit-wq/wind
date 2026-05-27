

CREATE PROC [dbo].[P_FAPremiumCalculateV5_F3015_표준FP수수료환수_저장]
/*========================================================*/
-- 작성일	:	2016.07.28
-- 작성자	:	BSPARK
-- 설명		:	FP수수료 정산 - 표준FP수수료 환수 계산
-- 변경이력	:	2016.02.26
--				전체금액을 구하기전 당월 이전 환수건은 대상에서 제외한 전체를 구한다.
--				2016.04.29
--				업적년월별 차액 계산 추가
-- EXEC USP_FAPremiumCalculateV5_Save01_F3015 '201601','','','','', 'ADMIN'
-- EXEC P_FAPremiumCalculateV5_F3015_표준FP수수료환수_저장 '201601','','','','', 'ADMIN'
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

-- 1. 표준FP수수료 환수
--		4회차 미유지건 까지만 환수
/**********************************************************************************************************************/

--기본정보 변수
DECLARE	@FA_DEPTCD			AS	NVARCHAR(10)

,		@수수료항목코드		AS	NVARCHAR(10)		--수수료항목코드
,		@수수료항목명		AS	NVARCHAR(30)		--수수료항목명

--,		@CUR_DATE			AS	NVARCHAR(6)
;

BEGIN
--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;


/**********************************************************************************************************************/
-- 1. 표준FP수수료
/**********************************************************************************************************************/
	SET		@수수료항목코드 = 'F3015';

	SELECT	@수수료항목명 = NM_CODE
	FROM	SY_HRCODE
	WHERE	CL_CODE = 'IS71'
	AND		CD_CODE = @수수료항목코드
	;

	--지사별 생손보성과수수료 규정
	/*-------------------------------------------------------------------------*/
	--소속지점규정
	SET @FA_DEPTCD = '0000000001';
	/*-------------------------------------------------------------------------*/
	
	--2016.02.26
	--당월날짜 셋팅
	--SET @CUR_DATE = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, +1, CONVERT(DATETIME, @ACCYYMM + '01')), 112), 1, 6);
/**********************************************************************************************************************/
-- 2. 생손보성과수수료 인별 등록
/**********************************************************************************************************************/

	--기 등록된 대상건 이력 환수로 업데이트
	UPDATE	PH
	SET		PH.CONTRACT_ST	= '환수'
	,		PH.RTN_ACCYYMM	= @업적년월	--2016.02.26

	,		PH.NO_MODIFY	= @등록사원코드
	,		PH.DT_MODIFY	= GETDATE()

	FROM	FAV5_STANDARD_PAYHIS							PH	WITH(NOLOCK)	
			INNER JOIN FAV5_PREMIUM_RETURNDATA_LONGSHORT	RD	WITH(NOLOCK)	ON	PH.ISRCORPCD = RD.ISRCORPCD AND PH.CONTACTNO = RD.CONTACTNO
			--시점별 조직에서
			LEFT OUTER JOIN 사원마스터						HU	WITH(NOLOCK)	ON	PH.NO_EMP = HU.사원코드

			--※선택한 조직으로 조회
	        INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) BB ON PH.CD_BRANCH = BB.점포코드

			LEFT OUTER JOIN FAV5_ACCOUNT_BRANCH_CONFIG	BC	ON	PH.CD_BRANCH = BC.CD_DEPT
					
	WHERE	RD.ACCYYMM = @업적년월
	AND		RD.LONGSHORT_GB = 'S01'

	--AND		(len(@지점코드)=0 OR BR.점포코드 = @지점코드)

	AND		(len(@사원코드)=0 OR RD.NO_EMP = @사원코드)

	AND		RD.PAIDTIMES BETWEEN 0 AND 4
	AND		RD.CONTRACT_GB = 'C08'
	AND		RD.YN_TARGET = 'T'
	--2015.02.10
	AND		ISNULL(BC.YN_ACCOUNT, 'T') = 'T'

	--AND		(len(@본부코드)=0 OR RG.점포코드 = @본부코드)
	
	--AND		(len(@지사코드)=0 OR DV.점포코드 = @지사코드)
	;


	--기 등록된 정산결과 표준FP수수료환수 삭제
	DELETE	RD
	FROM	FAV5_PREMIUM_ACCITEM_RESULT			RD	WITH(NOLOCK)
			--LEFT OUTER JOIN HU_PERSON			HU	WITH(NOLOCK)	ON	RD.NO_EMP = HU.NO_EMP
			
			--※선택한 조직으로 조회
	        INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) BB ON RD.CD_BRANCH = BB.점포코드

			--LEFT OUTER JOIN FAV5_ACCOUNT_BRANCH_CONFIG	BC	ON	RD.CD_BRANCH = BC.CD_DEPT
			--LEFT OUTER JOIN FAV5_ACCOUNT_BRANCH_CONFIG	BC	ON	HU.CD_DEPT = BC.CD_DEPT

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
	SELECT	@업적년월
	--,		RD.CD_BRANCH
	,		BB.점포코드
	,		RD.NO_EMP
	,		@수수료항목코드
	,		@수수료항목명
	,		MAX(HU.사원명)

	,		ISNULL(SUM(RD.REC_COUNT), 0)
	,		ISNULL(SUM(RD.CVT_AMOUNT), 0)
	,		0
	,		0
	,		SUM(ISNULL(RD.CAL_AMOUNT, 0))
	,		0
	,		SUM(ISNULL(RD.PAY_AMOUNT, 0))
	,		'T'
	,		'T'
	,		''
	,		'T'

	,		@등록사원코드
	,		GETDATE()
	,		@등록사원코드
	,		GETDATE()

	FROM	(
			SELECT	CD_DEPT			=	RD.CD_BRANCH	
			,		NO_EMP			=	RD.NO_EMP
			,		ACCYYMM			=	RD.ACCYYMM

			,		REC_COUNT		=	SUM(ISNULL(RD.REC_COUNT, 0))
			,		CVT_AMOUNT		=	SUM(ISNULL(RD.CVT_AMOUNT, 0))
			,		CAL_AMOUNT		=	FLOOR(ISNULL(SUM(RD.PAY_AMOUNT2), 0) - ISNULL(SUM(RD.PAY_AMOUNT1), 0))
			,		PAY_AMOUNT		=	FLOOR(ISNULL(SUM(RD.PAY_AMOUNT2), 0) - ISNULL(SUM(RD.PAY_AMOUNT1), 0))
			FROM	(
					--전체
					--2016.02.26 전체금액을 구하기전 당월 이전 환수건은 대상에서 제외한 전체를 구한다.
					SELECT	PH.ACCYYMM
					,		PH.CD_BRANCH
					,		PH.NO_EMP
					,		REC_COUNT	= COUNT(PH.CONTACTNO)
					,		CVT_AMOUNT	= ISNULL(SUM(PH.ADT_PREMIUM), 0)
					,		PAY_AMOUNT1	= FLOOR(ISNULL(DBO.UFN_GET_VALUE_F3015_PREMIUM_SUM_V5(PH.KAPPLY_YYMM, ISNULL(SUM(ISNULL(PH.K_PREMIUM, 0)), 0), ISNULL(SUM(ISNULL(PH.K_PREMIUM, 0)), 0)), 0))
					,		PAY_AMOUNT2	= 0
					FROM	FAV5_STANDARD_PAYHIS	PH	WITH(NOLOCK)
					--WHERE	PH.ACCYYMM IN	(
					--						--환수건 과거 지급년월
					--						SELECT	DISTINCT PH.ACCYYMM
					--						FROM	FAV5_STANDARD_PAYHIS							PH	WITH(NOLOCK)	
					--								INNER JOIN FAV5_PREMIUM_RETURNDATA_LONGSHORT	RT	WITH(NOLOCK)	ON	PH.ISRCORPCD = RT.ISRCORPCD AND PH.CONTACTNO = RT.CONTACTNO
					
					--						WHERE	RT.ACCYYMM = @ACCYYMM
					--						AND		RT.PAIDTIMES BETWEEN 0 AND 4
					--						AND		RT.LONGSHORT_GB = 'S01'
					--						AND		RT.CONTRACT_GB = 'C08'
					--						AND		RT.YN_TARGET = 'T'
					--						)
					--2015.05.21
							INNER JOIN (
										--환수건 과거 지급년월
										SELECT	DISTINCT PH.ACCYYMM, PH.NO_EMP
										FROM	FAV5_STANDARD_PAYHIS							PH	WITH(NOLOCK)	
												INNER JOIN FAV5_PREMIUM_RETURNDATA_LONGSHORT	RT	WITH(NOLOCK)	ON	PH.ISRCORPCD = RT.ISRCORPCD AND PH.CONTACTNO = RT.CONTACTNO
					
										WHERE	RT.ACCYYMM = @업적년월
										AND		RT.PAIDTIMES BETWEEN 0 AND 4
										AND		RT.LONGSHORT_GB = 'S01'
										AND		RT.CONTRACT_GB = 'C08'
										AND		RT.YN_TARGET = 'T'
										)	RT	ON	PH.ACCYYMM = RT.ACCYYMM AND PH.NO_EMP = RT.NO_EMP
							--2016.02.26			
							LEFT OUTER JOIN (
											SELECT	CD_BRANCH
											,		NO_EMP
											,		ISRCORPCD
											,		CONTACTNO
											FROM	FAV5_STANDARD_PAYHIS
											WHERE	CONTRACT_ST = '환수'
											--AND		CONVERT(NVARCHAR(6), DT_MODIFY, 112) < @CUR_DATE
											--2016.02.26
											AND		RTN_ACCYYMM < @업적년월
											)	EP	ON	PH.CD_BRANCH = EP.CD_BRANCH AND PH.NO_EMP = EP.NO_EMP AND PH.ISRCORPCD = EP.ISRCORPCD AND PH.CONTACTNO = EP.CONTACTNO
			
					WHERE	EP.CONTACTNO IS NULL
							GROUP BY PH.CD_BRANCH, PH.NO_EMP, PH.ACCYYMM, PH.KAPPLY_YYMM
			
					UNION ALL
					--유지, 부활만
					SELECT	PH.ACCYYMM
					,		PH.CD_BRANCH
					,		PH.NO_EMP
					,		REC_COUNT	= 0
					,		CVT_AMOUNT	= 0
					,		PAY_AMOUNT1 = 0
					,		PAY_AMOUNT2	= FLOOR(ISNULL(DBO.UFN_GET_VALUE_F3015_PREMIUM_SUM_V5(PH.KAPPLY_YYMM, ISNULL(SUM(ISNULL(PH.K_PREMIUM, 0)), 0), ISNULL(SUM(ISNULL(PH.K_PREMIUM, 0)), 0)), 0))

					FROM	FAV5_STANDARD_PAYHIS	PH	WITH(NOLOCK)
					--WHERE	PH.ACCYYMM IN	(
					--						--환수건 과거 지급년월
					--						SELECT	DISTINCT PH.ACCYYMM
					--						FROM	FAV5_STANDARD_PAYHIS							PH	WITH(NOLOCK)	
					--								INNER JOIN FAV5_PREMIUM_RETURNDATA_LONGSHORT	RT	WITH(NOLOCK)	ON	PH.ISRCORPCD = RT.ISRCORPCD AND PH.CONTACTNO = RT.CONTACTNO
					
					--						WHERE	RT.ACCYYMM = @ACCYYMM
					--						AND		RT.PAIDTIMES BETWEEN 0 AND 4
					--						AND		RT.LONGSHORT_GB = 'S01'
					--						AND		RT.CONTRACT_GB = 'C08'
					--						AND		RT.YN_TARGET = 'T'
					--						)
					--AND		PH.CONTRACT_ST IN ('유지', '부활')
					--2015.05.21
							INNER JOIN (
											--환수건 과거 지급년월
											SELECT	DISTINCT PH.ACCYYMM, PH.NO_EMP
											FROM	FAV5_STANDARD_PAYHIS							PH	WITH(NOLOCK)	
													INNER JOIN FAV5_PREMIUM_RETURNDATA_LONGSHORT	RT	WITH(NOLOCK)	ON	PH.ISRCORPCD = RT.ISRCORPCD AND PH.CONTACTNO = RT.CONTACTNO
					
											WHERE	RT.ACCYYMM = @업적년월
											AND		RT.PAIDTIMES BETWEEN 0 AND 4
											AND		RT.LONGSHORT_GB = 'S01'
											AND		RT.CONTRACT_GB = 'C08'
											AND		RT.YN_TARGET = 'T'
											)	RT	ON	PH.ACCYYMM = RT.ACCYYMM AND PH.NO_EMP = RT.NO_EMP
					WHERE	PH.CONTRACT_ST IN ('유지', '부활')

					GROUP BY PH.CD_BRANCH, PH.NO_EMP, PH.ACCYYMM, PH.KAPPLY_YYMM
					)	RD
			
			GROUP BY RD.CD_BRANCH, RD.NO_EMP, RD.ACCYYMM
			)												RD
			LEFT OUTER JOIN 사원마스터						HU	WITH(NOLOCK)	ON	RD.NO_EMP = HU.사원코드
			--시점별 조직에서
			--LEFT OUTER JOIN OG_DEPTCLASS					BR	WITH(NOLOCK)	ON	BR.DT_REORG = @ACCYYMM AND RD.CD_BRANCH = BR.CD_DEPT
			
			--※선택한 조직으로 조회
	        INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) BB ON RD.CD_DEPT = BB.점포코드

			--수수료정산 항목
			--LEFT OUTER JOIN FAV5_ACCOUNT_ITEM_DEFINE	AD	WITH(NOLOCK)	ON	RD.CD_BRANCH = AD.CD_DEPT AND AD.ACCITEMCODE = @ACCITEMCODE AND AD.APPLY_YN = 'T'
			LEFT OUTER JOIN FAV5_ACCOUNT_ITEM_DEFINE	AD	WITH(NOLOCK)	ON	HU.점포코드 = AD.CD_DEPT AND AD.ACCITEMCODE = @수수료항목코드 AND AD.APPLY_YN = 'T'
			--일시납/일반화재 지급율
			--LEFT OUTER JOIN FAV5_BRANCH_ETC_CONFIG		EC	WITH(NOLOCK)	ON	RD.CD_BRANCH = EC.CD_DEPT
			--2015.02.10 정산대상 점포
			--LEFT OUTER JOIN FAV5_ACCOUNT_BRANCH_CONFIG	BC	WITH(NOLOCK)	ON	RD.CD_BRANCH = BC.CD_DEPT
			LEFT OUTER JOIN FAV5_ACCOUNT_BRANCH_CONFIG	BC	WITH(NOLOCK)	ON	HU.점포코드 = BC.CD_DEPT

	WHERE	1=1
	AND		AD.ACCITEMCODE IS NOT NULL
	--2015.02.10
	AND		ISNULL(BC.YN_ACCOUNT, 'T') = 'T'
	
	--AND		(len(@본부코드)=0 OR RG.점포코드 = @본부코드)

	--AND		(len(@지사코드)=0 OR DV.점포코드 = @지사코드)

	--AND		(len(@지점코드)=0 OR BR.점포코드 = @지점코드)

	AND		(len(@사원코드)=0 OR RD.NO_EMP = @사원코드)

	--GROUP BY RD.CD_BRANCH, RD.NO_EMP
	GROUP BY BB.점포코드, RD.NO_EMP
	;

END

