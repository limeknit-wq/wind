-- =============================================
-- Author:		오종민
-- Create date: 2016.10.19
-- Description:	업로드(자동차) - 메리츠화재 자동차 수수료 업로드 처리

-- select * from 계약_자동차수수료_메리츠화재 order by 일련번호
-- truncate table 계약_자동차수수료_메리츠화재
-- =============================================
CREATE PROCEDURE [dbo].[P_CarContractUpload_자동차수수료업로드_메리츠화재](
	@구분				varchar(2)		= 'i'
	, @업적년월			varchar(6)		= ''
	, @보험사코드		varchar(10)		= ''
	, @증권번호			varchar(50)		= ''
	, @영수일자			varchar(50)		= ''
	, @일련번호			numeric(18, 0)	= 0
	, @차량번호			varchar(30)		= ''
	, @상품명			varchar(100)	= ''
	, @계약자명			varchar(80)		= ''
	, @보험료			varchar(50)		= ''
	, @지급액			varchar(50)		= ''
	, @리스크등급		varchar(1)		= ''
	, @아메바등급		varchar(1)		= ''
	, @용도구분			varchar(10)		= ''
	, @공동물건			varchar(10)		= ''
	, @행복나눔특약		varchar(1)		= ''
	, @고위험물건구분	varchar(20)		= ''
	, @수납종류코드		varchar(20)		= ''
	, @납입주기			varchar(50)		= ''
	, @배서내용			varchar(100)	= ''
	, @보험개시일자		varchar(50)		= ''
	, @보험종기일자		varchar(50)		= ''
	, @사용인코드		varchar(20)		= ''
	, @사용인명			varchar(50)		= ''
	, @등록사원코드		varchar(10)		= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n보험료	numeric(18, 0)
		, @n지급액	numeric(18, 0)

	select @일련번호		= isnull(@일련번호, 0)

	select @영수일자		= isnull(@영수일자, '')
	select @영수일자		= replace(@영수일자, '-', '')
	select @영수일자		= replace(@영수일자, '/', '')
	select @영수일자		= replace(@영수일자, '.', '')
	select @영수일자		= left(@영수일자, 8)

	select @보험개시일자	= isnull(@보험개시일자, '')
	select @보험개시일자	= replace(@보험개시일자, '-', '')
	select @보험개시일자	= replace(@보험개시일자, '/', '')
	select @보험개시일자	= replace(@보험개시일자, '.', '')
	select @보험개시일자	= left(@보험개시일자, 8)

	select @보험종기일자	= isnull(@보험종기일자, '')
	select @보험종기일자	= replace(@보험종기일자, '-', '')
	select @보험종기일자	= replace(@보험종기일자, '/', '')
	select @보험종기일자	= replace(@보험종기일자, '.', '')
	select @보험종기일자	= left(@보험종기일자, 8)

	select @상품명			= isnull(rtrim(ltrim(@상품명)), '')
	select @계약자명		= isnull(rtrim(ltrim(@계약자명)), '')

	select @n보험료			= case when isnull(@보험료, '')	<> '' then convert(numeric(18, 0), @보험료)	else 0 end
	select @n지급액			= case when isnull(@지급액, '')	<> '' then convert(numeric(18, 0), @지급액)	else 0 end

	if @구분 = 'ad'
	begin
		delete	a
		from	계약_자동차수수료_메리츠화재 as a
		where	업적년월	= @업적년월
		and		보험사코드	= @보험사코드
	end -- end of if @구분 = 'ad'

	if @구분 = 'd'
	begin
		delete	a
		from	계약_자동차수수료_메리츠화재 as a
		where	업적년월	= @업적년월
		and		보험사코드	= @보험사코드
		and		증권번호	= @증권번호
		and		영수일자	= @영수일자
		and		일련번호	= @일련번호
	end -- end of if @구분 = 'd'

	if @구분 = 'i'
	begin
		if isnull(@증권번호, '') <> ''
		begin
			insert into 계약_자동차수수료_메리츠화재(업적년월, 보험사코드, 증권번호, 영수일자
						, 차량번호, 상품명, 계약자명, 보험료, 지급액, 리스크등급, 아메바등급
						, 용도구분, 공동물건, 행복나눔특약, 고위험물건구분, 수납종류코드, 납입주기
						, 보험개시일자, 보험종기일자, 사용인코드, 사용인명
						, 등록사원코드, 수정사원코드)
			values		(@업적년월, @보험사코드, @증권번호, @영수일자
						, @차량번호, @상품명, @계약자명, @n보험료, @n지급액, @리스크등급, @아메바등급
						, @용도구분, @공동물건, @행복나눔특약, @고위험물건구분, @수납종류코드, @납입주기
						, @보험개시일자, @보험종기일자, @사용인코드, @사용인명
						, @등록사원코드, @등록사원코드)
		end
	end
END

