
-- =============================================
-- Author:김종진
-- Create date: 2016.03.04
-- Description:	수수료전체_사업단

-- exec P_M수수료상세_사업단 '2016-01','M230468','신계약수수료'
-- exec P_M수수료상세_사업단 '2016-01','M610012','유지수수료'
-- exec P_M수수료상세_사업단 '2016-01','M630124','OVR수수료'
-- exec P_M수수료상세_사업단 '2016-01','M230468','기타수수료'

-- select * from 수수료상세_사원 where 지급일자 like '201601%' and 사원코드 = 'M610012'
-- =============================================
CREATE PROCEDURE [dbo].[P_M수수료상세_사업단]
(
	@업적월		varchar(8) = ''
	,@사원코드	varchar(20) = ''
	,@구분		varchar(100) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n업적월		varchar(8)
		,@사업단	    varchar(10)
        ,@오픈미정건수 int

    select @사업단 = 사업단 from 사원마스터V where 사원코드 = @사원코드 
	select @n업적월 = replace(@업적월,'-','');
    -- select @n업적월 = convert(varchar(8),dateadd(dd,-1,dateadd(mm,1,@n업적월+'01')),112);
    select @n업적월 = left(@n업적월,6)

    -- 급여오픈일 체크
	if not Exists(
        select  'X'
        from    마감마스터 (nolock)
        where   본부코드 = @사업단
        and     마감년월 = left(@n업적월,6)
        and     급여개인오픈일 <= convert(varchar(8),getdate(),112)
    )
    begin 
        return
    end

	if not exists(select 'X' from 마감마스터 where 마감년월 = left(@n업적월,6) and 본부코드 = @사업단)
	begin
		return;
	end;

	if @구분 = '신계약수수료'
	begin
		select	b.nm_code as 보험사,count(*) as 건수,sum(지급액) as 수수료
		from	수수료상세_사원 as a (nolock)
        inner join
				SY_HRCODE as b (nolock)
        on      a.제휴사 = b.cd_code
        and     b.cl_code = 'is01'
		where	업적년월 = @n업적월
		and		사원코드 = @사원코드
		and		수수료명 = '초회수수료'
		and		수수료구분 = 'FC'
		group by b.nm_code
	end; -- end of 신계약수수료

	if @구분 = '유지수수료'
	begin
		select	b.nm_code as 보험사,count(*) as 건수,sum(지급액) as 수수료
		from	수수료상세_사원 as a (nolock)
        inner join
				SY_HRCODE as b (nolock)
        on      a.제휴사 = b.cd_code
        and     b.cl_code = 'is01'
		where	업적년월 = @n업적월
		and		사원코드 = @사원코드
		and		수수료명 in('유지수수료','환수수수료')
		and		수수료구분 = 'FC'
		group by b.nm_code
	end; -- end of 유지수수료

	if @구분 = 'OVR수수료'
	begin
		select	수수료명 as 수수료명 ,0 as 건수 ,sum(지급액) as 수수료
		from	수수료상세_사원 as a (nolock)
        inner join
				SY_HRCODE as b (nolock)
        on      a.제휴사 = b.cd_code
        and     b.cl_code = 'is01'
		where	업적년월 = @n업적월
		and		사원코드 = @사원코드
		and		수수료구분 in('관리자','팀장','지점장','본부장')
		group by a.수수료명
	end; -- end of OVR수수료

	if @구분 = '기타수수료'
	begin

		select	수수료명 as 수수료명 ,0 as 건수 ,sum(지급액) as 수수료
		from	수수료상세_사원 (nolock)
		where	업적년월 = @n업적월
		and		사원코드 = @사원코드
		and		수수료명 not in('초회수수료','유지수수료','환수수수료')
		and		수수료구분 = 'FC'
		and		지급구분 in('지급','환수')
		group by 수수료명
	end; -- end of OVR수수료

    if @구분 = '과표합계'
	begin
        select  '예외과표' as 예외과표 , isnull(sum(지급액), 0) as 지급액
        from    수수료상세_사원V  (nolock)
        where   업적년월 =  @n업적월  
        and     지급구분 like '과표%'
        and     사원코드 =  @사원코드
	end; -- end of OVR수수료

END
