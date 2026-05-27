-- Type: SQL_SCALAR_FUNCTION

-- 신전산 MegaNet 반영 완료

-- =============================================
-- Author: 김종진
-- Create date: 2016.11.23
-- Description:	수수료규정(F) - 지급규정정의
-- =============================================
CREATE FUNCTION [dbo].[f_지급_F01_규정정의]
(
	 @계약일자	varchar(8)
	,@본부코드	varchar(10)
	,@지사코드	varchar(10)
	,@지점코드	varchar(10)
	,@보험사구분	varchar(10)
	,@보험사코드	varchar(10)
	,@상품종류		varchar(20)
	,@상품명		varchar(200)
	,@납입방법		varchar(20)
	,@수수료직급	varchar(10)
)
RETURNS int
AS
BEGIN
	declare 
		 @n상품보종	  varchar(20) = ''
		,@n본부코드	  varchar(10) = ''
		,@n지사코드	  varchar(10) = ''
		,@n지점코드	  varchar(10) = ''
		,@n수수료직급 varchar(20) = ''
		,@nSeq		  int = 0
		,@nRowCnt	  int = 0

	
	--select @n상품보종 = 구분3 from 공용코드 where 대표코드 = '07001' and 구분1 = @보험사구분 and 구분4 = @상품종류
	select @n상품보종 = @상품종류

	-- Step 1-1 : 영업조직 정의 ----------------------------------------------------------------
	if exists(select	'X' 
			  from		지급_유지규정 (NOLOCK) 
			  where		@계약일자 between 시작일자 and 종료일자 
			  and		수수료직급 = @수수료직급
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
		from	지급_유지규정 (NOLOCK) 
		where	@계약일자 between 시작일자 and 종료일자 
		and		수수료직급 = @수수료직급
		and		보험사코드 = @보험사코드
		and		본부 = @본부코드

		if @nRowCnt >= 2
		begin
			if exists(select 'X' 
					  from	 지급_유지규정 (NOLOCK)
					  where	 @계약일자 between 시작일자 and 종료일자 
					  and	 수수료직급 = @수수료직급
					  and	 본부 = @본부코드
					  and	 지사 = @지사코드
					  and	 지점 = ''
					  and	 보험사코드 = @보험사코드)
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
	
	-- Step 2 : 상품에 대한 규정 찾기 = 있을경우 상품규정 -----------------------------------------
	if exists(select	'X'
			  from		지급_유지규정 (NOLOCK)
			  where		@계약일자 between 시작일자 and 종료일자 
			  and		수수료직급 = @수수료직급
			  and		보험사코드 = @보험사코드
			  and		본부 = @n본부코드
			  and		지사 = @n지사코드
			  and		지점 = @n지점코드
			  and		상품명 = @상품명)
	begin

		select	@nSeq = SEQ
		from	지급_유지규정 (NOLOCK)
		where	@계약일자 between 시작일자 and 종료일자 
		and		수수료직급 = @수수료직급
	    and		보험사코드 = @보험사코드
		and		본부	= @n본부코드
		and		지사	= @n지사코드
		and		지점	= @n지점코드
		and		상품명	= @상품명
		and		납입주기= @납입방법

		if @nSeq = 0
			select	@nSeq = SEQ
			from	지급_유지규정 (NOLOCK)
			where	@계약일자 between 시작일자 and 종료일자 
			and		수수료직급 = @수수료직급
		    and		보험사코드 = @보험사코드
			and		본부	= @n본부코드
			and		지사	= @n지사코드
			and		지점	= @n지점코드
			and		상품명	= @상품명
			and		납입주기	= ''

		goto rtnSEQ;
	end -- end of Step2

	-- Step 3 : 상품보종 ---------------------------------------------------------------------------
	if @nSeq = 0
		select	@nSeq = SEQ
		from	지급_유지규정 (NOLOCK)
		where	@계약일자 between 시작일자 and 종료일자 
		and		수수료직급 = @수수료직급
	    and		보험사코드 = @보험사코드
		and		본부		= @n본부코드
		and		지사		= @n지사코드
		and		지점		= @n지점코드
		and		상품구분	= @n상품보종
		and		납입주기	= @납입방법

	if @nSeq = 0
		select	@nSeq = SEQ
		from	지급_유지규정 (NOLOCK)
		where	@계약일자 between 시작일자 and 종료일자 
		and		수수료직급 = @수수료직급
	    and		보험사코드 = @보험사코드
		and		본부		= @n본부코드
		and		지사		= @n지사코드
		and		지점		= @n지점코드
		and		상품구분	= @n상품보종
		and		납입주기	= ''

	-- Step 4 : 영업조직 만 규정 정의 ---------------------------------------------------------------
	if @nSeq = 0
		select	@nSeq = SEQ
		from	지급_유지규정 (NOLOCK)
		where	@계약일자 between 시작일자 and 종료일자 
		and		수수료직급 = @수수료직급
	    and		보험사코드 = @보험사코드
		and		본부		= @n본부코드
		and		지사		= @n지사코드
		and		지점		= @n지점코드
		and		상품구분	= ''
		and		납입주기	= ''

		goto rtnSEQ;

rtnSEQ:
		return @nSeq

END
