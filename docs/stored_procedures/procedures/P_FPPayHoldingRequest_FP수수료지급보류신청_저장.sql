-- =============================================
-- Author:		S.H.J
-- Create date: 2016.05.02
-- Description:	FP수수료지급보류신청_저장
-- =============================================
CREATE PROCEDURE [dbo].[P_FPPayHoldingRequest_FP수수료지급보류신청_저장]
 @MOD				AS	NVARCHAR(1)
,@ACCYYMM			AS	NVARCHAR(6)
,@CD_BRANCH			AS	NVARCHAR(10)
,@NO_EMP			AS	NVARCHAR(10)
,@NM_KORNAME		AS	NVARCHAR(30)
,@HOLD_REASON		AS	NVARCHAR(100)
,@CD_APPROVE		AS	NVARCHAR(10)
,@ID_APPROVE		AS	NVARCHAR(10)
,@CANCEL_REASON		AS	NVARCHAR(100)
,@AFTER_RESULT		AS	NVARCHAR(100)

,@NO_REGIST			AS	NVARCHAR(10)
AS
BEGIN
	
	SET NOCOUNT ON;

    IF NOT EXISTS	(
						SELECT	1
						FROM	FAV5_ACCOUNT_HOLDING
						WHERE	ACCYYMM = @ACCYYMM
						AND		CD_BRANCH = @CD_BRANCH
						AND		NO_EMP = @NO_EMP
						)
		INSERT INTO FAV5_ACCOUNT_HOLDING	
					(	ACCYYMM
					,	CD_BRANCH
					,	NO_EMP
					,	NM_KORNAME
					
					,	HOLD_REASON
					,	CD_APPROVE
					,	ID_APPROVE
					,	CANCEL_REASON
					,	AFTER_RESULT

					,	NO_REGIST
					,	DT_REGIST
					,	NO_MODIFY
					,	DT_MODIFY
					)
			VALUES	(	@ACCYYMM
					,	@CD_BRANCH
					,	@NO_EMP
					,	@NM_KORNAME
					
					,	@HOLD_REASON
					,	@CD_APPROVE
					,	@ID_APPROVE
					,	@CANCEL_REASON
					,	@AFTER_RESULT

					,	@NO_REGIST
					,	GETDATE()
					,	@NO_REGIST
					,	GETDATE()
					)
	ElSE
		UPDATE	FAV5_ACCOUNT_HOLDING
		SET		NM_KORNAME		= @NM_KORNAME
		,		HOLD_REASON		= @HOLD_REASON
		,		CD_APPROVE		= @CD_APPROVE
		,		ID_APPROVE		= @ID_APPROVE
		,		CANCEL_REASON	= @CANCEL_REASON
		,		AFTER_RESULT	= @AFTER_RESULT

		,		NO_MODIFY		= @NO_REGIST
		,		DT_MODIFY		= GETDATE()
		WHERE	ACCYYMM = @ACCYYMM
		AND		CD_BRANCH = @CD_BRANCH
		AND		NO_EMP = @NO_EMP


	IF  @MOD = 'D' 
	BEGIN
		DELETE
		FROM	FAV5_ACCOUNT_HOLDING
		WHERE	ACCYYMM = @ACCYYMM
		AND		CD_BRANCH = @CD_BRANCH
		AND		NO_EMP = @NO_EMP
	END

END

