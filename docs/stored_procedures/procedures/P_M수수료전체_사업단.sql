
-- =============================================
-- Author: 김종진
-- Create date: 2016.03.02
-- Description:	수수료전체

-- exec P_M수수료전체_사업단 '201601','M610019'

-- 0000003 0000006 0000008 0000010 0000767
-- exec P_M수수료전체_사업단 '2016-01', 'M610012'

/*
	select	distinct 수수료구분
	from	수수료상세_사원
	where	지급일자 = '20160131'
	and		본부코드 = '0000006'
	and		사원코드 = 'M630004'

	and		지급구분 in('지급','환수')
	and		수수료구분 = 'FC'
	and		수수료명 not in('유지수수료','환수수수료')
*/

-- exec P_M수수료전체_사업단 '202007','M231992'
-- =============================================
CREATE PROCEDURE [dbo].[P_M수수료전체_사업단]
(
	@업적월	varchar(8) = ''
	,@사원코드	varchar(20) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n업적월 varchar(8)
		,@사업단 varchar(10)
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

	select @n업적월 = replace(@업적월,'-','');
	-- select @n업적월 = convert(varchar(8),dateadd(dd,-1,dateadd(mm,1,left(@n업적월,6)+'01')),112);
    select @n업적월 = left(@n업적월,6)

	select @사업단 = 사업단 from 사원마스터V (nolock) where 사원코드 = @사원코드 

    -- 급여오픈일 체크
	if not Exists(
        select  'X'
        from    마감마스터 (nolock)
        where   본부코드 = @사업단
        and     마감년월 = left(@n업적월,6)
        and     급여개인오픈일 <= convert(varchar(8),getdate(),112)
    )
    begin 
        select	@사원코드,0 신계약수수료,0 유지계약수수료,0 OVR수수료 ,0 기타수수료 ,0 과표합계,0 세후지급액,0 실지급액
        return
    end

	-- Data 조회
	insert into #tmpData(사원코드,신계약수수료,유지계약수수료,기타수수료)
	select	@사원코드
			,sum(case when 수수료명 = '초회수수료' then 지급액 else 0 end) 신계약수수료
			,sum(case when 수수료명 in('유지수수료','환수수수료') then 지급액 else 0 end) 유지계약수수료
			,sum(case when 수수료명 not in('초회수수료','유지수수료','환수수수료') then 지급액 else 0 end) 기타수수료
	from	수수료상세_사원 (nolock)
	where	업적년월 = @n업적월
	and		사원코드 = @사원코드
	and		지급구분 in('지급','환수')
	and		수수료구분 = 'FC'

	update	a
	set		OVR수수료 = (select isnull(sum(지급액),0) from 수수료상세_사원 (nolock) where 업적년월 = @n업적월 and 사원코드 = @사원코드 and 수수료구분 in('관리자','팀장','지점장','본부장'))
	from	#tmpData as a

	update	a
	set		세후지급액	= b.세후지급액
			,과표합계	= b.세전지급액
			,실지급액	= b.실지급액
	from	#tmpData as a join 
			(select 사원코드,세전지급액,세후지급액,실지급액 from 수수료집계_사원 (nolock) where 업적년월 = @n업적월 and 사원코드 = @사원코드) as b
			on a.사원코드 = b.사원코드


	select	사원코드,isnull(신계약수수료,0) 신계약수수료,isnull(유지계약수수료,0) 유지계약수수료
			,isnull(OVR수수료,0) OVR수수료 ,isnull(기타수수료,0) 기타수수료 ,과표합계,세후지급액,실지급액
	from	#tmpData

END
