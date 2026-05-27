-- Type: SQL_SCALAR_FUNCTION

-- 신전산 MegaNet 반영 완료

/*****************************************************
            (표준) 환수수수료 - 환수율(%) 찾기

 -- 생성일자 : 2017.08.09 백성흠
******************************************************/
CREATE FUNCTION [dbo].[f_지급_환수규정_표준]
(
	 @본부코드	    varchar(10)
	,@지사코드	    varchar(10)
	,@지점코드	    varchar(10)
	,@계약일자	    varchar(8)
	,@보험사코드	varchar(10)
	,@상품구분	    varchar(10)
	,@지급구분	    varchar(20)
	,@수수료직급	varchar(20)
	,@미유지회차	int
)
RETURNS NUMERIC(18,3)
AS
BEGIN

	DECLARE 
		 @n환수규정		int = 0
		,@n본부코드		varchar(10) = ''
		,@n지사코드		varchar(10) = ''
		,@n지점코드		varchar(10) = ''
		,@n수수료직급	varchar(20) = ''
		,@nRowCnt		int = 0
		,@환수율        NUMERIC(18,3) = 0

	set @본부코드	= isnull(@본부코드,'');
	set @지사코드	= isnull(@지사코드,'');
	set @지점코드	= isnull(@지점코드,'');
	set @계약일자	= isnull(@계약일자,'');
	set @보험사코드	= isnull(@보험사코드,'');
	set @상품구분	= isnull(@상품구분,'');
	set @지급구분	= isnull(@지급구분,'');
	set @수수료직급	= isnull(@수수료직급,'');
	set @미유지회차	= isnull(@미유지회차,0);


	-- Step 1-1 : 영업조직 정의 ----------------------------------------------------------------
	if exists(select	'X' 
			  from		지급_환수규정_표준 (NOLOCK) 
			  where		@계약일자 between 시작일자 and 종료일자 
			  and		보험사코드 = @보험사코드
			  and		본부 = @본부코드
			  and		지사 = @지사코드
			  and		지점 = @지점코드)
	begin
		select	@n본부코드 = @본부코드
		select	@n지사코드 = @지사코드
		select	@n지점코드 = @지점코드
	end 
	else begin
		select	@nRowCnt = count(*)
		from	지급_환수규정_표준 (NOLOCK) 
		where	@계약일자 between 시작일자 and 종료일자 
		and		보험사코드 = @보험사코드
		and		본부 = @본부코드

		if @nRowCnt >= 2
		begin
			if exists(select 'X' 
					  from	 지급_환수규정_표준 (NOLOCK)
					  where	 @계약일자 between 시작일자 and 종료일자 
					  and	 보험사코드 = @보험사코드
					  and	 본부 = @본부코드
					  and	 지사 = @지사코드
					  and	 지점 = '')
			begin
				select	@n본부코드 = @본부코드
				select	@n지사코드 = @지사코드
				select	@n지점코드 = ''
			end
			else begin
				select	@n본부코드 = @본부코드
				select	@n지사코드 = ''
				select	@n지점코드 = ''
			end
		end
		else
		begin
			select	@n본부코드 = @본부코드
			select	@n지사코드 = ''
			select	@n지점코드 = ''
		end
	end -- end of Step 1-1

	-- Step 1-2 : 수수료직급 ----------------------------------------------------------------
	set @n수수료직급 = ''
	if exists(select	'X' 
			  from		지급_환수규정_표준 (NOLOCK) 
			  where		@계약일자 between 시작일자 and 종료일자 
			  and		보험사코드	= @보험사코드
			  and		본부		= @n본부코드
			  and		직급		= @수수료직급)
	begin
		select	@n수수료직급 = @수수료직급
	end -- end of Step 1-2

	-- Step 2 : 규정찾기 ---------------------------------------------------------------------
	select	@n환수규정 = SEQ
	from	지급_환수규정_표준 (NOLOCK) 
	where	@계약일자 between 시작일자 and 종료일자 
	and		보험사코드	= @보험사코드
	and		본부			= @n본부코드
	and		지사			= @n지사코드
	and		지점			= @n지점코드
	and		지급구분		= @지급구분
	and		isnull(직급,'')		= @n수수료직급
	and		isnull(상품구분,'')	= @상품구분

	if @n환수규정 = 0
		select	@n환수규정 = SEQ
		from	지급_환수규정_표준 (NOLOCK) 
		where	@계약일자 between 시작일자 and 종료일자 
		and		보험사코드	= @보험사코드
		and		본부			= @n본부코드
		and		지사			= @n지사코드
		and		지점			= @n지점코드
		and		지급구분		= @지급구분
		and		isnull(직급,'')		= @n수수료직급
		and		isnull(상품구분,'')	= ''


	-- Step 3 환수율 ------------------------------------------------------------------------
	select	@환수율 = case @미유지회차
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
	from	지급_환수규정_표준 (NOLOCK) 
	where	SEQ = @n환수규정 		


	-- Return ---------------------------------------------------------------------------------
	RETURN @환수율

END
