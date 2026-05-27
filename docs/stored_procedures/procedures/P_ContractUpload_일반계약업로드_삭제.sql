-- =============================================
-- Author:		오종민
-- Create date: 2016.06.16
-- Description:	일반 계약 업로드 삭제
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractUpload_일반계약업로드_삭제](
	@계약구분		varchar(50)		= ''
	, @보험사코드	varchar(50)		= ''
	, @증권번호		varchar(50)		= ''
	, @업로드구분	varchar(50)		= ''
	, @영수일자		varchar(8)		= ''
	, @원보험료		numeric(18, 0)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

    if @계약구분 = '2'
	begin
		delete	a
		from	계약_일반계약업로드 a
		where	보험사코드	= @보험사코드
		and		증권번호	= @증권번호
		and		업로드구분	= @업로드구분
		and		영수일자	= @영수일자
		and		원보험료	= @원보험료
	end
END

