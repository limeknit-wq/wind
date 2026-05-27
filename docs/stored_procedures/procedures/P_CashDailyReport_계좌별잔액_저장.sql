-- =============================================
-- Author:		S.H.J
-- Create date: 2016.08.01
-- Description:	계좌별잔액_저장

-- TAMS USP_CashDailyReport_Sel01 
-- =============================================
CREATE PROCEDURE [dbo].[P_CashDailyReport_계좌별잔액_저장]
 @MOD				AS	NVARCHAR(1)
,@DT_ENTRY			AS	NVARCHAR(8)
,@ACCOUNTNUM		AS	NVARCHAR(20)
,@BANKNAME			AS	NVARCHAR(30)
,@DEPOSIT_KIND		AS	NVARCHAR(20)
,@PRE_BALANCE		AS	NUMERIC(18, 0)
,@IM_AMOUNT			AS	NUMERIC(18, 0)
,@EX_AMOUNT			AS	NUMERIC(18, 0)
,@CUR_BALANCE		AS	NUMERIC(18, 0)

,@NO_REGIST			AS	NVARCHAR(10)


AS
BEGIN
	
	SET NOCOUNT ON;

	IF @MOD = 'I' OR @MOD = 'U'
		BEGIN
			IF EXISTS	(
						SELECT	1
						FROM	FI_BANKBOOK_BALANCE
						WHERE	DT_ENTRY = @DT_ENTRY
						AND		ACCOUNTNUM = @ACCOUNTNUM
						)
				UPDATE FI_BANKBOOK_BALANCE
				SET		BANKNAME		= @BANKNAME
				,		DEPOSIT_KIND	= @DEPOSIT_KIND
				,		PRE_BALANCE		= @PRE_BALANCE
				,		IM_AMOUNT		= @IM_AMOUNT
				,		EX_AMOUNT		= @EX_AMOUNT
				,		CUR_BALANCE		= @CUR_BALANCE

				,		NO_MODIFY		= @NO_REGIST
				,		DT_MODIFY		= GETDATE()
				WHERE	DT_ENTRY = @DT_ENTRY
				AND		ACCOUNTNUM = @ACCOUNTNUM
				;
			ELSE
				INSERT INTO FI_BANKBOOK_BALANCE
						(	DT_ENTRY
						,	ACCOUNTNUM
						,	BANKNAME
						,	DEPOSIT_KIND
						,	PRE_BALANCE
						,	IM_AMOUNT
						,	EX_AMOUNT
						,	CUR_BALANCE

						,	NO_REGIST
						,	DT_REGIST
						,	NO_MODIFY
						,	DT_MODIFY
						)
				VALUES	(	@DT_ENTRY
						,	@ACCOUNTNUM
						,	@BANKNAME
						,	@DEPOSIT_KIND
						,	@PRE_BALANCE
						,	@IM_AMOUNT
						,	@EX_AMOUNT
						,	@CUR_BALANCE

						,	@NO_REGIST
						,	GETDATE()
						,	@NO_REGIST
						,	GETDATE()
						)
				;
		END

	ELSE IF  @MOD = 'D' 
		BEGIN
			DELETE
			FROM	FI_BANKBOOK_BALANCE
			WHERE	DT_ENTRY = @DT_ENTRY
			AND		ACCOUNTNUM = @ACCOUNTNUM
			;
		END


END

