-- =============================================
-- Author:		오종민
-- Create date: 2016.10.21
-- Description:	업로드(자동차) - 자동차 수수료 업로드 개별 수정 및 삭제
-- =============================================
CREATE PROCEDURE [dbo].[P_CarContractUpload_자동차수수료업로드](
	@구분			varchar(2)		= ''
	, @업적년월		varchar(6)		= ''
	, @보험사코드	varchar(10)		= ''
	, @증권번호		varchar(20)		= ''
	, @영수일자		varchar(8)		= ''
	, @일련번호		numeric(18, 0)	= 0
	, @처리구분		varchar(10)		= ''
	, @처리사유		varchar(500)	= ''
	, @성과수수료   numeric(18,3)   = 0
	, @성과수수료2  numeric(18,3)   = 0
	, @보험료       numeric(18,3)   = 0
	, @책임보험료   numeric(18,3)   = 0
	, @임의보험료   numeric(18,3)   = 0
	, @비례수수료   numeric(18,3)   = 0
	, @사업용구분   varchar(10) = ''
	, @우량구분     varchar(10) = ''
	, @모집사용인코드    varchar(20) = ''
	, @모집사원코드      varchar(10) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare @pre_보험료  numeric(18,3) = 0

	if @구분 = 'u'
	begin
	    select @pre_보험료 = 보험료 
	    from	계약_자동차수수료업로드 as a
		where	업적년월	= @업적년월
		and		보험사코드	= @보험사코드
		and		증권번호	= @증권번호
		and		영수일자	= @영수일자
		and		일련번호	= @일련번호

		update	a
		set		처리구분	= @처리구분
				, 처리사유	= @처리사유
				, 성과수수료 = @성과수수료
				, 성과수수료2 = @성과수수료2
				, 수수료합계  = 비례수수료 + isnull(@성과수수료,0) + isnull(@성과수수료2,0)
				, 보험료 = @보험료
				, 수정여부 = case when @pre_보험료 = @보험료 then 'F' else 'T' end  -- 이전보험료와 같지 않으면, 수정됐다고 보고, 수수료 돌릴때, 수정안되게 처리..
				, 책임보험료 = @책임보험료
				, 임의보험료 = @임의보험료
				, 비례수수료 = @비례수수료
				, 사업용구분 = @사업용구분
				, 우량구분   = @우량구분 
				, 모집사용인코드 = @모집사용인코드
				, 모집사원코드 = @모집사원코드
		from	계약_자동차수수료업로드 as a
		where	업적년월	= @업적년월
		and		보험사코드	= @보험사코드
		and		증권번호	= @증권번호
		and		영수일자	= @영수일자
		and		일련번호	= @일련번호
	end

	if @구분 = 'd'
	begin
		delete	a
		from	계약_자동차수수료업로드 as a
		where	업적년월	= @업적년월
		and		보험사코드	= @보험사코드
		and		증권번호	= @증권번호
		and		영수일자	= @영수일자
		and		일련번호	= @일련번호
	end -- end of if @구분 : d
END

