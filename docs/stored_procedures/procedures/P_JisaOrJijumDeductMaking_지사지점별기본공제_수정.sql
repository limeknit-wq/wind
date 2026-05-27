-- =============================================
-- Author:		S.H.J
-- Create date: 2016.09.26
-- Description:	지사(지점별)기본공제 수정
-- =============================================
CREATE PROCEDURE [dbo].[P_JisaOrJijumDeductMaking_지사지점별기본공제_수정]
 @업적년월			AS NVARCHAR(6)
, @점포코드			AS NVARCHAR(10)
, @비고				AS NVARCHAR(100)

, @수정사원코드		AS NVARCHAR(10)
 
AS
BEGIN
	 
	SET NOCOUNT ON;
		

	UPDATE	지사공제_기본공제내역

	SET		비고			= @비고
	,		수정사원코드	= @수정사원코드
	,		수정일자		= GETDATE()

	WHERE	업적년월		= @업적년월
	AND		점포코드		= @점포코드


END

