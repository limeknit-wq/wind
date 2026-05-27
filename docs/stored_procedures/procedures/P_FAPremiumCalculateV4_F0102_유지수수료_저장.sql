

CREATE PROC [dbo].[P_FAPremiumCalculateV4_F0102_유지수수료_저장]
/*========================================================*/
-- 작성일	:	2016.10.25
-- 작성자	:	BSPARK
-- 설명		:	FP수수료 정산 - 유지수수료 (지사)
-- 변경이력	:	
-- EXEC USP_FAPremiumCalculateV4_Save01_F0102 '201204', '201422', @작업자
/*========================================================*/
 @업적년월		AS	NVARCHAR(6)
,@사원코드		AS	NVARCHAR(10)

,@작업자		AS	NVARCHAR(10)
AS
/**********************************************************************************************************************/
-- 계산식 설명
/**********************************************************************************************************************/
-- 0. 관련 테이블
--		FAV4_PREMIUM_PAYDATA_LONGSHORT	지급자료
--		FAV4_PREMIUM_EACHDATA_RESULT	증별 정산결과
--		FAV4_PREMIUM_ACCITEM_RESULT		인별 정산결과

--		FAV4_CONFIG_PER_ISRBOJONG		K율, 지급타입, 환산P구분
--		FAV4_REPAY_DELAY_RATE			부활/연체/화재/일시납

-- 1. 유지수수료
--		1) 유지수수료는 신계약건에 대해 건별로 계산한다.
/**********************************************************************************************************************/

--기본정보 변수
DECLARE	@본부				AS	NVARCHAR(10)
,		@지사				AS	NVARCHAR(10)
,		@지점				AS	NVARCHAR(10)

,		@FA_DEPTCD			AS	NVARCHAR(10)
,		@KRATE_DEPTCD		AS	NVARCHAR(10)

,		@ACCITEMCODE		AS	NVARCHAR(10)		--수수료항목코드
,		@ACCITEMNAME		AS	NVARCHAR(30)		--수수료항목명
,		@CONTRACT_LIST		AS	NVARCHAR(MAX)
,		@CUR_CONTACTNO		AS	NVARCHAR(20)

,		@GNR_RATE			AS	NUMERIC(10, 4)

--,		@KAPPLY_YYMM		AS	NVARCHAR(6)
,		@SAPPLY_YYMM		AS	NVARCHAR(6) = ''
;

BEGIN
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;

/**********************************************************************************************************************/
-- 1. 
/**********************************************************************************************************************/
	SET		@ACCITEMCODE = 'F0102';
	SELECT	@ACCITEMNAME = NM_CODE
	FROM	SY_HRCODE(nolock)
	WHERE	CL_CODE = 'IS71'
	AND		CD_CODE = @ACCITEMCODE
	;

	--소속정보
	/*-------------------------------------------------------------------------*/

	SELECT	@본부		= HU.본부
	,		@지사		= HU.지사
	,		@지점		= HU.지점
	FROM	사원마스터_시점별V						HU	WITH(NOLOCK)
	WHERE	사원코드 = @사원코드
	AND		@업적년월 BETWEEN LEFT(시작년월,6) AND LEFT(종료년월,6)
	;

	--지사별 화재/일반 지급율/K율적용년월/성과적용년월
	/*-------------------------------------------------------------------------*/
	--소속지점규정
	IF EXISTS	(
				SELECT	1
				FROM	FAV5_BRANCH_ETC_CONFIG
				WHERE	CD_DEPT = @지점
				)
		SELECT	@GNR_RATE		= GNR_RATE
		FROM	FAV5_BRANCH_ETC_CONFIG(nolock)
		WHERE	CD_DEPT = @지점
		;
	ELSE
		--지속지사규정
		IF EXISTS	(
					SELECT	1
					FROM	FAV5_BRANCH_ETC_CONFIG(nolock)
					WHERE	CD_DEPT = @지사
					)
			SELECT	@GNR_RATE		= GNR_RATE
			FROM	FAV5_BRANCH_ETC_CONFIG(nolock)
			WHERE	CD_DEPT = @지사
			;
		ELSE
			IF EXISTS	(
						SELECT	1
						FROM	FAV5_BRANCH_ETC_CONFIG
						WHERE	CD_DEPT = @본부
						)
				SELECT	@GNR_RATE		= GNR_RATE
				FROM	FAV5_BRANCH_ETC_CONFIG(nolock)
				WHERE	CD_DEPT = @본부
				;
			ELSE
				SELECT	@GNR_RATE		= GNR_RATE
				FROM	FAV5_BRANCH_ETC_CONFIG(nolock)						--FAV4_REPAY_DELAY_RATE
				WHERE	CD_DEPT = '0000000001'
				;
	SET @GNR_RATE = ISNULL(@GNR_RATE, 1);
	/*-------------------------------------------------------------------------*/

	--지사별 K율 규정
	/*-------------------------------------------------------------------------*/
	--소속지점규정
	IF EXISTS	(
				SELECT	1
				FROM	FAV4_CONFIG_PER_ISRBOJONG(nolock)
				WHERE	CD_DEPT = @지점
				)
		SET @KRATE_DEPTCD = @지점;
	ELSE
		--지속지사규정
		IF EXISTS	(
					SELECT	1
					FROM	FAV4_CONFIG_PER_ISRBOJONG(nolock)
					WHERE	CD_DEPT = @지사
					)
			SET @KRATE_DEPTCD = @지사;
		ELSE
			IF EXISTS	(
						SELECT	1
						FROM	FAV4_CONFIG_PER_ISRBOJONG(nolock)
						WHERE	CD_DEPT = @본부
						)
				SET @KRATE_DEPTCD = @본부;
			ELSE
				SET @KRATE_DEPTCD = '0000000001';		--FAV5_PAYRATE_TABLE_F01
	/*-------------------------------------------------------------------------*/

	--지사별 모집유지 지급 규정
	/*-------------------------------------------------------------------------*/
	--소속지점규정
	IF EXISTS	(
				SELECT	1
				FROM	FAV4_PAYRATE_TABLE_F01(nolock)
				WHERE	CD_DEPT = @지점
				)
		SET @FA_DEPTCD = @지점;
	ELSE
		--지속지사규정
		IF EXISTS	(
					SELECT	1
					FROM	FAV4_PAYRATE_TABLE_F01(nolock)
					WHERE	CD_DEPT = @지사
					)
			SET @FA_DEPTCD = @지사;
		ELSE
			IF EXISTS	(
						SELECT	1
						FROM	FAV4_PAYRATE_TABLE_F01(nolock)
						WHERE	CD_DEPT = @본부
						)
				SET @FA_DEPTCD = @본부;
			ELSE
				SET @FA_DEPTCD = '0000000001';			--FAV5_PAYRATE_TABLE_F01
	/*-------------------------------------------------------------------------*/
	
/**********************************************************************************************************************/
-- 2. 유지수수료 증별 등록
/**********************************************************************************************************************/
	--기 등록된 증별 정산결과 삭제
	DELETE
	FROM	FAV4_PREMIUM_EACHDATA_RESULT 
	WHERE	ACCYYMM = @업적년월
	AND		NO_EMP = @사원코드
	AND		ACCITEMCODE = @ACCITEMCODE
	;
	

	INSERT INTO FAV4_PREMIUM_EACHDATA_RESULT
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

	,	KAPPLY_YYMM
	,	SAPPLY_YYMM

	,	MON_PREMIUM
	,	ADT_PREMIUM
	,	ISR_CHARGE

	,	K_RATE
	,	A_RATE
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
	
	,		ACCITEMCODE		=	@ACCITEMCODE
	
	,		NM_KORNAME		=	A.NM_KORNAME
	,		DT_CONTRACT		=	A.DT_CONTRACT
	,		NEXT_TIMES		=	A.NEXT_TIMES
	,		CONTRACT_ST		=	A.CONTRACT_ST
	,		PAY_METHOD		=	A.PAY_METHOD
	,		INSUR_AND_CAR	=	ISNULL(A.INSUR_NAME,'')
	,		BOJONG_CODE		=	A.BOJONG_CODE

	,		KAPPLY_YYMM		=	A.KAPPLY_YYMM
	,		SAPPLY_YYMM		=	A.SAPPLY_YYMM

	,		MON_PREMIUM		=	ISNULL(A.MON_PREMIUM, 0)
	,		ADT_PREMIUM		=	ISNULL(A.ADT_PREMIUM, 0)
	,		ISR_CHARGE		=	ISNULL(A.ISR_CHARGE, 0)

	,		K_RATE			=	ISNULL(A.K_RATE, 0)
	,		A_RATE			=	ISNULL(A.A_RATE, 0)
	,		K_PREMIUM		=	ISNULL(A.K_PREMIUM, 0)
	
	,		PAY_RATE		=	CASE WHEN ISNULL(A.PAY_METHOD, '월납') = '일시납'
								THEN ISNULL(A.GNR_RATE, 0)
								ELSE ISNULL(A.PAY_RATE, 0)
								END
	,		DELAY_RATE		=	ISNULL(A.DELAY_RATE, 0)	
	,		PAY_CHARGE		=	CASE WHEN ISNULL(A.PAY_METHOD, '월납') = '일시납'
								THEN FLOOR(ISNULL(A.ISR_CHARGE, 0) * ISNULL(A.GNR_RATE, 0))
								ELSE FLOOR(
											CASE ISNULL(A.CONTRACT_ST, '')
											WHEN 'C1' THEN ISNULL(A.K_PREMIUM, 0) * ISNULL(A.PAY_RATE, 0)
											WHEN 'D1' THEN ISNULL(A.K_PREMIUM, 0) * ISNULL(A.PAY_RATE, 0) * ISNULL(A.DELAY_RATE, 1)
											ELSE ISNULL(A.K_PREMIUM, 0) * ISNULL(A.PAY_RATE, 0)
											END)
								END
								
	,		CD_PAYTYPE		=	A.CD_PAYTYPE
	,		YN_TARGET		=	A.YN_TARGET
	,		@작업자
	,		getdate()
	,		@작업자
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

			,		KAPPLY_YYMM		=	ISNULL(FT.KAPPLY_YYMM, '201301')
			,		SAPPLY_YYMM		=	@SAPPLY_YYMM

			,		MON_PREMIUM		=	ISNULL(RD.MON_PREMIUM, 0)
			,		ADT_PREMIUM		=	ISNULL(RD.ADT_PREMIUM, 0)
			,		ISR_CHARGE		=	ISNULL(RD.ISR_CHARGE, 0)
			
			,		K_RATE			=	ISNULL(KR.K_RATE, 0)
			,		A_RATE			=	ISNULL(FT.A_RATE, 0)
			,		TOTAL_RATE		=	ISNULL(KR.K_RATE, 0) + ISNULL(FT.A_RATE, 0)
			,		K_PREMIUM		=	CASE WHEN KR.YN_OVERPREMIUM = 'T'
										THEN FLOOR((ISNULL(KR.K_RATE, 0) + ISNULL(FT.A_RATE, 0)) * ISNULL(RD.ADT_PREMIUM, 0))
										ELSE
												CASE WHEN FLOOR((ISNULL(KR.K_RATE, 0) + ISNULL(FT.A_RATE, 0)) * ISNULL(RD.ADT_PREMIUM, 0)) > ISNULL(RD.MON_PREMIUM, 0)
												THEN ISNULL(RD.MON_PREMIUM, 0)
												ELSE FLOOR((ISNULL(KR.K_RATE, 0) + ISNULL(FT.A_RATE, 0)) * ISNULL(RD.ADT_PREMIUM, 0))
												END
										END

			,		PAY_RATE		=	CASE ISNULL(CONVERT(SMALLINT, RD.PAIDTIMES), 0)
										WHEN 1	THEN FT.RATE01 WHEN 2  THEN FT.RATE02 WHEN 3  THEN FT.RATE03 WHEN 4  THEN FT.RATE04 WHEN 5  THEN FT.RATE05
										WHEN 6	THEN FT.RATE06 WHEN 7  THEN FT.RATE07 WHEN 8  THEN FT.RATE08 WHEN 9  THEN FT.RATE09 WHEN 10 THEN FT.RATE10
										WHEN 11 THEN FT.RATE11 WHEN 12 THEN FT.RATE12 WHEN 13 THEN FT.RATE13 WHEN 14 THEN FT.RATE14 WHEN 15 THEN FT.RATE15
										WHEN 16 THEN FT.RATE16 WHEN 17 THEN FT.RATE17 WHEN 18 THEN FT.RATE18 WHEN 19 THEN FT.RATE19 WHEN 20 THEN FT.RATE20
										WHEN 21 THEN FT.RATE21 WHEN 22 THEN FT.RATE22 WHEN 23 THEN FT.RATE23 WHEN 24 THEN FT.RATE24 WHEN 25 THEN FT.RATE25
										WHEN 26 THEN FT.RATE26 WHEN 27 THEN FT.RATE27 WHEN 28 THEN FT.RATE28 WHEN 29 THEN FT.RATE29 WHEN 30 THEN FT.RATE30
										WHEN 31 THEN FT.RATE31 WHEN 32 THEN FT.RATE32 WHEN 33 THEN FT.RATE33 WHEN 34 THEN FT.RATE34 WHEN 35 THEN FT.RATE35
										WHEN 36 THEN FT.RATE36
										ELSE 1
										END
			,		DELAY_RATE		=	ISNULL(KR.DELAY_RATE, 0)
			,		GNR_RATE		=	@GNR_RATE

			,		CD_PAYTYPE		=	RD.CD_PAYTYPEV4						--지사버전 정산타입
			,		YN_TARGET		=	ISNULL(RD.YN_TARGETV4,'F')			--지사버전 정산여부

			FROM	FAV5_PREMIUM_PAYDATA_LONGSHORT			RD	WITH(NOLOCK)
					LEFT OUTER JOIN FAV4_PAYRATE_TABLE_F01	FT	WITH(NOLOCK)	ON	FT.CD_DEPT = @FA_DEPTCD AND RD.CD_PAYTYPEV4 = FT.CD_PAYTYPE		--<<<<<<CD_PAYTYPEV4

					LEFT OUTER JOIN (
									SELECT	ISRCORPCD
									,		BOJONG_CODE
									,		DT_REORG
									,		K_RATE
									,		DELAY_RATE
									,		ISNULL(YN_OVERPREMIUM, 'T')	AS YN_OVERPREMIUM
									FROM	FAV4_CONFIG_PER_ISRBOJONG	WITH(NOLOCK)
									WHERE	CD_DEPT = @KRATE_DEPTCD
									)						KR	ON	RD.ISRCORPCD = KR.ISRCORPCD AND RD.BOJONG_CODE = KR.BOJONG_CODE AND FT.KAPPLY_YYMM = KR.DT_REORG
									--2015.09.23
									--)						KR	ON	RD.ISRCORPCD = KR.ISRCORPCD AND RD.BOJONG_CODE = KR.BOJONG_CODE AND KR.DT_REORG = @KAPPLY_YYMM
									
					
			WHERE	RD.ACCYYMM = @업적년월
			AND		RD.NO_EMP = @사원코드
			AND		RD.LONGSHORT_GB = 'S01'
			AND		RD.PAIDTIMES BETWEEN 2 AND 36
			AND		RD.YN_TARGETV4 = 'T'

			) A
	;

/**********************************************************************************************************************/
-- 3. 유지수수료 인별 등록
/**********************************************************************************************************************/
	--신계약 증권번호 리스트
	SET @CONTRACT_LIST = '';
	DECLARE PAY_CUR1 CURSOR FOR	(	
								SELECT	CONTACTNO
								FROM	FAV4_PREMIUM_EACHDATA_RESULT	WITH(NOLOCK)
								WHERE	ACCYYMM = @업적년월
								AND		NO_EMP = @사원코드
								AND		ACCITEMCODE = @ACCITEMCODE
								AND		YN_TARGET = 'T'
								)
	OPEN  PAY_CUR1
	FETCH NEXT FROM PAY_CUR1 INTO @CUR_CONTACTNO
	WHILE (@@FETCH_STATUS = 0)
	BEGIN
		--증권번호 리스트 누적
		SET @CONTRACT_LIST = @CONTRACT_LIST + ' ' + @CUR_CONTACTNO; 

		FETCH NEXT FROM PAY_CUR1 INTO @CUR_CONTACTNO
	END
	CLOSE  PAY_CUR1
	DEALLOCATE  PAY_CUR1

	SET @CONTRACT_LIST = RTRIM(LTRIM(@CONTRACT_LIST))

	--기 등록된 정산결과 지급 유지수수료 삭제
	DELETE
	FROM	FAV4_PREMIUM_ACCITEM_RESULT 
	WHERE	ACCYYMM = @업적년월
	AND		NO_EMP = @사원코드
	AND		ACCITEMCODE = @ACCITEMCODE
	;

	--수수료항목별 정산수수료 등록
	INSERT INTO FAV4_PREMIUM_ACCITEM_RESULT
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
	SELECT	ACCYYMM
	,		MAX(CD_BRANCH)
	,		NO_EMP
	,		@ACCITEMCODE
	,		@ACCITEMNAME
	,		MAX(NM_KORNAME)

	,		COUNT(*)
	,		SUM(ADT_PREMIUM)
	,		SUM(K_PREMIUM)
	,		SUM(PAY_CHARGE)
	,		0
	,		SUM(PAY_CHARGE)

	,		'T'
	,		'F'
	,		@CONTRACT_LIST
	,		'T'

	,		@작업자
	,		GETDATE()
	,		@작업자
	,		GETDATE()
	FROM	FAV4_PREMIUM_EACHDATA_RESULT	WITH(NOLOCK)
	WHERE	ACCYYMM = @업적년월
	AND		NO_EMP = @사원코드
	AND		ACCITEMCODE = @ACCITEMCODE
	AND		YN_TARGET = 'T'
	GROUP BY ACCYYMM, NO_EMP
	;

END

