-- =============================================
-- Author:		S.H.J
-- Create date: 2017.01.10
-- Description:	주식매매계약서 저장
-- =============================================
CREATE PROCEDURE [dbo].[P_StockTradeContractPrint_주식매매계약서_저장]
@MOD				AS VARCHAR(2)
, @REG_DATE			AS NVARCHAR(8)
, @SEQNO			AS BIGINT
, @SEL_NO_EMP		AS NVARCHAR(10)
, @SEL_NM_KORNAME	AS NVARCHAR(30)
, @SEL_NO_RES		AS NVARCHAR(15)
, @SEL_ADDR			AS NVARCHAR(200)
, @BUY_NO_EMP		AS NVARCHAR(10)
, @BUY_NM_KORNAME	AS NVARCHAR(30)
, @BUY_NO_RES		AS NVARCHAR(15)
, @BUY_ADDR			AS NVARCHAR(200)
, @STC_DANGA		AS NUMERIC(18, 0)
, @STC_QTY			AS NUMERIC(18, 0)
, @STC_AMOUNT		AS NUMERIC(18, 0)

, @NO_REGIST		AS NVARCHAR(10)

AS
BEGIN
	
	SET NOCOUNT ON;

	IF @MOD = 'IU'
    BEGIN
		IF NOT EXISTS	(
				SELECT	1
				FROM	FI_STOCKTRADE_PRINT
				WHERE   REG_DATE = @REG_DATE
				AND		SEQNO = @SEQNO
			)

		BEGIN
			INSERT INTO FI_STOCKTRADE_PRINT
						(   REG_DATE
						,	SEL_NO_EMP
						,	SEL_NM_KORNAME
						,	SEL_NO_RES
						,	SEL_ADDR
						,	BUY_NO_EMP
						,	BUY_NM_KORNAME
						,	BUY_NO_RES
						,	BUY_ADDR
						,	STC_DANGA
						,	STC_QTY
						,	STC_AMOUNT

						,   NO_REGIST
						,   DT_REGIST
						,   NO_MODIFY
						,   DT_MODIFY
						)
			VALUES  (   @REG_DATE
					,	@SEL_NO_EMP
					,	@SEL_NM_KORNAME
					,	@SEL_NO_RES
					,	@SEL_ADDR
					,	@BUY_NO_EMP
					,	@BUY_NM_KORNAME
					,	@BUY_NO_RES
					,	@BUY_ADDR
					,	@STC_DANGA
					,	@STC_QTY
					,	@STC_DANGA*@STC_QTY

					,   @NO_REGIST
					,   GETDATE()
					,   @NO_REGIST
					,   GETDATE()
					)
		END
		ELSE 
		BEGIN
			UPDATE  FI_STOCKTRADE_PRINT
			SET     SEL_NO_EMP		= @SEL_NO_EMP
			,		SEL_NM_KORNAME	= @SEL_NM_KORNAME
			,		SEL_NO_RES		= @SEL_NO_RES
			,		SEL_ADDR		= @SEL_ADDR

			,		BUY_NO_EMP		= @BUY_NO_EMP
			,		BUY_NM_KORNAME	= @BUY_NM_KORNAME
			,		BUY_NO_RES		= @BUY_NO_RES
			,		BUY_ADDR		= @BUY_ADDR
			,		STC_DANGA		= @STC_DANGA
			,		STC_QTY			= @STC_QTY
			,		STC_AMOUNT		= @STC_DANGA*@STC_QTY

			,       NO_MODIFY       = @NO_REGIST
			,       DT_MODIFY       = GETDATE()
			
			WHERE   REG_DATE = @REG_DATE
			AND		SEQNO = @SEQNO
		END
    END

    ELSE IF  @MOD = 'D'
    BEGIN
        DELETE	
		FROM	FI_STOCKTRADE_PRINT
		WHERE   REG_DATE = @REG_DATE
		AND		SEQNO = @SEQNO
        ;
    END

END

