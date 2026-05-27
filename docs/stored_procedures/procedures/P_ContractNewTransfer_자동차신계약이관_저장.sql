-- =============================================
-- Author:		오종민
-- Create date: 2016.08.09
-- Description:	신계약이관 조회 - 자동차 보험
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractNewTransfer_자동차신계약이관_저장](
	@처리구분			varchar(2)		= 'i'
	, @체크				varchar(1)		= ''
	, @실적년월			varchar(6)		= ''
	, @보험사코드		varchar(10)		= ''
	, @증권번호			varchar(20)		= ''
	, @일련번호			numeric(18, 0)	= 0
	, @관리사원코드		varchar(10)		= ''
	
	, @변경기준일자		varchar(8)		= ''
	, @변경사원코드		varchar(10)		= ''
	, @이관구분			varchar(10)		= ''
	, @이관사유			varchar(1000)	= ''
	, @등록사원코드		varchar(10)		= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n변경사용인코드 varchar(50)

	if @처리구분 = 'i'
	begin
		if @체크 = '1'
		begin
			/*
				FSP 처리 단에서 변수로 넣어서 값을 전달할 때 변수에 대한 값이 띄어쓰기가 포함해서 오는 경우도 있으므로
				띄어쓰기 값을 Xplatform에서 "^" 문자로 치환했기 때문에 여기서는 다시 띄어쓰기 된 것처럼 치환 처리가 필요함.
			*/
			select @이관사유 = replace(@이관사유, '^', space(1))

			-- 해당 사용인코드 찾기
			select	top 1 @n변경사용인코드 = 사용인코드
			from	사원_사용인코드 (nolock)
			where	보험사코드 = @보험사코드
			and		사원코드 = @변경사원코드
			order by 위촉일자 desc

			update	a
			set		모집사용인코드	= @n변경사용인코드
					, 모집사원코드	= @변경사원코드
			from	계약_자동차신계약업로드 as a
			where	업적년월		= @실적년월
			and		보험사코드		= @보험사코드
			and		증권번호		= @증권번호
			and		일련번호		= @일련번호

			exec P_계약_이관변경이력 'i', @보험사코드, @증권번호, '', @변경기준일자, '01', @관리사원코드, '', @변경사원코드, '', @이관구분, @이관사유, @등록사원코드
		end
	end
END

