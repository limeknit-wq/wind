-- =============================================
-- Author:		서정배
-- Create date: 2017-03-14
-- Description:	계좌 등록/변경 파일 업로드
-- =============================================
CREATE PROCEDURE [dbo].[P_FpAccountChangeFile_iu]
@IDX		BIGINT = 0,
@FILE_NAME	VARCHAR(200) = '',
@FILE_URL	VARCHAR(200) = '',
@FILE_SIZE	INT = 0,
@BINFILE	NVARCHAR(MAX)
AS
BEGIN
	SET NOCOUNT ON;

	INSERT INTO IS_FP_ACCOUNT_CHANGE_FILE (
		IDX, FILE_NAME, FILE_URL, FILE_SIZE, BINFILE, REG_DATE
	) VALUES (
		@IDX, @FILE_NAME, @FILE_URL, @FILE_SIZE, CONVERT(VARBINARY(MAX), @BINFILE), GETDATE()
	)
END
