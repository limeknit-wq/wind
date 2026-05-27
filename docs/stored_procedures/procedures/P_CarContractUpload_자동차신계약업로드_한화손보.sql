-- =============================================
-- Author:		오종민
-- Create date: 2016.10.19
-- Description:	업로드(자동차) - 한화손보 자동차 신계약 업로드 처리

-- select * from 계약_자동차신계약_한화손보 order by 일련번호
-- truncate table 계약_자동차신계약_한화손보
-- =============================================
CREATE PROCEDURE [dbo].[P_CarContractUpload_자동차신계약업로드_한화손보](
	@처리구분			varchar(2)		= 'i'
	, @업적년월			varchar(6)		= ''
	, @보험사코드		varchar(10)		= ''
	, @증권번호			varchar(50)		= ''
	, @영수일자			varchar(50)		= ''
	, @일련번호			numeric(18, 0)	= 0
	, @사용인코드		varchar(20)		= ''
	, @피보험자명		varchar(80)		= ''
	, @차량번호			varchar(30)		= ''
	, @보험상품			varchar(100)	= ''
	, @플랜형			varchar(100)	= ''
	, @마일리지특약		varchar(100)	= ''
	, @보험기간			varchar(50)		= ''
	, @표준율			varchar(50)		= ''
	, @발생구분			varchar(50)		= ''
	, @납입회차			varchar(10)		= ''
	, @보험료			varchar(50)		= ''
	, @금종구분			varchar(30)		= ''
	, @자율여부			varchar(30)		= ''
	, @가입구분			varchar(30)		= ''
	, @물건구분			varchar(30)		= ''
	, @비례소득			varchar(50)		= ''
	, @등록사원코드		varchar(10)		= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n표준율		numeric(18, 1)
		, @n납입회차	int
		, @n보험료		numeric(18, 0)
		, @n비례소득	numeric(18, 0)

	select @일련번호		= isnull(@일련번호, 0)

	select @영수일자		= isnull(@영수일자, '')
	select @영수일자		= replace(@영수일자, '-', '')
	select @영수일자		= replace(@영수일자, '/', '')
	select @영수일자		= replace(@영수일자, '.', '')
	select @영수일자		= left(@영수일자, 8)

	select @피보험자명		= isnull(rtrim(ltrim(@피보험자명)), '')
	select @보험상품		= isnull(rtrim(ltrim(@보험상품)), '')

	select @n표준율			= case when isnull(@표준율, '')		<> '' then convert(numeric(18, 1), @표준율)		else 0 end
	select @n납입회차		= case when isnull(@납입회차, '')	<> '' then convert(int, @납입회차)				else 0 end
	select @n보험료			= case when isnull(@보험료, '')		<> '' then convert(numeric(18, 0), @보험료)		else 0 end
	select @n비례소득		= case when isnull(@비례소득, '')	<> '' then convert(numeric(18, 0), @비례소득)	else 0 end

	if @처리구분 = 'ad'
	begin
		delete	a
		from	계약_자동차신계약_한화손보 as a
		where	업적년월	= @업적년월
		and		보험사코드	= @보험사코드
	end -- end of if @구분 = 'ad'

	if @처리구분 = 'd'
	begin
		delete	a
		from	계약_자동차신계약_한화손보 as a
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
			insert into 계약_자동차신계약_한화손보(업적년월, 보험사코드, 증권번호, 영수일자
						, 사용인코드, 피보험자명, 차량번호, 보험상품, 플랜형, 마일리지특약, 보험기간
						, 표준율, 발생구분, 납입회차, 보험료, 금종구분, 자율여부, 가입구분, 물건구분, 비례소득
						, 등록사원코드, 수정사원코드)
			values		(@업적년월, @보험사코드, @증권번호, @영수일자
						, @사용인코드, @피보험자명, @차량번호, @보험상품, @플랜형, @마일리지특약, @보험기간
						, @n표준율, @발생구분, @n납입회차, @n보험료, @금종구분, @자율여부, @가입구분, @물건구분, @n비례소득
						, @등록사원코드, @등록사원코드)
		end
	end
END

