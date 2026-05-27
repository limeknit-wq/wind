-- Type: SQL_TABLE_VALUED_FUNCTION

-- =============================================
-- Author:		오종민
-- Create date: 2016.04.08
-- Description:	계약_수금마스터 당월, 전월, 전전월의 최종월도 및 최종입금일 구하기 위한 Function Table

-- select * from F_수금마스터('ISR210', '51604939090000', convert(varchar(8), getdate(), 112), 0)
-- =============================================
CREATE FUNCTION [dbo].[F_수금마스터](
	@보험사코드		varchar(15)
	, @증권번호		varchar(20)
	, @기준일자		varchar(8)
	, @월차			int
)
RETURNS @PAYMASTER TABLE(
	최종월도		varchar(8)
	, 최종입금일	varchar(8)
)
AS
BEGIN
	insert	into @PAYMASTER(최종월도, 최종입금일)
	select	max(최종월도), max(최종입금일)
	from	계약_수금마스터 (nolock)
	where	보험사코드 = @보험사코드
	and		증권번호 = @증권번호
	and		입금보험료 > 0
	and		datediff(month, convert(datetime, case when isdate(최종입금일) = 1 then 최종입금일 else '19000101' end, 112), @기준일자) = @월차
	--and		datediff(month, convert(datetime, 최종월도 + '01', 112), @기준일자) = @월차
	RETURN
END


