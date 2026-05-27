-- Type: SQL_SCALAR_FUNCTION

-- 신전산 MegaNet 반영 완료

-- =============================================
-- Author:김종진
-- Create date: 2015.05.26
-- Description:	유지수수료-메가:미래라이프
-- =============================================
CREATE FUNCTION [dbo].[f_유지수수료_미래라이프]
(
     @계산보험료 float
    ,@경과회차   int
    ,@SEQ        int
	,@본부코드   varchar(10)
)
RETURNS float
AS
BEGIN
	-- Declare the return variable here
	DECLARE 
		   @유지지급율 float = 0
		  ,@유지지급액 float = 0

		  
	select @유지지급율 =  
			case @경과회차 
				when 1  then 지급율01	when 2  then 지급율02	when 3  then 지급율03	when 4  then 지급율04	when 5  then 지급율05
				when 6  then 지급율06	when 7  then 지급율07	when 8  then 지급율08	when 9  then 지급율09	when 10 then 지급율10
				when 11 then 지급율11	when 12 then 지급율12	when 13 then 지급율13	when 14 then 지급율14	when 15 then 지급율15
				when 16 then 지급율16	when 17 then 지급율17	when 18 then 지급율18	when 19 then 지급율19	when 20 then 지급율20
				when 21 then 지급율21	when 22 then 지급율22	when 23 then 지급율23	when 24 then 지급율24	when 25 then 지급율25
				when 26 then 지급율26	when 27 then 지급율27	when 28 then 지급율28	when 29 then 지급율29	when 30 then 지급율30
				when 31 then 지급율31	when 32 then 지급율32	when 33 then 지급율33	when 34 then 지급율34	when 35 then 지급율35
				when 36 then 지급율36 
				else 0 end
	from	유지수수료규정2 (nolock)
	where	본부 = @본부코드
	and		SEQ = @SEQ


	select @유지지급액 = @계산보험료 * (@유지지급율 / 100.0)

	RETURN @유지지급액

END
