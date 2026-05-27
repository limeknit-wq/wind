-- =============================================
-- Author:		오종민
-- Create date: 2016.07.12
-- Description:	수금율 증권별 저장

-- exec P_CollectRate_수금율증권별_처리 'i', '201605', '0000000689', '202314', 'ISR103', '111564042', '1', '2'
-- =============================================
CREATE PROCEDURE [dbo].[P_CollectRate_수금율증권별_처리](
	@구분			varchar(2)	= 'i'
	, @업적년월		varchar(6)	= ''
	, @점포코드		varchar(10)	= ''
	, @사원코드		varchar(10)	= ''
	, @보험사코드	varchar(10)	= ''
	, @증권번호		varchar(20)	= ''
	, @납입회차		bigint		= 0
	, @책임건		int			= 0
)
AS
BEGIN
	SET NOCOUNT ON;

	if @구분 = 'i'
	begin
		update	a
		set		책임건			= @책임건
				, 책임보험료	= @책임건 * 보험료
		from	계약_수금마스터_일자별내역 a
		where	업적년월		= @업적년월
		and		점포코드		= @점포코드
		and		사원코드		= @사원코드
		and		보험사코드		= @보험사코드
		and		증권번호		= @증권번호
		and		납입회차		= @납입회차
	end
END

