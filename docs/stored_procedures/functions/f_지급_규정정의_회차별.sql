-- Type: SQL_SCALAR_FUNCTION

-- 신전산 MegaNet 반영 완료

-- =============================================
-- Author:	김종진
-- Create date: 2016.09.01
-- Description:	수수료 지급율

/*
select a.* 
from 지급_유지규정_사원 as a 
     inner join 사원마스터V as b on a.사원코드 = b.사원코드
where b.사업단 = '0000000006'
*/

-- 사용하는 곳
-- P_수수료상세_사원_메가부산 --> 메가금융서비스

-- =============================================
CREATE FUNCTION [dbo].[f_지급_규정정의_회차별]
(
	 @사원코드	 varchar(10)
	,@보험사코드 varchar(10)
	,@보험사구분 varchar(10)
	,@납입회차	 int
	,@계약일자	 varchar(10)
	,@상품보종	 varchar(10)
	,@본부코드	 varchar(10)
	,@마감일자	 varchar(10)
)
RETURNS numeric(5,2)
AS
BEGIN
	DECLARE
		 @n보험사코드	varchar(10) = ''
		,@n상품보종		varchar(10) = ''
		,@n지급제한일자 varchar(10) = ''
		,@n총지급회차	int = 0
		,@n선지급월		int = 0
		,@n지급율		numeric(5,2) = 0
		,@nLoop			int = 1
		,@n규정번호		int = 0;

	-- 변수초기화
	if exists(select 'X' from 지급_유지규정_사원 (NOLOCK) 
	            where 보험사코드 = @보험사코드 and 사원코드 = @사원코드 and 상품보종 = @상품보종
				and		@계약일자 between 시작일자 and 종료일자  ) -- 2021.03.05 전체로 신 규정 발생할수 있음 기간조건 추가
	begin
		select @n보험사코드 = @보험사코드;
	end -- end of if

	-- 규정 존재 유/무 확인
	if not exists(select 'X' from 지급_유지규정_사원 (NOLOCK) 
	               where 보험사코드 = @n보험사코드 and 사원코드 = @사원코드
				   and		@계약일자 between 시작일자 and 종료일자 ) -- 2021.03.05 전체로 신 규정 발생할수 있음 기간조건 추가
	begin
		set @n지급율 = 0;

		goto nResult;
	end -- end of if

	-- 사업단별 상품보종 정의
	select @n상품보종 = case when @본부코드 in('0000000006','0000000010') -- 메가부산,CJLIFE
							 then (case when @상품보종 in('일반','자동차') 
										then @상품보종 
										else '장기'
								   end)
							 else ''
	                    end;

	-- 수수료규정
	select	@n규정번호 = a.SEQ 
			,@n총지급회차 = isnull(총지급회차,0) 
			,@n선지급월  = isnull(선지급월,0)
			,@n지급제한일자 = isnull(지급제한일자,'')
	from	지급_유지규정_사원 as a (nolock)
	where	@계약일자 between 시작일자 and 종료일자 
	and		보험사코드	= @n보험사코드
	and		상품보종	= @n상품보종
	and		보험사구분	= @보험사구분
	and		사원코드	= @사원코드;

	if @n선지급월 <> 0
	begin
	    while @nLoop <= @n선지급월
		begin 
			select @n지급율 = @n지급율 
							  + case @납입회차 
									when 1  then 지급율01 when 2  then 지급율02 when 3  then 지급율03 when 4  then 지급율04 when 5  then 지급율05
									when 6  then 지급율06 when 7  then 지급율07 when 8  then 지급율08 when 9  then 지급율09 when 10 then 지급율10
									when 11 then 지급율11 when 12 then 지급율12 when 13 then 지급율13 when 14 then 지급율14 when 15 then 지급율15
									when 16 then 지급율16 when 17 then 지급율17 when 18 then 지급율18 when 19 then 지급율19 when 20 then 지급율20
									when 21 then 지급율21 when 22 then 지급율22 when 23 then 지급율23 when 24 then 지급율24 when 25 then 지급율25
									when 26 then 지급율26 when 27 then 지급율27 when 28 then 지급율28 when 29 then 지급율29 when 30 then 지급율30
									when 31 then 지급율31 when 32 then 지급율32 when 33 then 지급율33 when 34 then 지급율34 when 35 then 지급율35
									when 36 then 지급율36 when 37 then 지급율37 when 38 then 지급율38 when 39 then 지급율39 when 40 then 지급율40
									when 41 then 지급율41 when 42 then 지급율42 when 43 then 지급율43 when 44 then 지급율44 when 45 then 지급율45
									when 46 then 지급율46 when 47 then 지급율47 when 48 then 지급율48 when 49 then 지급율49 when 50 then 지급율50
									when 51 then 지급율51 when 52 then 지급율52 when 53 then 지급율53 when 54 then 지급율54 when 55 then 지급율55
									when 56 then 지급율56 when 57 then 지급율57 when 58 then 지급율58 when 59 then 지급율59 when 60 then 지급율60
									else 0
								end
			from	지급_유지규정_사원 (nolock)
			where	SEQ = @n규정번호

			select @nLoop = @nLoop + 1
		end	
	end 
	else 
	begin
		select @n지급율 = case @납입회차 
								when 1  then 지급율01 when 2  then 지급율02 when 3  then 지급율03 when 4  then 지급율04 when 5  then 지급율05
								when 6  then 지급율06 when 7  then 지급율07 when 8  then 지급율08 when 9  then 지급율09 when 10 then 지급율10
								when 11 then 지급율11 when 12 then 지급율12 when 13 then 지급율13 when 14 then 지급율14 when 15 then 지급율15
								when 16 then 지급율16 when 17 then 지급율17 when 18 then 지급율18 when 19 then 지급율19 when 20 then 지급율20
								when 21 then 지급율21 when 22 then 지급율22 when 23 then 지급율23 when 24 then 지급율24 when 25 then 지급율25
								when 26 then 지급율26 when 27 then 지급율27 when 28 then 지급율28 when 29 then 지급율29 when 30 then 지급율30
								when 31 then 지급율31 when 32 then 지급율32 when 33 then 지급율33 when 34 then 지급율34 when 35 then 지급율35
								when 36 then 지급율36 when 37 then 지급율37 when 38 then 지급율38 when 39 then 지급율39 when 40 then 지급율40
								when 41 then 지급율41 when 42 then 지급율42 when 43 then 지급율43 when 44 then 지급율44 when 45 then 지급율45
								when 46 then 지급율46 when 47 then 지급율47 when 48 then 지급율48 when 49 then 지급율49 when 50 then 지급율50
								when 51 then 지급율51 when 52 then 지급율52 when 53 then 지급율53 when 54 then 지급율54 when 55 then 지급율55
								when 56 then 지급율56 when 57 then 지급율57 when 58 then 지급율58 when 59 then 지급율59 when 60 then 지급율60
								else 0
							end
		from	지급_유지규정_사원 (nolock)
		where	SEQ = @n규정번호

	end -- end of if~else

	-- 총지급회차 & 선지급월 확인
	select @n지급율 = case when @n총지급회차 < @납입회차 then 0 else @n지급율 end

	select @n지급율 = case when @n선지급월 <> 0 
		                   then (case when (@납입회차 = 1 and @n선지급월 > @납입회차) then @n지급율 else 0 end)
						   else @n지급율 -- 회차별 지급율 
					  end

	select @n지급율 = case when (@n지급제한일자 <> '' and @n지급제한일자 <= @마감일자)
						   then 0
						   else @n지급율	
					  end 
	
	goto nResult;

	-- Return the result of the function
nResult:

	RETURN @n지급율;

END
