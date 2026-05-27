-- =============================================
-- Author:		S.H.J
-- Create date: 2016.05.13
-- Description:	원천징수 저장
-- =============================================
CREATE PROCEDURE [dbo].[P_FPWithholdingTaxPgm_FP원천징수용수수료_저장]
@MOD				AS NVARCHAR(2)
, @ACCYYMM			AS NVARCHAR(6)
, @CD_COMPANY		AS NVARCHAR(10)
, @WTHOLD_AMOUNT	AS NUMERIC(18,0)
, @TAX_AMOUNT		AS NUMERIC(18,0)

, @NO_REGIST		AS NVARCHAR(10)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	IF @MOD = 'I'
		BEGIN
		/* IF NOT EXISTS	(
							SELECT	1
							FROM	IS_WITHHOLDINGTAX_VER2
							WHERE	
							AND		
									)	*/


		INSERT INTO	IS_WITHHOLDINGTAX_VER2( 
					 ACCYYMM
					, CD_COMPANY
					, WTHOLD_AMOUNT
					, TAX_AMOUNT
					, NO_REGIST
					, DT_REGIST
					, NO_MODIFY
					, DT_MODIFY
		 ) VALUES ( 
					 @ACCYYMM
					, @CD_COMPANY
					, @WTHOLD_AMOUNT
					, @TAX_AMOUNT
					, @NO_REGIST
					, GETDATE()
					, @NO_REGIST
					, GETDATE()
		
		 ) 
		 END

	ELSE IF @MOD = 'U'
	BEGIN
		UPDATE	IS_WITHHOLDINGTAX_VER2
		SET		WTHOLD_AMOUNT	= @WTHOLD_AMOUNT
		,		TAX_AMOUNT		= @TAX_AMOUNT

		,		NO_MODIFY		= @NO_REGIST
		,		DT_MODIFY		= GETDATE()

		WHERE	ACCYYMM = @ACCYYMM
		AND		CD_COMPANY = @CD_COMPANY
	END

	ELSE IF @MOD = 'D'
		BEGIN
			DELETE FROM IS_WITHHOLDINGTAX_VER2
			WHERE		ACCYYMM		= @ACCYYMM
			AND			CD_COMPANY	= @CD_COMPANY
		END
END

