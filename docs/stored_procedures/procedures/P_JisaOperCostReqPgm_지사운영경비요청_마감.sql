-- =============================================
-- Author:		S.H.J
-- Create date: 2016.03.30
-- Description:	지사운영경비 요청 - 경비 신청 내역 마감
-- exec P_JisaOperCostReqPgm_지사운영경비요청_마감 'S','201510',null,'205541'
-- drop PROCEDURE P_JisaOperCostReqPgm_지사운영경비요청_마감
-- =============================================
CREATE PROCEDURE [dbo].[P_JisaOperCostReqPgm_지사운영경비요청_마감]
@ACCYYMM			AS	NVARCHAR(6)
,@YN_CLOSE			AS	NVARCHAR(1)

,@NO_REGIST			AS	NVARCHAR(10)

AS
BEGIN

	SET NOCOUNT ON;


	IF NOT EXISTS	(
				SELECT	1
				FROM	FI_EXPENSE_CLOSE
				WHERE	ACCYYMM = @ACCYYMM
				)
		INSERT INTO FI_EXPENSE_CLOSE
					(	ACCYYMM
					,	YN_CLOSE

					,	NO_MODIFY
					,	DT_MODIFY
					)
			VALUES	(	@ACCYYMM
					,	@YN_CLOSE

					,	@NO_REGIST
					,	GETDATE()
					)
	ELSE 
		UPDATE	FI_EXPENSE_CLOSE
		SET		YN_CLOSE	= @YN_CLOSE
		WHERE	ACCYYMM = @ACCYYMM

END

