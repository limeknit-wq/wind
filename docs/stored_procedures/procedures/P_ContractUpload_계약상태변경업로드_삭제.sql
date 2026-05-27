-- =============================================
-- Author:		오종민
-- Create date: 2016.09.30
-- Description:	계약상태 업로드 삭제
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractUpload_계약상태변경업로드_삭제](
	@작업일자		varchar(8)	= ''
	, @보험사코드	varchar(50)	= ''
	, @증권번호		varchar(50)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	delete	a
	from	계약_계약상태업로드 as a
	where	작업일자	= @작업일자
	and		보험사코드	= @보험사코드
	and		증권번호	= @증권번호
END

