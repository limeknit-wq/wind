

CREATE PROC [dbo].[P_FAPremiumCalculateV5_F3001_환수수수료_저장]
/*========================================================*/
-- 작성일	:	2016.07.28
-- 작성자	:	BSPARK
-- 설명		:	FP수수료 정산 V5 - 환수수수료
-- 변경이력	:	
--				2016.09.20 변경건 반영
-- EXEC USP_FAPremiumCalculateV5_Save01_F3001 '201601','','','','', 'ADMIN'
-- EXEC P_FAPremiumCalculateV5_F3001_환수수수료_저장 '201601','','','','', 'ADMIN'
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
--		FAV5_PREMIUM_RETURNDATA_LONGSHORT	환수자료
--		FAV5_PREMIUM_EACHDATA_RESULT		증별 정산결과
--		FAV5_PREMIUM_ACCITEM_RESULT			인별 정산결과
--		FAV5_RETURNRATE_TABLE_F30			환수율
--		FAV5_PAYRATE_TABLE_F01				모집,유지,성과 지급율
--		FAV5_ACCOUNT_ITEM_DEFINE			수수료종류
--		FAV5_BRANCH_ETC_CONFIG				일시납/일반화재 지급율

-- 1. 환수수수료
--		1) 과거 지급한 수수료의 환수율을 적용해 환수 한다.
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


/**********************************************************************************************************************/
-- 1. 
/**********************************************************************************************************************/
	SET		@수수료항목코드 = 'F3001';
	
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

	--지사별 환수율 규정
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
-- 2. 환수수수료 증별 등록
/**********************************************************************************************************************/
	--기 등록된 증별 정산결과 삭제
	DELETE	RD
	FROM	FAV5_PREMIUM_EACHDATA_RESULT	RD	WITH(NOLOCK)
			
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
	,		CONTRACT_GB		=	''
	
	,		ACCITEMCODE		=	@수수료항목코드
	
	,		NM_KORNAME		=	A.NM_KORNAME
	,		DT_CONTRACT		=	A.DT_CONTRACT
	,		NEXT_TIMES		=	0
	,		CONTRACT_ST		=	''
	,		PAY_METHOD		=	A.PAY_METHOD
	,		INSUR_AND_CAR	=	ISNULL(A.INSUR_NAME,'')
	,		BOJONG_CODE		=	A.BOJONG_CODE

	,		MON_PREMIUM		=	ISNULL(A.MON_PREMIUM, 0)
	,		ADT_PREMIUM		=	ISNULL(A.ADT_PREMIUM, 0)
	,		ISR_CHARGE		=	ISNULL(A.ISR_CHARGE, 0)
	,		DT_REORG		=	ISNULL(A.DT_REORG, '')

	,		K_RATE			=	0
	,		K_PREMIUM		=	ISNULL(A.K_PREMIUM, 0)
	
	,		PAY_RATE		=	ISNULL(A.PAY_RATE, 0)
	,		DELAY_RATE		=	0
	,		PAY_CHARGE		=	FLOOR(ISNULL(A.K_PREMIUM, 0) * ISNULL(A.PAY_RATE, 1))
								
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
			,		PAIDTIMES		=	RD.PAIDTIMES + 1
			,		LONGSHORT_GB	=	RD.LONGSHORT_GB

			,		NM_KORNAME		=	RD.NM_KORNAME
			,		DT_CONTRACT		=	RD.DT_CONTRACT
			
			,		PAY_METHOD		=	ISNULL(RD.PAY_METHOD, '월납')
			,		INSUR_NAME		=	RD.INSUR_NAME
			,		BOJONG_CODE		=	ISNULL(RD.BOJONG_CODE, '없음')

			,		MON_PREMIUM		=	ISNULL(RD.MON_PREMIUM, 0)
			,		ADT_PREMIUM		=	ISNULL(RD.RETURN_CVTP, 0)
			,		ISR_CHARGE		=	ISNULL(RD.ISR_RETURN, 0)
			,		DT_REORG		=	ISNULL(FT.KAPPLY_YYMM, '201401')
			
			--,		K_PREMIUM		=	ISNULL(RD.BEFORPAY_TOTAL, 0)
			----2015.07.23(이전 지급액)
			--,		K_PREMIUM		=	CASE
			--							WHEN	RD.CONTRACT_GB = 'C10'	--감액
			--							THEN	0
			--							ELSE	CASE WHEN RD.BOJONG_CODE = '일반'
			--									THEN	ISNULL(EC.GNR_RETURN_RATE, 0) * DBO.UFN_GET_VALUE_F01_PREMIUM_SUM_V5(@ACCYYMM,RD.ISRCORPCD, RD.CONTACTNO)
			--									ELSE
			--											CASE WHEN RD.BOJONG_CODE = '일시' OR RD.PAY_METHOD = '일시납'
			--											THEN ISNULL(EC.ONE_RETURN_RATE, 0) * DBO.UFN_GET_VALUE_F01_PREMIUM_SUM_V5(@ACCYYMM,RD.ISRCORPCD, RD.CONTACTNO)
			--											ELSE DBO.UFN_GET_VALUE_F01_PREMIUM_SUM_V5(@ACCYYMM,RD.ISRCORPCD, RD.CONTACTNO)
			--											END
			--									END
			--							END
			--2016.09.20
			--민원해지환수인 경우 추가
			--이전 지급액 = 모집 + 유지 + 부활 - 환수
			,		K_PREMIUM		=	CASE WHEN DBO.UFN_GET_VALUE_F01_PREMIUM_SUM_V5(@업적년월,RD.ISRCORPCD, RD.CONTACTNO) < 0
										THEN	0
										ELSE	CASE
												WHEN	RD.CONTRACT_GB = 'C10'	--감액
												THEN	0
												ELSE	CASE WHEN RD.CONTRACT_GB = 'C15'	--무효해지
																THEN	DBO.UFN_GET_VALUE_F01_PREMIUM_SUM_V5(@업적년월,RD.ISRCORPCD, RD.CONTACTNO)
																ELSE	CASE WHEN RD.BOJONG_CODE = '일반'
																		THEN	ISNULL(EC.GNR_RETURN_RATE, 0) * DBO.UFN_GET_VALUE_F01_PREMIUM_SUM_V5(@업적년월,RD.ISRCORPCD, RD.CONTACTNO)
																		ELSE
																				CASE WHEN RD.BOJONG_CODE = '일시' OR RD.PAY_METHOD = '일시납'
																				THEN	ISNULL(EC.ONE_RETURN_RATE, 0) * DBO.UFN_GET_VALUE_F01_PREMIUM_SUM_V5(@업적년월,RD.ISRCORPCD, RD.CONTACTNO)
																				ELSE	DBO.UFN_GET_VALUE_F01_PREMIUM_SUM_V5(@업적년월,RD.ISRCORPCD, RD.CONTACTNO)
																				END
																		END
																END
												END
										END
			--2016.09.20
			--민원해지환수인 경우 지급율 100%
			,		PAY_RATE		=	CASE WHEN RD.CONTRACT_GB = 'C15'	--무효해지
										THEN	1
										ELSE	ISNULL(
												CASE ISNULL(CONVERT(SMALLINT, RD.PAIDTIMES), 0) + 1
												WHEN 1	THEN RT.RATE01 WHEN 2  THEN RT.RATE02 WHEN 3  THEN RT.RATE03 WHEN 4  THEN RT.RATE04 WHEN 5  THEN RT.RATE05
												WHEN 6	THEN RT.RATE06 WHEN 7  THEN RT.RATE07 WHEN 8  THEN RT.RATE08 WHEN 9  THEN RT.RATE09 WHEN 10 THEN RT.RATE10
												WHEN 11 THEN RT.RATE11 WHEN 12 THEN RT.RATE12 WHEN 13 THEN RT.RATE13 WHEN 14 THEN RT.RATE14 WHEN 15 THEN RT.RATE15
												WHEN 16 THEN RT.RATE16 WHEN 17 THEN RT.RATE17 WHEN 18 THEN RT.RATE18 WHEN 19 THEN RT.RATE19 WHEN 20 THEN RT.RATE20
												WHEN 21 THEN RT.RATE21 WHEN 22 THEN RT.RATE22 WHEN 23 THEN RT.RATE23 WHEN 24 THEN RT.RATE24 WHEN 25 THEN RT.RATE25
												WHEN 26 THEN RT.RATE26 WHEN 27 THEN RT.RATE27 WHEN 28 THEN RT.RATE28 WHEN 29 THEN RT.RATE29 WHEN 30 THEN RT.RATE30
												WHEN 31 THEN RT.RATE31 WHEN 32 THEN RT.RATE32 WHEN 33 THEN RT.RATE33 WHEN 34 THEN RT.RATE34 WHEN 35 THEN RT.RATE35
												WHEN 36 THEN RT.RATE36
												ELSE 1
												END, 1)
										END
			,		DELAY_RATE		=	0

			,		CD_PAYTYPE		=	RD.CD_PAYTYPE
			,		YN_TARGET		=	RD.YN_TARGET

			FROM	FAV5_PREMIUM_RETURNDATA_LONGSHORT				RD	WITH(NOLOCK)	
					LEFT OUTER JOIN FAV5_PAYRATE_TABLE_F01			FT	WITH(NOLOCK)	ON	FT.CD_DEPT = @FA_DEPTCD AND RD.CD_PAYTYPE = FT.CD_PAYTYPE		--  
					LEFT OUTER JOIN FAV5_RETURNRATE_TABLE_F30		RT	WITH(NOLOCK)	ON	RT.CD_DEPT = '0000000001' AND RD.CD_PAYTYPE = RT.CD_PAYTYPE
					
					--※선택한 조직으로 조회
					INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) BB ON RD.CD_BRANCH = BB.점포코드
					--수수료정산 항목
					LEFT OUTER JOIN FAV5_ACCOUNT_ITEM_DEFINE		AD	WITH(NOLOCK)	ON	RD.CD_BRANCH = AD.CD_DEPT AND AD.ACCITEMCODE = @수수료항목코드 AND AD.APPLY_YN = 'T'
					--일시납/일반화재 지급율
					LEFT OUTER JOIN FAV5_BRANCH_ETC_CONFIG			EC	WITH(NOLOCK)	ON	RD.CD_BRANCH = EC.CD_DEPT
					--2015.02.10 정산대상 점포
					LEFT OUTER JOIN FAV5_ACCOUNT_BRANCH_CONFIG		BC	WITH(NOLOCK)	ON	RD.CD_BRANCH = BC.CD_DEPT

			WHERE	RD.ACCYYMM = @업적년월
			AND		RD.LONGSHORT_GB = 'S01'

			--AND		(len(@지점코드)=0 OR BR.점포코드 = @지점코드)

			AND		(len(@사원코드)=0 OR RD.NO_EMP = @사원코드)

			--2014.12.26
			AND		RD.BOJONG_CODE <> '일시'
			--AND		RD.CONTRACT_GB = 'C08'
			--2016.09.20
			AND		RD.CONTRACT_GB IN ('C08','C15')
			AND		RD.YN_TARGET = 'T'

			AND		AD.ACCITEMCODE IS NOT NULL
			--2015.02.10
			AND		ISNULL(BC.YN_ACCOUNT, 'T') = 'T'

			--AND		(len(@본부코드)=0 OR RG.점포코드 = @본부코드)

			--AND		(len(@지사코드)=0 OR DV.점포코드 = @지사코드)
			) A

/**********************************************************************************************************************/
-- 3. 환수수수료 인별 등록
/**********************************************************************************************************************/

	--기 등록된 정산결과 환수수수료 삭제
	DELETE	RD
	FROM	FAV5_PREMIUM_ACCITEM_RESULT		RD	WITH(NOLOCK)
			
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
	,		-SUM(ED.PAY_CHARGE)
	,		0
	,		-SUM(ED.PAY_CHARGE)
	
	,		'T'
	,		'T'
	,		''
	,		'T'

	,		@등록사원코드
	,		GETDATE()
	,		@등록사원코드
	,		GETDATE()

	FROM	FAV5_PREMIUM_EACHDATA_RESULT		ED	WITH(NOLOCK)
			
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

	GROUP BY ED.ACCYYMM, ED.NO_EMP, ED.CD_BRANCH
	;

END

