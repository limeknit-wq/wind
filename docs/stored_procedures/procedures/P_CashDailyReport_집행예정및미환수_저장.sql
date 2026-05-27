-- =============================================
-- Author:		S.H.J
-- Create date: 2016.08.01
-- Description:	계좌별잔액_저장

-- TAMS USP_CashDailyReport_Sel01 
-- =============================================
CREATE PROCEDURE [dbo].[P_CashDailyReport_집행예정및미환수_저장]
 @MOD				AS	NVARCHAR(1)
,@SEQNO				AS	BIGINT
,@DT_ENTRY			AS	NVARCHAR(8)
,@NM_SUMMARY		AS	NVARCHAR(30)
,@NM_CUSTOMER		AS	NVARCHAR(50)
,@IM_EXPECT			AS	NUMERIC(18, 0)
,@EX_EXPECT			AS	NUMERIC(18, 0)
,@YN_FINISH			AS	NVARCHAR(1)
,@BIGO				AS	NVARCHAR(50)

,@NO_REGIST			AS	NVARCHAR(10)


AS
BEGIN
	
	SET NOCOUNT ON;

	IF @MOD = 'I'
		BEGIN
			INSERT INTO FI_BE_EXPECTED
					(	DT_ENTRY
					,	NM_SUMMARY
					,	NM_CUSTOMER
					,	IM_EXPECT
					,	EX_EXPECT
					,	YN_FINISH
					,	BIGO

					,	NO_REGIST
					,	DT_REGIST
					,	NO_MODIFY
					,	DT_MODIFY
					)
			VALUES	(	@DT_ENTRY
					,	@NM_SUMMARY
					,	@NM_CUSTOMER
					,	@IM_EXPECT
					,	@EX_EXPECT
					,	@YN_FINISH
					,	@BIGO

					,	@NO_REGIST
					,	GETDATE()
					,	@NO_REGIST
					,	GETDATE()
					)
			;
		END

	ELSE IF @MOD = 'U'
		BEGIN
			UPDATE	FI_BE_EXPECTED
			SET		DT_ENTRY		= @DT_ENTRY
			,		NM_SUMMARY		= @NM_SUMMARY
			,		NM_CUSTOMER		= @NM_CUSTOMER
			,		IM_EXPECT		= @IM_EXPECT
			,		EX_EXPECT		= @EX_EXPECT
			,		YN_FINISH		= @YN_FINISH
			,		BIGO			= @BIGO

			,		NO_MODIFY		= @NO_REGIST
			,		DT_MODIFY		= GETDATE()
			WHERE	SEQNO = @SEQNO
			;
		END

	ELSE IF  @MOD = 'D' 
		BEGIN
			DELETE
			FROM	FI_BE_EXPECTED
			WHERE	SEQNO = @SEQNO
			;
		END


END

