-- =============================================
-- Author:		오종민
-- Create date: 2016.10.19
-- Description:	업로드(자동차) - KB손보 자동차 신계약 업로드 처리

-- select * from 계약_자동차신계약_KB손보 order by 일련번호
-- truncate table 계약_자동차신계약_KB손보
-- exec P_CarContractUpload_자동차신계약업로드_KB손보 'i', '201608', 'ISR201', '20163454028', '20160801000000000', NULL,'6402429','김정근','KB이륜차','고우람','851018*******','서울서초사67**','84100','갱신','정상','20160801000000000','20170801000000000',NULL,'ADMIN'
-- =============================================
CREATE PROCEDURE [dbo].[P_CarContractUpload_자동차신계약업로드_KB손보](
	@처리구분			varchar(2)		= 'i'
	, @업적년월			varchar(6)		= ''
	, @보험사코드		varchar(10)		= ''
	, @증권번호			varchar(50)		= ''
	, @영수일자			varchar(50)		= ''
	, @일련번호			numeric(18, 0)	= 0
	, @사용인코드		varchar(20)		= ''
	, @사용인명			varchar(50)		= ''
	, @상품명			varchar(100)	= ''
	, @피보험자명		varchar(80)		= ''
	, @주민번호			varchar(15)		= ''
	, @차량번호			varchar(30)		= ''
	, @보험료			varchar(50)		= ''
	, @인수유형			varchar(50)		= ''
	, @구분				varchar(50)		= ''
	, @입력일			varchar(50)		= ''
	, @보험개시일자		varchar(50)		= ''
	, @보험종기일자		varchar(50)		= ''
	, @계약변경코드		varchar(100)	= ''
	, @등록사원코드		varchar(10)		= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n보험료 numeric(18, 0)

	select @일련번호		= isnull(@일련번호, 0)

	select @영수일자		= isnull(@영수일자, '')
	select @영수일자		= replace(@영수일자, '-', '')
	select @영수일자		= replace(@영수일자, '/', '')
	select @영수일자		= replace(@영수일자, '.', '')
	select @영수일자		= left(@영수일자, 8)

	select @입력일			= isnull(@입력일, '')
	select @입력일			= replace(@입력일, '-', '')
	select @입력일			= replace(@입력일, '/', '')
	select @입력일			= replace(@입력일, '.', '')
	select @입력일			= left(@입력일, 8)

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
	select @피보험자명		= isnull(rtrim(ltrim(@피보험자명)), '')

	select @n보험료			= case when isnull(@보험료, '') <> '' then convert(numeric(18, 0), @보험료) else 0 end

	if @처리구분 = 'ad'
	begin
		delete	a
		from	계약_자동차신계약_KB손보 as a
		where	업적년월	= @업적년월
		and		보험사코드	= @보험사코드
	end -- end of if @구분 = 'ad'

	if @처리구분 = 'd'
	begin
		delete	a
		from	계약_자동차신계약_KB손보 as a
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
			insert into 계약_자동차신계약_KB손보(업적년월, 보험사코드, 증권번호, 영수일자
						, 사용인코드, 사용인명, 상품명, 피보험자명, 주민번호, 차량번호, 보험료
						, 인수유형, 구분, 입력일, 보험개시일자, 보험종기일자, 계약변경코드
						, 등록사원코드, 수정사원코드)
			values		(@업적년월, @보험사코드, @증권번호, @영수일자
						, @사용인코드, @사용인명, @상품명, @피보험자명, @주민번호, @차량번호, @n보험료
						, @인수유형, @구분, @입력일, @보험개시일자, @보험종기일자, @계약변경코드
						, @등록사원코드, @등록사원코드)
		end
	end
END

