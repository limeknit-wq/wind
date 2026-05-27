-- =============================================
-- Author:		오종민
-- Create date: 2016.09.09
-- Description:	분급대상 증권 등록 - 일괄생성
 --  P_DistributeTargetSecurity_일괄생성_처리 '201701','0000000539','203717'
-- =============================================
CREATE PROCEDURE [dbo].[P_DistributeTargetSecurity_일괄생성_처리](
	@업적년월		varchar(6)	= ''
	, @점포코드		varchar(10)	= ''
	, @등록사원코드	varchar(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	--기본정보 변수
	DECLARE		@CUR_ISRCORPCD		AS	NVARCHAR(10)
	,			@CUR_CONTACTNO		AS	NVARCHAR(20)
	,			@CUR_S_PAYYYMM		AS	NVARCHAR(6)
	,			@CUR_CD_BRANCH		AS	NVARCHAR(10)
	,			@CUR_NO_EMP			AS	NVARCHAR(10)
	,			@CUR_NM_KORNAME		AS	NVARCHAR(30)
	,			@CUR_CONTACTDT		AS	NVARCHAR(8)
	,			@CUR_BOJONG_CODE	AS	NVARCHAR(10)
	,			@CUR_PAIDMETHOD		AS	NVARCHAR(10)
	,			@CUR_INSURANCEFEE	AS	NUMERIC(18, 0)
	,			@CUR_CONVERTFEE		AS	NUMERIC(18, 0)
	,			@CUR_PREMIUM_TOTAL	AS	NUMERIC(18, 0)
	,			@CUR_YN_TARGET		AS	NVARCHAR(1)
	;

	DECLARE		@ACC_YYMM			AS	NVARCHAR(6)
	,			@PAY_YYMM			AS	NVARCHAR(6)
	,			@REC_CNT			AS	SMALLINT

	,			@intBaseAmount		AS	NUMERIC(18,0)
	,			@intPreHoldAmount	AS	NUMERIC(18,0)
	,			@intPremiumTotal	AS	NUMERIC(18,0)
	,			@intDiviedAmount	AS	NUMERIC(18,0)
	,			@intHoldAmount		AS	NUMERIC(18,0)
	,			@intBalanceAmount	AS	NUMERIC(18,0)
	,			@intPayAmount		AS	NUMERIC(18,0)
	;

 

	/**********************************************************************************************************************/
	-- 1. 
	/**********************************************************************************************************************/
		SET @ACC_YYMM = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -1, CONVERT(DATETIME, @업적년월 + '01')), 112), 1, 6);
	
	 
										 
	/**********************************************************************************************************************/
	-- 2. 미생성된 분급자료 생성
	/**********************************************************************************************************************/
		--분급지급자료가 미생성된 대상건
		DECLARE PAY_CUR1 CURSOR FOR	(	
									SELECT	A.ISRCORPCD
									,		A.CONTACTNO
									,		A.S_PAYYYMM
									,		A.CD_BRANCH
									,		A.NO_EMP
									,		A.NM_KORNAME
									,		A.CONTACTDT
									,		A.BOJONG_CODE
									,		A.PAIDMETHOD
									,		A.INSURANCEFEE
									,		A.CONVERTFEE
									,		A.PREMIUM_TOTAL
									,		A.YN_TARGET

									--,		B.ACCYYMM
									--,		B.CONTACTNO
									--,		B.ISRCORPCD

									FROM	BR_DIVIEDPAY_TARGET_ROWDATA		A
											LEFT OUTER JOIN	(
															SELECT	ISRCORPCD
															,		CONTACTNO
															,		ACCYYMM
															FROM	BR_DIVIEDPAY_HISTORY
															GROUP BY ISRCORPCD, CONTACTNO, ACCYYMM
															)	B	ON	A.ISRCORPCD = B.ISRCORPCD AND A.CONTACTNO = B.CONTACTNO AND A.S_PAYYYMM = B.ACCYYMM
												
									WHERE	A.S_PAYYYMM = @ACC_YYMM
									AND		A.YN_TARGET = 'T'
									AND		CASE WHEN @점포코드 = '' OR @점포코드 = '%' THEN '1' ELSE A.CD_BRANCH END
										=	CASE WHEN @점포코드 = '' OR @점포코드 = '%' THEN '1' ELSE @점포코드 END
									--미생성된 자료만
									AND		B.ACCYYMM IS NULL
									)
		OPEN  PAY_CUR1
		FETCH NEXT FROM PAY_CUR1 INTO	@CUR_ISRCORPCD
									,	@CUR_CONTACTNO
									,	@CUR_S_PAYYYMM
									,	@CUR_CD_BRANCH
									,	@CUR_NO_EMP
									,	@CUR_NM_KORNAME
									,	@CUR_CONTACTDT
									,	@CUR_BOJONG_CODE
									,	@CUR_PAIDMETHOD
									,	@CUR_INSURANCEFEE
									,	@CUR_CONVERTFEE
									,	@CUR_PREMIUM_TOTAL
									,	@CUR_YN_TARGET
		WHILE (@@FETCH_STATUS = 0)
		BEGIN
			SET @PAY_YYMM = @CUR_S_PAYYYMM;
			SET @REC_CNT = 1;
			SET @intPremiumTotal = @CUR_PREMIUM_TOTAL;
			SET @intDiviedAmount = ROUND(@intPremiumTotal / 12, 0);

			PRINT @CUR_CONTACTNO

			--12번 생성
			WHILE(@REC_CNT < 13)
			BEGIN
				--날짜 증가
				SET @PAY_YYMM = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, 1, CONVERT(DATETIME, @PAY_YYMM + '01')), 112), 1, 6);

				--금액
				if (@REC_CNT = 1)
				BEGIN
					SET @intBaseAmount = @intPremiumTotal;
					SET @intBalanceAmount = @intPremiumTotal;

					SET @intHoldAmount = @intBaseAmount - @intDiviedAmount;
					SET @intPreHoldAmount = 0;
				END
				ELSE
				BEGIN
					SET @intBaseAmount = @intDiviedAmount;
					SET @intBalanceAmount = 0;

					SET @intPreHoldAmount = @intHoldAmount;
					SET @intHoldAmount = @intPreHoldAmount - @intDiviedAmount;
				END

				SET @intPayAmount = @intDiviedAmount - @intBalanceAmount;
				 
				--
				PRINT @PAY_YYMM
				INSERT INTO BR_DIVIEDPAY_HISTORY
				(	ISRCORPCD
				,	CONTACTNO
				,	PAY_YYMM
				,	CD_BRANCH
				,	NO_EMP
				,	ACCYYMM

				,	PREMIUM_TOTAL
				,	DIVIED_AMOUNT
				,	HOLD_AMOUNT
				,	BALANCE_AMOUNT
				,	PAY_AMOUNT
				,	PAY_TIMES

				,	YN_TARGET
				,	YN_FINISH
				,	EXP_YYMM
				,	EXP_NO_EMP
				,	EXP_REGDT
				,	EXP_REASON

				,	NO_REGIST
				,	NO_MODIFY
				)
				VALUES
				(	@CUR_ISRCORPCD
				,	@CUR_CONTACTNO
				,	@PAY_YYMM
				,	@CUR_CD_BRANCH
				,	@CUR_NO_EMP
				,	@CUR_S_PAYYYMM

				,	@intPremiumTotal
				,	@intDiviedAmount
				,	@intHoldAmount
				,	@intBalanceAmount
				,	@intPayAmount
				,	@REC_CNT

				,	'T'
				,	'F'
				,	''
				,	''
				,	''
				,	''

				,	@등록사원코드
				,	@등록사원코드
				)
				;

				SET @REC_CNT = @REC_CNT + 1;
			END

			FETCH NEXT FROM PAY_CUR1 INTO @CUR_ISRCORPCD
									,	@CUR_CONTACTNO
									,	@CUR_S_PAYYYMM
									,	@CUR_CD_BRANCH
									,	@CUR_NO_EMP
									,	@CUR_NM_KORNAME
									,	@CUR_CONTACTDT
									,	@CUR_BOJONG_CODE
									,	@CUR_PAIDMETHOD
									,	@CUR_INSURANCEFEE
									,	@CUR_CONVERTFEE
									,	@CUR_PREMIUM_TOTAL
									,	@CUR_YN_TARGET
		END

		CLOSE  PAY_CUR1
		DEALLOCATE  PAY_CUR1
END

