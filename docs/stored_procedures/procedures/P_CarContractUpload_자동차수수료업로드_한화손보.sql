-- =============================================
-- Author:		오종민
-- Create date: 2016.10.19
-- Description:	업로드(자동차) - 한화손보 자동차 수수료 업로드 처리

-- select * from 계약_자동차수수료_한화손보 order by 일련번호
-- truncate table 계약_자동차수수료_한화손보
-- =============================================
CREATE PROCEDURE [dbo].[P_CarContractUpload_자동차수수료업로드_한화손보](
	@구분					varchar(2)		= 'i'
	, @업적년월				varchar(6)		= ''
	, @보험사코드			varchar(10)		= ''
	, @증권번호				varchar(50)		= ''
	, @영수일자				varchar(50)		= ''
	, @일련번호				numeric(18, 0)	= 0
	, @보험종목코드			varchar(20)		= ''
	, @보험종목명			varchar(100)	= ''
	, @차량번호				varchar(30)		= ''
	, @계약자명				varchar(80)		= ''
	, @피보험자명			varchar(80)		= ''
	, @입금원인코드			varchar(1)		= ''
	, @입금원인코드명		varchar(20)		= ''
	, @입금세부원인코드		varchar(1)		= ''
	, @입금세부원인코드명	varchar(20)		= ''
	, @납입회차				varchar(10)		= ''
	, @보험개시일자			varchar(50)		= ''
	, @보험종기일자			varchar(50)		= ''
	, @사용인코드			varchar(20)		= ''
	, @사용인명				varchar(50)		= ''
	, @수수료				varchar(50)		= ''
	, @성과수수료			varchar(50)		= ''
	, @자율구분				varchar(20)		= ''
	, @보험료				varchar(50)		= ''
	, @계상일자				varchar(50)		= ''
	, @물건구분             varchar(50)     = ''
	, @등록사원코드			varchar(10)		= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n납입회차		int
		, @n수수료		numeric(18, 0)
		, @n성과수수료	numeric(18, 0)
		, @n보험료		numeric(18, 0)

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

	select @계상일자		= isnull(@계상일자, '')
	select @계상일자		= replace(@계상일자, '-', '')
	select @계상일자		= replace(@계상일자, '/', '')
	select @계상일자		= replace(@계상일자, '.', '')
	select @계상일자		= left(@계상일자, 8)

	select @보험종목명		= isnull(rtrim(ltrim(@보험종목명)), '')
	select @계약자명		= isnull(rtrim(ltrim(@계약자명)), '')
	select @피보험자명		= isnull(rtrim(ltrim(@피보험자명)), '')

	select @성과수수료		= case when charindex('0원', @성과수수료) > 0 then '0' else @성과수수료 end

	select @n납입회차		= case when isnull(@납입회차, '')	<> '' then convert(int, @납입회차)				else 0 end
	select @n수수료			= case when isnull(@수수료, '')		<> '' then convert(numeric(18, 0), @수수료)		else 0 end
	select @n성과수수료		= case when isnull(@성과수수료, '')	<> '' then convert(numeric(18, 0), @성과수수료)	else 0 end
	select @n보험료			= case when isnull(@보험료, '')		<> '' then convert(numeric(18, 0), @보험료)		else 0 end

	if @구분 = 'ad'
	begin
		delete	a
		from	계약_자동차수수료_한화손보 as a
		where	업적년월	= @업적년월
		and		보험사코드	= @보험사코드
	end -- end of if @구분 = 'ad'

	if @구분 = 'd'
	begin
		delete	a
		from	계약_자동차수수료_한화손보 as a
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
			insert into 계약_자동차수수료_한화손보(업적년월, 보험사코드, 증권번호, 영수일자
						, 보험종목코드, 보험종목명, 차량번호, 계약자명, 피보험자명
						, 입금원인코드, 입금원인코드명, 입금세부원인코드, 입금세부원인코드명
						, 납입회차, 보험개시일자, 보험종기일자, 사용인코드, 사용인명
						, 수수료, 성과수수료, 자율구분, 보험료, 계상일자, 물건구분
						, 등록사원코드, 수정사원코드)
			values		(@업적년월, @보험사코드, @증권번호, @영수일자
						, @보험종목코드, @보험종목명, @차량번호, @계약자명, @피보험자명
						, @입금원인코드, @입금원인코드명, @입금세부원인코드, @입금세부원인코드명
						, @n납입회차, @보험개시일자, @보험종기일자, @사용인코드, @사용인명
						, @n수수료, @n성과수수료, @자율구분, @n보험료, @계상일자, @물건구분 
						, @등록사원코드, @등록사원코드)
		end
	end
END

