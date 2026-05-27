

CREATE PROC [dbo].[P_FAPremiumCalculateV5_수수료항목별저장]
/*========================================================*/
-- 작성일	:	2016.09.28
-- 작성자	:	BSPARK
-- 설명		:	FP수수료 정산 V5 - 수수료항목별(수수료정산처리) 저장
-- 변경이력	:	2015.09.14
--				추가수수료 금액 제한(1,000만원)
-- (KTAMS) USP_FAPremiumCalculateV5_Save02_P0
-- EXEC P_FAPremiumCalculateV5_수수료항목별저장 '','201605','0000000284','100059','F9990','사용자정의 수수료90','박혜숙','','0','0','0','20000000','20000000','T','F','','T','120006'
/*========================================================*/
@SEQNO				AS	BIGINT
,@ACCYYMM			AS	NVARCHAR(6)
,@CD_BRANCH			AS	NVARCHAR(10)
,@NO_EMP			AS	NVARCHAR(10)
,@ACCITEMCODE		AS	NVARCHAR(10)
,@ACCITEMNAME		AS	NVARCHAR(30)
,@NM_KORNAME		AS	NVARCHAR(30)

,@REC_COUNT			AS	SMALLINT
,@CVT_AMOUNT		AS	NUMERIC(18, 0)
,@K_PREMIUM			AS	NUMERIC(18, 0)
,@CAL_AMOUNT		AS	NUMERIC(18, 0)
,@ADD_AMOUNT		AS	NUMERIC(18, 0)
,@PAY_AMOUNT		AS	NUMERIC(18, 0)
,@TAX_YN			AS	NVARCHAR(1)
,@DDT_YN			AS	NVARCHAR(1)
,@CONTRACT_LIST		AS	NVARCHAR(MAX)
,@USE_YN			AS	NVARCHAR(1)

,@NO_REGIST			AS	NVARCHAR(10)
AS

DECLARE @MESSAGE			AS  NVARCHAR(200)
,		@CD_JOBRES			AS	NVARCHAR(10)
;

--출력문구 저장용
DECLARE	@FA_DEPTCD			AS	NVARCHAR(10)
,		@SENTENCE			AS	NVARCHAR(500)

,		@PRE_ACCYYMM		AS	NVARCHAR(6)
;

BEGIN
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

	IF @TAX_YN = '1'
		BEGIN
			SET @TAX_YN = 'T'
		END
	ELSE
		BEGIN
			SET @TAX_YN = 'F'
		END

	IF @DDT_YN = '1'
		BEGIN
			SET @DDT_YN = 'T'
		END
	ELSE
		BEGIN
			SET @DDT_YN = 'F'
		END

	--마감 여부 체크
	IF EXISTS	(
				SELECT	1
				FROM	FAV5_ACCOUNT_CLOSE
				WHERE	ACCYYMM = @ACCYYMM
				AND		CD_BRANCH = @CD_BRANCH
				AND		YN_CLOSE = 'T'
				--AND		YN_DISPLAY = 'F'
				)
		BEGIN
			SET @MESSAGE = '이미 마감되었거나 정산 기능이 활성화되지 않아 저장할 수 없습니다.';
			RAISERROR(@MESSAGE, 16, -1);
			RETURN;
		END

	SELECT	@CD_JOBRES = 권한코드
	FROM	사원마스터V
	WHERE	사원코드 = @NO_EMP
	;


--등록전 체크
	--본사 소속이 아닌경우 추가 수수료는 1,000만원 넘을 수 없다.
	IF @NO_REGIST NOT IN ('ADMIN','203717','120003','214855','208912')
	BEGIN
		--2016.01.21
		IF @CD_JOBRES NOT IN ('00004','00006','02001','04001','05001')		--A03,A05,B00,C00,E00
		BEGIN
			IF EXISTS	(
						SELECT	1
						FROM	FAV5_PREMIUM_ACCITEM_RESULT	WITH(NOLOCK)
						WHERE	ACCYYMM = @ACCYYMM
						AND		CD_BRANCH = @CD_BRANCH
						AND		NO_EMP = @NO_EMP
						AND		ACCITEMCODE = 'F9990'
						GROUP BY NO_EMP
						HAVING SUM(PAY_AMOUNT) > 10000000
						)
				BEGIN
					SET @MESSAGE = '추가 수수료는 1,000만원을 넘을 수 없습니다!!!';
					RAISERROR(@MESSAGE, 16, -1);
					RETURN;
				END
		END
	END


	IF EXISTS	(
				SELECT	1
				FROM	FAV5_PREMIUM_ACCITEM_RESULT	WITH(NOLOCK)
				WHERE	ACCYYMM = @ACCYYMM
				AND		CD_BRANCH = @CD_BRANCH
				AND		NO_EMP = @NO_EMP
				AND		ACCITEMCODE = @ACCITEMCODE
				AND		SEQNO = @SEQNO
				)
		BEGIN
			UPDATE	FAV5_PREMIUM_ACCITEM_RESULT
			SET		ACCITEMNAME		= @ACCITEMNAME
			,		NM_KORNAME		= @NM_KORNAME

			,		REC_COUNT		= @REC_COUNT
			,		CVT_AMOUNT		= @CVT_AMOUNT
			,		K_PREMIUM		= @K_PREMIUM
			,		CAL_AMOUNT		= @CAL_AMOUNT
			,		ADD_AMOUNT		= @ADD_AMOUNT
			,		PAY_AMOUNT		= @PAY_AMOUNT
			,		TAX_YN			= @TAX_YN
			,		DDT_YN			= @DDT_YN
			--,		CONTRACT_LIST	= @CONTRACT_LIST
			,		USE_YN			= @USE_YN

			,		NO_MODIFY	= @NO_REGIST
			,		DT_MODIFY	= GETDATE()
			
			--2015.03.24 일련번호로만 WHERE조건해야 함
			--2015.10.22 PK 조건으로
			WHERE	ACCYYMM = @ACCYYMM
			AND		CD_BRANCH = @CD_BRANCH
			AND		NO_EMP = @NO_EMP
			AND		ACCITEMCODE = @ACCITEMCODE
			AND		SEQNO = @SEQNO
			;
		END
	ELSE
		BEGIN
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
			VALUES	(	@ACCYYMM
					,	@CD_BRANCH
					,	@NO_EMP
					,	@ACCITEMCODE
					,	@ACCITEMNAME
					,	@NM_KORNAME

					,	@REC_COUNT
					,	@CVT_AMOUNT
					,	@K_PREMIUM
					,	@CAL_AMOUNT
					,	@ADD_AMOUNT
					,	@PAY_AMOUNT
					
					,	@TAX_YN
					,	@DDT_YN
					,	@CONTRACT_LIST
					,	@USE_YN

					,	@NO_REGIST
					,	GETDATE()
					,	@NO_REGIST
					,	GETDATE()
					)
			;
		END



/**********************************************************************************************************************/
--출력 문구 조회용 소속 및 등록 지사
/**********************************************************************************************************************/

	/*-------------------------------------------------------------------------*/
	--소속지점
	SET @FA_DEPTCD = '0000000001';		--A000001
	
	--마지막 년월로 등록된 출력문구
	SELECT	@SENTENCE = SENTENCE
	FROM	FAV5_REPORT_SENTENCE	WITH(NOLOCK)
	WHERE	ACCYYMM =	(
						SELECT	MAX(ACCYYMM)
						FROM	FAV5_REPORT_SENTENCE
						WHERE	CD_DEPT = @FA_DEPTCD
						)
	AND		CD_DEPT =	@FA_DEPTCD
	;
	
	--전월
	SET	@PRE_ACCYYMM = CONVERT(NVARCHAR(6),DATEADD(MONTH, -1, CONVERT(DATETIME, @ACCYYMM+'01', 112)), 112);
	/*-------------------------------------------------------------------------*/

/**********************************************************************************************************************/
-- 소득정산 총소득 등록
-- 1. 각 합계를 구하고 총액을 등록한다.
--		산출수수료 : 과세 산출수수료 합
--		수수료가감 : 과세 수수료가감 합
--		과세표준   : 산출수수료합 + 수수료가감합
--		세금 :	과세표준 - 소득세(원단위절사) - 주민세(원단위절사)
--				소득세 = 과세표준 * 0.03
--						 FLOOR(@ASSESSMENT * 0.03 / 10) * 10;
--				주민세 = 소득세 * 0.1
--						 FLOOR(@TAXAMT_SO * 0.1 / 10) * 10;
--		수수료가감(세후) : 비과세 수수료가감 합
--		실지급액 : 과세표준-세금 + 수수료가감(세후)
--
--		소득세 1000 이하면 세금 0원
--		과세표준금액 마이너스인 경우 세금 0 원 처리
/**********************************************************************************************************************/


/**********************************************************************************************************************/
-- 2. 총액 등록
/**********************************************************************************************************************/
	BEGIN
		--정산된 수수료 항목이 없는 경우 CLEAR 안되어
		DELETE	PT
		FROM	FAV5_PREMIUM_PERSON_TOTAL		PT	WITH(NOLOCK)
		WHERE	PT.ACCYYMM = @ACCYYMM
		AND		PT.CD_BRANCH =	@CD_BRANCH
		AND		PT.NO_EMP =	@NO_EMP
		;
					
		INSERT INTO FAV5_PREMIUM_PERSON_TOTAL
				(	ACCYYMM
				,	CD_BRANCH
				,	NO_EMP
				
				,	PAY_TOTAL
				,	ADD_TOTAL
				,	ASSESSMENT
				,	TAX_AMOUNT
				,	FREE_TOTAL
				,	FORWARD_AMOUNT
				
				,	REALPAY_AMOUNT

				,	SENTENCE
				
				,	NO_REGIST
				,	DT_REGIST
				,	NO_MODIFY
				,	DT_MODIFY
				)
		SELECT	AR.ACCYYMM
		,		AR.CD_BRANCH
		,		AR.NO_EMP

		,		AR.TAXPAYSUM
		,		AR.TAXADDSUM
		,		AR.ASSESSMENT
		,		TAX_AMOUNT		=	CASE WHEN AR.ASSESSMENT < 0
									THEN	0
									ELSE	CASE WHEN AR.TAXAMT_SO <= 1000
											THEN 0
											ELSE AR.TAXAMT_SO
											END
									END
								+
									CASE WHEN AR.ASSESSMENT < 0
									THEN	0
									ELSE	CASE WHEN AR.TAXAMT_SO <= 1000
											THEN 0
											ELSE AR.TAXAMT_JU
											END
									END
		,		AR.FREE_TOTAL
		,		ISNULL(AR.FORWARD_AMOUNT, 0)
		
		,		REALPAY_AMOUNT	=	AR.ASSESSMENT
								-	(
									CASE WHEN AR.ASSESSMENT < 0
									THEN	0
									ELSE	CASE WHEN AR.TAXAMT_SO <= 1000
											THEN 0
											ELSE AR.TAXAMT_SO
											END
									END
									+
									CASE WHEN AR.ASSESSMENT < 0
									THEN	0
									ELSE	CASE WHEN AR.TAXAMT_SO <= 1000
											THEN 0
											ELSE AR.TAXAMT_JU
											END
									END
									)
								+	AR.FREE_TOTAL
								+	ISNULL(AR.FORWARD_AMOUNT, 0)

		,		@SENTENCE
				
		,		@NO_REGIST
		,		GETDATE()
		,		@NO_REGIST
		,		GETDATE()

		FROM	(
				SELECT	A.ACCYYMM
				,		A.CD_BRANCH
				,		A.NO_EMP
				
				,		ISNULL(SUM(A.TAXPAYSUM), 0)			AS TAXPAYSUM
				,		ISNULL(SUM(A.TAXADDSUM), 0)			AS TAXADDSUM
				,		ISNULL(SUM(A.ASSESSMENT), 0)		AS ASSESSMENT
				,		ISNULL(SUM(A.FREE_TOTAL), 0)		AS FREE_TOTAL
				,		ISNULL(SUM(A.FORWARD_AMOUNT), 0)	AS FORWARD_AMOUNT
				,		ISNULL(SUM(A.TAXAMT_SO), 0)			AS TAXAMT_SO
				,		ISNULL(SUM(A.TAXAMT_JU), 0)			AS TAXAMT_JU
				FROM	(
						SELECT	AR.ACCYYMM
						,		AR.CD_BRANCH
						,		AR.NO_EMP

						,		TAXPAYSUM		= ISNULL(SUM(CASE WHEN AR.TAX_YN = 'T' THEN AR.CAL_AMOUNT ELSE 0 END), 0)
						,		TAXADDSUM		= ISNULL(SUM(CASE WHEN AR.TAX_YN = 'T' THEN AR.ADD_AMOUNT ELSE 0 END), 0)
						,		ASSESSMENT		= ISNULL(SUM(CASE WHEN AR.TAX_YN = 'T' THEN AR.CAL_AMOUNT + AR.ADD_AMOUNT ELSE 0 END), 0)
						,		FREE_TOTAL		= ISNULL(SUM(CASE WHEN AR.TAX_YN = 'F' THEN AR.CAL_AMOUNT + AR.ADD_AMOUNT ELSE 0 END), 0)	
						,		FORWARD_AMOUNT	= 0
						,		TAXAMT_SO		= FLOOR(ISNULL(SUM(CASE WHEN AR.TAX_YN = 'T' THEN AR.CAL_AMOUNT + AR.ADD_AMOUNT ELSE 0 END), 0) * 0.03 / 10) * 10
						,		TAXAMT_JU		= FLOOR((FLOOR(ISNULL(SUM(CASE WHEN AR.TAX_YN = 'T' THEN AR.CAL_AMOUNT + AR.ADD_AMOUNT ELSE 0 END), 0) * 0.03 / 10) * 10) * 0.1 / 10) * 10
						
						FROM	FAV5_PREMIUM_ACCITEM_RESULT		AR	WITH(NOLOCK)
								--현 조직에서
								--LEFT OUTER JOIN OG_DEPT			BR	WITH(NOLOCK)	ON	AR.CD_BRANCH = BR.CD_DEPT
								--LEFT OUTER JOIN OG_DEPT			DV	WITH(NOLOCK)	ON	BR.CD_DIVISION = DV.CD_DEPT
								--LEFT OUTER JOIN OG_DEPT			RG	WITH(NOLOCK)	ON	DV.CD_DIVISION = RG.CD_DEPT

						WHERE	AR.ACCYYMM = @ACCYYMM
						AND		AR.CD_BRANCH = @CD_BRANCH
						AND		AR.NO_EMP =	@NO_EMP

						GROUP BY AR.ACCYYMM, AR.CD_BRANCH, AR.NO_EMP
--2014.01.23 임시 주석						
						--UNION ALL
						----전월 부치
						--SELECT	@ACCYYMM			AS ACCYYMM
						--,		CD_BRANCH
						--,		NO_EMP
						
						--,		0					AS TAXPAYSUM
						--,		0					AS TAXADDSUM
						--,		0					AS ASSESSMENT
						--,		0					AS FREE_TOTAL
						--,		REALPAY_AMOUNT		AS FORWARD_AMOUNT
						--,		0					AS TAXAMT_SO
						--,		0					AS TAXAMT_JU
						--FROM	FAV5_PREMIUM_PERSON_TOTAL
						--WHERE	ACCYYMM = @PRE_ACCYYMM
						--AND		REALPAY_AMOUNT < 0
						)	A
				GROUP BY A.ACCYYMM, A.CD_BRANCH, A.NO_EMP
				)								AR

		WHERE	AR.ACCYYMM = @ACCYYMM
		--2015.02.10
		--AND		ISNULL(BC.YN_ACCOUNT, 'T') = 'T'

		AND		AR.CD_BRANCH = @CD_BRANCH
		AND		AR.NO_EMP =	@NO_EMP
		;
	END


--등록후 체크
	--본사 소속이 아닌경우 추가 수수료는 1,000만원 넘을 수 없다.
	IF @NO_REGIST NOT IN ('ADMIN','203717','120003','214855','208912')
	BEGIN
		--2016.01.21
		IF @CD_JOBRES NOT IN ('00004','00006','02001','04001','05001')		--A03,A05,B00,C00,E00
		BEGIN
			IF EXISTS	(
						SELECT	1
						FROM	FAV5_PREMIUM_ACCITEM_RESULT	WITH(NOLOCK)
						WHERE	ACCYYMM = @ACCYYMM
						AND		CD_BRANCH = @CD_BRANCH
						AND		NO_EMP = @NO_EMP
						AND		ACCITEMCODE = 'F9990'
						GROUP BY NO_EMP
						HAVING SUM(PAY_AMOUNT) > 10000000
						)
				BEGIN
					SET @MESSAGE = '추가 수수료는 1,000만원을 넘을 수 없습니다!!!';
					RAISERROR(@MESSAGE, 16, -1);
					RETURN;
				END
		END
	END


	--총액저장
	--EXEC P_FAPremiumCalculateV5_M2_총액_저장 @ACCYYMM, @CD_BRANCH, @NO_EMP, @NO_REGIST


END

