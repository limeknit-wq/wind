-- =============================================
-- Author:		오종민
-- Create date: 2016.10.19
-- Description:	업로드(자동차) - 흥국화재 자동차 수수료 업로드 처리

-- select * from 계약_자동차수수료_흥국화재 order by 일련번호
-- truncate table 계약_자동차수수료_흥국화재
-- =============================================
CREATE PROCEDURE [dbo].[P_CarContractUpload_자동차수수료업로드_흥국화재](
	@구분			varchar(2)		= 'i'
	, @업적년월		varchar(6)		= ''
	, @보험사코드	varchar(10)		= ''
	, @증권번호		varchar(50)		= ''
	, @영수일자		varchar(50)		= ''
	, @일련번호		numeric(18, 0)	= 0
	, @상품코드		varchar(20)		= ''
	, @상품명		varchar(100)	= ''
	, @회차			varchar(10)		= ''
	, @계약상태		varchar(10)		= ''
	, @납방			varchar(20)		= ''
	, @계약자명		varchar(80)		= ''
	, @보험료		varchar(50)		= ''
	, @모집수수료	varchar(50)		= ''
	, @성과수수료   varchar(50)		= ''
	, @차량번호		varchar(30)		= ''
	, @성과여부		varchar(20)		= ''
	, @사용인코드  	varchar(20)		= ''
	, @만기일자		varchar(50)		= ''
	, @등록사원코드	varchar(10)		= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n회차			int
		, @n보험료		numeric(18, 0)
		, @n모집수수료	numeric(18, 0)
		, @n성과수수료  numeric(18, 0)

	select @일련번호	= isnull(@일련번호, 0)

	select @영수일자	= isnull(@영수일자, '')
	select @영수일자	= replace(@영수일자, '-', '')
	select @영수일자	= replace(@영수일자, '/', '')
	select @영수일자	= replace(@영수일자, '.', '')
	select @영수일자	= left(@영수일자, 8)

	select @상품명		= isnull(rtrim(ltrim(@상품명)), '')
	select @계약자명	= isnull(rtrim(ltrim(@계약자명)), '')

	select @n회차		= case when isnull(@회차, '')		<> '' then convert(int, @회차)					else 0 end
	select @n보험료		= case when isnull(@보험료, '')		<> '' then convert(numeric(18, 0), @보험료)		else 0 end
	select @n모집수수료	= case when isnull(@모집수수료, '')	<> '' then convert(numeric(18, 0), @모집수수료)	else 0 end
	select @n성과수수료	= case when isnull(@성과수수료, '')	<> '' then convert(numeric(18, 0), @성과수수료)	else 0 end

	set @만기일자 = replace(@만기일자,'-','')


	if @구분 = 'ad'
	begin
		delete	a
		from	계약_자동차수수료_흥국화재 as a
		where	업적년월	= @업적년월
		and		보험사코드	= @보험사코드
	end -- end of if @구분 = 'ad'

	if @구분 = 'd'
	begin
		delete	a
		from	계약_자동차수수료_흥국화재 as a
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
			insert into 계약_자동차수수료_흥국화재(업적년월, 보험사코드, 증권번호, 영수일자
						, 상품코드, 상품명, 회차, 계약상태, 납방, 계약자명
						, 보험료, 모집수수료, 성과수수료, 차량번호, 성과여부, 사용인코드, 만기일자
						, 등록사원코드, 수정사원코드)
			values		(@업적년월, @보험사코드, @증권번호, @영수일자
						, @상품코드, @상품명, @n회차, @계약상태, @납방, @계약자명
						, @n보험료, @n모집수수료, @n성과수수료, @차량번호, @성과여부, @사용인코드, @만기일자
						, @등록사원코드, @등록사원코드)
		end
	end
END

