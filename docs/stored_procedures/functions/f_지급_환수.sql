-- Type: SQL_SCALAR_FUNCTION


-- =============================================
-- Author: 김종진
-- Create date: 2015.07.04
-- Description:	환수-수수료 계산 
-- select * from 지급_환수규정 where SEQ = 5
-- =============================================
CREATE FUNCTION [dbo].[f_지급_환수]
(
	 @환수SEQ		int
	,@계약일자		varchar(8)
	,@계약상태		varchar(10)
	,@계약상세상태	varchar(20)
	,@제휴사코드		varchar(10)
	,@증권번호		varchar(20)
	,@수금사원코드	varchar(9)
	,@이전환산보험료	float
	,@감액환산보험료	float
	,@미유지회차		int	
)
RETURNS float
AS
BEGIN
	DECLARE 
		 @n환수금액	float
		,@n환수율	float
		,@n기지급액	float
		,@n조정율	float

	-- Step 0-1 기지급액 --------------------------------------------------------------------
	select	 @n환수금액	= 0
			,@n환수율	= 0
			,@n기지급액	= 0
			,@n조정율	= 0

	select	@n기지급액 = isnull(sum(지급액),0) 
	from	수수료상세_사원 (nolock) 
	where	사원코드	= @수금사원코드 
	and		제휴사	= @제휴사코드
	and		증권번호	= @증권번호
	and		수수료구분 = 'FC'

	-- Step 0-2 기지급액 --------------------------------------------------------------------
	if	@계약상태 = '감액'
		select @n조정율 = (1 - (@감액환산보험료 / @이전환산보험료)) *  100

	-- Step 1 환수율 ------------------------------------------------------------------------
	select	@n환수율 = case @미유지회차
							when 2	then 환수율2	
							when 3	then 환수율3	
							when 4	then 환수율4	
							when 5	then 환수율5	
							when 6	then 환수율6	
							when 7	then 환수율7	
							when 8	then 환수율8	
							when 9	then 환수율9	
							when 10 then 환수율10
							when 11 then 환수율11
							when 12 then 환수율12
							when 13 then 환수율13
							when 14 then 환수율14
							when 15 then 환수율15
							when 16 then 환수율16
							when 17 then 환수율17
							when 18 then 환수율18
							when 19 then 환수율19
							when 20 then 환수율20
							when 21 then 환수율21
							when 22 then 환수율22
							when 23 then 환수율23
							when 24 then 환수율24
							else 0
					   end
	from	지급_환수규정
	where	SEQ = @환수SEQ 		

	-- Step 2 환수금액 ------------------------------------------------------------------------
	select	@n환수금액 = round(@n기지급액 * @n환수율 / 100.0,2)

	RETURN @n환수금액

END
