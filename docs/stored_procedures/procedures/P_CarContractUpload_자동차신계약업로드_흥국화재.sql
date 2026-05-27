-- =============================================
-- Author:		오종민
-- Create date: 2016.10.19
-- Description:	업로드(자동차) - 흥국화재 자동차 신계약 업로드 처리

-- select * from 계약_자동차신계약_흥국화재 order by 일련번호
-- truncate table 계약_자동차신계약_흥국화재
-- =============================================
CREATE PROCEDURE [dbo].[P_CarContractUpload_자동차신계약업로드_흥국화재](
	@처리구분			varchar(2)		= 'i'
	, @업적년월			varchar(6)		= ''
	, @보험사코드		varchar(10)		= ''
	, @증권번호			varchar(50)		= ''
	, @영수일자			varchar(50)		= ''
	, @일련번호			numeric(18, 0)	= 0
	, @상품코드			varchar(20)		= ''
	, @상품명			varchar(100)	= ''
	, @회차				varchar(10)		= ''
	, @계약자명			varchar(80)		= ''
	, @피보험자명		varchar(80)		= ''
	, @상태				varchar(50)		= ''
	, @납입방법			varchar(50)		= ''
	, @물건구분			varchar(30)		= ''
	, @대상				varchar(30)		= ''
	, @보험료			varchar(50)		= ''
	, @사용인코드		varchar(20)		= ''
	, @등록사원코드		varchar(10)		= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n회차		int
		, @n보험료	numeric(18, 0)

	select @일련번호		= isnull(@일련번호, 0)

	select @영수일자		= isnull(@영수일자, '')
	select @영수일자		= replace(@영수일자, '-', '')
	select @영수일자		= replace(@영수일자, '/', '')
	select @영수일자		= replace(@영수일자, '.', '')
	select @영수일자		= left(@영수일자, 8)

	select @상품명			= isnull(rtrim(ltrim(@상품명)), '')
	select @계약자명		= isnull(rtrim(ltrim(@계약자명)), '')
	select @피보험자명		= isnull(rtrim(ltrim(@피보험자명)), '')

	select @n회차			= case when isnull(@회차, '')	<> '' then convert(int, @회차)				else 0 end
	select @n보험료			= case when isnull(@보험료, '')	<> '' then convert(numeric(18, 0), @보험료) else 0 end

	if @처리구분 = 'ad'
	begin
		delete	a
		from	계약_자동차신계약_흥국화재 as a
		where	업적년월	= @업적년월
		and		보험사코드	= @보험사코드
	end -- end of if @구분 = 'ad'

	if @처리구분 = 'd'
	begin
		delete	a
		from	계약_자동차신계약_흥국화재 as a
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
			insert into 계약_자동차신계약_흥국화재(업적년월, 보험사코드, 증권번호, 영수일자
						, 상품코드, 상품명, 회차, 계약자명, 피보험자명, 상태, 납입방법
						, 물건구분, 대상, 보험료, 사용인코드
						, 등록사원코드, 수정사원코드)
			values		(@업적년월, @보험사코드, @증권번호, @영수일자
						, @상품코드, @상품명, @n회차, @계약자명, @피보험자명, @상태, @납입방법
						, @물건구분, @대상, @n보험료, @사용인코드
						, @등록사원코드, @등록사원코드)
		end
	end
END

