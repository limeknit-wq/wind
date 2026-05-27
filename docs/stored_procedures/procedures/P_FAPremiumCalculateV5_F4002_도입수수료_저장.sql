

CREATE PROC [dbo].[P_FAPremiumCalculateV5_F4002_도입수수료_저장]
/*========================================================*/
-- 작성일	:	2014.12.29
-- 작성자	:	OH.J.S
-- 설명		:	FP수수료 정산 V5 - 도입수수료 계산
-- 변경이력	:	
-- EXEC USP_FAPremiumCalculateV5_Save01_F4002 '201601','','','','', 'ADMIN'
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
--		FAV5_INTRODUCT_PREMIUM			도입대상
--		FAV5_INTRO_NEWCOMER_PAY_TABLE	지급율
--
--		FAV5_PREMIUM_PAYDATA_LONGSHORT	지급자료
--		FAV5_PREMIUM_ACCITEM_RESULT		인별/증별 정산결과
--		FAV5_PAYRATE_TABLE_F01			모집,유지,성과
--
-- 1. 도입수수료 대상 조회
-- 2. 도입대상의 신계약 K성적합의 회차별 지급율 적용 산출
-- 
/**********************************************************************************************************************/

--기본정보 변수
DECLARE	@FA_DEPTCD				AS	NVARCHAR(10)
,		@PAY_YYMM				AS	NVARCHAR(6)			--조회할 지급년월

,		@수수료항목코드			AS	NVARCHAR(10)		--수수료항목코드
,		@수수료항목명			AS	NVARCHAR(30)		--수수료항목명
;

BEGIN
--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;


/**********************************************************************************************************************/
-- 1. 기본정보 읽기
/**********************************************************************************************************************/
	--SET @FA_DEPTCD = '0000000001';
	SET	@수수료항목코드 = 'F4002';
	--지급년월
	SET @PAY_YYMM = CONVERT(NVARCHAR(6), DATEADD(mm, 1, CAST(@업적년월 + '01' AS DATETIME)), 112);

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
	--지사별 모집유지 지급 규정
	/*-------------------------------------------------------------------------*/
	--소속지점규정
	--SET @FA_DEPTCD = '0000000001';
	--소속지점규정
	IF EXISTS	(
				SELECT	1
				FROM	FAV5_PAYRATE_TABLE_F01(nolock)
				WHERE	CD_DEPT = @지점
				)
		SET @FA_DEPTCD = @지점;
	ELSE
		SET @FA_DEPTCD = '0000000001';		--FAV5_PAYRATE_TABLE_F01
	/*-------------------------------------------------------------------------*/

/**********************************************************************************************************************/
-- 2. 사용자정의 수수료 정산 처리
/**********************************************************************************************************************/

	--기 등록된 정산결과 지급 사용자정의 수수료 삭제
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

	--도입수수료 대상
	--K성적 금액합 : 모집수수료를 정산하지 않는 지사가 존재해 건별에서 산출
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
	,		DP.DP_CD_DEPT
	,		DP.DP_NO_EMP
	,		@수수료항목코드
	,		@수수료항목명
	,		MAX(HU.사원명)
				
	,		0
	,		0
	,		0
	,		0
	,		ISNULL(SUM(
						CASE WHEN FT.YN_OVERPREMIUM = 'T'
						THEN FLOOR(ISNULL(FT.K_RATE, 0) * ISNULL(RD.ADT_PREMIUM, 0) *	CASE DP.PAY_MONTH
																						WHEN '1' THEN NP.RATE01
																						WHEN '2' THEN NP.RATE02
																						WHEN '3' THEN NP.RATE03
																						WHEN '4' THEN NP.RATE04
																						WHEN '5' THEN NP.RATE05
																						WHEN '6' THEN NP.RATE06
																						ELSE 0
																						END)
						ELSE
								CASE WHEN FLOOR(ISNULL(FT.K_RATE, 0) * ISNULL(RD.ADT_PREMIUM, 0)) > ISNULL(RD.MON_PREMIUM, 0)
								THEN ISNULL(RD.MON_PREMIUM, 0) *	CASE DP.PAY_MONTH
																	WHEN '1' THEN NP.RATE01
																	WHEN '2' THEN NP.RATE02
																	WHEN '3' THEN NP.RATE03
																	WHEN '4' THEN NP.RATE04
																	WHEN '5' THEN NP.RATE05
																	WHEN '6' THEN NP.RATE06
																	ELSE 0
																	END
								ELSE FLOOR(ISNULL(FT.K_RATE, 0) * ISNULL(RD.ADT_PREMIUM, 0) *	CASE DP.PAY_MONTH
																								WHEN '1' THEN NP.RATE01
																								WHEN '2' THEN NP.RATE02
																								WHEN '3' THEN NP.RATE03
																								WHEN '4' THEN NP.RATE04
																								WHEN '5' THEN NP.RATE05
																								WHEN '6' THEN NP.RATE06
																								ELSE 0
																								END)
								END
						END
						), 0)
	,		0
	,		ISNULL(SUM(
						CASE WHEN FT.YN_OVERPREMIUM = 'T'
						THEN FLOOR(ISNULL(FT.K_RATE, 0) * ISNULL(RD.ADT_PREMIUM, 0) *	CASE DP.PAY_MONTH
																						WHEN '1' THEN NP.RATE01
																						WHEN '2' THEN NP.RATE02
																						WHEN '3' THEN NP.RATE03
																						WHEN '4' THEN NP.RATE04
																						WHEN '5' THEN NP.RATE05
																						WHEN '6' THEN NP.RATE06
																						ELSE 0
																						END)
						ELSE
								CASE WHEN FLOOR(ISNULL(FT.K_RATE, 0) * ISNULL(RD.ADT_PREMIUM, 0)) > ISNULL(RD.MON_PREMIUM, 0)
								THEN ISNULL(RD.MON_PREMIUM, 0) *	CASE DP.PAY_MONTH
																	WHEN '1' THEN NP.RATE01
																	WHEN '2' THEN NP.RATE02
																	WHEN '3' THEN NP.RATE03
																	WHEN '4' THEN NP.RATE04
																	WHEN '5' THEN NP.RATE05
																	WHEN '6' THEN NP.RATE06
																	ELSE 0
																	END
								ELSE FLOOR(ISNULL(FT.K_RATE, 0) * ISNULL(RD.ADT_PREMIUM, 0) *	CASE DP.PAY_MONTH
																								WHEN '1' THEN NP.RATE01
																								WHEN '2' THEN NP.RATE02
																								WHEN '3' THEN NP.RATE03
																								WHEN '4' THEN NP.RATE04
																								WHEN '5' THEN NP.RATE05
																								WHEN '6' THEN NP.RATE06
																								ELSE 0
																								END)
								END
						END
						), 0)
				
	,		'T'
	,		'F'
	,		''
	,		'T'

	,		@등록사원코드
	,		GETDATE()
	,		@등록사원코드
	,		GETDATE()

	FROM	FAV5_PREMIUM_PAYDATA_LONGSHORT						RD	WITH(NOLOCK)
			INNER JOIN		FAV5_INTRODUCT_PREMIUM				DP	WITH(NOLOCK)	ON	DP.PAY_YYMM = @PAY_YYMM AND RD.CD_BRANCH = DP.NC_CD_DEPT AND RD.NO_EMP = DP.NC_NO_EMP
			LEFT OUTER JOIN FAV5_INTRO_NEWCOMER_PAY_TABLE		NP	WITH(NOLOCK)	ON	DP.DP_CD_DEPT = NP.CD_DEPT AND DP.CD_PAYTYPE = NP.CD_PAYTYPE
			
			--※선택한 조직으로 조회
	        INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) BB ON RD.CD_BRANCH = BB.점포코드
				
			LEFT OUTER JOIN FAV5_PAYRATE_TABLE_F01				FT	WITH(NOLOCK)	ON	FT.CD_DEPT = @FA_DEPTCD AND RD.CD_PAYTYPE = FT.CD_PAYTYPE		-- 2016.12.28
			LEFT OUTER JOIN 사원마스터							HU	WITH(NOLOCK)	ON	DP.DP_NO_EMP = HU.사원코드
			--2015.02.10 정산대상 점포
			LEFT OUTER JOIN FAV5_ACCOUNT_BRANCH_CONFIG	BC	WITH(NOLOCK)	ON	RD.CD_BRANCH = BC.CD_DEPT

	WHERE	RD.ACCYYMM = @업적년월

	--AND		(len(@지점코드)=0 OR BR.점포코드 = @지점코드)
	--피도입자
	--AND		CASE WHEN @NO_EMP = '' OR @NO_EMP = '%' THEN '1' ELSE DP.NC_NO_EMP END	
	--	=	CASE WHEN @NO_EMP = '' OR @NO_EMP = '%' THEN '1' ELSE @NO_EMP END
	--2015.04.23
	--도입자
	AND		(len(@사원코드)=0 OR DP.DP_NO_EMP = @사원코드)

	AND		RD.PAIDTIMES = 1
	AND		RD.LONGSHORT_GB = 'S01'		--장기보험
	AND		RD.YN_TARGET = 'T'

	AND		DP.PAY_YYMM = @PAY_YYMM
	--2015.02.10
	AND		ISNULL(BC.YN_ACCOUNT, 'T') = 'T'

	--AND		(len(@본부코드)=0 OR RG.점포코드 = @본부코드)

	--AND		(len(@지사코드)=0 OR DV.점포코드 = @지사코드)

	GROUP BY RD.ACCYYMM, DP.DP_CD_DEPT, DP.DP_NO_EMP
	;

END

