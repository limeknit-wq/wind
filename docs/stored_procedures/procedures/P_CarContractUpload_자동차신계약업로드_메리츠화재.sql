-- =============================================
-- Author:		오종민
-- Create date: 2016.10.19
-- Description:	업로드(자동차) - 메리츠화재 자동차 신계약 업로드 처리

-- select * from 계약_자동차신계약_메리츠화재 order by 일련번호
-- truncate table 계약_자동차신계약_메리츠화재
-- =============================================
CREATE PROCEDURE [dbo].[P_CarContractUpload_자동차신계약업로드_메리츠화재](
	@처리구분			varchar(2)		= 'i'
	, @업적년월			varchar(6)		= ''
	, @보험사코드		varchar(10)		= ''
	, @증권번호			varchar(50)		= ''
	, @영수일자			varchar(50)		= ''
	, @일련번호			numeric(18, 0)	= 0
	, @보험료			varchar(50)		= ''
	, @상품명           varchar(100)    = ''
	, @납입주기			varchar(50)		= ''
	, @횟수				varchar(10)		= ''
	, @수금방법			varchar(20)		= ''
	, @영수				varchar(30)		= ''
	, @계약자명			varchar(80)		= ''
	, @차량번호			varchar(30)		= ''
	, @입력일			varchar(50)		= ''
	, @리스크등급		varchar(20)		= ''
	, @사용인코드		varchar(20)		= ''
	, @사용인명			varchar(50)		= ''
	, @등록사원코드		varchar(10)		= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n보험료	numeric(18, 0)
		, @n횟수	int

	select @일련번호		= isnull(@일련번호, 0)

	select @영수일자		= isnull(@영수일자, '')
	select @영수일자		= replace(@영수일자, '-', '')
	select @영수일자		= replace(@영수일자, '/', '')
	select @영수일자		= replace(@영수일자, '.', '')
	select @영수일자		= left(@영수일자, 8)

	select @입력일			= isnull(@입력일, '')
	select @입력일			= replace(@입력일, '-', '')
	select @입력일			= replace(@입력일, '/', '')
	select @입력일			= replace(@입력일, '.', '')
	select @입력일			= left(@입력일, 8)

	select @계약자명		= isnull(rtrim(ltrim(@계약자명)), '')

	select @n보험료			= case when isnull(@보험료, '')	<> '' then convert(numeric(18, 0), @보험료)	else 0 end
	select @n횟수			= case when isnull(@횟수, '')	<> '' then convert(int, @횟수)				else 0 end

	if @처리구분 = 'ad'
	begin
		delete	a
		from	계약_자동차신계약_메리츠화재 as a
		where	업적년월	= @업적년월
		and		보험사코드	= @보험사코드
	end -- end of if @구분 = 'ad'

	if @처리구분 = 'd'
	begin
		delete	a
		from	계약_자동차신계약_메리츠화재 as a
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
			insert into 계약_자동차신계약_메리츠화재(업적년월, 보험사코드, 증권번호, 영수일자
						, 보험료, 상품명, 납입주기, 횟수, 수금방법, 영수, 계약자명, 차량번호, 입력일, 리스크등급, 사용인코드, 사용인명
						, 등록사원코드, 수정사원코드)
			values		(@업적년월, @보험사코드, @증권번호, @영수일자
						, @n보험료, @상품명,  @납입주기, @n횟수, @수금방법, @영수, @계약자명, @차량번호, @입력일, @리스크등급, @사용인코드, @사용인명
						, @등록사원코드, @등록사원코드)
		end
	end
END
