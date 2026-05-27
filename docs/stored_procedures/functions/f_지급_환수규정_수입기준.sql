-- Type: SQL_SCALAR_FUNCTION


-- =============================================
-- Author:	김종진
-- Create date: 2015.12.03
-- Description:	지급_환수규정_수입기준

-- select * from [dbo].[수수료환수규정2] where 본부 = '0000767'

-- select * from 보험사코드 order by 보험사구분
-- =============================================
CREATE FUNCTION [dbo].[f_지급_환수규정_수입기준]
(
	 @계약일자	    varchar(8)
	,@본부코드	    varchar(10)
	,@지사코드	    varchar(10)
	,@지점코드	    varchar(10)
	,@보험사코드	varchar(10)
	,@상품보종	    varchar(20)
	,@미유지회차	int
)
RETURNS numeric(5,1)
AS
BEGIN
	declare 
		 @n상품보종	varchar(20) = ''
		,@n본부코드	varchar(10) = ''
		,@n지사코드	varchar(10) = ''
		,@n지점코드	varchar(10) = ''
		,@nSeq		numeric(5,0)
		,@nRowCnt	int

	set @nSEQ = 0

	--기존 메가
	/*
	select	@n상품보종 = isnull(구분3,'')
	from	공용코드 as a
			inner join
			(select 보험사코드,보험사명,보험사구분 from 보험사코드 where 보험사코드 = @보험사코드) as b
			on a.구분1 = b.보험사구분
	where	a.대표코드 = '07001'
	and		a.구분4 = @상품보종
	*/

    --신전산(메가넷) : 중분류
    SELECT @n상품보종 = LTRIM(RTRIM(STR_RELATION3))
      FROM SY_HRCODE (NOLOCK)
     WHERE CL_CODE = 'IS22' AND CD_CODE <> '*'
       AND  LTRIM(RTRIM(STR_RELATION5)) = @상품보종
       AND  LTRIM(RTRIM(STR_RELATION6)) = (CASE WHEN LEFT(@보험사코드,4) = 'ISR1' THEN '생보' ELSE '손보' END)


	-- Step 1 : 영업조직 정의 ----------------------------------------------------------------
	if exists(select 'X' from 수수료환수규정2 where @계약일자 between 시작일자 and 종료일자 and 보험사코드 = @보험사코드 and 본부 = @본부코드 and 지사 = @지사코드 and 지점 = @지점코드)
	begin
		select	@n본부코드 = @본부코드
		select	@n지사코드 = @지사코드
		select	@n지점코드 = @지점코드
	end 
	else begin
		select	@nRowCnt = count(*) from 수수료환수규정2 where @계약일자 between 시작일자 and 종료일자 and 보험사코드 = @보험사코드 and 본부 = @본부코드

		if @nRowCnt >= 2
		begin
			if exists(select 'X' 
					  from	 수수료환수규정2
					  where	 본부 = @본부코드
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

	if not exists(select 'X' from 수수료환수규정2 where @계약일자 between 시작일자 and 종료일자 and 보험사코드 = @보험사코드 and 본부 = @본부코드 and 지사 = @지사코드 and 지점 = @지점코드 and 상품구분=@n상품보종)
	begin
		select @n상품보종 = ''
	end 

	-- Step 2. 환수율 ----------------------------------------------------------------------------
	if @nSeq = 0
		select	@nSeq = case when @미유지회차 = 2 then 환수율2
							 when @미유지회차 = 3 then 환수율3
							 when @미유지회차 = 4 then 환수율4
							 when @미유지회차 = 5 then 환수율5
							 when @미유지회차 = 6 then 환수율6
							 when @미유지회차 = 7 then 환수율7
							 when @미유지회차 = 8 then 환수율8
							 when @미유지회차 = 9 then 환수율9
							 when @미유지회차 = 10 then 환수율10
							 when @미유지회차 = 11 then 환수율11
							 when @미유지회차 = 12 then 환수율12
							 when @미유지회차 = 13 then 환수율13
							 when @미유지회차 = 14 then 환수율14
							 when @미유지회차 = 15 then 환수율15
							 when @미유지회차 = 16 then 환수율16
							 when @미유지회차 = 17 then 환수율17
							 when @미유지회차 = 18 then 환수율18
							 when @미유지회차 = 19 then 환수율19
							 when @미유지회차 = 20 then 환수율20
							 when @미유지회차 = 21 then 환수율21
							 when @미유지회차 = 22 then 환수율22
							 when @미유지회차 = 23 then 환수율23
							 when @미유지회차 = 24 then 환수율24
							 else 0
						end
		from	수수료환수규정2
		where	@계약일자 between 시작일자 and 종료일자 
	    and		보험사코드	= @보험사코드
		and		본부			= @n본부코드
		and		지사			= @n지사코드
		and		지점			= @n지점코드
		and		isnull(상품구분,'')	= @n상품보종

	return @nSeq
END
