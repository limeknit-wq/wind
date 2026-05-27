-- Type: SQL_SCALAR_FUNCTION

-- 신전산 MegaNet 반영 완료

/*************************************************************
                f_지급_규정정의_표준_유지지급율

 --1.2017.05.18 백성흠

 -- select dbo.f_지급_규정정의_표준_유지지급율(327,1)
 *************************************************************/
CREATE FUNCTION [dbo].[f_지급_규정정의_표준_유지지급율](
     @SEQ			int
    ,@지급회차		int
)
RETURNS numeric(18,3)
--RETURNS VARCHAR(100)  --검증할때 사용함
AS
BEGIN

	DECLARE 
		 @n유지지급율    numeric(18,3) = 0
		,@n초회수수료율	 numeric(18,3) = 0
		,@n총선지급율	 numeric(18,3) = 0
		,@n총지급회차    int = 0
		,@n선지급월	     int = 0
		,@nLoop	         int = 1

	/**********************************************************************************************
	                            1. 기초정보 설정 (시작)
	***********************************************************************************************/
	-- 변수 초기화
	SET	@nLoop = @지급회차;
	
	SELECT	 @n총지급회차	= ISNULL(총지급회차,0)
			,@n선지급월		= ISNULL(선지급월,0)
			,@n초회수수료율	= ISNULL(초회수수료율,0)
			,@n총선지급율	= ISNULL(총선지급율,0)
	FROM	지급_유지규정_표준 (NOLOCK)
	WHERE	SEQ = @SEQ

    IF ISNULL(@n선지급월,0) = 0 SET @n선지급월 = 0;
	/**********************************************************************************************
	                            1. 기초정보 설정 (끝)
	***********************************************************************************************/


	/**********************************************************************************************
	                            2. 회차별 지급율 설정 (시작)
	***********************************************************************************************/
	--1. 1회차일 경우 : 초회수수료율 더함
	IF @지급회차 = 1 SET @n유지지급율 = @n유지지급율 + @n초회수수료율;

	-- 초회/유지율 산출
	IF (@지급회차 = 1  AND @n선지급월 <> 0)
	BEGIN
	    SELECT @n유지지급율 = @n유지지급율 + @n총선지급율

		--아래 로직은 사용하지 않음(※이유:1회차인 경우에는 초회수수료율, 총선지급율 사용함)
	    /*
	    WHILE (@nLoop <= @n선지급월)
		BEGIN
			SELECT @n유지지급율 = @n유지지급율 + 
				   case @nLoop 
						when 2  then 지급율02	when 3  then 지급율03	when 4  then 지급율04	when 5  then 지급율05
						when 6  then 지급율06	when 7  then 지급율07	when 8  then 지급율08	when 9  then 지급율09	when 10 then 지급율10
						when 11 then 지급율11	when 12 then 지급율12	when 13 then 지급율13	when 14 then 지급율14	when 15 then 지급율15
						when 16 then 지급율16	when 17 then 지급율17	when 18 then 지급율18	when 19 then 지급율19	when 20 then 지급율20
						when 21 then 지급율21	when 22 then 지급율22	when 23 then 지급율23	when 24 then 지급율24	when 25 then 지급율25
						when 26 then 지급율26	when 27 then 지급율27	when 28 then 지급율28	when 29 then 지급율29	when 30 then 지급율30
						when 31 then 지급율31	when 32 then 지급율32	when 33 then 지급율33	when 34 then 지급율34	when 35 then 지급율35
						when 36 then 지급율36   when 37 then 지급율37   when 38 then 지급율38   when 39 then 지급율39   when 40 then 지급율40
						when 41 then 지급율41   when 42 then 지급율42   when 43 then 지급율43   when 44 then 지급율44   when 45 then 지급율45
						when 46 then 지급율46   when 47 then 지급율47   when 48 then 지급율48   when 49 then 지급율49   when 50 then 지급율50
						when 51 then 지급율51   when 52 then 지급율52   when 53 then 지급율53   when 54 then 지급율54   when 55 then 지급율55
						when 56 then 지급율56   when 57 then 지급율57   when 58 then 지급율58   when 59 then 지급율59   when 60 then 지급율60
						else 0 
					end
			 FROM	지급_유지규정_표준 (NOLOCK)
			 WHERE	SEQ = @SEQ

			 SET @nLoop = @nLoop + 1;
		END --end of while
		*/

		/*
	    --검증용			       
	    return '1:'+'규정번호 : '+convert(varchar,@SEQ) + ' /총지급회차 : '+convert(varchar,@n총지급회차) + ' /선지급월 : '+convert(varchar,@n선지급월)
	               + ' /지급율 : '+convert(varchar,@n유지지급율) + ' /@nLoop : '+convert(varchar,@nLoop)
        */
	END
	ELSE
	BEGIN
			SELECT @n유지지급율 =  
				   case @지급회차 
						when 1  then 지급율01	when 2  then 지급율02	when 3  then 지급율03	when 4  then 지급율04	when 5  then 지급율05
						when 6  then 지급율06	when 7  then 지급율07	when 8  then 지급율08	when 9  then 지급율09	when 10 then 지급율10
						when 11 then 지급율11	when 12 then 지급율12	when 13 then 지급율13	when 14 then 지급율14	when 15 then 지급율15
						when 16 then 지급율16	when 17 then 지급율17	when 18 then 지급율18	when 19 then 지급율19	when 20 then 지급율20
						when 21 then 지급율21	when 22 then 지급율22	when 23 then 지급율23	when 24 then 지급율24	when 25 then 지급율25
						when 26 then 지급율26	when 27 then 지급율27	when 28 then 지급율28	when 29 then 지급율29	when 30 then 지급율30
						when 31 then 지급율31	when 32 then 지급율32	when 33 then 지급율33	when 34 then 지급율34	when 35 then 지급율35
						when 36 then 지급율36   when 37 then 지급율37   when 38 then 지급율38   when 39 then 지급율39   when 40 then 지급율40
						when 41 then 지급율41   when 42 then 지급율42   when 43 then 지급율43   when 44 then 지급율44   when 45 then 지급율45
						when 46 then 지급율46   when 47 then 지급율47   when 48 then 지급율48   when 49 then 지급율49   when 50 then 지급율50
						when 51 then 지급율51   when 52 then 지급율52   when 53 then 지급율53   when 54 then 지급율54   when 55 then 지급율55
						when 56 then 지급율56   when 57 then 지급율57   when 58 then 지급율58   when 59 then 지급율59   when 60 then 지급율60
						else 0 
					end
			 FROM	지급_유지규정_표준 (NOLOCK)
			 WHERE	SEQ = @SEQ
	END --end of if~else
	/**********************************************************************************************
	                            2. 회차별 지급율 설정 (끝)
	***********************************************************************************************/

	/*
	--검증용
	return '2:'+'규정번호 : '+convert(varchar,@SEQ) + ' /총지급회차 : '+convert(varchar,@n총지급회차) + ' /선지급월 : '+convert(varchar,@n선지급월)
	           + ' /지급율 : '+convert(varchar,@n유지지급율)
    */

	/**********************************************************************************************
	                            3. 최종 지급율 설정 (시작)
	***********************************************************************************************/
	--1.총지급회차 이상이면 수수료지급종료
	--if @지급회차 > @n총지급회차 set @n유지지급율 = 0

	--2.지급회차가 선지급회차 이내에 있다면 지급율 = 0
	/*
	SELECT @n유지지급율 = (CASE WHEN @n선지급월 <> 0 
		                        THEN (CASE WHEN (@지급회차 > 1 AND @n선지급월 >= @지급회차) THEN 0 ELSE @n유지지급율 END)
						        ELSE @n유지지급율 -- 회차별 지급율 
					            END)
    */
	/**********************************************************************************************
	                            3. 최종 지급율 설정 (끝)
	***********************************************************************************************/

	RETURN @n유지지급율
END


