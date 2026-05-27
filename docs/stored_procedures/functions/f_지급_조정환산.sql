-- Type: SQL_SCALAR_FUNCTION

-- 신전산 MegaNet 반영 완료

-- =============================================
-- Author:김종진
-- Create date: 2015.06.30
-- Description:	조정환산P

-- select * from 지급_환산규정 where 본부 = '0000000012'

-- =============================================
CREATE FUNCTION [dbo].[f_지급_조정환산]
(
	 @계약일자	    varchar(8)
	,@본부코드	    varchar(10)
	,@지사코드	    varchar(10)
	,@지점코드	    varchar(10)
	,@보험사구분	varchar(10)
	,@보험사코드	varchar(10)
	,@상품종류	    varchar(20)
	,@상품코드	    varchar(200)
	,@상품명		varchar(200)
	,@납입방법	    varchar(20)
	,@환산보험료	int
	,@보험료		int
)
RETURNS float
AS
BEGIN
	declare 
		 @n상품보종	varchar(20) = ''
		,@n지급기준	varchar(20) = ''
		,@n본부코드	varchar(10) = ''
		,@n지사코드	varchar(10) = ''
		,@n지점코드	varchar(10) = ''
		,@n상품명	varchar(200) = ''
		,@n기준금액	float = 0
		,@n조정율	float = 0
		,@n조정환산	float = 0
		,@n경과월차	int = 0
		,@nRowCnt	int = 0


	if @본부코드 = '0000000012'
	begin
		select @n상품보종 =  @상품종류
	end
	else 
	begin
		--select @n상품보종 = 구분3 from 공용코드 where 대표코드 = '07001' and 구분1 = @보험사구분 and 구분4 = @상품종류
		select @n상품보종 = (SELECT TOP 1 LTRIM(RTRIM(STR_RELATION3))    --구분3 
		                       FROM SY_HRCODE (NOLOCK) 
		                      WHERE CL_CODE = 'IS22' 
							    AND LTRIM(RTRIM(STR_RELATION6)) = '생보' 
								AND LTRIM(RTRIM(STR_RELATION5)) = @상품종류)
	end; -- end of if~else


	select @n경과월차 = floor(DATEDIFF(dd,@계약일자,convert(varchar(8),getdate(),112))/365)+1;

	select @n상품명 = @상품명
	if @상품코드 <> ''
		SELECT @n상품명 = 상품명 FROM 상품코드 (NOLOCK) WHERE 상품코드 = @상품코드;

	-- Step 1-1 : 영업조직 정의 ----------------------------------------------------------------
	if exists(select	'X' 
			  from		지급_환산규정 (NOLOCK)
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
		from	지급_환산규정 (NOLOCK)
		where	@계약일자 between 시작일자 and 종료일자 
		and		보험사코드 = @보험사코드
		and		본부 = @본부코드

		if @nRowCnt >= 2
		begin
			if exists(select 'X' 
					  from	 지급_환산규정 (NOLOCK)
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
		
	-- Step 2 : 상품에 대한 규정 찾기 = 있을경우 상품규정 -----------------------------------------
	if exists(select	'X'
			  from		지급_환산규정 (NOLOCK)
			  where		@계약일자 between 시작일자 and 종료일자 
			  and		보험사코드 = @보험사코드
			  and		본부 = @n본부코드
			  and		지사 = @n지사코드
			  and		지점 = @n지점코드
			  and		상품명 = @n상품명)
	begin

		select	 @n지급기준 = 지급기준
				,@n조정율 = isnull((case @n경과월차
										when 1 then 조정율
										when 2 then (case when 조정율2 = 0 then 조정율 else 조정율2 end)
										when 3 then (case when 조정율3 = 0 then 조정율 else 조정율3 end)
										else 조정율
									end),0)
		from	지급_환산규정 (NOLOCK)
		where	@계약일자 between 시작일자 and 종료일자
		and		보험사코드	= @보험사코드
		and		본부			= @n본부코드
		and		지사			= @n지사코드
		and		지점			= @n지점코드
		and		상품명		= @n상품명
		and		납입주기		= @납입방법

		if @n조정율 = 0
			select	 @n지급기준 = 지급기준
					,@n조정율 = isnull((case @n경과월차
											when 1 then 조정율
											when 2 then (case when 조정율2 = 0 then 조정율 else 조정율2 end)
											when 3 then (case when 조정율3 = 0 then 조정율 else 조정율3 end)
											else 조정율
										end),0)
			from	지급_환산규정 (NOLOCK)
			where	@계약일자 between 시작일자 and 종료일자
			and		보험사코드	= @보험사코드
			and		본부			= @n본부코드
			and		지사			= @n지사코드
			and		지점			= @n지점코드
			and		상품명		= @n상품명
			and		납입주기		= ''

		goto rtnSEQ;
	end -- end of Step2

	-- Step 3 : 상품보종 ---------------------------------------------------------------------------
	if @n조정율 = 0
			select	 @n지급기준 = 지급기준
					,@n조정율 = isnull((case @n경과월차
											when 1 then 조정율
											when 2 then (case when 조정율2 = 0 then 조정율 else 조정율2 end)
											when 3 then (case when 조정율3 = 0 then 조정율 else 조정율3 end)
											else 조정율
										end),0)
			from	지급_환산규정 (NOLOCK)
			where	@계약일자 between 시작일자 and 종료일자
			and		보험사코드	= @보험사코드
			and		본부			= @n본부코드
			and		지사			= @n지사코드
			and		지점			= @n지점코드
			and		상품구분		= @n상품보종
			and		납입주기		= @납입방법
			and		상품명		= ''

	if @n조정율 = 0
		select	 @n지급기준 = 지급기준
				,@n조정율 = isnull((case @n경과월차
										when 1 then 조정율
										when 2 then (case when 조정율2 = 0 then 조정율 else 조정율2 end)
										when 3 then (case when 조정율3 = 0 then 조정율 else 조정율3 end)
										else 조정율
									end),0)
		from	지급_환산규정 (NOLOCK)
		where	@계약일자 between 시작일자 and 종료일자 
	    and		보험사코드 = @보험사코드
		and		본부		= @n본부코드
		and		지사		= @n지사코드
		and		지점		= @n지점코드
		and		상품구분	= @n상품보종
		and		납입주기	= ''
		and		상품명	= ''

	-- Step 4 : 영업조직 만 규정 정의 ---------------------------------------------------------------
	if @n조정율 = 0
		select	 @n지급기준 = 지급기준
				,@n조정율 = isnull((case @n경과월차
										when 1 then 조정율
										when 2 then (case when 조정율2 = 0 then 조정율 else 조정율2 end)
										when 3 then (case when 조정율3 = 0 then 조정율 else 조정율3 end)
										else 조정율
									end),0)
		from	지급_환산규정 (NOLOCK)
		where	@계약일자 between 시작일자 and 종료일자 
	    and		보험사코드 = @보험사코드
		and		본부		= @n본부코드
		and		지사		= @n지사코드
		and		지점		= @n지점코드
		and		상품구분	= ''
		and		납입주기	= ''
		and		상품명	= ''

		goto rtnSEQ;

rtnSEQ:
	select @n조정환산 = case @n지급기준
							when '원수환산'	then @환산보험료 * @n조정율 / 100.0
							when '보험료'	then @보험료 * @n조정율 / 100.0
							else 0
					   end

	return @n조정환산

END
