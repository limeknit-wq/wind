
-- 신전산 MegaNet 반영 완료

-- =============================================
-- Author:김종진
-- Create date: 2016.03.04
-- Description:	M수수료상세_메가리치

-- exec P_M수수료상세_메가리치 '201601','M210005','기타수수료'

-- =============================================
CREATE PROCEDURE [dbo].[P_M수수료상세_메가리치]
(
	@업적월		varchar(8) = ''
	,@사원코드	varchar(20) = ''
	,@구분		varchar(100) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n업적월 varchar(8)
        ,@본부코드	varchar(10)
        ,@오픈미정건수 int

    select @본부코드 = 사업단 from 사원마스터 where 사원코드 = @사원코드 
	select @n업적월 = replace(@업적월,'-','');
	select @n업적월 = convert(varchar(8),dateadd(dd,-1,dateadd(mm,1,@n업적월+'01')),112);

	/*
	--마감마스터 테이블 정리 및 이관되면 해당 주석 풀어야 함(※2020.02.06 백성흠)

    -- 급여오픈일 체크
	if not Exists(
        select  'X'
        from    마감마스터 (nolock)
        where   본부코드 = @본부코드
        and     마감년월 = left(@n업적월,6)
        and     급여개인오픈일 <= convert(varchar(8),getdate(),112)
    )
    begin 
        return
    end
	*/


	if @구분 = '신계약수수료'
	begin
		select	제휴사명 as 보험사,count(*) 건수,sum(isnull(지급액,0)) 수수료 
		from	수수료상세_사원v (nolock)
		where	업적년월 = @n업적월
		and		사원코드 = @사원코드 
		and		수수료구분 = 'FC'
		and		수수료명 like '초회%'
		and		isnull(상품종류,'') not in ('시상','시상환수','사무지원')
		group by 제휴사명
	end; -- end of 신계약수수료

	if @구분 = '유지수수료'
	begin
		select	제휴사명 as 보험사,count(*) 건수 ,sum(isnull(지급액,0)) 수수료 
		from	수수료상세_사원v (nolock)
		where	업적년월 = @n업적월
		and		사원코드 = @사원코드 
		and		수수료구분 = 'FC'
		and		(수수료명 like '유지%' or 수수료명 like '환수%')
		and		isnull(상품종류,'') not in ('시상','시상환수','사무지원')  --메가리치에서는 시상항목 -> 기타수수료에서 보여줌
		and		지급액 <> 0
		group by 제휴사명
	end; -- end of 유지수수료


	if @구분 = 'OVR수수료'
	begin
	   select 수수료명, 0 건수, sum(isnull(지급액,0)) 수수료  
	     from 수수료상세_사원v   (nolock)
		where 업적년월	= @n업적월
		  and 사원코드	= @사원코드 
		  and 수수료구분 not in ('FC','예외처리')
	      and isnull(상품종류,'') not in ('시상','시상환수','사무지원')  --메가리치에서는 시상항목 -> 기타수수료에서 보여줌
		group by 수수료명
	end; -- end of OVR수수료

	if @구분 = '기타수수료'
	begin

		select	'시상' as 수수료명, 0 건수, isnull(sum(지급액),0) 수수료  
		from	수수료상세_사원v   (nolock)
		where	업적년월 = @n업적월
		and		사원코드 = @사원코드 
		and		isnull(상품종류,'') in ('시상','시상환수')
		union all
		select	'사무지원' as 수수료명, 0 건수, isnull(sum(지급액),0) 수수료  
		from	수수료상세_사원v   
		where	업적년월 = @n업적월
		and		사원코드 = @사원코드 
		and		isnull(상품종류,'') in ('사무지원')
		union all
		select	수수료명 ,0 건수 ,isnull(sum(지급액),0) 수수료  
		from	수수료상세_사원v   (nolock)
		where	업적년월 = @n업적월
		and		사원코드 = @사원코드 
		and		수수료구분  = 'FC'	
		and		수수료명 in ('기타','성과수수료','장기근속수수료','교육수수료')
		and		isnull(상품종류,'') not in ('시상','시상환수','사무지원')
		group by 수수료명

	end; -- end of 기타수수료

    if @구분 = '과표합계'
	begin
        select  '예외과표' as 예외과표 , isnull(sum(지급액), 0) as 지급액
        from    수수료상세_사원V (nolock)
        where   업적년월 =  @n업적월  
        and     지급구분 like '과표%'
        and     사원코드 =  @사원코드
	end; -- end of OVR수수료

END

       
