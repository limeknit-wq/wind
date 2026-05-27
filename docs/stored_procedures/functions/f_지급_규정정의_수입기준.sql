-- Type: SQL_SCALAR_FUNCTION

-- 신전산 MegaNet 반영 완료

-- =============================================
-- Author: 김종진
-- Create date: 2015.12.03
-- Description:	수입수수료 기반 - 지급율 규정 찾기 함수

-- select * from [dbo].[지급_수입기준규정] where 본부코드 = '0000767'

-- select * from 지급_수입기준 where 팀 = '0001059'

-- select * from 지급_수입기준규정 where 팀코드 = '0001059'
-- select isnull(dbo.f_지급_규정정의_수입기준('20160110','0000767','0000819','0000231','0001289','00001','','초회지급율','11'),0)
-- =============================================
CREATE FUNCTION [dbo].[f_지급_규정정의_수입기준]
(
	 @계약일자	    varchar(8)
	,@보험사코드	varchar(10)
	,@보험사구분    varchar(10)
	,@상품종류	    varchar(20)
	,@지급구분	    varchar(50)
	--,@수수료등급	varchar(2)
	,@사원코드	    varchar(20)
	,@경과회차	    int
)
RETURNS numeric(5,1)
AS
BEGIN
	declare 
		 @n상품보종		varchar(20)
		,@n보험사코드	varchar(10)
		,@n지급율		numeric(5,1)
		,@n선지급월		int

	set @n보험사코드 = '00000';
	set @n상품보종 = '전체';
	set	@n지급율  = 0;
	set @n선지급월 = 0;

	if exists(select 'X' 
	            from 지급_수입기준사원지급율 (NOLOCK) 
	           where @계약일자 between 시작일자 and 종료일자 and 사원코드 = @사원코드 and 보험사코드 = @보험사코드)
	begin
		set @n보험사코드 = @보험사코드;
	end;

	if exists(select 'X' 
	            from 지급_수입기준사원지급율 (NOLOCK) 
	           where @계약일자 between 시작일자 and 종료일자 and 사원코드 = @사원코드 and 상품보종 = @상품종류)
	begin
		set @n상품보종 = @상품종류;
	end;

	select	@n선지급월 = 선지급개월
	from	지급_수입기준사원지급율  (NOLOCK) 
	where	@계약일자 between 시작일자 and 종료일자
	and		사원코드 = @사원코드 
	and		보험사코드 = @n보험사코드
	and		상품보종 = @n상품보종;


	-- 지급율 조회 ---------------------------------------------
	-- 1) 지급율 산출
	select	@n지급율 = case when @지급구분 = '초회지급율' then 초회지급율
						    when @지급구분 = '유지지급율' then 유지지급율
							when @지급구분 = '일반지급율' then 일반지급율
							when @지급구분 = '자동차지급율' then 자동차지급율
					   end 
	from	지급_수입기준사원지급율 (NOLOCK) 
	where	@계약일자 between 시작일자 and 종료일자
	and		사원코드 = @사원코드 
	and		보험사코드 = @n보험사코드
	and		상품보종 = @n상품보종;

	-- 2) 선지급월 - 체크
	select @n지급율 = case when @n선지급월 = 0 then @n지급율
	                       else (case when @경과회차 = 1 then @n선지급월 * @n지급율
						              else (case when @n선지급월 < @경과회차 then @n지급율 else 0 end)
						         end)
	                  end 

	return @n지급율;
END
