-- =============================================
-- Author:		오종민
-- Create date: 2016.10.19
-- Description:	업로드(자동차) - KB손보 자동차 수수료 업로드 처리

-- select * from 계약_자동차수수료_KB손보 order by 일련번호
-- truncate table 계약_자동차수수료_KB손보
-- =============================================
CREATE PROCEDURE [dbo].[P_CarContractUpload_자동차수수료업로드_KB손보](
	@구분						varchar(2)		= 'i'
	, @업적년월					varchar(6)		= ''
	, @보험사코드				varchar(10)		= ''
	, @증권번호					varchar(50)		= ''
	, @영수일자					varchar(50)		= ''
	, @일련번호					numeric(18, 0)	= 0
	, @종합코드					varchar(20)		= ''
	, @상품코드					varchar(20)		= ''
	, @상품명					varchar(100)	= ''
	, @보험개시일자				varchar(50)		= ''
	, @보험종기일자				varchar(50)		= ''
	, @계약자명					varchar(80)		= ''
	, @피보험자명				varchar(80)		= ''
	, @보험료					varchar(50)		= ''
	, @비례						varchar(50)		= ''
	, @자보성과					varchar(50)		= ''
	, @수수료계					varchar(50)		= ''
	, @차량번호					varchar(30)		= ''
	, @사용인코드				varchar(20)		= ''
	, @고위험계약여부			varchar(50)		= ''
	, @집중관리여부				varchar(1)		= ''
	, @서민여부					varchar(1)		= ''
	, @공동물건여부				varchar(1)		= ''
	, @마일리지특약성과우대여부	varchar(1)		= ''
	, @등록사원코드				varchar(10)		= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n보험료		numeric(18, 0)
		, @n비례		numeric(18, 0)
		, @n자보성과	numeric(18, 0)
		, @n수수료계	numeric(18, 0)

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

	select @n보험료			= case when isnull(@보험료, '')		<> '' then convert(numeric(18, 0), @보험료)		else 0 end
	select @n비례			= case when isnull(@비례, '')		<> '' then convert(numeric(18, 0), @비례)		else 0 end
	select @n자보성과		= case when isnull(@자보성과, '')	<> '' then convert(numeric(18, 0), @자보성과)	else 0 end
	select @n수수료계		= case when isnull(@수수료계, '')	<> '' then convert(numeric(18, 0), @수수료계)	else 0 end

	if @구분 = 'ad'
	begin
		delete	a
		from	계약_자동차수수료_KB손보 as a
		where	업적년월	= @업적년월
		and		보험사코드	= @보험사코드
	end -- end of if @구분 = 'ad'

	if @구분 = 'd'
	begin
		delete	a
		from	계약_자동차수수료_KB손보 as a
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
			insert into 계약_자동차수수료_KB손보(업적년월, 보험사코드, 증권번호, 영수일자
						, 종합코드, 상품코드, 상품명, 보험개시일자, 보험종기일자
						, 계약자명, 피보험자명, 보험료, 비례, 자보성과, 수수료계
						, 차량번호, 사용인코드, 고위험계약여부, 집중관리여부, 서민여부, 공동물건여부, 마일리지특약성과우대여부
						, 등록사원코드, 수정사원코드)
			values		(@업적년월, @보험사코드, @증권번호, @영수일자
						, @종합코드, @상품코드, @상품명, @보험개시일자, @보험종기일자
						, @계약자명, @피보험자명, @n보험료, @n비례, @n자보성과, @n수수료계
						, @차량번호, @사용인코드, @고위험계약여부, @집중관리여부, @서민여부, @공동물건여부, @마일리지특약성과우대여부
						, @등록사원코드, @등록사원코드)
		end
	end
END

