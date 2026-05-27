-- Type: SQL_SCALAR_FUNCTION

-- 신전산 MegaNet 반영 완료

-- =============================================
-- Author: 김종진
-- Create date: 2016.11.23
-- Description:	환수수수료 - 구계약 환수수수료
-- =============================================
CREATE FUNCTION [dbo].[f_지급_F05_구계약환수금액]
(
	 @환수SEQ		int
	,@초회유지SEQ	int
	,@미유지회차	int	
	,@환산보험료	float
	,@계약상태		varchar(20)
	,@마감일자		varchar(10)
)
RETURNS numeric(18,2)
AS
BEGIN

	declare 
		 @n계산보험료		numeric(18,2) = 0
		,@n유지수수료금액	numeric(18,2) = 0
		,@n환수율			numeric(18,2) = 0
		,@n초회지급율		numeric(18,2) = 0
		,@n유지지급율		numeric(18,2) = 0
		,@n환수금액			numeric(18,2) = 0
		,@nI				int = 0
		,@n본부				varchar(10) = ''
		,@n분급				varchar(10) = '';

	-- 지급율에 따른 지급액산출 --------------------------------------------------------------------------------------------------------- 
	select	@n초회지급율 = 초회수수료율
	,		@n분급		 = 수수료직급
	from	지급_유지규정 (nolock)
	where	SEQ = @초회유지SEQ

	select @n유지지급율 = @n초회지급율;

	while @nI <= (@미유지회차-1) 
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
		 where	SEQ = @초회유지SEQ

		 select	@nI = @nI + 1
	end --end of while

	select @n유지수수료금액 = @환산보험료 * @n유지지급율/100.0

	 		

	-- 환수 계산 ---------------------------------------------------------------------------------------------------------------------------
	select	@n환수율 = case @미유지회차
							when 2	then 환수율2 when 3	then 환수율3 when 4	then 환수율4 when 5	then 환수율5 when 6	then 환수율6	
							when 7	then 환수율7 when 8	then 환수율8 when 9	then 환수율9 when 10 then 환수율10 when 11 then 환수율11
							when 12 then 환수율12 when 13 then 환수율13 when 14 then 환수율14 when 15 then 환수율15 when 16 then 환수율16
							when 17 then 환수율17 when 18 then 환수율18 when 19 then 환수율19 when 20 then 환수율20 when 21 then 환수율21
							when 22 then 환수율22 when 23 then 환수율23 when 24 then 환수율24
							else 0
					   end
	from	지급_환수규정
	where	SEQ = @환수SEQ 		


	select	@n환수금액 = case when @계약상태 in('실효','해약','해지') then round(@n유지수수료금액 * @n환수율 / 100.0,2)
							  when @계약상태 in('청약철회','품보','취소') then @n유지수수료금액 --계약상태 '취소'구분 추가 , '해지' 제외
						 end

	select @n본부 = 본부 from 지급_환수규정 (NOLOCK) where SEQ = @환수SEQ

	--18.08.08 이상민과장 메가웰스 분급 환수는 0 처리
	IF @n본부 = '0000000012' AND @n분급 = '분급'
		SET @n환수금액 = 0;

	RETURN @n환수금액

END
