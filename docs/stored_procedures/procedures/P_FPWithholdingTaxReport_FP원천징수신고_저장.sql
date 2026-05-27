-- =============================================
-- Author:		S.H.J
-- Create date: 2016.08.04
-- Description:	FP원천징수 신고

-- TAMS 프로시저 USP_FAPremiumSecondeCalculateV5_Save01

-- P_FPWithholdingTaxReport_FP원천징수신고_저장 'I',N'201701',N'0000002882',N'218663',N'이경애',N'',0,0,0,0,10000,330,0,0,NULL,NULL,NULL,NULL,NULL,NULL,N'ADMIN'

-- =============================================
CREATE PROCEDURE [dbo].[P_FPWithholdingTaxReport_FP원천징수신고_저장]
@MOD			AS NVARCHAR(1)
,@ACCYYMM		AS	NVARCHAR(6)
,@CD_BRANCH		AS	NVARCHAR(10)
,@NO_EMP		AS	NVARCHAR(10)
,@NM_KORNAME	AS	NVARCHAR(30)
,@NO_RES		AS	NVARCHAR(13)

,@ACC_AMOUNT	AS	NUMERIC(18, 0)
,@ACC_TAX		AS	NUMERIC(18, 0)
,@ADD_NOTAX		AS	NUMERIC(18, 0)
,@SND_AMOUNT	AS	NUMERIC(18, 0)
,@ADD_AMOUNT	AS	NUMERIC(18, 0)
,@ADD_TAX		AS	NUMERIC(18, 0)
,@GOD_AMOUNT	AS	NUMERIC(18, 0)
,@GOD_TAX		AS	NUMERIC(18, 0)

,@BRGOD_AMOUNT	AS NUMERIC(18, 0)
,@BRGOD_TAX		AS NUMERIC(18, 0)

,@RISKSUF_AMOUNT AS NUMERIC(18,0)  -- 위험충당금
,@RISKSUF_TAX    AS NUMERIC(18,0)  -- 위험충당금

,@TOT_AMOUNT	AS	NUMERIC(18, 0)

,@BIGODESC		AS	NVARCHAR(100)

,@NO_REGIST		AS	NVARCHAR(10)

AS
BEGIN
	
	SET NOCOUNT ON;
	

	if @BRGOD_AMOUNT is null set @BRGOD_AMOUNT = 0
	if @BRGOD_TAX is null set @BRGOD_TAX = 0
	if @RISKSUF_AMOUNT is null set @RISKSUF_AMOUNT = 0
	if @RISKSUF_TAX is null set @RISKSUF_TAX = 0
	if @TOT_AMOUNT is null set @TOT_AMOUNT = 0
    if @GOD_AMOUNT is null set @GOD_AMOUNT = 0
	if @GOD_TAX is null set @GOD_TAX=0

	IF @MOD = 'I'
	BEGIN
		IF NOT EXISTS	(
						SELECT	1
						FROM	FAV5_PREMIUM_SECOND_PAY
						WHERE	ACCYYMM = @ACCYYMM
						AND		CD_BRANCH = @CD_BRANCH
						AND		NO_EMP = @NO_EMP
						)
		BEGIN
			INSERT INTO FAV5_PREMIUM_SECOND_PAY	
					(	ACCYYMM
					,	CD_BRANCH
					,	NO_EMP
					,	NM_KORNAME
					,	NO_RES

					,	ACC_AMOUNT
					,	ACC_TAX
					,   RISKSUF_AMOUNT
					,   RISKSUF_TAX
					,	ADD_NOTAX
					,	SND_AMOUNT
					,	ADD_AMOUNT
					,	ADD_TAX
					,	GOD_AMOUNT
					,	GOD_TAX

					, BRGOD_AMOUNT
					, BRGOD_TAX


					,	TOT_AMOUNT

					,	BIGODESC

					,	NO_REGIST
					,	DT_REGIST
					,	NO_MODIFY
					,	DT_MODIFY
					)
			VALUES	(	@ACCYYMM
					,	@CD_BRANCH
					,	@NO_EMP
					,	@NM_KORNAME
					,	@NO_RES

					,	@ACC_AMOUNT
					,	@ACC_TAX
					,   @RISKSUF_AMOUNT
					,   @RISKSUF_TAX
					,	@ADD_NOTAX
					,	@SND_AMOUNT
					,	@ADD_AMOUNT
					,	@ADD_TAX
					,	@GOD_AMOUNT
					,	@GOD_TAX

					,	 @BRGOD_AMOUNT
					,	 @BRGOD_TAX

					,	@TOT_AMOUNT

					,	@BIGODESC

					,	@NO_REGIST
					,	GETDATE()
					,	@NO_REGIST
					,	GETDATE()
					)
			;
		END
		ELSE
		BEGIN
			UPDATE	FAV5_PREMIUM_SECOND_PAY
			SET		ADD_AMOUNT		= @ADD_AMOUNT
			,		ADD_TAX			= @ADD_TAX
			,		GOD_AMOUNT		= @GOD_AMOUNT
			,		GOD_TAX			= @GOD_TAX
			,       RISKSUF_AMOUNT  = @RISKSUF_AMOUNT  -- 위험충당금
			,       RISKSUF_TAX     = @RISKSUF_TAX

			,		BRGOD_AMOUNT = @BRGOD_AMOUNT
			,		BRGOD_TAX = @BRGOD_TAX


			,		TOT_AMOUNT		= @TOT_AMOUNT

			,		BIGODESC		= @BIGODESC

			,		NO_MODIFY		= @NO_REGIST
			,		DT_MODIFY		= GETDATE()
			WHERE	ACCYYMM = @ACCYYMM
			AND		CD_BRANCH = @CD_BRANCH
			AND		NO_EMP = @NO_EMP
			;
		END
	END

	ELSE IF @MOD = 'U'
	BEGIN
		UPDATE	FAV5_PREMIUM_SECOND_PAY
		SET		ADD_AMOUNT		= @ADD_AMOUNT
		,		ADD_TAX			= @ADD_TAX
		,       RISKSUF_AMOUNT  = @RISKSUF_AMOUNT  -- 위험충당금
		,       RISKSUF_TAX     = @RISKSUF_TAX
		,		GOD_AMOUNT		= @GOD_AMOUNT
		,		GOD_TAX			= @GOD_TAX

		,		BRGOD_AMOUNT = @BRGOD_AMOUNT
		,		BRGOD_TAX = @BRGOD_TAX

		,		TOT_AMOUNT		= @TOT_AMOUNT

		,		BIGODESC		= @BIGODESC

		,		NO_MODIFY		= @NO_REGIST
		,		DT_MODIFY		= GETDATE()
		WHERE	ACCYYMM = @ACCYYMM
		AND		CD_BRANCH = @CD_BRANCH
		AND		NO_EMP = @NO_EMP
		;
	END

	ELSE IF  @MOD = 'D' 
	BEGIN
		DELETE
		FROM	FAV5_PREMIUM_SECOND_PAY
		WHERE	ACCYYMM = @ACCYYMM
		AND		CD_BRANCH = @CD_BRANCH
		AND		NO_EMP = @NO_EMP
		;
	END

END

