-- =============================================
-- Author:		서정배
-- Create date: 2017-03-16
-- Description:	계좌 등록/변경 파일 조회
-- exec P_FpAccountChangeFile_s 56
-- =============================================
CREATE PROCEDURE [dbo].[P_FpAccountChangeFile_s]
	@IDX		BIGINT = 0
AS
BEGIN
	SET NOCOUNT ON;

	SELECT		0	AS CHK
	,			SEQ
	,			IDX
	,			FILE_NAME
	,			FILE_URL
	,			FILE_SIZE
	,           BINFILE
	FROM		IS_FP_ACCOUNT_CHANGE_FILE
	WHERE		IDX		=	@IDX
END

