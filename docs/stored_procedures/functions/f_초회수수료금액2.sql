-- Type: SQL_SCALAR_FUNCTION

 -- 신전산 MegaNet 반영 완료

CREATE FUNCTION [dbo].[f_초회수수료금액2]
(
	 @계산보험료  float
	,@경과회차	  int
	,@SEQ		  int
	,@본부코드	  varchar(10)
	,@납입기간	  varchar(20)
)
RETURNS float
AS
BEGIN
	DECLARE  
		 @초회수수료금액   float = 0
		,@초회수수료율	   float = 0
		,@n납입기간		   varchar(20) = ''

	select @n납입기간 = case when @납입기간 <> '일시납' then '' else @납입기간 end

	select	@초회수수료율 = 초회수수료율
	from	유지수수료규정2 (nolock) 
	where	본부 = @본부코드
	and		isnull(납입주기,'') = @n납입기간
	and		SEQ = @SEQ

    select @초회수수료금액 = case when @계산보험료 = 0 then 0 else @계산보험료 * (@초회수수료율/100.0) end

	RETURN @초회수수료금액
END

