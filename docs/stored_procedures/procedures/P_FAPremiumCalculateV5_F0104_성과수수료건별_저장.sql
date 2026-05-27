

CREATE PROC [dbo].[P_FAPremiumCalculateV5_F0104_성과수수료건별_저장]
/*========================================================*/
-- 작성일	:	2016.07.28
-- 작성자	:	BSPARK
-- 설명		:	FP수수료 정산 V5 - 성과수수료(건별)
-- 변경이력	:	
-- EXEC USP_FAPremiumCalculateV5_Save01_F0104 '201602','','','','', 'ADMIN'
-- EXEC P_FAPremiumCalculateV5_F0104_성과수수료건별_저장 '201602','','','','', 'ADMIN'
/*========================================================*/
 @업적년월			AS	NVARCHAR(6)
,@점포코드			AS	NVARCHAR(10)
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
--		FAV5_PREMIUM_EACHDATA_RESULT	증별 정산결과
--		FAV5_PREMIUM_ACCITEM_RESULT		인별 정산결과
--		FAV5_ACCOUNT_ITEM_DEFINE		수수료종류
--		FAV5_BRANCH_ETC_CONFIG			일시납/일반화재 지급율

-- 1. 성과(건별)수수료
--		1) 성과(건별)수수료는 신계약건에 대해 건별로 계산한다.
/**********************************************************************************************************************/

--기본정보 변수
DECLARE	@FA_DEPTCD			AS	NVARCHAR(10)

,		@수수료항목코드		AS	NVARCHAR(10)		--수수료항목코드
,		@수수료항목명		AS	NVARCHAR(30)		--수수료항목명
;

BEGIN
--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
SET QUOTED_IDENTIFIER ON;
Set NOCOUNT ON;

/**********************************************************************************************************************/
-- 1. 
/**********************************************************************************************************************/
	SET		@수수료항목코드 = 'F0104';
	
	SELECT	@수수료항목명 = NM_CODE
	FROM	SY_HRCODE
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

	--지사별 K율, 연체율 규정
	--지사별 성과(건별)유지 지급 규정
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
	
/**********************************************************************************************************************/
-- 2. 성과(건별)수수료 증별 등록
/**********************************************************************************************************************/

	--기 등록된 증별 정산결과 삭제
	DELETE	RD
	FROM	FAV5_PREMIUM_EACHDATA_RESULT	RD	WITH(NOLOCK)
			--시점별 조직에서
			--LEFT OUTER JOIN 점포마스터			BR	ON	RD.CD_BRANCH = BR.점포코드
			--LEFT OUTER JOIN 점포마스터			DV	ON	BR.직상점포코드 = DV.점포코드
			--LEFT OUTER JOIN 점포마스터			RG	ON	DV.직상점포코드 = RG.점포코드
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
	
	--증별 정산결과 등록
	INSERT INTO FAV5_PREMIUM_EACHDATA_RESULT
	(	ACCYYMM
	,	CD_BRANCH	
	,	NO_EMP	
	,	ISRCORPCD	
	,	CONTACTNO	
	,	PAIDTIMES	
	,	LONGSHORT_GB	
	,	CONTRACT_GB	
	
	,	ACCITEMCODE
	
	,	NM_KORNAME	
	,	DT_CONTRACT	
	,	NEXT_TIMES	
	,	CONTRACT_ST	
	,	PAY_METHOD	
	,	INSUR_AND_CAR	
	,	BOJONG_CODE
	
	,	MON_PREMIUM	
	,	ADT_PREMIUM	
	,	ISR_CHARGE	
	,	DT_REORG	
	
	,	K_RATE	
	,	K_PREMIUM
	
	,	PAY_RATE	
	,	DELAY_RATE	
	,	PAY_CHARGE
	
	,	CD_PAYTYPE	
	,	YN_TARGET	
	,	NO_REGIST
	,	DT_REGIST
	,	NO_MODIFY
	,	DT_MODIFY
	)
	SELECT	ACCYYMM			=	A.ACCYYMM
	,		CD_BRANCH		=	A.CD_BRANCH
	,		NO_EMP			=	A.NO_EMP
	,		ISRCORPCD		=	A.ISRCORPCD
	,		CONTACTNO		=	A.CONTACTNO
	,		PAIDTIMES		=	A.PAIDTIMES
	,		LONGSHORT_GB	=	A.LONGSHORT_GB
	,		CONTRACT_GB		=	A.CONTRACT_GB
	
	,		ACCITEMCODE		=	@수수료항목코드
	
	,		NM_KORNAME		=	A.NM_KORNAME
	,		DT_CONTRACT		=	A.DT_CONTRACT
	,		NEXT_TIMES		=	A.NEXT_TIMES
	,		CONTRACT_ST		=	A.CONTRACT_ST
	,		PAY_METHOD		=	A.PAY_METHOD
	,		INSUR_AND_CAR	=	ISNULL(A.INSUR_NAME,'')
	,		BOJONG_CODE		=	A.BOJONG_CODE

	,		MON_PREMIUM		=	ISNULL(A.MON_PREMIUM, 0)
	,		ADT_PREMIUM		=	ISNULL(A.ADT_PREMIUM, 0)
	,		ISR_CHARGE		=	ISNULL(A.ISR_CHARGE, 0)
	,		DT_REORG		=	ISNULL(A.DT_REORG, '')

	,		K_RATE			=	ISNULL(A.K_RATE, 0)
	,		K_PREMIUM		=	ISNULL(A.K_PREMIUM, 0)
	
	,		PAY_RATE		=	ISNULL(A.PAY_RATE, 0)
	,		DELAY_RATE		=	ISNULL(A.DELAY_RATE, 1)	
	,		PAY_CHARGE		=	FLOOR(	CASE ISNULL(A.CONTRACT_ST, '')
										WHEN 'C1' THEN ISNULL(A.K_PREMIUM, 0) * ISNULL(A.PAY_RATE, 0)
										WHEN 'D1' THEN ISNULL(A.K_PREMIUM, 0) * ISNULL(A.PAY_RATE, 0) * ISNULL(A.DELAY_RATE, 1)
										ELSE ISNULL(A.K_PREMIUM, 0) * ISNULL(A.PAY_RATE, 0)
										END)
								
	,		CD_PAYTYPE		=	ISNULL(A.CD_PAYTYPE, '')
	,		YN_TARGET		=	A.YN_TARGET
	,		@등록사원코드
	,		getdate()
	,		@등록사원코드
	,		getdate()

	FROM	(
			SELECT	ACCYYMM			=	RD.ACCYYMM
			,		CD_BRANCH		=	RD.CD_BRANCH
			,		NO_EMP			=	RD.NO_EMP
			,		ISRCORPCD		=	RD.ISRCORPCD
			,		CONTACTNO		=	RD.CONTACTNO
			,		PAIDTIMES		=	RD.PAIDTIMES
			,		LONGSHORT_GB	=	RD.LONGSHORT_GB
			,		CONTRACT_GB		=	RD.CONTRACT_GB

			,		NM_KORNAME		=	RD.NM_KORNAME
			,		DT_CONTRACT		=	RD.DT_CONTRACT
			,		NEXT_TIMES		=	RD.NEXT_TIMES
			,		CONTRACT_ST		=	RD.CONTRACT_ST
			
			,		PAY_METHOD		=	ISNULL(RD.PAY_METHOD, '월납')
			,		INSUR_NAME		=	RD.INSUR_NAME
			,		BOJONG_CODE		=	ISNULL(RD.BOJONG_CODE, '없음')

			,		MON_PREMIUM		=	ISNULL(RD.MON_PREMIUM, 0)
			,		ADT_PREMIUM		=	ISNULL(RD.ADT_PREMIUM, 0)
			,		ISR_CHARGE		=	ISNULL(RD.ISR_CHARGE, 0)
			,		DT_REORG		=	ISNULL(FT.KAPPLY_YYMM, '201401')
			
			,		K_RATE			=	ISNULL(FT.K_RATE, 0)
			,		K_PREMIUM		=	CASE WHEN FT.YN_OVERPREMIUM = 'T'
										THEN FLOOR(ISNULL(FT.K_RATE, 0) * ISNULL(RD.ADT_PREMIUM, 0))
										ELSE
												FLOOR(ISNULL(FT.K_RATE, 0) * ISNULL(RD.ADT_PREMIUM, 0))			-- 20170223 이승렬차장 요청
												--CASE WHEN FLOOR(ISNULL(FT.K_RATE, 0) * ISNULL(RD.ADT_PREMIUM, 0)) > ISNULL(RD.MON_PREMIUM, 0)
												--THEN ISNULL(RD.MON_PREMIUM, 0)
												--ELSE FLOOR(ISNULL(FT.K_RATE, 0) * ISNULL(RD.ADT_PREMIUM, 0))
												--END
										END
			,		PAY_RATE		=	ISNULL(FT.RATE01_SUNGGA, 0)
			,		DELAY_RATE		=	ISNULL(FT.DELAY_RATE, 1)

			,		CD_PAYTYPE		=	RD.CD_PAYTYPE
			,		YN_TARGET		=	RD.YN_TARGET

			FROM	FAV5_PREMIUM_PAYDATA_LONGSHORT					RD	WITH(NOLOCK)	
					LEFT OUTER JOIN FAV5_PAYRATE_TABLE_F01			FT	WITH(NOLOCK)	ON	FT.CD_DEPT = @FA_DEPTCD AND RD.CD_PAYTYPE = FT.CD_PAYTYPE		-- 2016.12.28
					--시점별 조직에서
					--LEFT OUTER JOIN 점포마스터						BR	WITH(NOLOCK)	ON	RD.CD_BRANCH = BR.점포코드
					--LEFT OUTER JOIN 점포마스터						DV	WITH(NOLOCK)	ON	BR.직상점포코드 = DV.점포코드
					--LEFT OUTER JOIN 점포마스터						RG	WITH(NOLOCK)	ON	DV.직상점포코드 = RG.점포코드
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

			AND		RD.LONGSHORT_GB = 'S01'
			--2014.12.26
			AND		RD.BOJONG_CODE <> '일시'
			AND		RD.PAIDTIMES = 1
			AND		RD.YN_TARGET = 'T'

			AND		AD.ACCITEMCODE IS NOT NULL

			--2015.02.10
			AND		ISNULL(BC.YN_ACCOUNT, 'T') = 'T'

			--AND		(len(@본부코드)=0 OR RG.점포코드 = @본부코드)

			--AND		(len(@지사코드)=0 OR DV.점포코드 = @지사코드)
			) A
	
/**********************************************************************************************************************/
-- 3. 성과(건별)수수료 인별 등록
/**********************************************************************************************************************/

	--기 등록된 인별 정산결과 삭제
	DELETE	RD
	FROM	FAV5_PREMIUM_ACCITEM_RESULT		RD	WITH(NOLOCK)
			--시점별 조직에서
			--LEFT OUTER JOIN 점포마스터			BR	ON	RD.CD_BRANCH = BR.점포코드
			--LEFT OUTER JOIN 점포마스터			DV	ON	BR.직상점포코드 = DV.점포코드
			--LEFT OUTER JOIN 점포마스터			RG	ON	DV.직상점포코드 = RG.점포코드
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
	SELECT	ED.ACCYYMM
	,		ED.CD_BRANCH
	,		ED.NO_EMP
	,		@수수료항목코드
	,		@수수료항목명
	,		MAX(ED.NM_KORNAME)
	
	,		COUNT(ED.CONTACTNO)
	,		SUM(ED.ADT_PREMIUM)
	,		SUM(ED.K_PREMIUM)
	,		SUM(ED.PAY_CHARGE)
	,		0
	,		SUM(ED.PAY_CHARGE)
	
	,		'T'
	,		'F'
	,		''
	,		'T'

	,		@등록사원코드
	,		GETDATE()
	,		@등록사원코드
	,		GETDATE()
	FROM	FAV5_PREMIUM_EACHDATA_RESULT	ED	WITH(NOLOCK)
			--시점별 조직에서
			--LEFT OUTER JOIN 점포마스터			BR	WITH(NOLOCK)	ON	ED.CD_BRANCH = BR.점포코드
			--LEFT OUTER JOIN 점포마스터			DV	WITH(NOLOCK)	ON	BR.직상점포코드 = DV.점포코드
			--LEFT OUTER JOIN 점포마스터			RG	WITH(NOLOCK)	ON	DV.직상점포코드 = RG.점포코드
			--※선택한 조직으로 조회
	        INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) BB ON ED.CD_BRANCH = BB.점포코드

			LEFT OUTER JOIN FAV5_ACCOUNT_BRANCH_CONFIG	BC	ON	ED.CD_BRANCH = BC.CD_DEPT

	WHERE	ED.ACCYYMM = @업적년월
	AND		ED.ACCITEMCODE = @수수료항목코드
	AND		(len(@사원코드)=0 OR ED.NO_EMP = @사원코드)
	AND		ED.YN_TARGET = 'T'
	--2015.02.10
	AND		ISNULL(BC.YN_ACCOUNT, 'T') = 'T'

	--AND		(len(@본부코드)=0 OR RG.점포코드 = @본부코드)

	--AND		(len(@지사코드)=0 OR DV.점포코드 = @지사코드)

	--AND		(len(@지점코드)=0 OR BR.점포코드 = @지점코드)

	GROUP BY ED.ACCYYMM, ED.CD_BRANCH, ED.NO_EMP
	;

END

