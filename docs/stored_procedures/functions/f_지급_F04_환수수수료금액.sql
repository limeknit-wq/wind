-- Type: SQL_SCALAR_FUNCTION


-- =============================================
-- Author: 김종진
-- Create date: 2016.11.23
-- Description:	지급규정F - 환수수수료금액
-- =============================================
CREATE FUNCTION [dbo].[f_지급_F04_환수수수료금액]
(
	 @환수SEQ		    int
	,@계약일자		    varchar(8)
	,@계약상태		    varchar(10)
	,@제휴사코드	    varchar(10)
	,@증권번호		    varchar(20)
	,@수금사원코드	    varchar(10)
	,@이전환산보험료	numeric(18,2)
	,@감액환산보험료	numeric(18,2)
	,@미유지회차		int	
	,@마감일자			varchar(10)
	,@사원구분			varchar(10)
)
RETURNS numeric(18,2)
AS
BEGIN
	DECLARE 
		 @n환수금액	numeric(18,2) = 0
		,@n환수율	numeric(18,2) = 0
		,@n기지급액	numeric(18,2) = 0
		,@n조정율	numeric(18,2) = 0

	-- Step 0-1 기지급액 --------------------------------------------------------------------
	select	@n기지급액 = isnull(sum(지급액),0) 
	from	수수료상세_사원 (nolock) 
	where	사원코드	= @수금사원코드 
	and		제휴사	= @제휴사코드
	and		증권번호	= @증권번호
	and		수수료구분 = 'FC'
	and		업적년월 < LEFT(@마감일자,6)
	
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
	from	지급_환수규정 (nolock)
	where	SEQ = @환수SEQ 		

	-- Step 2 환수금액 ------------------------------------------------------------------------

	---if @사원구분 = '임직원' (※ 사원구분 없이 임직원도 FC 지급규정환수율 적용 2018.02.02 정경윤 )
	--begin
	--	select	@n환수금액 = @n기지급액
	--end 
	--else begin
		select	@n환수금액 =	case when @계약상태 in('실효','해약','해지') then round(@n기지급액 * @n환수율 / 100.0,2)
									 when @계약상태 in('청약철회','취소','품보') then @n기지급액 --해지 = 품질보증
									 when @계약상태 = '감액' then (@n기지급액 * @n환수율 / 100.0) * @n조정율 /100.0
								end
	--end --end of if~else

	RETURN @n환수금액
END
