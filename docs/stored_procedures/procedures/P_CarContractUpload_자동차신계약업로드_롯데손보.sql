-- =============================================
-- Author:		오종민
-- Create date: 2016.10.19
-- Description:	업로드(자동차) - 롯데손보 자동차 신계약 업로드 처리

-- select * from 계약_자동차신계약_롯데손보 order by 일련번호
-- truncate table 계약_자동차신계약_롯데손보
-- =============================================
CREATE PROCEDURE [dbo].[P_CarContractUpload_자동차신계약업로드_롯데손보](
	@구분				varchar(2)		= 'i'
	, @업적년월			varchar(6)		= ''
	, @보험사코드		varchar(10)		= ''
	, @증권번호			varchar(50)		= ''
	, @영수일자			varchar(50)		= ''
	, @일련번호			numeric(18, 0)	= 0
	, @취급자코드		varchar(20)		= ''
	, @보종명			varchar(100)	= ''
	, @보험개시일자		varchar(50)		= ''
	, @보험종기일자		varchar(50)		= ''
	, @주민번호			varchar(15)		= ''
	, @계약자명			varchar(80)		= ''
	, @처리구분			varchar(50)		= ''
	, @당사보험료_주	varchar(50)		= ''
	, @수납실적_부		varchar(50)		= ''
	, @수당합계			varchar(50)		= ''
	, @수입실적			varchar(50)		= ''
	, @납입방법			varchar(50)		= ''
	, @군분류			varchar(10)		= ''
	, @차량번호			varchar(30)		= ''
	, @물건				varchar(30)		= ''
	, @공동인수여부		varchar(50)		= ''
	, @사용인코드		varchar(20)		= ''
	, @등록사원코드		varchar(10)		= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n당사보험료_주		numeric(18, 0)
		, @n수납실적_부		numeric(18, 0)
		, @n수당합계		numeric(18, 0)
		, @n수입실적		numeric(18, 0)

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

	select @보종명			= isnull(rtrim(ltrim(@보종명)), '')
	select @계약자명		= isnull(rtrim(ltrim(@계약자명)), '')

	select @n당사보험료_주	= case when isnull(@당사보험료_주, '')	<> '' then convert(numeric(18, 0), @당사보험료_주)	else 0 end
	select @n수납실적_부	= case when isnull(@수납실적_부, '')	<> '' then convert(numeric(18, 0), @수납실적_부)	else 0 end
	select @n수당합계		= case when isnull(@수당합계, '')		<> '' then convert(numeric(18, 0), @수당합계)		else 0 end
	select @n수입실적		= case when isnull(@수입실적, '')		<> '' then convert(numeric(18, 0), @수입실적)		else 0 end

	if @구분 = 'ad'
	begin
		delete	a
		from	계약_자동차신계약_롯데손보 as a
		where	업적년월	= @업적년월
		and		보험사코드	= @보험사코드
	end -- end of if @구분 = 'ad'

	if @구분 = 'd'
	begin
		delete	a
		from	계약_자동차신계약_롯데손보 as a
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
			insert into 계약_자동차신계약_롯데손보(업적년월, 보험사코드, 증권번호, 영수일자
						, 취급자코드, 보종명, 보험개시일자, 보험종기일자, 주민번호, 계약자명
						, 처리구분, 당사보험료_주, 수납실적_부, 수당합계, 수입실적, 납입방법, 군분류, 차량번호, 물건, 공동인수여부, 사용인코드
						, 등록사원코드, 수정사원코드)

			values		(@업적년월, @보험사코드, @증권번호, @영수일자
						, @취급자코드, @보종명, @보험개시일자, @보험종기일자, @주민번호, @계약자명
						, @처리구분, @n당사보험료_주, @n수납실적_부, @n수당합계, @n수입실적, @납입방법, @군분류, @차량번호, @물건, @공동인수여부, @사용인코드
						, @등록사원코드, @등록사원코드)
		end
	end
END

