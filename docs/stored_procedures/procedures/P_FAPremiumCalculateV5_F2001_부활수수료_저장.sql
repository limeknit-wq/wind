

CREATE PROC [dbo].[P_FAPremiumCalculateV5_F2001_부활수수료_저장]
/*========================================================*/
-- 작성일	:	2016.07.28
-- 작성자	:	BSPARK
-- 설명		:	FP수수료 정산 V5 - 부활수수료
-- 변경이력	:
--				2016.09.20 당월 이전 건 반영	
-- EXEC USP_FAPremiumCalculateV5_Save01_F2001 '201601','','','','', 'ADMIN'
-- EXEC P_FAPremiumCalculateV5_F2001_부활수수료_저장 '201601','','','','', 'ADMIN'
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
--		FAV5_PREMIUM_REPAYDATA_LONGSHORT	부활자료
--		FAV5_PREMIUM_EACHDATA_RESULT		증별 정산결과
--		FAV5_PREMIUM_ACCITEM_RESULT			인별 정산결과
--		FAV5_CONTRACT_PAYTYPE
--		FAV5_PAYRATE_TABLE_F01			모집,유지,성과 지급율
--		FAV5_ACCOUNT_ITEM_DEFINE		수수료종류
--		FAV5_BRANCH_ETC_CONFIG			일시납/일반화재 지급율

-- 1. 부활수수료
--		1) 과거 환수한 수수료의 부활율을 적용해 부활 한다.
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
	SET		@수수료항목코드 = 'F2001';
	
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
	--소속정보
	/*-------------------------------------------------------------------------*/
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
-- 2. 부활수수료 증별 등록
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
	SELECT	ACCYYMM			=	RD.ACCYYMM
	,		CD_BRANCH		=	RD.CD_BRANCH
	,		NO_EMP			=	RD.NO_EMP
	,		ISRCORPCD		=	RD.ISRCORPCD
	,		CONTACTNO		=	RD.CONTACTNO
	,		PAIDTIMES		=	RD.PAIDTIMES
	,		LONGSHORT_GB	=	RD.LONGSHORT_GB
	,		CONTRACT_GB		=	''
	
	,		ACCITEMCODE		=	@수수료항목코드
	
	,		NM_KORNAME		=	RD.NM_KORNAME
	,		DT_CONTRACT		=	RD.DT_CONTRACT
	,		NEXT_TIMES		=	0
	,		CONTRACT_ST		=	''
	,		PAY_METHOD		=	RD.PAY_METHOD
	,		INSUR_AND_CAR	=	ISNULL(RD.INSUR_NAME,'')
	,		BOJONG_CODE		=	RD.BOJONG_CODE

	,		MON_PREMIUM		=	ISNULL(RD.MON_PREMIUM, 0)
	,		ADT_PREMIUM		=	ISNULL(RD.REPAY_CVTP, 0)
	,		ISR_CHARGE		=	ISNULL(RD.ISR_REPAY, 0)
	,		DT_REORG		=	ISNULL(FT.KAPPLY_YYMM, '201401')

	,		K_RATE			=	ISNULL(FT.K_RATE, 0)
	--,		K_PREMIUM		=	ISNULL(RD.LAST_RETURN, 0)
	,		K_PREMIUM		=	CASE WHEN CG.CONTACTNO IS NULL
								THEN ISNULL(PC.RETURN_CHARGE, 0)
								ELSE ISNULL(PD.RETURN_CHARGE, 0)
								END
	
	,		PAY_RATE		=	ISNULL(FT.REPAY_RATE, 0)
	,		DELAY_RATE		=	1		--부활건은 연체율 적용 안함 ISNULL(KR.DELAY_RATE, 0)
	--,		PAY_CHARGE		=	FLOOR(ISNULL(RD.LAST_RETURN, 0) * ISNULL(KR.DELAY_RATE, 0))
	--2014.07.16
	,		PAY_CHARGE		=	CASE WHEN CG.CONTACTNO IS NULL
								THEN FLOOR(ISNULL(PC.RETURN_CHARGE, 0))		--부활건은 연체율 적용 안함* ISNULL(KR.DELAY_RATE, 0))
								ELSE FLOOR(ISNULL(PD.RETURN_CHARGE, 0))		--
								END
								
	,		CD_PAYTYPE		=	ISNULL(FT.CD_PAYTYPE, '')
	,		YN_TARGET		=	RD.YN_TARGET
	,		@등록사원코드
	,		getdate()
	,		@등록사원코드
	,		getdate()

	FROM	FAV5_PREMIUM_REPAYDATA_LONGSHORT			RD	WITH(NOLOCK)	
			LEFT OUTER JOIN FAV5_CONTRACT_PAYTYPE		PT	WITH(NOLOCK)	ON	RD.ISRCORPCD = PT.ISRCORPCD AND RD.CONTACTNO = PT.CONTACTNO
			LEFT OUTER JOIN FAV5_PAYRATE_TABLE_F01		FT	WITH(NOLOCK)	ON	FT.CD_DEPT = @FA_DEPTCD AND PT.CD_PAYTYPE = FT.CD_PAYTYPE		-- 2016.12.28
			LEFT OUTER JOIN (
							SELECT	ACCYYMM
							,		NO_EMP
							,		ISRCORPCD
							,		CONTACTNO
							FROM	FAV5_PREMIUM_RETURNDATA_LONGSHORT
							WHERE	ACCYYMM = @업적년월
							AND		CONTRACT_GB = 'C15'		--무효해지
							GROUP BY ACCYYMM, NO_EMP, ISRCORPCD, CONTACTNO
							)							CG	ON	RD.ACCYYMM = CG.ACCYYMM AND RD.ISRCORPCD = CG.ISRCORPCD AND RD.CONTACTNO = CG.CONTACTNO
			--과거 환수액(당월포함)
			LEFT OUTER JOIN	(
							SELECT	@업적년월			AS ACCYYMM
							,		A.CD_BRANCH
							,		A.NO_EMP
							,		A.ISRCORPCD
							,		A.CONTACTNO
							,		SUM(A.PAY_CHARGE)	AS RETURN_CHARGE
							FROM	FAV5_PREMIUM_EACHDATA_RESULT A	WITH(NOLOCK)
									INNER JOIN (
												SELECT	ISRCORPCD
												,		CONTACTNO
												,		MAX(ACCYYMM)	AS ACCYYMM
												FROM	FAV5_PREMIUM_EACHDATA_RESULT	WITH(NOLOCK)
												WHERE	ACCYYMM <= @업적년월
												AND		ACCITEMCODE = 'F3001'
												AND		YN_TARGET = 'T'
												--GROUP BY ACCYYMM, ISRCORPCD, CONTACTNO
												--2014.10.23 환수중 마지막 환수건만
												GROUP BY ISRCORPCD, CONTACTNO
												) B	ON	A.ACCYYMM = B.ACCYYMM AND A.ISRCORPCD = B.ISRCORPCD AND A.CONTACTNO = B.CONTACTNO

							WHERE	A.ACCYYMM <= @업적년월
							AND		A.ACCITEMCODE = 'F3001'
							AND		A.YN_TARGET = 'T'
							GROUP BY A.CD_BRANCH, A.NO_EMP, A.ISRCORPCD, A.CONTACTNO
							)	PC	ON	RD.ACCYYMM = PC.ACCYYMM
									--2015.02.25
									--소속이 변경된 경우가 있음
									--AND	RD.CD_BRANCH = PC.CD_BRANCH
									AND	RD.NO_EMP = PC.NO_EMP
									AND RD.ISRCORPCD = PC.ISRCORPCD
									AND RD.CONTACTNO = PC.CONTACTNO
			--과거 환수액(당월미포함)
			LEFT OUTER JOIN	(
							SELECT	@업적년월			AS ACCYYMM
							,		A.CD_BRANCH
							,		A.NO_EMP
							,		A.ISRCORPCD
							,		A.CONTACTNO
							,		SUM(A.PAY_CHARGE)	AS RETURN_CHARGE
							FROM	FAV5_PREMIUM_EACHDATA_RESULT A	WITH(NOLOCK)
									INNER JOIN (
												SELECT	ISRCORPCD
												,		CONTACTNO
												,		MAX(ACCYYMM)	AS ACCYYMM
												FROM	FAV5_PREMIUM_EACHDATA_RESULT	WITH(NOLOCK)
												--2016.09.20 당월 이전
												WHERE	ACCYYMM < @업적년월
												AND		ACCITEMCODE = 'F3001'
												AND		YN_TARGET = 'T'
												GROUP BY ISRCORPCD, CONTACTNO
												) B	ON	A.ACCYYMM = B.ACCYYMM AND A.ISRCORPCD = B.ISRCORPCD AND A.CONTACTNO = B.CONTACTNO

							WHERE	A.ACCYYMM <= @업적년월
							AND		A.ACCITEMCODE = 'F3001'
							AND		A.YN_TARGET = 'T'
							GROUP BY A.CD_BRANCH, A.NO_EMP, A.ISRCORPCD, A.CONTACTNO
							)	PD	ON	RD.ACCYYMM = PD.ACCYYMM
									--2015.02.25
									--소속이 변경된 경우가 있음
									--AND	RD.CD_BRANCH = PC.CD_BRANCH
									AND	RD.NO_EMP = PD.NO_EMP
									AND RD.ISRCORPCD = PD.ISRCORPCD
									AND RD.CONTACTNO = PD.CONTACTNO
			
			--※선택한 조직으로 조회
	        INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) BB ON RD.CD_BRANCH = BB.점포코드
			--수수료정산 항목
			LEFT OUTER JOIN FAV5_ACCOUNT_ITEM_DEFINE	AD	WITH(NOLOCK)	ON	RD.CD_BRANCH = AD.CD_DEPT AND AD.ACCITEMCODE = @수수료항목코드 AND AD.APPLY_YN = 'T'
			--일시납/일반화재 지급율
			--LEFT OUTER JOIN FAV5_BRANCH_ETC_CONFIG		EC	WITH(NOLOCK)	ON	RD.CD_BRANCH = EC.CD_DEPT
			--2015.02.10 정산대상 점포
			LEFT OUTER JOIN FAV5_ACCOUNT_BRANCH_CONFIG	BC	WITH(NOLOCK)	ON	RD.CD_BRANCH = BC.CD_DEPT

	WHERE	RD.ACCYYMM = @업적년월

	--AND		(len(@지점코드)=0 OR BR.점포코드 = @지점코드)

	AND		(len(@사원코드)=0 OR RD.NO_EMP = @사원코드)

	AND		RD.YN_TARGET = 'T'

	AND		AD.ACCITEMCODE IS NOT NULL

	--2015.02.10
	AND		ISNULL(BC.YN_ACCOUNT, 'T') = 'T'

	--AND		(len(@본부코드)=0 OR RG.점포코드 = @본부코드)

	--AND		(len(@지사코드)=0 OR DV.점포코드 = @지사코드)
	;
	
/**********************************************************************************************************************/
-- 3. 부활수수료 인별 등록
/**********************************************************************************************************************/

	--기 등록된 정산결과 지급 부활수수료 삭제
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
	--2016.11.23 환수금액이 0이 아닌 경우만
	HAVING SUM(ED.PAY_CHARGE) <> 0
	;

END

