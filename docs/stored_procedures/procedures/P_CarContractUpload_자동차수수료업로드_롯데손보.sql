-- =============================================
-- Author:		오종민
-- Create date: 2016.10.19
-- Description:	업로드(자동차) - 롯데손보 자동차 수수료 업로드 처리

-- select * from 계약_자동차수수료_롯데손보 order by 일련번호
-- truncate table 계약_자동차수수료_롯데손보
-- =============================================
CREATE PROCEDURE [dbo].[P_CarContractUpload_자동차수수료업로드_롯데손보](
	@구분			varchar(2)		= 'i'
	, @업적년월		varchar(6)		= ''
	, @보험사코드	varchar(10)		= ''
	, @증권번호		varchar(50)		= ''
	, @영수일자		varchar(50)		= ''
	, @일련번호		numeric(18, 0)	= 0
	, @처리구분		varchar(20)		= ''
	, @보험종목		varchar(20)		= ''
	, @상품명		varchar(100)	= ''
	, @계약자명		varchar(80)		= ''
	, @차량번호		varchar(30)		= ''
	, @회차			varchar(10)		= ''
	, @보험시기		varchar(50)		= ''
	, @수납방법		varchar(30)		= ''
	, @사용인코드	varchar(20)		= ''
	, @사용인명		varchar(50)		= ''
	, @보험료		varchar(50)		= ''
	, @기본수수료	varchar(50)		= ''
	, @수금수수료	varchar(50)		= ''
	, @지역군		varchar(5)		= ''
	, @고위험       varchar(50)     = ''
	, @등록사원코드	varchar(10)		= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n회차			int
		, @n보험료		numeric(18, 0)
		, @n기본수수료	numeric(18, 0)
		, @n수금수수료	numeric(18, 0)

	select @일련번호	= isnull(@일련번호, 0)

	select @영수일자	= isnull(@영수일자, '')
	select @영수일자	= replace(@영수일자, '-', '')
	select @영수일자	= replace(@영수일자, '/', '')
	select @영수일자	= replace(@영수일자, '.', '')
	select @영수일자	= left(@영수일자, 8)

	select @보험시기	= isnull(@보험시기, '')
	select @보험시기	= replace(@보험시기, '-', '')
	select @보험시기	= replace(@보험시기, '/', '')
	select @보험시기	= replace(@보험시기, '.', '')
	select @보험시기	= left(@보험시기, 8)

	select @상품명		= isnull(rtrim(ltrim(@상품명)), '')
	select @계약자명	= isnull(rtrim(ltrim(@계약자명)), '')

	select @n회차		= case when isnull(@회차, '')		<> '' then convert(int, @회차)					else 0 end
	select @n보험료		= case when isnull(@보험료, '')		<> '' then convert(numeric(18, 0), @보험료)		else 0 end
	select @n기본수수료	= case when isnull(@기본수수료, '')	<> '' then convert(numeric(18, 0), @기본수수료)	else 0 end
	select @n수금수수료	= case when isnull(@수금수수료, '')	<> '' then convert(numeric(18, 0), @수금수수료)	else 0 end

	if @구분 = 'ad'
	begin
		delete	a
		from	계약_자동차수수료_롯데손보 as a
		where	업적년월	= @업적년월
		and		보험사코드	= @보험사코드
	end -- end of if @구분 = 'ad'

	if @구분 = 'd'
	begin
		delete	a
		from	계약_자동차수수료_롯데손보 as a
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
			insert into 계약_자동차수수료_롯데손보(업적년월, 보험사코드, 증권번호, 영수일자
						, 처리구분, 보험종목, 상품명, 계약자명, 차량번호, 회차, 보험시기
						, 수납방법, 사용인코드, 사용인명, 보험료, 기본수수료, 수금수수료, 지역군,고위험
						, 등록사원코드, 수정사원코드)
			values		(@업적년월, @보험사코드, @증권번호, @영수일자
						, @처리구분, @보험종목, @상품명, @계약자명, @차량번호, @n회차, @보험시기
						, @수납방법, @사용인코드, @사용인명, @n보험료, @n기본수수료, @n수금수수료, @지역군, @고위험
						, @등록사원코드, @등록사원코드)
		end
	end
END

