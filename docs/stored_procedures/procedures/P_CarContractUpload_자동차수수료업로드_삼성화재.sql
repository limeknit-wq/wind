-- =============================================
-- Author:		오종민
-- Create date: 2016.10.19
-- Description:	업로드(자동차) - 삼성화재 자동차 수수료 업로드 처리

-- select * from 계약_자동차수수료_삼성화재 order by 일련번호
-- truncate table 계약_자동차수수료_삼성화재
-- =============================================
CREATE PROCEDURE [dbo].[P_CarContractUpload_자동차수수료업로드_삼성화재](
	@구분			varchar(2)		= 'i'
	, @업적년월		varchar(6)		= ''
	, @보험사코드	varchar(10)		= ''
	, @증권번호		varchar(50)		= ''
	, @영수일자		varchar(50)		= ''
	, @일련번호		numeric(18, 0)	= 0
	, @상품명		varchar(100)	= ''
	, @계약자명		varchar(80)		= ''
	, @납회			varchar(10)		= ''
	, @보험료		varchar(50)		= ''
	, @자보성과		varchar(50)		= ''
	, @책임보험료	varchar(50)		= ''
	, @커미션계		varchar(50)		= ''
	, @금종			varchar(10)		= ''
	, @피보험자명	varchar(80)		= ''
	, @차량번호		varchar(30)		= ''
	, @차종			varchar(100)	= ''
	, @납입방법		varchar(20)		= ''
	, @상품코드		varchar(20)		= ''
	, @사용인명		varchar(50)		= ''
	, @사용인코드	varchar(20)		= ''
	, @보험개시일자	varchar(50)		= ''
	, @보험종기일자	varchar(50)		= ''
	, @관련번호		varchar(10)		= ''
	, @등록사원코드	varchar(10)		= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n납회			int
		, @n보험료		numeric(18, 0)
		, @n자보성과	numeric(18, 0)
		, @n책임보험료	numeric(18, 0)
		, @n커미션계	numeric(18, 0)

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
	select @피보험자명		= isnull(rtrim(ltrim(@피보험자명)), '')

	select @n납회			= case when isnull(@납회, '')		<> '' then convert(int, @납회)					else 0 end
	select @n보험료			= case when isnull(@보험료, '')		<> '' then convert(numeric(18, 0), @보험료)		else 0 end
	select @n자보성과		= case when isnull(@자보성과, '')	<> '' then convert(numeric(18, 0), @자보성과)	else 0 end
	select @n책임보험료		= case when isnull(@책임보험료, '')	<> '' then convert(numeric(18, 0), @책임보험료)	else 0 end
	select @n커미션계		= case when isnull(@커미션계, '')	<> '' then convert(numeric(18, 0), @커미션계)	else 0 end

	if @구분 = 'ad'
	begin
		delete	a
		from	계약_자동차수수료_삼성화재 as a
		where	업적년월	= @업적년월
		and		보험사코드	= @보험사코드
	end -- end of if @구분 = 'ad'

	if @구분 = 'd'
	begin
		delete	a
		from	계약_자동차수수료_삼성화재 as a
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
			insert into 계약_자동차수수료_삼성화재(업적년월, 보험사코드, 증권번호, 영수일자
						, 상품명, 계약자명, 납회, 보험료, 자보성과, 책임보험료, 커미션계, 금종, 피보험자명
						, 차량번호, 차종, 납입방법, 상품코드, 사용인명, 사용인코드, 보험개시일자, 보험종기일자
						, 관련번호
						, 등록사원코드, 수정사원코드)
			values		(@업적년월, @보험사코드, @증권번호, @영수일자
						, @상품명, @계약자명, @n납회, @n보험료, @n자보성과, @n책임보험료, @n커미션계, @금종, @피보험자명
						, @차량번호, @차종, @납입방법, @상품코드, @사용인명, @사용인코드, @보험개시일자, @보험종기일자
						, @관련번호
						, @등록사원코드, @등록사원코드)
		end
	end
END

