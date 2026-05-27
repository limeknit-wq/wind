-- =============================================
-- Author: 서정배
-- Create date: 2017-03-14
-- Description:	계좌 등록/변경 삭제
-- =============================================
CREATE PROCEDURE [dbo].[P_FpAccountChange_d]
@IDX			BIGINT = 0
AS
BEGIN
	SET NOCOUNT ON;

	UPDATE IS_FP_ACCOUNT_CHANGE
	SET	STATUS_CD	= '9'
	WHERE	IDX		= @IDX
END
