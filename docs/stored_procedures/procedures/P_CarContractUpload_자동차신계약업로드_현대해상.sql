-- =============================================
-- Author:		오종민
-- Create date: 2016.10.19
-- Description:	업로드(자동차) - 현대해상 자동차 신계약 업로드 처리

-- select * from 계약_자동차신계약_현대해상 order by 일련번호
-- truncate table 계약_자동차신계약_현대해상
-- =============================================
CREATE PROCEDURE [dbo].[P_CarContractUpload_자동차신계약업로드_현대해상](
	@처리구분			varchar(2)		= 'i'
	, @업적년월			varchar(6)		= ''
	, @보험사코드		varchar(10)		= ''
	, @증권번호			varchar(50)		= ''
	, @영수일자			varchar(50)		= ''
	, @일련번호			numeric(18, 0)	= 0
	, @입력일자			varchar(8)		= ''
	, @보험개시일자		varchar(50)		= ''
	, @사용인명			varchar(50)		= ''
	, @사용인코드		varchar(20)		= ''
	, @보종명			varchar(100)	= ''
	, @보종코드			varchar(20)		= ''
	, @계약자명			varchar(80)		= ''
	, @피보험자명		varchar(80)		= ''
	, @차량번호			varchar(30)		= ''
	, @지역구분			varchar(10)		= ''
	, @보험료			varchar(50)		= ''
	, @공동인수보험료	varchar(50)		= ''
	, @배서구분코드		varchar(100)	= ''
	, @계약구분			varchar(30)		= ''
	, @수납방법			varchar(20)		= ''
	, @납입방법			varchar(50)		= ''
	, @유입방법			varchar(10)		= ''
	, @전가입사			varchar(50)		= ''
	, @할인할증			varchar(50)		= ''
	, @만기일자			varchar(50)		= ''
	, @등록사원코드		varchar(10)		= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n보험료			numeric(18, 0)
		, @n공동인수보험료	numeric(18, 0)
		, @n할인할증		numeric(18, 3)

	select @일련번호		= isnull(@일련번호, 0)

	select @영수일자		= isnull(@영수일자, '')
	select @영수일자		= replace(@영수일자, '-', '')
	select @영수일자		= replace(@영수일자, '/', '')
	select @영수일자		= replace(@영수일자, '.', '')
	select @영수일자		= left(@영수일자, 8)

	select @입력일자		= isnull(@입력일자, '')
	select @입력일자		= replace(@입력일자, '-', '')
	select @입력일자		= replace(@입력일자, '/', '')
	select @입력일자		= replace(@입력일자, '.', '')
	select @입력일자		= left(@입력일자, 8)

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

	select @보종명			= isnull(rtrim(ltrim(@보종명)), '')
	select @계약자명		= isnull(rtrim(ltrim(@계약자명)), '')
	select @피보험자명		= isnull(rtrim(ltrim(@피보험자명)), '')

	select @n보험료			= case when isnull(@보험료, '')			<> '' then convert(numeric(18, 0), @보험료)			else 0 end
	select @n공동인수보험료	= case when isnull(@공동인수보험료, '')	<> '' then convert(numeric(18, 0), @공동인수보험료)	else 0 end
	select @n할인할증		= case when isnull(@할인할증, '')		<> '' then convert(numeric(18, 3), @할인할증)		else 0 end

	if @처리구분 = 'ad'
	begin
		delete	a
		from	계약_자동차신계약_현대해상 as a
		where	업적년월	= @업적년월
		and		보험사코드	= @보험사코드
	end -- end of if @구분 = 'ad'

	if @처리구분 = 'd'
	begin
		delete	a
		from	계약_자동차신계약_현대해상 as a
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
			insert into 계약_자동차신계약_현대해상(업적년월, 보험사코드, 증권번호, 영수일자
						, 입력일자, 보험개시일자, 사용인명, 사용인코드, 보종명, 보종코드
						, 계약자명, 피보험자명, 차량번호, 지역구분, 보험료, 공동인수보험료
						, 배서구분코드, 계약구분, 수납방법, 납입방법, 유입방법, 전가입사, 할인할증
						, 만기일자 , 등록사원코드, 수정사원코드)
			values		(@업적년월, @보험사코드, @증권번호, @영수일자
						, @입력일자, @보험개시일자, @사용인명, @사용인코드, @보종명, @보종코드
						, @계약자명, @피보험자명, @차량번호, @지역구분, @n보험료, @n공동인수보험료
						, @배서구분코드, @계약구분, @수납방법, @납입방법, @유입방법, @전가입사, @n할인할증
						, @만기일자 , @등록사원코드, @등록사원코드)
		end
	end
END
