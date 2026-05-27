-- Type: SQL_SCALAR_FUNCTION


-- =============================================
-- Author:김종진
-- Create date: 2015.07.04
-- Description:	환수수수료-규정찾기
-- select * from 지급_환수규정 where 본부 = '0000012'

-- =============================================
CREATE FUNCTION [dbo].[f_지급_환수규정]
(
	 @본부코드	varchar(10)
	,@지사코드	varchar(10)
	,@지점코드	varchar(10)
	,@계약일자	varchar(8)
	,@제휴사코드	varchar(10)
	,@상품구분	varchar(10)
	,@지급구분	varchar(20)
	,@수수료직급	varchar(20)
)
RETURNS int
AS
BEGIN

	DECLARE 
		 @n환수규정		int
		,@n본부코드		varchar(10)
		,@n지사코드		varchar(10)
		,@n지점코드		varchar(10)
		,@n수수료직급	varchar(20)
		,@n상품보종		varchar(20)
		,@nRowCnt		int;

	set @n환수규정 = 0;
	set @n수수료직급 = '';

	if @본부코드 in ('0000000002','0000000012')
	begin
		select @n상품보종 = @상품구분;
	end
	else 
	begin
		 --select	@n상품보종 = 구분3 from 공용코드 where 대표코드='07001' and 구분1 = (select 보험사구분 from 보험사코드 where 보험사코드 = @제휴사코드) and 구분4 = @상품구분

         --신전산(메가넷) : 중분류
         SELECT @상품구분 = LTRIM(RTRIM(STR_RELATION3))
           FROM SY_HRCODE (NOLOCK)
          WHERE CL_CODE = 'IS22' AND CD_CODE <> '*'
           AND  LTRIM(RTRIM(STR_RELATION5)) = @상품구분
		   AND  LTRIM(RTRIM(STR_RELATION6)) = (CASE WHEN LEFT(@제휴사코드,4) = 'ISR1' THEN '생보' ELSE '손보' END)
	end;



	-- Step 1-1 : 영업조직 정의 ----------------------------------------------------------------
	if exists(select	'X' 
			  from		지급_환수규정 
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
		from	지급_환수규정 
		where	@계약일자 between 시작일자 and 종료일자 
		and		보험사코드 = @제휴사코드
		and		본부 = @본부코드

		if @nRowCnt >= 2
		begin
			if exists(select 'X' 
					  from	 지급_환수규정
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
	from	지급_환수규정 
	where	@계약일자 between 시작일자 and 종료일자 
	and		보험사코드	= @제휴사코드
	and		본부			= @n본부코드
	and		지사			= @n지사코드
	and		지점			= @n지점코드
	and		지급구분		= @지급구분
	and		isnull(직급,'')		= @n수수료직급
	and		isnull(상품구분,'')	= @n상품보종

	if @n환수규정 = 0
		select	@n환수규정 = SEQ
		from	지급_환수규정 
		where	@계약일자 between 시작일자 and 종료일자 
		and		보험사코드	= @제휴사코드
		and		본부			= @n본부코드
		and		지사			= @n지사코드
		and		지점			= @n지점코드
		and		지급구분		= @지급구분
		and		isnull(직급,'')		= @n수수료직급
		and		isnull(상품구분,'')	= ''

	-- Return ---------------------------------------------------------------------------------
	RETURN @n환수규정

END
