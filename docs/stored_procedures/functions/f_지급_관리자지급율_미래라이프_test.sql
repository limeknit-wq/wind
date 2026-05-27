-- Type: SQL_SCALAR_FUNCTION

-- 신전산 MegaNet 반영 완료

-- =============================================
-- Author:김종진
-- Create date: 2015.07.08
-- Description:	관리자규정 select

-- select * from [dbo].[관리자수수료규정]
-- select dbo.f_지급_관리자지급율_미래라이프_test(@본부코드,@지사코드,@지점코드,@계약일자,@직급코드,@생손보구분,@상품구분,@비고)
-- =============================================
create FUNCTION [dbo].[f_지급_관리자지급율_미래라이프_test]
(
  @본부코드		varchar(10)
 ,@지사코드		varchar(10)
 ,@지점코드		varchar(10)
 ,@계약일자		varchar(8)
 ,@직급코드		varchar(20)
 ,@생손보구분	varchar(10)
 ,@상품구분		varchar(20)
 ,@비고			varchar(100)
)
RETURNS float
AS
BEGIN
	DECLARE 
		 @n지급율	float = 0
		,@n본부코드	varchar(10) = ''
		,@n지사코드	varchar(10) = ''
		,@n지점코드	varchar(10) = ''
		,@nRowCnt	int = 0


	-- Step 1-1 : 영업조직 정의 ----------------------------------------------------------------
	if exists(select	'X' 
			  from		관리자수수료규정 (NOLOCK)
			  where		@계약일자 between 시작일자 and 종료일자 
			  and		수수료명 = '오버라이드_관리자'
			  and		본부 = @본부코드
			  and		지사 = @지사코드
			  and		지점 = @지점코드
			  and		직급코드 = @직급코드
			  and		isnull(비고,'') = @비고)
	begin
		select	@n본부코드 = @본부코드
		select	@n지사코드 = @지사코드
		select	@n지점코드 = @지점코드
	end 
	else begin
		select	@nRowCnt = count(*)
		from	관리자수수료규정  (NOLOCK)
		where	@계약일자 between 시작일자 and 종료일자 
	    and		수수료명 = '오버라이드_관리자'
		and		본부 = @본부코드
		and		직급코드 = @직급코드
		and		isnull(비고,'') = @비고

		if @nRowCnt >= 2
		begin
			if exists(select 'X' 
					  from	 관리자수수료규정 (NOLOCK)
					  where	 본부 = @본부코드
					  and	 지사 = @지사코드
					  and	 지점 = ''
					  and	 수수료명 = '오버라이드_관리자'
					  and	 직급코드 = @직급코드
					  and	 isnull(비고,'') = @비고)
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
	select	@n지급율 = 수수료율
	from	관리자수수료규정  (NOLOCK)
	where	@계약일자 between 시작일자 and 종료일자 
    and		수수료명 = '오버라이드_관리자'
	and		본부		= @n본부코드
	and		지사		= @n지사코드
	and		지점		= @n지점코드
	and		isnull(직급코드,'')	= @직급코드
	and		isnull(생손보구분,'') = @생손보구분
	and		isnull(상품구분,'') = @상품구분
	and		isnull(비고,'') = @비고

	if isnull(@n지급율,0) = 0
	begin
		select	@n지급율 = 수수료율
		from	관리자수수료규정  (NOLOCK)
		where	@계약일자 between 시작일자 and 종료일자 
		and		수수료명 = '오버라이드_관리자'
		and		본부		= @n본부코드
		and		지사		= @n지사코드
		and		지점		= @n지점코드
		and		isnull(직급코드,'')	= @직급코드
		and		isnull(상품구분,'') = @상품구분
		and		isnull(비고,'') = @비고
	end


	-- Return the result of the function
	RETURN @n지급율

END


