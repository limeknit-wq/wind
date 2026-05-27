-- =============================================
-- Author:		S.H.J
-- Create date: 2016.07.27
-- Description:	고객등록_계약정보 매칭

-- =============================================
CREATE PROCEDURE [dbo].[P_CustomerRegPgm_고객등록_계약정보_매칭]
@고객번호				AS BIGINT
,@보험사코드			AS NVARCHAR(10)
,@증권번호				AS NVARCHAR(20)
--,@계약일자				AS NVARCHAR(8)

AS
BEGIN

	SET NOCOUNT ON;


	UPDATE	계약마스터

	SET		계약자고객번호	= @고객번호
	
	WHERE	보험사코드		= @보험사코드
	AND		증권번호		= @증권번호
	--AND		계약일자		= @계약일자

END

