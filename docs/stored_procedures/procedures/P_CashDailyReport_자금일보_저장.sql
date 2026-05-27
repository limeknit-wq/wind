-- =============================================
-- Author:		S.H.J
-- Create date: 2016.08.01
-- Description:	자금일보 조회

-- TAMS USP_CashDailyReport_Sel01 
-- =============================================
CREATE PROCEDURE [dbo].[P_CashDailyReport_자금일보_저장]
 @MOD				AS	NVARCHAR(1)
,@SEQNO				AS	BIGINT
,@DT_ENTRY			AS	NVARCHAR(8)
,@NM_SUMMARY		AS	NVARCHAR(30)
,@NM_ITEM			AS	NVARCHAR(30)
,@NM_CUSTOMER		AS	NVARCHAR(50)
,@IM_AMOUNT			AS	NUMERIC(18, 0)
,@EX_AMOUNT			AS	NUMERIC(18, 0)
,@BIGO				AS	NVARCHAR(50)
,@CD_ACC_D			AS	NVARCHAR(10)
,@CD_ACC_C			AS	NVARCHAR(10)

,@NO_REGIST			AS	NVARCHAR(10)


AS
BEGIN
	

	SET NOCOUNT ON;

	IF @MOD = 'I'
		BEGIN
			INSERT INTO FI_CASH_DAILY
					(	DT_ENTRY
					,	NM_SUMMARY
					,	NM_ITEM
					,	NM_CUSTOMER
					,	IM_AMOUNT
					,	EX_AMOUNT
					,	BIGO
					,	CD_ACC_D
					,	CD_ACC_C

					,	NO_REGIST
					,	DT_REGIST
					,	NO_MODIFY
					,	DT_MODIFY
					)
			VALUES	(	@DT_ENTRY
					,	@NM_SUMMARY
					,	@NM_ITEM
					,	@NM_CUSTOMER
					,	isnull(@IM_AMOUNT,0)
					,	isnull(@EX_AMOUNT,0)
					,	@BIGO
					,	@CD_ACC_D
					,	@CD_ACC_C

					,	@NO_REGIST
					,	GETDATE()
					,	@NO_REGIST
					,	GETDATE()
					)
			;
		END

	ELSE IF @MOD = 'U'
		BEGIN
			UPDATE	FI_CASH_DAILY
			SET		DT_ENTRY		= @DT_ENTRY
			,		NM_SUMMARY		= @NM_SUMMARY
			,		NM_ITEM			= @NM_ITEM
			,		NM_CUSTOMER		= @NM_CUSTOMER
			,		IM_AMOUNT		= isnull(@IM_AMOUNT,0)
			,		EX_AMOUNT		= isnull(@EX_AMOUNT,0)
			,		BIGO			= @BIGO
			,		CD_ACC_D		= @CD_ACC_D
			,		CD_ACC_C		= @CD_ACC_C

			,		NO_MODIFY		= @NO_REGIST
			,		DT_MODIFY		= GETDATE()
			WHERE	SEQNO = @SEQNO
			;
		END

	ELSE IF  @MOD = 'D' 
		BEGIN
			DELETE
			FROM	FI_CASH_DAILY
			WHERE	SEQNO = @SEQNO
			;
		END


END

