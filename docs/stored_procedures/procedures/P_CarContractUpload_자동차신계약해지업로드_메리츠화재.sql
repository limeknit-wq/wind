-- =============================================
-- Author:		오종민
-- Create date: 2016.10.27
-- Description:	업로드(자동차) - 메리츠화재 자동차 신계약(해지) 업로드 처리
-- =============================================
CREATE PROCEDURE [dbo].[P_CarContractUpload_자동차신계약해지업로드_메리츠화재](
	@처리구분			varchar(2)		= 'i'
	, @업적년월			varchar(6)		= ''
	, @보험사코드		varchar(10)		= ''
	, @증권번호			varchar(50)		= ''
	, @영수일자			varchar(50)		= ''
	, @일련번호			numeric(18, 0)	= 0
	, @해약금액			varchar(50)		= ''
	, @계약자명			varchar(80)		= ''
	, @차량번호			varchar(30)		= ''
	, @사용인명			varchar(50)		= ''
	, @사용인코드		varchar(20)		= ''
	, @등록사원코드		varchar(10)		= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n해약금액 numeric(18, 0)

	select @일련번호		= isnull(@일련번호, 0)

	select @영수일자		= isnull(@영수일자, '')
	select @영수일자		= replace(@영수일자, '-', '')
	select @영수일자		= replace(@영수일자, '/', '')
	select @영수일자		= replace(@영수일자, '.', '')
	select @영수일자		= left(@영수일자, 8)

	select @계약자명		= isnull(rtrim(ltrim(@계약자명)), '')

	select @n해약금액		= case when isnull(@해약금액, '')	<> '' then convert(numeric(18, 0), @해약금액)	else 0 end

	if @처리구분 = 'ad'
	begin
		delete	a
		from	계약_자동차신계약해지_메리츠화재 as a
		where	업적년월	= @업적년월
		and		보험사코드	= @보험사코드
	end -- end of if @구분 = 'ad'

	if @처리구분 = 'd'
	begin
		delete	a
		from	계약_자동차신계약해지_메리츠화재 as a
		where	업적년월	= @업적년월
		and		보험사코드	= @보험사코드
		and		증권번호	= @증권번호
		and		영수일자	= @영수일자
		and		일련번호	= @일련번호
	end -- end of if @구분 = 'd'

	if @처리구분 = 'i'
	begin
		if isnull(@증권번호, '') <> ''
		begin
			insert into 계약_자동차신계약해지_메리츠화재(업적년월, 보험사코드, 증권번호, 영수일자
						, 해약금액, 계약자명, 차량번호, 사용인명, 사용인코드
						, 등록사원코드, 수정사원코드)
			values		(@업적년월, @보험사코드, @증권번호, @영수일자
						, @n해약금액, @계약자명, @차량번호, @사용인명, @사용인코드
						, @등록사원코드, @등록사원코드)
		end
	end
END

