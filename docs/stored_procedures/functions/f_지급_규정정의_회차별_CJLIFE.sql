-- Type: SQL_SCALAR_FUNCTION


-- 신전산 MegaNet 반영 완료

/*********************************************************************
               수수료 지급율 (사원별) : CJLIFE 사용
-- 참고사항 
    : 61회차 ~ 이상인 회차가 있을 경우 60회차 지급율 적용함 (※수금/갱신 수수료 때문)

-- 회차별 지급율 조회
-- 1.생성일자: 2020.04.03 (백성흠)
*********************************************************************/
CREATE FUNCTION [dbo].[f_지급_규정정의_회차별_CJLIFE]
(
	 @SEQ		 int
	,@납입회차	 int
	,@마감일자	 varchar(10)
)
RETURNS numeric(5,2)
AS
BEGIN
	DECLARE
		 @n지급제한일자 VARCHAR(10) = ''
		,@n총지급회차	INT = 0
		,@n선지급월		INT = 0
		,@n지급율		NUMERIC(5,2) = 0
		,@nLoop			INT = 1
		
		
	/**********************************************************************************************
	                            1. 기초정보 설정 (시작)
	***********************************************************************************************/
	-- 수수료규정
	select	 @n총지급회차 = isnull(총지급회차,0) 
			,@n선지급월   = isnull(선지급월,0)
			,@n지급제한일자 = isnull(지급제한일자,'')
	from	지급_유지규정_사원 as a (nolock)
	where	SEQ = @SEQ
	/**********************************************************************************************
	                            1. 기초정보 설정 (끝)
	***********************************************************************************************/

	/**********************************************************************************************
	                            2. 회차별 지급율 설정 (시작)
	***********************************************************************************************/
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
			where	SEQ = @SEQ

			select @nLoop = @nLoop + 1
		end	

		--60회차 이상일 경우 : 60회차 지급율 적용
		IF @납입회차 > 60
		BEGIN
		    SELECT @n지급율 = ISNULL(지급율60,0) FROM 지급_유지규정_사원 (NOLOCK) WHERE	SEQ = @SEQ;
		END
	end 
	else 
	begin
	       IF @납입회차 <= 60
		   BEGIN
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
		        where	SEQ = @SEQ
		   END
	       ELSE   --60회차 이상일 경우 : 60회차 지급율 적용
		   BEGIN
		        SELECT @n지급율 = ISNULL(지급율60,0) FROM 지급_유지규정_사원 (NOLOCK) WHERE	SEQ = @SEQ;
		   END
	end -- end of if~else
	/**********************************************************************************************
	                            2. 회차별 지급율 설정 (끝)
	***********************************************************************************************/


	/**********************************************************************************************
	                            3. 최종 지급율 설정 (시작)
	***********************************************************************************************/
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
	/**********************************************************************************************
	                            3. 최종 지급율 설정 (끝)
	***********************************************************************************************/
		
	goto nResult;

	-- Return the result of the function
nResult:

	RETURN @n지급율;

END

