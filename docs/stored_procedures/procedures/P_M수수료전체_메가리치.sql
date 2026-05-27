
-- 신전산 MegaNet 반영 완료

-- =============================================
-- Author:김종진
-- Create date: 2016.03.04
-- Description:	<Description,,>

-- exec P_M수수료전체_메가리치 '201602','M210020'

-- exec P_M수수료전체_메가리치 '201706','M210020'

--select * from 수수료상세_사원 where 사원코드 = 'M210020' 

-- select 비밀번호,* from 사원마스터v where 사원코드 = 'M210020'

-- select * from 마감마스터
-- =============================================
CREATE PROCEDURE [dbo].[P_M수수료전체_메가리치]
(
	@업적월	varchar(8) = ''
	,@사원코드	varchar(20) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n업적월   varchar(8)
        ,@본부코드 varchar(10)
        ,@오픈미정건수 int

	create table #tmpData(
		 사원코드		varchar(20)	
		,신계약수수료	numeric(18,0) default 0
		,유지계약수수료	numeric(18,0) default 0
		,OVR수수료		numeric(18,0) default 0
		,기타수수료		numeric(18,0) default 0
		,과표합계		numeric(18,0) default 0
		,세후지급액		numeric(18,0) default 0
		,실지급액		numeric(18,0) default 0
	)

    select @본부코드 = 사업단 from 사원마스터V (nolock) where 사원코드 = @사원코드 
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
        select	@사원코드,0 신계약수수료,0 유지계약수수료,0 OVR수수료 ,0 기타수수료 ,0 과표합계,0 세후지급액,0 실지급액
        return
    end
	*/

	-- Data 조회
	insert into #tmpData(사원코드,신계약수수료)
	select	@사원코드, isnull(sum(isnull(지급액,0)), 0) 수수료 
	from	수수료상세_사원 (nolock)
	where	업적년월 = @n업적월
	and		사원코드 = @사원코드 
	and		수수료구분 = 'FC'
	and		수수료명 like '초회%'
	and		isnull(상품종류,'') not in ('시상','시상환수','사무지원')

	update	a
	set		유지계약수수료 = isnull((select sum(지급액) as 지급액
									from	수수료상세_사원 (nolock)
									where	업적년월 = @n업적월 
									and		사원코드 = @사원코드
									and		수수료구분 = 'FC'
									and		(수수료명 like '유지%' or 수수료명 like '환수%')
									and		isnull(상품종류,'') not in ('시상','시상환수','사무지원')
									and		지급액 <> 0),0)
	from	#tmpData as a

	update	a
	set		OVR수수료 = isnull((select	sum(지급액)
						        from	수수료상세_사원 (nolock)
								where	업적년월	= @n업적월
								and		사원코드	= @사원코드 
								and		수수료구분 not in ('FC','예외처리')
								and		isnull(상품종류,'') not in ('시상','시상환수','사무지원')),0)
	from	#tmpData as a

	update	a
	set		기타수수료 = isnull((select	sum(isnull(지급액,0))
	                               from 수수료상세_사원 (nolock) 
	                              where 업적년월 = @n업적월 and 사원코드 = @사원코드 and isnull(상품종류,'') in ('시상','시상환수','사무지원')),0)
	from	#tmpData as a

	update	a
	set		기타수수료 = 기타수수료 +
						 isnull((select	sum(isnull(지급액,0))
						         from	수수료상세_사원 (nolock)
								 where	업적년월 = @n업적월
								 and	사원코드 = @사원코드 
								 and	수수료구분  = 'FC'	
								 and	수수료명 in ('기타','성과수수료','장기근속수수료','교육수수료')
								 and	isnull(상품종류,'') not in ('시상','시상환수','사무지원')),0)
	from	#tmpData as a

	update	a
	set		세후지급액	= b.세후지급액
			,과표합계	= b.세전지급액
			,실지급액	= b.실지급액
	from	#tmpData as a join 
			(select 사원코드,세전지급액,세후지급액,실지급액 
			   from 수수료집계_사원 (nolock) 
			   where 업적년월 = @n업적월 and 사원코드 = @사원코드) as b
			on a.사원코드 = b.사원코드	

	select	사원코드,신계약수수료,유지계약수수료,OVR수수료,기타수수료,과표합계,세후지급액,실지급액
	from	#tmpData

END

