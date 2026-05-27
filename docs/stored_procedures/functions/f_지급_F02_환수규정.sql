-- Type: SQL_SCALAR_FUNCTION

-- 신전산 MegaNet 반영 완료

-- =============================================
-- Author: 김종진
-- Create date: 2016.11.23
-- Description:	지급수수료F-환수규정정의
-- =============================================
CREATE FUNCTION [dbo].[f_지급_F02_환수규정]
(
	 @본부코드	    varchar(10)
	,@지사코드	    varchar(10)
	,@지점코드	    varchar(10)
	,@계약일자	    varchar(8)
	,@제휴사코드	varchar(10)
	,@상품구분	    varchar(10)
	,@지급구분	    varchar(20)
)
RETURNS int
AS
BEGIN

	DECLARE 
		 @n환수규정		int = 0
		,@n본부코드		varchar(10) = ''
		,@n지사코드		varchar(10) = ''
		,@n지점코드		varchar(10) = ''
		,@nRowCnt		int = 0

	-- Step 1-1 : 영업조직 정의 ----------------------------------------------------------------
	if exists(select	'X' 
			  from		지급_환수규정 (NOLOCK) 
			  where		@계약일자 between 시작일자 and 종료일자 
			  and		보험사코드 = @제휴사코드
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
		from	지급_환수규정 (NOLOCK) 
		where	@계약일자 between 시작일자 and 종료일자 
		and		보험사코드 = @제휴사코드
		and		본부 = @본부코드

		if @nRowCnt >= 2
		begin
			if exists(select 'X' 
					  from	 지급_환수규정 (NOLOCK)
					  where	 @계약일자 between 시작일자 and 종료일자 
					  and	 보험사코드 = @제휴사코드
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

	-- Step 2 : 규정찾기 ---------------------------------------------------------------------
	select	@n환수규정 = SEQ
	from	지급_환수규정 (NOLOCK) 
	where	@계약일자 between 시작일자 and 종료일자 
	and		보험사코드	= @제휴사코드
	and		본부			= @n본부코드
	and		지사			= @n지사코드
	and		지점			= @n지점코드
	and		지급구분		= @지급구분
	and		isnull(상품구분,'')	= @상품구분

	if @n환수규정 = 0
		select	@n환수규정 = SEQ
		from	지급_환수규정  (NOLOCK)
		where	@계약일자 between 시작일자 and 종료일자 
		and		보험사코드	= @제휴사코드
		and		본부			= @n본부코드
		and		지사			= @n지사코드
		and		지점			= @n지점코드
		and		지급구분		= @지급구분
		and		isnull(상품구분,'')	= ''

	-- Return ---------------------------------------------------------------------------------
	RETURN @n환수규정

END
