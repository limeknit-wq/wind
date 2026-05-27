-- =============================================
-- Author:		오종민
-- Create date: 2016.10.19
-- Description:	업로드(자동차) - 현대해상 자동차 수수료 업로드 처리

-- select * from 계약_자동차수수료_현대해상 order by 일련번호
-- truncate table 계약_자동차수수료_현대해상
-- =============================================
CREATE PROCEDURE [dbo].[P_CarContractUpload_자동차수수료업로드_현대해상](
	@구분				varchar(2)		= 'i'
	, @업적년월			varchar(6)		= ''
	, @보험사코드		varchar(10)		= ''
	, @증권번호			varchar(50)		= ''
	, @영수일자			varchar(50)		= ''
	, @일련번호			numeric(18, 0)	= 0
	, @보험개시일자		varchar(50)		= ''
	, @사용인코드		varchar(20)		= ''
	, @상품코드			varchar(20)		= ''
	, @상품명			varchar(100)	= ''
	, @처리구분			varchar(10)		= ''
	, @처리구분명		varchar(20)		= ''
	, @계약자명			varchar(80)		= ''
	, @차량번호			varchar(30)		= ''
	, @지역구분			varchar(1)		= ''
	, @피보험자명		varchar(80)		= ''
	, @보험료			varchar(50)		= ''
	, @배서구분			varchar(100)	= ''
	, @할인할증율		varchar(50)		= ''
	, @수당				varchar(50)		= ''
	, @수납방법			varchar(10)		= ''
	, @납입주기			varchar(20)		= ''
	, @차종				varchar(100)	= ''
	, @만기일자			varchar(50)		= ''
	, @집중관리계약여부	varchar(1)		= ''
	, @등록사원코드		varchar(10)		= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n보험료		numeric(18, 0)
		, @n할인할증율	numeric(18, 1)
		, @n수당		numeric(18, 0)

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

	select @만기일자		= isnull(@만기일자, '')
	select @만기일자		= replace(@만기일자, '-', '')
	select @만기일자		= replace(@만기일자, '/', '')
	select @만기일자		= replace(@만기일자, '.', '')
	select @만기일자		= left(@만기일자, 8)

	select @상품명			= isnull(rtrim(ltrim(@상품명)), '')
	select @계약자명		= isnull(rtrim(ltrim(@계약자명)), '')
	select @피보험자명		= isnull(rtrim(ltrim(@피보험자명)), '')

	select @n보험료			= case when isnull(@보험료, '')		<> '' then convert(numeric(18, 0), @보험료)		else 0 end
	select @n할인할증율		= case when isnull(@할인할증율, '')	<> '' then convert(numeric(18, 1), @할인할증율)	else 0 end
	select @n수당			= case when isnull(@수당, '')		<> '' then convert(numeric(18, 0), @수당)		else 0 end

	if @구분 = 'ad'
	begin
		delete	a
		from	계약_자동차수수료_현대해상 as a
		where	업적년월	= @업적년월
		and		보험사코드	= @보험사코드
	end -- end of if @구분 = 'ad'

	if @구분 = 'd'
	begin
		delete	a
		from	계약_자동차수수료_현대해상 as a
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
			insert into 계약_자동차수수료_현대해상(업적년월, 보험사코드, 증권번호, 영수일자
						, 보험개시일자, 사용인코드, 상품코드, 상품명, 처리구분, 처리구분명
						, 계약자명, 차량번호, 지역구분, 피보험자명, 보험료, 배서구분, 할인할증율, 수당
						, 수납방법, 납입주기, 차종, 만기일자, 집중관리계약여부
						, 등록사원코드, 수정사원코드)
			values		(@업적년월, @보험사코드, @증권번호, @영수일자
						, @보험개시일자, @사용인코드, @상품코드, @상품명, @처리구분, @처리구분명
						, @계약자명, @차량번호, @지역구분, @피보험자명, @n보험료, @배서구분, @n할인할증율, @n수당
						, @수납방법, @납입주기, @차종, @만기일자, @집중관리계약여부
						, @등록사원코드, @등록사원코드)
		end
	end
END

