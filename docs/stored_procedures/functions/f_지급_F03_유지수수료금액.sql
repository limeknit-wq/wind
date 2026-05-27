-- Type: SQL_SCALAR_FUNCTION

-- 신전산 MegaNet 반영 완료

-- =============================================
-- Author:	김종진
-- Create date: 2016.11.23
-- Description:	초회/유지수수료 계산

-- select * from 지급_유지규정 where 본부 = '0000000012'
-- =============================================
CREATE FUNCTION [dbo].[f_지급_F03_유지수수료금액]
(
     @SEQ		    int
    ,@환산보험료	float
    ,@납입보험료	float
    ,@경과회차	    int
    ,@구분		    varchar(10) -- 응당/연체
)
RETURNS float
AS
BEGIN
	-- 유지수수료 : (계산보험료 * (지급회차에따른 지급%))
	-- 수금이관: (계산보험료 * (지급회차에따른 지급%)) * 수금이관%

	declare 
		 @n지급기준			varchar(15) = '' -- 원수환산,보험료
		,@n초회수수료율		float = 0
		,@n계산보험료		float = 0
		,@n유지수수료금액	float = 0
		,@n유지지급율		float = 0
		,@n수금이관			float = 0
		,@n총지급회차		int = 0
		,@n선지급월			int = 0
		,@nI				int = 1


	select	 @n총지급회차	= isnull(총지급회차,0)
			,@n선지급월		= isnull(선지급월,0)
			,@n수금이관		= isnull(수금이관,'')
			,@n지급기준		= isnull(지급기준,'')
			,@n초회수수료율	= isnull(초회수수료율,0)
	from	지급_유지규정 as z (nolock)
	where	SEQ = @SEQ

	select @n계산보험료 = case when @n지급기준	= '원수환산'	then @환산보험료
							   when @n지급기준	= '보험료'	then @납입보험료
							   else @환산보험료
						 end 	

    if isnull(@n선지급월,0) = 0 select @n선지급월 = 1

	-- 초회/유지율 산출
    if @경과회차 = 1
	begin
	    while @nI <= @n선지급월 
		begin
			select @n유지지급율 = @n유지지급율 + 
				   case @nI 
						when 1  then 지급율01	when 2  then 지급율02	when 3  then 지급율03	when 4  then 지급율04	when 5  then 지급율05
						when 6  then 지급율06	when 7  then 지급율07	when 8  then 지급율08	when 9  then 지급율09	when 10 then 지급율10
						when 11 then 지급율11	when 12 then 지급율12	when 13 then 지급율13	when 14 then 지급율14	when 15 then 지급율15
						when 16 then 지급율16	when 17 then 지급율17	when 18 then 지급율18	when 19 then 지급율19	when 20 then 지급율20
						when 21 then 지급율21	when 22 then 지급율22	when 23 then 지급율23	when 24 then 지급율24	when 25 then 지급율25
						when 26 then 지급율26	when 27 then 지급율27	when 28 then 지급율28	when 29 then 지급율29	when 30 then 지급율30
						when 31 then 지급율31	when 32 then 지급율32	when 33 then 지급율33	when 34 then 지급율34	when 35 then 지급율35
						when 36 then 지급율36   
						else 0 
					end
			 from	지급_유지규정 (nolock)
			 where	SEQ = @SEQ

			 select	@nI = @nI + 1
		end --end of while

		select @n유지지급율 = @n유지지급율 + @n초회수수료율
	end
	else
	begin
			select @n유지지급율 =  
				   case @경과회차 
						when 1  then 지급율01	when 2  then 지급율02	when 3  then 지급율03	when 4  then 지급율04	when 5  then 지급율05
						when 6  then 지급율06	when 7  then 지급율07	when 8  then 지급율08	when 9  then 지급율09	when 10 then 지급율10
						when 11 then 지급율11	when 12 then 지급율12	when 13 then 지급율13	when 14 then 지급율14	when 15 then 지급율15
						when 16 then 지급율16	when 17 then 지급율17	when 18 then 지급율18	when 19 then 지급율19	when 20 then 지급율20
						when 21 then 지급율21	when 22 then 지급율22	when 23 then 지급율23	when 24 then 지급율24	when 25 then 지급율25
						when 26 then 지급율26	when 27 then 지급율27	when 28 then 지급율28	when 29 then 지급율29	when 30 then 지급율30
						when 31 then 지급율31	when 32 then 지급율32	when 33 then 지급율33	when 34 then 지급율34	when 35 then 지급율35
						when 36 then 지급율36   
						else 0 
					end
			 from	지급_유지규정 (nolock)
			 where	SEQ = @SEQ

	end --end of if~else

	-- 연체확인
	if @구분 = '연체'
	begin
		select @n유지지급율 = 연체 from 지급_유지규정 (nolock) where SEQ = @SEQ
	end -- end of if

	select @n유지수수료금액 = round(@n계산보험료 * (@n유지지급율/100.0),2)

	-- 총지급회차 이상이면 수수료지급종료
	if @경과회차 > @n총지급회차 set @n유지수수료금액 = 0

	-- 선지급 이내 유지수수료 = 0
	if (@경과회차 > 1 and @경과회차 <= @n선지급월)  set @n유지수수료금액 = 0


	RETURN @n유지수수료금액
END
