-- =============================================
-- Author:		오종민
-- Create date: 2016.10.31
-- Description:	계약마스터 배서 조회 및 처리

-- select * from 계약마스터_자동차_배서
-- exec P_ContractCarReg_p01_계약마스터_배서 's', '', 'ISR201', '343242342332'
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractCarReg_p01_계약마스터_배서](
	@구분			varchar(2)		= 's'
	, @업적년월		varchar(6)		= ''
	, @보험사코드	varchar(10)		= ''
	, @증권번호		varchar(20)		= ''
	, @일련번호		numeric(18, 0)	= 0
	, @영수구분		varchar(100)	= ''
	, @영수일자		varchar(8)		= ''
	, @계약상태		varchar(50)		= ''
	, @결제방법		varchar(50)		= ''
	, @영수보험료	numeric(18, 0)	= 0
	, @메모			varchar(500)	= ''
	, @등록사원코드	varchar(10)		= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	if @구분 = 's'
	begin
		select	업적년월, 보험사코드, 증권번호, 일련번호, 영수구분, 영수일자, 계약상태, 결제방법, 영수보험료, 메모
		from	계약마스터_자동차_배서
		where	보험사코드	= @보험사코드
		and		증권번호	= @증권번호
	end -- end of if @구분 : 's'

	if @구분 = 'i'
	begin
		update	a
		set		영수구분		= @영수구분
				, 영수일자		= @영수일자
				, 계약상태		= @계약상태
				, 결제방법		= @결제방법
				, 영수보험료	= @영수보험료
				, 메모			= @메모
				, 수정사원코드	= @등록사원코드
				, 수정일자		= getdate()
		from	계약마스터_자동차_배서 as a
		where	업적년월		= @업적년월
		and		보험사코드		= @보험사코드
		and		증권번호		= @증권번호
		and		일련번호		= @일련번호

		if @@ROWCOUNT = 0
		begin
			insert into 계약마스터_자동차_배서(업적년월, 보험사코드, 증권번호
					, 영수구분, 영수일자, 계약상태, 결제방법, 영수보험료, 메모, 등록사원코드, 수정사원코드)
			values	(@업적년월, @보험사코드, @증권번호
					, @영수구분, @영수일자, @계약상태, @결제방법, @영수보험료, @메모, @등록사원코드, @등록사원코드)
		end
	end -- end of if @구분 : 'i'

	if @구분 = 'd'
	begin
		delete	a
		from	계약마스터_자동차_배서 as a
		where	업적년월	= @업적년월
		and		보험사코드	= @보험사코드
		and		증권번호	= @증권번호
		and		일련번호	= @일련번호
	end -- end of if @구분 : 'd'
END

