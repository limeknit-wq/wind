-- Type: SQL_SCALAR_FUNCTION

 -- 신전산 MegaNet 반영 완료

-- =============================================
-- Author:김종진
-- Create date: 2015.06.25
-- Description:	지급수수료 규정 정의
-- =============================================
CREATE FUNCTION [dbo].[f_지급수수료규정정의]
(
	 @계약일자	    varchar(8)
	,@본부코드	    varchar(10)
	,@지사코드	    varchar(10)
	,@지점코드	    varchar(10)
	,@보험사구분	varchar(10)
	,@보험사코드	varchar(10)
	,@상품종류	    varchar(20)
	,@상품명		varchar(200)
	,@납입방법	    varchar(20)
)
RETURNS int
AS
BEGIN
	declare 
		 @n상품보종	varchar(20) = ''
		,@n본부코드	varchar(10) = ''
		,@n지사코드	varchar(10) = ''
		,@n지점코드	varchar(10) = ''
		,@nSeq		int = 0

		
	--select @n상품보종 = 구분3 from 공용코드 where 대표코드 = '07001' and 구분1 = @보험사구분 and 구분4 = @상품종류
	
	SELECT @n상품보종 = LTRIM(RTRIM(STR_RELATION3))
      FROM SY_HRCODE (NOLOCK) 
	 WHERE CL_CODE = 'IS22'
	   AND LTRIM(RTRIM(STR_RELATION6)) = @보험사구분 AND LTRIM(RTRIM(STR_RELATION5)) = @상품종류

	-- Step 1 : 영업조직 정의 ----------------------------------------------------------------
	if exists(select	'X' 
			  from		유지수수료규정2 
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
		if exists(select	'X' 
				  from		유지수수료규정2 
				  where		@계약일자 between 시작일자 and 종료일자 
				  and		보험사코드 = @보험사코드
				  and		본부 = @본부코드
				  and		지사 = @지사코드)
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
	end -- end of Step 1
		
	-- Step 2 : 상품에 대한 규정 찾기 = 있을경우 상품규정 -----------------------------------------
	if exists(select	'X'
			  from		유지수수료규정2
			  where		@계약일자 between 시작일자 and 종료일자 
			  and		보험사코드 = @보험사코드
			  and		본부 = @n본부코드
			  and		지사 = @n지사코드
			  and		지점 = @n지점코드
			  and		상품명 = @상품명)
	begin

		select	@nSeq = SEQ
		from	유지수수료규정2
		where	@계약일자 between 시작일자 and 종료일자 
	    and		보험사코드 = @보험사코드
		and		본부		= @n본부코드
		and		지사		= @n지사코드
		and		지점		= @n지점코드
		and		상품명	= @상품명
		and		납입주기	= @납입방법

		if @nSeq = 0
			select	@nSeq = SEQ
			from	유지수수료규정2
			where	@계약일자 between 시작일자 and 종료일자 
		    and		보험사코드 = @보험사코드
			and		본부		= @n본부코드
			and		지사		= @n지사코드
			and		지점		= @n지점코드
			and		상품명	= @상품명
			and		납입주기	= ''

		goto rtnSEQ;
	end -- end of Step2

	-- Step 3 : 상품보종 ---------------------------------------------------------------------------
	if @nSeq = 0
		select	@nSeq = SEQ
		from	유지수수료규정2
		where	@계약일자 between 시작일자 and 종료일자 
	    and		보험사코드 = @보험사코드
		and		본부		= @n본부코드
		and		지사		= @n지사코드
		and		지점		= @n지점코드
		and		상품구분	= @n상품보종
		and		납입주기	= @납입방법


	if @nSeq = 0
		select	@nSeq = SEQ
		from	유지수수료규정2
		where	@계약일자 between 시작일자 and 종료일자 
	    and		보험사코드 = @보험사코드
		and		본부		= @n본부코드
		and		지사		= @n지사코드
		and		지점		= @n지점코드
		and		상품구분	= @n상품보종
		and		납입주기	= ''

		goto rtnSEQ;

rtnSEQ:
		return @nSeq

END
