-- =============================================
-- Author:		오종민
-- Create date: 2016.09.22
-- Description:	계약업로드(자동차) - 자동차 신계약 업로드 개별 수정 및 삭제
-- =============================================
CREATE PROCEDURE [dbo].[P_CarContractUpload_자동차신계약업로드](
	@구분				AS varchar(2)			= ''
	, @업적년월			AS varchar(6)			= ''
	, @보험사코드		AS varchar(10)			= ''
	, @증권번호			AS varchar(20)			= ''
	, @영수일자			AS varchar(8)			= ''
	, @OLD_영수일자		AS varchar(8)			= ''
	, @일련번호			AS numeric(18, 0)		= 0	
	, @모집사용인코드	AS VARCHAR(20)			= ''
	, @물건구분			AS VARCHAR(50)			= ''
	, @보험료			AS NUMERIC(18, 0)		= 0	
	, @처리구분			AS varchar(10)			= ''
	, @처리사유			AS varchar(500)			= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	if @구분 = 'i'
	begin
		update	a
		set		영수일자			= @영수일자
		        , 보험료            = @보험료
				, 모집사용인코드	= @모집사용인코드
				, 물건구분			= @물건구분
				, 처리구분			= @처리구분
				, 처리사유			= @처리사유
				
		from	계약_자동차신계약업로드 as a
		where	업적년월	= @업적년월
		and		보험사코드	= @보험사코드
		and		증권번호	= @증권번호
		and		영수일자	= @OLD_영수일자
		and		일련번호	= @일련번호
	end

	if @구분 = 'd'
	begin
		delete	a
		from	계약_자동차신계약업로드 as a
		where	업적년월	= @업적년월
		and		보험사코드	= @보험사코드
		and		증권번호	= @증권번호
		and		영수일자	= @영수일자
		and		일련번호	= @일련번호
	end -- end of if @구분 : d
END

