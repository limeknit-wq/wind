

CREATE PROC [dbo].[P_FAPremiumCalculateV4_F980x_사용자수수료_저장]
/*========================================================*/
-- 작성일	:	2016.11.14
-- 작성자	:	BSPARK
-- 설명		:	FP수수료 정산 - 지사 규정 정산
-- 변경이력	:	
-- EXEC USP_FAPremiumCalculateV4_Save03 '201012', '201422', 'F01', 'ADMIN'
-- exec USP_FAPremiumCalculateV4_Save03 @업적년월=N'201303',@점포코드=N'A603001',@사원코드=N'204899',@작업자=N'ADMIN'
-- EXEC P_FAPremiumCalculateV4_F980x_사용자수수료_저장 '201611','0000000350','211952','ADMIN'
/*========================================================*/
 @업적년월		AS	NVARCHAR(6)
,@점포코드		AS	NVARCHAR(10)
,@사원코드		AS	NVARCHAR(10)

,@작업자		AS	NVARCHAR(10)
AS
/**********************************************************************************************************************/
-- 계산식 설명
/**********************************************************************************************************************/
-- 0. 관련 테이블
--		FAV4_PREMIUM_PAYDATA_LONGSHORT	지급자료
--		FAV4_PREMIUM_ACCITEM_RESULT		인별/증별 정산결과
-- 1. 지사별 수수료 정의 조회
-- 2. 수수료정의 증별, 성적별, 원수사별에 따라 정산
-- 
/**********************************************************************************************************************/

--기본정보 변수
DECLARE		@커서_일련번호			AS	BIGINT
,			@커서_사원코드			AS	NVARCHAR(10)		--커서에서 받은 사원번호
,			@커서_점포코드			AS	NVARCHAR(10)		--커서에서 받은 소속코드
,			@커서_수수료항목코드	AS	NVARCHAR(10)		--커서에서 받은 수수료항목코드
,			@커서_수수료항목명		AS	NVARCHAR(30)		--커서에서 받은 수수료항목명
,			@커서_시작회차			AS	SMALLINT			--커서에서 받은 회차시작
,			@커서_종료회차			AS	SMALLINT			--커서에서 받은 회차종료
,			@커서_그룹타입			AS	NVARCHAR(10)		--커서에서 받은 증권별 성적별
,			@커서_그룹성적			AS	NVARCHAR(10)		--커서에서 받은 성적 그룹조건
,			@커서_총합				AS	NUMERIC(18, 0)
,			@커서_그룹지급율		AS	NVARCHAR(10)		--커서에서 받은 지급율 그룹조건
,			@커서_K타입				AS	NVARCHAR(1)			--커서에서 받은 K타입

,			@정산결과총액			AS	NVARCHAR(10)		--정산결과 총액
,			@사원명					AS	NVARCHAR(30)		--사원명
;

DECLARE @MESSAGE			AS  NVARCHAR(200)
,		@본부				AS	NVARCHAR(10)
,		@지사				AS	NVARCHAR(10)
,		@팀					AS	NVARCHAR(10)
,		@FA_DEPTCD			AS	NVARCHAR(10)	--규정이 등록된 소속코드(팀)
,		@T01_DEPTCD			AS	NVARCHAR(10)	--모집커미션 지급율 적용소속
,		@KRATE_DEPTCD		AS	NVARCHAR(10)

,		@KAPPLY_YYMM		AS	NVARCHAR(6)
,		@SAPPLY_YYMM		AS	NVARCHAR(6)
;

BEGIN
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;

	--마감 여부 체크
	IF EXISTS	(
				SELECT	1
				FROM	FAV5_ACCOUNT_CLOSE(nolock)
				WHERE	ACCYYMM = @업적년월
				AND		CD_BRANCH = @점포코드
				AND		YN_CLOSE = 'T'
				AND		YN_DISPLAY = 'F'
				)
		BEGIN
			SET @MESSAGE = '이미 마감되었거나 정산 기능이 활성화되지 않아 정산할 수 없습니다.';
			RAISERROR(@MESSAGE, 16, -1);
			RETURN;
		END

/**********************************************************************************************************************/
-- 1. 기본정보 읽기
/**********************************************************************************************************************/
	--
	SELECT	@사원명 = 사원명
	FROM	사원마스터(nolock)
	WHERE	사원코드 = @사원코드
	;
	--소속정보
	/*-------------------------------------------------------------------------*/
	SELECT	@본부			= HU.본부
	,		@지사			= HU.지사
	,		@점포코드		= HU.지점
	,		@팀				= HU.팀
	FROM	사원마스터_시점별V						HU	WITH(NOLOCK)
			--LEFT OUTER JOIN OG_DEPTCLASS	BR	WITH(NOLOCK)	ON	BR.DT_REORG = @업적년월 AND HU.CD_DEPT = BR.CD_DEPT
			--LEFT OUTER JOIN OG_DEPTCLASS	DV	WITH(NOLOCK)	ON	DV.DT_REORG = @업적년월 AND BR.CD_DIVISION = DV.CD_DEPT
			--LEFT OUTER JOIN OG_DEPTCLASS	RG	WITH(NOLOCK)	ON	RG.DT_REORG = @업적년월 AND DV.CD_DIVISION = RG.CD_DEPT
	WHERE	사원코드 = @사원코드
	AND		@업적년월 BETWEEN 시작년월 AND 종료년월
	;
	--사용자정의 수수료 규정(팀단위 까지)
	/*-------------------------------------------------------------------------*/
	--소속지점규정
	IF EXISTS	(
				SELECT	1
				FROM	FAV4_USERDEFINE_PAY_CONFIG(nolock)
				WHERE	CD_DEPT = @팀
				)
		SET @FA_DEPTCD = @팀;
	ELSE
		--소속지점규정
		IF EXISTS	(
					SELECT	1
					FROM	FAV4_USERDEFINE_PAY_CONFIG(nolock)
					WHERE	CD_DEPT = @점포코드
					)
			SET @FA_DEPTCD = @점포코드;
		ELSE
			--지속지사규정
			IF EXISTS	(
						SELECT	1
						FROM	FAV4_USERDEFINE_PAY_CONFIG(nolock)
						WHERE	CD_DEPT = @지사
						)
				SET @FA_DEPTCD = @지사;
			ELSE
				IF EXISTS	(
							SELECT	1
							FROM	FAV4_USERDEFINE_PAY_CONFIG(nolock)
							WHERE	CD_DEPT = @본부
							)
					SET @FA_DEPTCD = @본부;
				ELSE
					SET @FA_DEPTCD = '0000000001';		--A000001
	/*-------------------------------------------------------------------------*/

	--모집커미션 지급율 적용소속
	/*-------------------------------------------------------------------------*/
	--소속지점규정
	IF EXISTS	(
				SELECT	1
				FROM	FAV5_PAYRATE_TABLE_F01(nolock)
				WHERE	CD_DEPT = @팀
				)
		SET @T01_DEPTCD = @팀;
	ELSE
		--소속지점규정
		IF EXISTS	(
					SELECT	1
					FROM	FAV5_PAYRATE_TABLE_F01(nolock)
					WHERE	CD_DEPT = @점포코드
					)
			SET @T01_DEPTCD = @점포코드;
		ELSE
			--지속지사규정
			IF EXISTS	(
						SELECT	1
						FROM	FAV5_PAYRATE_TABLE_F01(nolock)
						WHERE	CD_DEPT = @지사
						)
				SET @T01_DEPTCD = @지사;
			ELSE
				IF EXISTS	(
							SELECT	1
							FROM	FAV5_PAYRATE_TABLE_F01(nolock)
							WHERE	CD_DEPT = @본부
							)
					SET @T01_DEPTCD = @본부;
				ELSE
					SET @T01_DEPTCD = '0000000001';		--A000001
	/*-------------------------------------------------------------------------*/

	--지사별 화재/일반 지급율/K율적용년월/성과적용년월
	/*-------------------------------------------------------------------------*/
	--소속지점규정
	/*
	IF EXISTS	(
				SELECT	1
				FROM	FAV5_BRANCH_ETC_CONFIG			--FAV4_REPAY_DELAY_RATE
				WHERE	CD_DEPT = @점포코드
				)
		SELECT	@KAPPLY_YYMM	= APPLY_DATE
		,		@SAPPLY_YYMM	= APPLY_DATE
		FROM	FAV5_BRANCH_ETC_CONFIG
		WHERE	CD_DEPT = @점포코드
		;
	ELSE
		--지속지사규정
		IF EXISTS	(
					SELECT	1
					FROM	FAV4_REPAY_DELAY_RATE
					WHERE	CD_DEPT = @지사
					)
			SELECT	@KAPPLY_YYMM	= KAPPLY_YYMM
			,		@SAPPLY_YYMM	= SAPPLY_YYMM
			FROM	FAV4_REPAY_DELAY_RATE
			WHERE	CD_DEPT = @지사
			;
		ELSE
			IF EXISTS	(
						SELECT	1
						FROM	FAV4_REPAY_DELAY_RATE
						WHERE	CD_DEPT = @본부
						)
				SELECT	@KAPPLY_YYMM	= KAPPLY_YYMM
				,		@SAPPLY_YYMM	= SAPPLY_YYMM
				FROM	FAV4_REPAY_DELAY_RATE
				WHERE	CD_DEPT = @본부
				;
			ELSE
				SELECT	@KAPPLY_YYMM	= KAPPLY_YYMM
				,		@SAPPLY_YYMM	= SAPPLY_YYMM
				FROM	FAV4_REPAY_DELAY_RATE
				WHERE	CD_DEPT = '0000000001'		--A000001
				;
	*/
	/*-------------------------------------------------------------------------*/

	--지사별 K율, 연체율 규정
	/*-------------------------------------------------------------------------*/
	--소속지점규정
	IF EXISTS	(
				SELECT	1
				FROM	FAV5_PAYRATE_TABLE_F01(nolock)				--FAV4_CONFIG_PER_ISRBOJONG
				WHERE	CD_DEPT = @점포코드
				)
		SET @KRATE_DEPTCD = @점포코드;
	ELSE
		--지속지사규정
		IF EXISTS	(
					SELECT	1
					FROM	FAV5_PAYRATE_TABLE_F01(nolock)
					WHERE	CD_DEPT = @지사
					)
			SET @KRATE_DEPTCD = @지사;
		ELSE
			IF EXISTS	(
						SELECT	1
						FROM	FAV5_PAYRATE_TABLE_F01(nolock)
						WHERE	CD_DEPT = @본부
						)
				SET @KRATE_DEPTCD = @본부;
			ELSE
				SET @KRATE_DEPTCD = '0000000001';		--A000001-
	/*-------------------------------------------------------------------------*/
	
/**********************************************************************************************************************/
-- 2. 사용자정의 수수료 정산 처리
/**********************************************************************************************************************/
	--사용자정의 수수료 항목
	DECLARE PAY_CUR1 CURSOR FOR	(	
								SELECT	SEQNO
								,		CD_DEPT
								,		ACCITEMCODE
								,		ACCITEMNAME
								,		S_PAIDTIMES
								,		E_PAIDTIMES
								,		GROUP_TYPE
								,		GROUP_AMT
								,		GROUP_ISR
								,		K_TYPE
								FROM	FAV4_USERDEFINE_PAY_CONFIG		WITH(NOLOCK)
								WHERE	CD_DEPT = @FA_DEPTCD
								AND		APPLY_YN = 'T'
								)
	OPEN  PAY_CUR1
	FETCH NEXT FROM PAY_CUR1 INTO @커서_일련번호, @커서_점포코드, @커서_수수료항목코드, @커서_수수료항목명, @커서_시작회차, @커서_종료회차, @커서_그룹타입, @커서_그룹성적, @커서_그룹지급율, @커서_K타입
	WHILE (@@FETCH_STATUS = 0)
	BEGIN
		--2012.10.23	OH.J.S
		--모집수수료를 정산하지 않는 지사가 존재해 건별에서 산출
		SELECT	@커서_총합	=	ISNULL(SUM(
												CASE WHEN KR.YN_OVERPREMIUM = 'T'
												THEN FLOOR((ISNULL(KR.K_RATE, 0)) * ISNULL(RD.ADT_PREMIUM, 0))		--ISNULL(KR.A_RATE, 0)
												ELSE
														--FLOOR((ISNULL(KR.K_RATE, 0) + ISNULL(KR.A_RATE, 0)) * ISNULL(RD.ADT_PREMIUM, 0))
														--CASE WHEN FLOOR((ISNULL(KR.K_RATE, 0) + ISNULL(KR.A_RATE, 0)) * ISNULL(RD.ADT_PREMIUM, 0)) > ISNULL(RD.MON_PREMIUM, 0)
														--THEN ISNULL(RD.MON_PREMIUM, 0)
														--ELSE FLOOR((ISNULL(KR.K_RATE, 0) + ISNULL(KR.A_RATE, 0)) * ISNULL(RD.ADT_PREMIUM, 0))
														--END
														--CASE WHEN FLOOR((ISNULL(KR.K_RATE, 0)) * ISNULL(RD.ADT_PREMIUM, 0)) > ISNULL(RD.MON_PREMIUM, 0)
														--THEN ISNULL(RD.MON_PREMIUM, 0)
														--ELSE 
														--END
														FLOOR((ISNULL(KR.K_RATE, 0)) * ISNULL(RD.ADT_PREMIUM, 0))
												END
												), 0)

		FROM	FAV5_PREMIUM_PAYDATA_LONGSHORT			RD	WITH(NOLOCK)
				LEFT OUTER JOIN (
								SELECT	ISRCORPCD
								,		BOJONG_CODE
								,		CD_PAYTYPE
								,		KAPPLY_YYMM
								,		K_RATE
								,		A_RATE
								,		DELAY_RATE
								,		ISNULL(YN_OVERPREMIUM, 'T')	AS YN_OVERPREMIUM
								FROM	FAV5_PAYRATE_TABLE_F01	WITH(NOLOCK)			--FAV4_CONFIG_PER_ISRBOJONG
								WHERE	CD_DEPT = @KRATE_DEPTCD
								)						KR	ON	RD.ISRCORPCD = KR.ISRCORPCD AND RD.BOJONG_CODE = KR.BOJONG_CODE AND RD.CD_PAYTYPE = KR.CD_PAYTYPE
				

		WHERE	RD.ACCYYMM = @업적년월
		AND		RD.NO_EMP = @사원코드
		AND		RD.LONGSHORT_GB = 'S01'
		AND		RD.YN_TARGET = 'T'
		AND		(RD.PAIDTIMES BETWEEN @커서_시작회차 AND @커서_종료회차)
		--AND		RD.PAIDTIMES = 1
		AND		CASE @커서_그룹성적
				WHEN 'ISR000' THEN LEFT(RD.ISRCORPCD, 3) 
				WHEN 'ISR100' THEN LEFT(RD.ISRCORPCD, 4) 
				WHEN 'ISR200' THEN LEFT(RD.ISRCORPCD, 4) 
				WHEN 'ISR777' THEN LEFT(RD.ISRCORPCD, 4)
				WHEN 'ISR888' THEN LEFT(RD.ISRCORPCD, 4)
				ELSE RD.ISRCORPCD
				END
			= 
				CASE @커서_그룹성적
				WHEN 'ISR000' THEN 'ISR'
				WHEN 'ISR100' THEN 'ISR1'
				WHEN 'ISR200' THEN 'ISR2'
				WHEN 'ISR777' THEN 'ISR1'
				WHEN 'ISR888' THEN 'ISR2'
				ELSE RD.ISRCORPCD --@CUR_ISRCORPCD
				END
		AND     CASE @커서_그룹성적
				WHEN 'ISR777' THEN LEFT(RD.BOJONG_CODE,2)
				WHEN 'ISR888' THEN LEFT(RD.BOJONG_CODE,2)
				ELSE '1'
				END
			= 
				CASE @커서_그룹성적
				WHEN 'ISR777' THEN '생종'
				WHEN 'ISR888' THEN '손보'
				ELSE '1'
				END
		;
		
		--사용자정의 수수료 합계 금액 리턴
		SELECT @정산결과총액 = ISNULL(DBO.UFN_GET_VALUE_USERDEFINE_PREMIUM_SUM_V4(@커서_일련번호, @업적년월, @커서_점포코드, @사원코드, @커서_그룹타입, @커서_그룹성적, @커서_총합), 0);

		--지급율 등록
		--EXEC USP_FAPremiumCalculateV4_Save03_R1 @커서_일련번호, @업적년월, @커서_점포코드, @사원코드, @커서_그룹타입, @커서_그룹성적, @커서_시작회차, @커서_종료회차;
		
		
		--기 등록된 정산결과 지급 사용자정의 수수료 삭제
		DELETE
		FROM	FAV5_PREMIUM_ACCITEM_RESULT
		WHERE	ACCYYMM = @업적년월
		--AND		CD_BRANCH = @커서_점포코드
		AND		NO_EMP = @사원코드
		AND		ACCITEMCODE = @커서_수수료항목코드
		;

		--지급할 금액이 있는 경우만 등록
		IF @정산결과총액 <> 0
		BEGIN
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
			VALUES	(	@업적년월
					,	@점포코드
					,	@사원코드
					,	@커서_수수료항목코드
					,	@커서_수수료항목명
					,	@사원명
				
					,	0
					,	0
					,	0
					,	0
					,	@정산결과총액
					,	0
					,	@정산결과총액
				
					,	'T'
					,	'F'
					,	''
					,	'T'

					,	@작업자
					,	GETDATE()
					,	@작업자
					,	GETDATE()
					)
			;
		END

		FETCH NEXT FROM PAY_CUR1 INTO @커서_일련번호, @커서_점포코드, @커서_수수료항목코드, @커서_수수료항목명, @커서_시작회차, @커서_종료회차, @커서_그룹타입, @커서_그룹성적, @커서_그룹지급율, @커서_K타입
	END

	CLOSE  PAY_CUR1
	DEALLOCATE  PAY_CUR1

	/********************************************************************************/
	--총액 등록
	EXEC P_FAPremiumCalculateV5_M2_총액_저장 @업적년월, @점포코드, @사원코드, @작업자
	;

END

