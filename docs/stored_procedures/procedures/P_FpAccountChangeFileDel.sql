-- =============================================
-- Author:		서정배
-- Create date: 2017-03-14
-- Description:	계좌 등록/변경 파일 삭제
-- =============================================
CREATE PROCEDURE [dbo].[P_FpAccountChangeFileDel]
	@SEQ		BIGINT = 0
AS
BEGIN
	SET NOCOUNT ON;

    DELETE FROM IS_FP_ACCOUNT_CHANGE_FILE WHERE SEQ = @SEQ
END
