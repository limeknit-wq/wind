-- =============================================
-- Author:	서정배
-- Create date: 2017.01.17
-- Description:	주식보관증 저장
-- =============================================
CREATE PROCEDURE [dbo].[P_StockClaimtag_주식보관증_저장]
  @MOD				AS VARCHAR(2)
, @REG_DATE			AS NVARCHAR(8)
, @SEQNO			AS BIGINT
, @NO_EMP			AS NVARCHAR(10)
, @NM_KORNAME			AS NVARCHAR(30)
, @NO_RES			AS NVARCHAR(15)
, @ADDR				AS NVARCHAR(200)
, @STC_DANGA			AS NUMERIC(18, 0)
, @STC_QTY			AS NUMERIC(18, 0)
, @STC_AMOUNT			AS NUMERIC(18, 0)
, @NO_REGIST			AS NVARCHAR(10)

AS
BEGIN
	
	SET NOCOUNT ON;

	IF @MOD = 'IU'
    BEGIN
		IF NOT EXISTS	(
				SELECT	1
				FROM	FI_STOCK_CLAIMTAG
				WHERE   REG_DATE = @REG_DATE
				AND	SEQNO = @SEQNO
			)

		BEGIN
			INSERT INTO FI_STOCK_CLAIMTAG
						(   REG_DATE
						,	NO_EMP    
						,	NM_KORNAME
						,	NO_RES    
						,	ADDR      
						,	STC_DANGA 
						,	STC_QTY   
						,	STC_AMOUNT
						,	NO_REGIST 
						,	DT_REGIST 
						,	NO_MODIFY 
						,	DT_MODIFY 
						)
			VALUES 
						( @REG_DATE
						,	@NO_EMP    
						,	@NM_KORNAME
						,	@NO_RES    
						,	@ADDR      
						,	@STC_DANGA 
						,	@STC_QTY   
						,	@STC_DANGA*@STC_QTY
						,	@NO_REGIST
						,	GETDATE()
						,	@NO_REGIST
						,	GETDATE()
					)
		END
		ELSE 
		BEGIN
			UPDATE  FI_STOCK_CLAIMTAG
			SET     NO_EMP		= @NO_EMP
			,	NM_KORNAME	= @NM_KORNAME
			,	NO_RES		= @NO_RES
			,	ADDR		= @ADDR
			,	STC_DANGA	= @STC_DANGA
			,	STC_QTY		= @STC_QTY
			,	STC_AMOUNT	= @STC_DANGA*@STC_QTY
			,	NO_MODIFY       = @NO_REGIST
			,	DT_MODIFY       = GETDATE()
			WHERE   REG_DATE = @REG_DATE
			AND	SEQNO = @SEQNO
		END
    END

    ELSE IF  @MOD = 'D'
    BEGIN
        DELETE	
		FROM	FI_STOCK_CLAIMTAG
		WHERE   REG_DATE = @REG_DATE
		AND	SEQNO = @SEQNO
        ;
    END

END

