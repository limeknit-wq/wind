-- =============================================
-- Author:		오종민
-- Create date: 2016.08.04
-- Description:	신계약 순증(세부) - 장기 보험

-- exec P_NewReceiptionProgress_장기신계약세부순증_조회 '0000000012', '20160701', '20160731', '접수'
-- =============================================
CREATE PROCEDURE [dbo].[P_NewReceiptionProgress_장기신계약세부순증_조회](
	@점포코드		varchar(10)	= ''
	, @조회시작일자	varchar(8)	= ''
	, @조회종료일자	varchar(8)	= ''
	, @접수상태		varchar(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n레벨					varchar(100)
		, @n조회년월			varchar(6)
		, @n조회전월			varchar(6)
		, @n조회전전월			varchar(6)
		, @n조회전년			varchar(6)

		, @n조회시작일자_전월	varchar(8)
		, @n조회종료일자_전월	varchar(8)
		, @n조회시작일자_전전월	varchar(8)
		, @n조회종료일자_전전월	varchar(8)
		, @n조회시작일자_전년	varchar(8)
		, @n조회종료일자_전년	varchar(8)

		, @n보험사코드			varchar(10)
		, @n보험사명			varchar(50)

		, @CREATEBEGINSQL		varchar(max)	= ''
		, @SUBCREATESQL01		varchar(max)	= ''
		, @SUBCREATESQL02		varchar(max)	= ''
		, @CREATEENDSQL			varchar(max)	= ''

		, @INSERTBEGINSQL		varchar(max)	= ''
		, @SUBINSERTSQL01		varchar(max)	= ''
		, @SUBINSERTSQL02		varchar(max)	= ''
		, @INSERTENDSQL			varchar(max)	= ''

		, @SELECTBEGINSQL		varchar(max)	= ''
		, @SUBSELECTSQL01		varchar(max)	= ''
		, @SUBSELECTSQL02		varchar(max)	= ''
		, @SUBSELECTSQL03		varchar(max)	= ''
		, @SELECTENDSQL			varchar(max)	= ''

		, @SELINTOBEGINSQL		varchar(max)	= ''
		, @SUBSELINTOSQL01		varchar(max)	= ''
		, @SUBSELINTOSQL02		varchar(max)	= ''
		, @SUBSELINTOSQL03		varchar(max)	= ''
		, @SELINTOENDSQL		varchar(max)	= ''

		, @UPDATESQL			varchar(max)	= ''

		, @SUBUPDATESQL			varchar(max)	= ''

		, @ALLSELBEGINSQL		varchar(max)	= ''
		, @ALLSELENDSQL			varchar(max)	= ''
		, @ALLUPDATEBEGINSQL	varchar(max)	= ''
		, @ALLUPDATEENDSQL		varchar(max)	= ''

		, @BONBUSELBEGINSQL		varchar(max)	= ''
		, @BONBUSELENDSQL		varchar(max)	= ''
		, @BONBUUPDATEBEGINSQL	varchar(max)	= ''
		, @BONBUUPDATEENDSQL	varchar(max)	= ''
		, @BONBUUPDATESQL		varchar(max)	= ''

		, @JISASELBEGINSQL		varchar(max)	= ''
		, @JISASELENDSQL		varchar(max)	= ''
		, @JISAUPDATEBEGINSQL	varchar(max)	= ''
		, @JISAUPDATEENDSQL		varchar(max)	= ''
		, @JISAUPDATESQL		varchar(max)	= ''

		, @JIJUMSELBEGINSQL		varchar(max)	= ''
		, @JIJUMSELENDSQL		varchar(max)	= ''
		, @JIJUMUPDATEBEGINSQL	varchar(max)	= ''
		, @JIJUMUPDATEENDSQL	varchar(max)	= ''
		, @JIJUMUPDATESQL		varchar(max)	= ''

		, @TEAMSELBEGINSQL		varchar(max)	= ''
		, @TEAMSELENDSQL		varchar(max)	= ''
		, @TEAMUPDATEBEGINSQL	varchar(max)	= ''
		, @TEAMUPDATEENDSQL		varchar(max)	= ''
		, @TEAMUPDATESQL		varchar(max)	= ''

	select @n조회년월					= substring(@조회시작일자, 1, 6)
	select @n조회전월					= substring(convert(varchar(8), dateadd(m, -1, convert(smalldatetime, @조회시작일자, 120)), 112), 1, 6)
	select @n조회전전월					= substring(convert(varchar(8), dateadd(m, -2, convert(smalldatetime, @조회시작일자, 120)), 112), 1, 6)
	select @n조회전년					= substring(convert(varchar(8), dateadd(year, -1, convert(smalldatetime, @조회시작일자, 120)), 112), 1, 6)

	select @n조회시작일자_전월			= convert(varchar(8), dateadd(m, -1, convert(smalldatetime, @조회시작일자, 120)), 112)
	select @n조회종료일자_전월			= convert(varchar(8), dateadd(m, -1, convert(smalldatetime, @조회종료일자, 120)), 112)
	select @n조회시작일자_전전월		= convert(varchar(8), dateadd(m, -2, convert(smalldatetime, @조회시작일자, 120)), 112)
	select @n조회종료일자_전전월		= convert(varchar(8), dateadd(m, -2, convert(smalldatetime, @조회종료일자, 120)), 112)
	select @n조회시작일자_전년			= convert(varchar(8), dateadd(year, -1, convert(smalldatetime, @조회시작일자, 120)), 112)
	select @n조회종료일자_전년			= convert(varchar(8), dateadd(year, -1, convert(smalldatetime, @조회종료일자, 120)), 112)

	select @접수상태 = case when @접수상태 = 'A' then '접수' else '정산' end

	if substring(convert(varchar(8), dateadd(D, 1, convert(smalldatetime, @조회종료일자, 120)), 112), 7, 2) = '01'
	begin
		select @n조회종료일자_전월		= dbo.F_기준일자_마지막일(@n조회종료일자_전월)
		select @n조회종료일자_전전월	= dbo.F_기준일자_마지막일(@n조회종료일자_전전월)
		select @n조회종료일자_전년		= dbo.F_기준일자_마지막일(@n조회종료일자_전년)
	end

	-- 레벨 -> 본부 : 2, 지사 : 4, 지점 : 5, 팀 : 6
	select	@n레벨 = 점포레벨
	from	점포마스터
	where	점포코드 = @점포코드

	create table #계약_장기신계약업로드(
		사원코드		varchar(10)

		, 보험사코드	varchar(10)
		, 보험사명		varchar(50)

		, 계약일자		varchar(10)
		, 월납P			numeric(18, 0)

		, 순서3			numeric(18, 0)
		, 순서4			int
	)

	-- 점포 부분 집계
	select	점포코드, 점포영업유무, 순서3
	into	#점포
	from	F_ORG_TopDown(@점포코드)

	-- 사원마스터v 집계
	select	a.본부, a.지사, a.지점, a.팀, a.단축본부명 as 본부명, a.지사명, a.지점명, a.팀명, a.사원코드, a.사원명, a.퇴직여부, b.순서3
	into	#사원마스터v
	from	사원마스터v as a (nolock)
			inner join #점포 as b
			on a.팀 = b.점포코드

	-- 계약업로드 기본 자료 집계
	insert into #계약_장기신계약업로드(사원코드, 보험사코드, 보험사명, 계약일자, 월납P, 순서3, 순서4)
	select	모집인사원코드, 보험사코드, isnull(s1.NM_CODE, '') as 보험사명, a.계약일자, isnull(월납P, 0) as 월납P, 순서3, 10 as 순서4
	from	계약_장기신계약업로드 as a (nolock)

			inner join #사원마스터v as b
			on a.모집인사원코드 = b.사원코드

			left outer join SY_HRCODE as s1 (nolock)
			on s1.CL_CODE = 'IS01'
			and s1.CD_CODE = a.보험사코드
	where	(
				계약일자 between @조회시작일자 and @조회종료일자
				or
				계약일자 between @n조회시작일자_전월 and @n조회종료일자_전월
				or
				계약일자 between @n조회시작일자_전전월 and @n조회종료일자_전전월
				or
				계약일자 between @n조회시작일자_전년 and @n조회종료일자_전년
			)
	and		접수상태 = @접수상태
	order by 순서3

	-- 조직별 재적 집계
	select	본부, 지사, 지점, 팀, 본부명, 지사명, 지점명, 팀명, count(사원코드) as 재적수
	into	#조직별재적
	from	#사원마스터v
	where	퇴직여부 <> 'T'
	group by 본부, 지사, 지점, 팀, 본부명, 지사명, 지점명, 팀명

	-- 현재 사용되는 보험사코드 Cursor 생성
	declare 보험사코드 CURSOR FOR

		select CD_CODE as 보험사코드, NM_CODE as 보험사명
		from SY_HRCODE (nolock)
		where CL_CODE = 'IS01'
		and CD_CODE <> '*'
		and YN_USE = 'T'

		union all

		select CD_CODE as 보험사코드, NM_CODE as 보험사명
		from SY_HRCODE (nolock)
		where CL_CODE = 'IS01'
		and CD_CODE in ('ISR100', 'ISR200') 

	OPEN 보험사코드;

	FETCH 보험사코드 INTO @n보험사코드, @n보험사명

	-- Cursor로 집계된 보험사 만큼 Loop 하여 보험사별 집계용 쿼리를 변수에 할당
	while @@fetch_status <> -1
	begin
		-- 계약업로드 자료 집계용 Table 생성에 사용될 쿼리 문장
		select @SUBCREATESQL01 = @SUBCREATESQL01 + ', ' + @n보험사명 + '_당월_건수		numeric(18, 0)	default 0.0'
		select @SUBCREATESQL01 = @SUBCREATESQL01 + ', ' + @n보험사명 + '_당월_월납P		numeric(18, 0)	default 0.0'
		select @SUBCREATESQL01 = @SUBCREATESQL01 + ', ' + @n보험사명 + '_전월_건수		numeric(18, 0)	default 0.0'
		select @SUBCREATESQL01 = @SUBCREATESQL01 + ', ' + @n보험사명 + '_전월_월납P		numeric(18, 0)	default 0.0'
		select @SUBCREATESQL01 = @SUBCREATESQL01 + ', ' + @n보험사명 + '_전전월_건수	numeric(18, 0)	default 0.0'
		select @SUBCREATESQL01 = @SUBCREATESQL01 + ', ' + @n보험사명 + '_전전월_월납P	numeric(18, 0)	default 0.0'
		select @SUBCREATESQL01 = @SUBCREATESQL01 + ', ' + @n보험사명 + '_전년_건수		numeric(18, 0)	default 0.0'
		select @SUBCREATESQL01 = @SUBCREATESQL01 + ', ' + @n보험사명 + '_전년_월납P		numeric(18, 0)	default 0.0'

		-- 계약 업로드 자료 집계 Insert에 사용될 쿼리 문장
		select @SUBINSERTSQL01 = @SUBINSERTSQL01 + ', ' + @n보험사명 + '_당월_건수, ' + @n보험사명 + '_당월_월납P'
		select @SUBINSERTSQL01 = @SUBINSERTSQL01 + ', ' + @n보험사명 + '_전월_건수, ' + @n보험사명 + '_전월_월납P'
		select @SUBINSERTSQL01 = @SUBINSERTSQL01 + ', ' + @n보험사명 + '_전전월_건수, ' + @n보험사명 + '_전전월_월납P'
		select @SUBINSERTSQL01 = @SUBINSERTSQL01 + ', ' + @n보험사명 + '_전년_건수, ' + @n보험사명 + '_전년_월납P'

		-- 계약 업로드 자료 집계 Insert -> Select에 사용될 쿼리 문장
		if @n보험사코드 in ('ISR100', 'ISR200') -- 생보전체, 손보전체
		begin
			select @SUBSELECTSQL03 = @SUBSELECTSQL03 + ', isnull(sum(case when 계약일자 like ''' + @n조회년월 + '%'' and left(보험사코드, 4) = ''' + left(@n보험사코드, 4) + ''' then 1 else 0 end), 0) as ' + @n보험사명 + '_당월_건수'
			select @SUBSELECTSQL03 = @SUBSELECTSQL03 + ', isnull(sum(case when 계약일자 like ''' + @n조회년월 + '%'' and left(보험사코드, 4) = ''' + left(@n보험사코드, 4) + ''' then 월납P else 0 end), 0) as ' + @n보험사명 + '_당월_월납P'
			select @SUBSELECTSQL03 = @SUBSELECTSQL03 + ', isnull(sum(case when 계약일자 like ''' + @n조회전월 + '%'' and left(보험사코드, 4) = ''' + left(@n보험사코드, 4) + ''' then 1 else 0 end), 0) as ' + @n보험사명 + '_전월_건수'
			select @SUBSELECTSQL03 = @SUBSELECTSQL03 + ', isnull(sum(case when 계약일자 like ''' + @n조회전월 + '%'' and left(보험사코드, 4) = ''' + left(@n보험사코드, 4) + ''' then 월납P else 0 end), 0) as ' + @n보험사명 + '_전월_월납P'
			select @SUBSELECTSQL03 = @SUBSELECTSQL03 + ', isnull(sum(case when 계약일자 like ''' + @n조회전전월 + '%'' and left(보험사코드, 4) = ''' + left(@n보험사코드, 4) + ''' then 1 else 0 end), 0) as ' + @n보험사명 + '_전전월_건수'
			select @SUBSELECTSQL03 = @SUBSELECTSQL03 + ', isnull(sum(case when 계약일자 like ''' + @n조회전전월 + '%'' and left(보험사코드, 4) = ''' + left(@n보험사코드, 4) + ''' then 월납P else 0 end), 0) as ' + @n보험사명 + '_전전월_월납P'
			select @SUBSELECTSQL03 = @SUBSELECTSQL03 + ', isnull(sum(case when 계약일자 like ''' + @n조회전년 + '%'' and left(보험사코드, 4) = ''' + left(@n보험사코드, 4) + ''' then 1 else 0 end), 0) as ' + @n보험사명 + '_전년_건수'
			select @SUBSELECTSQL03 = @SUBSELECTSQL03 + ', isnull(sum(case when 계약일자 like ''' + @n조회전년 + '%'' and left(보험사코드, 4) = ''' + left(@n보험사코드, 4) + ''' then 월납P else 0 end), 0) as ' + @n보험사명 + '_전년_월납P'
		end -- end of if @n보험사코드 in ('ISR100', 'ISR200')
		else -- 생보 및 손보
		begin
			if left(@n보험사코드, 4) = 'ISR1' -- 보험사가 생보인 경우
			begin
				select @SUBSELECTSQL01 = @SUBSELECTSQL01 + ', isnull(sum(case when 계약일자 like ''' + @n조회년월 + '%'' and left(보험사코드, 4) = ''' + left(@n보험사코드, 4) + ''' then 1 else 0 end), 0) as ' + @n보험사명 + '_당월_건수'
				select @SUBSELECTSQL01 = @SUBSELECTSQL01 + ', isnull(sum(case when 계약일자 like ''' + @n조회년월 + '%'' and left(보험사코드, 4) = ''' + left(@n보험사코드, 4) + ''' then 월납P else 0 end), 0) as ' + @n보험사명 + '_당월_월납P'
				select @SUBSELECTSQL01 = @SUBSELECTSQL01 + ', isnull(sum(case when 계약일자 like ''' + @n조회전월 + '%'' and left(보험사코드, 4) = ''' + left(@n보험사코드, 4) + ''' then 1 else 0 end), 0) as ' + @n보험사명 + '_전월_건수'
				select @SUBSELECTSQL01 = @SUBSELECTSQL01 + ', isnull(sum(case when 계약일자 like ''' + @n조회전월 + '%'' and left(보험사코드, 4) = ''' + left(@n보험사코드, 4) + ''' then 월납P else 0 end), 0) as ' + @n보험사명 + '_전월_월납P'
				select @SUBSELECTSQL01 = @SUBSELECTSQL01 + ', isnull(sum(case when 계약일자 like ''' + @n조회전전월 + '%'' and left(보험사코드, 4) = ''' + left(@n보험사코드, 4) + ''' then 1 else 0 end), 0) as ' + @n보험사명 + '_전전월_건수'
				select @SUBSELECTSQL01 = @SUBSELECTSQL01 + ', isnull(sum(case when 계약일자 like ''' + @n조회전전월 + '%'' and left(보험사코드, 4) = ''' + left(@n보험사코드, 4) + ''' then 월납P else 0 end), 0) as ' + @n보험사명 + '_전전월_월납P'
				select @SUBSELECTSQL01 = @SUBSELECTSQL01 + ', isnull(sum(case when 계약일자 like ''' + @n조회전년 + '%'' and left(보험사코드, 4) = ''' + left(@n보험사코드, 4) + ''' then 1 else 0 end), 0) as ' + @n보험사명 + '_전년_건수'
				select @SUBSELECTSQL01 = @SUBSELECTSQL01 + ', isnull(sum(case when 계약일자 like ''' + @n조회전년 + '%'' and left(보험사코드, 4) = ''' + left(@n보험사코드, 4) + ''' then 월납P else 0 end), 0) as ' + @n보험사명 + '_전년_월납P'
			end -- end of if left(@n보험사코드, 4) = 'ISR1'
			else -- 보험사가 손보인 경우
			begin
				select @SUBSELECTSQL02 = @SUBSELECTSQL02 + ', isnull(sum(case when 계약일자 like ''' + @n조회년월 + '%'' and left(보험사코드, 4) = ''' + left(@n보험사코드, 4) + ''' then 1 else 0 end), 0) as ' + @n보험사명 + '_당월_건수'
				select @SUBSELECTSQL02 = @SUBSELECTSQL02 + ', isnull(sum(case when 계약일자 like ''' + @n조회년월 + '%'' and left(보험사코드, 4) = ''' + left(@n보험사코드, 4) + ''' then 월납P else 0 end), 0) as ' + @n보험사명 + '_당월_월납P'
				select @SUBSELECTSQL02 = @SUBSELECTSQL02 + ', isnull(sum(case when 계약일자 like ''' + @n조회전월 + '%'' and left(보험사코드, 4) = ''' + left(@n보험사코드, 4) + ''' then 1 else 0 end), 0) as ' + @n보험사명 + '_전월_건수'
				select @SUBSELECTSQL02 = @SUBSELECTSQL02 + ', isnull(sum(case when 계약일자 like ''' + @n조회전월 + '%'' and left(보험사코드, 4) = ''' + left(@n보험사코드, 4) + ''' then 월납P else 0 end), 0) as ' + @n보험사명 + '_전월_월납P'
				select @SUBSELECTSQL02 = @SUBSELECTSQL02 + ', isnull(sum(case when 계약일자 like ''' + @n조회전전월 + '%'' and left(보험사코드, 4) = ''' + left(@n보험사코드, 4) + ''' then 1 else 0 end), 0) as ' + @n보험사명 + '_전전월_건수'
				select @SUBSELECTSQL02 = @SUBSELECTSQL02 + ', isnull(sum(case when 계약일자 like ''' + @n조회전전월 + '%'' and left(보험사코드, 4) = ''' + left(@n보험사코드, 4) + ''' then 월납P else 0 end), 0) as ' + @n보험사명 + '_전전월_월납P'
				select @SUBSELECTSQL02 = @SUBSELECTSQL02 + ', isnull(sum(case when 계약일자 like ''' + @n조회전년 + '%'' and left(보험사코드, 4) = ''' + left(@n보험사코드, 4) + ''' then 1 else 0 end), 0) as ' + @n보험사명 + '_전년_건수'
				select @SUBSELECTSQL02 = @SUBSELECTSQL02 + ', isnull(sum(case when 계약일자 like ''' + @n조회전년 + '%'' and left(보험사코드, 4) = ''' + left(@n보험사코드, 4) + ''' then 월납P else 0 end), 0) as ' + @n보험사명 + '_전년_월납P'
			end -- end of else
		end -- end of else

		-- 회사계, 본부별, 지사별, 지점별, 팀별 집계 Select into 문장에 사용되어질 쿼리
		if @n보험사코드 in ('ISR100', 'ISR200') -- 생보전체, 손보전체
		begin
			select @SUBSELINTOSQL03 = @SUBSELINTOSQL03 + ', isnull(sum(' + @n보험사명 + '_당월_건수), 0) as ' + @n보험사명 + '_당월_건수'
			select @SUBSELINTOSQL03 = @SUBSELINTOSQL03 + ', convert(numeric(18, 0), isnull(sum(' + @n보험사명 + '_당월_월납P), 0)) as ' + @n보험사명 + '_당월_월납P'

			select @SUBSELINTOSQL03 = @SUBSELINTOSQL03 + ', isnull(sum(' + @n보험사명 + '_전월_건수), 0) as ' + @n보험사명 + '_전월_건수'
			select @SUBSELINTOSQL03 = @SUBSELINTOSQL03 + ', convert(numeric(18, 4), 0) as ' + @n보험사명 + '_전월_건수_순증'
			select @SUBSELINTOSQL03 = @SUBSELINTOSQL03 + ', convert(numeric(18, 0), isnull(sum(' + @n보험사명 + '_전월_월납P), 0)) as ' + @n보험사명 + '_전월_월납P'
			select @SUBSELINTOSQL03 = @SUBSELINTOSQL03 + ', convert(numeric(18, 4), 0) as ' + @n보험사명 + '_전월_월납P_순증'

			select @SUBSELINTOSQL03 = @SUBSELINTOSQL03 + ', isnull(sum(' + @n보험사명 + '_전전월_건수), 0) as ' + @n보험사명 + '_전전월_건수'
			select @SUBSELINTOSQL03 = @SUBSELINTOSQL03 + ', convert(numeric(18, 4), 0) as ' + @n보험사명 + '_전전월_건수_순증'
			select @SUBSELINTOSQL03 = @SUBSELINTOSQL03 + ', convert(numeric(18, 0), isnull(sum(' + @n보험사명 + '_전전월_월납P), 0)) as ' + @n보험사명 + '_전전월_월납P'
			select @SUBSELINTOSQL03 = @SUBSELINTOSQL03 + ', convert(numeric(18, 4), 0) as ' + @n보험사명 + '_전전월_월납P_순증'

			select @SUBSELINTOSQL03 = @SUBSELINTOSQL03 + ', isnull(sum(' + @n보험사명 + '_전년_건수), 0) as ' + @n보험사명 + '_전년_건수'
			select @SUBSELINTOSQL03 = @SUBSELINTOSQL03 + ', convert(numeric(18, 4), 0) as ' + @n보험사명 + '_전년_건수_순증'
			select @SUBSELINTOSQL03 = @SUBSELINTOSQL03 + ', convert(numeric(18, 0), isnull(sum(' + @n보험사명 + '_전년_월납P), 0)) as ' + @n보험사명 + '_전년_월납P'
			select @SUBSELINTOSQL03 = @SUBSELINTOSQL03 + ', convert(numeric(18, 4), 0) as ' + @n보험사명 + '_전년_월납P_순증'
		end -- end of if @n보험사코드 in ('ISR100', 'ISR200')
		else -- 생보 및 손보
		begin
			if left(@n보험사코드, 4) = 'ISR1' -- 보험사가 생보인 경우
			begin
				select @SUBSELINTOSQL01 = @SUBSELINTOSQL01 + ', isnull(sum(' + @n보험사명 + '_당월_건수), 0) as ' + @n보험사명 + '_당월_건수'
				select @SUBSELINTOSQL01 = @SUBSELINTOSQL01 + ', convert(numeric(18, 0), isnull(sum(' + @n보험사명 + '_당월_월납P), 0)) as ' + @n보험사명 + '_당월_월납P'

				select @SUBSELINTOSQL01 = @SUBSELINTOSQL01 + ', isnull(sum(' + @n보험사명 + '_전월_건수), 0) as ' + @n보험사명 + '_전월_건수'
				select @SUBSELINTOSQL01 = @SUBSELINTOSQL01 + ', convert(numeric(18, 4), 0) as ' + @n보험사명 + '_전월_건수_순증'
				select @SUBSELINTOSQL01 = @SUBSELINTOSQL01 + ', convert(numeric(18, 0), isnull(sum(' + @n보험사명 + '_전월_월납P), 0)) as ' + @n보험사명 + '_전월_월납P'
				select @SUBSELINTOSQL01 = @SUBSELINTOSQL01 + ', convert(numeric(18, 4), 0) as ' + @n보험사명 + '_전월_월납P_순증'

				select @SUBSELINTOSQL01 = @SUBSELINTOSQL01 + ', isnull(sum(' + @n보험사명 + '_전전월_건수), 0) as ' + @n보험사명 + '_전전월_건수'
				select @SUBSELINTOSQL01 = @SUBSELINTOSQL01 + ', convert(numeric(18, 4), 0) as ' + @n보험사명 + '_전전월_건수_순증'
				select @SUBSELINTOSQL01 = @SUBSELINTOSQL01 + ', convert(numeric(18, 0), isnull(sum(' + @n보험사명 + '_전전월_월납P), 0)) as ' + @n보험사명 + '_전전월_월납P'
				select @SUBSELINTOSQL01 = @SUBSELINTOSQL01 + ', convert(numeric(18, 4), 0) as ' + @n보험사명 + '_전전월_월납P_순증'

				select @SUBSELINTOSQL01 = @SUBSELINTOSQL01 + ', isnull(sum(' + @n보험사명 + '_전년_건수), 0) as ' + @n보험사명 + '_전년_건수'
				select @SUBSELINTOSQL01 = @SUBSELINTOSQL01 + ', convert(numeric(18, 4), 0) as ' + @n보험사명 + '_전년_건수_순증'
				select @SUBSELINTOSQL01 = @SUBSELINTOSQL01 + ', convert(numeric(18, 0), isnull(sum(' + @n보험사명 + '_전년_월납P), 0)) as ' + @n보험사명 + '_전년_월납P'
				select @SUBSELINTOSQL01 = @SUBSELINTOSQL01 + ', convert(numeric(18, 4), 0) as ' + @n보험사명 + '_전년_월납P_순증'
			end -- end of if left(@n보험사코드, 4) = 'ISR1'
			else -- 보험사가 손보인 경우
			begin
				select @SUBSELINTOSQL02 = @SUBSELINTOSQL02 + ', isnull(sum(' + @n보험사명 + '_당월_건수), 0) as ' + @n보험사명 + '_당월_건수'
				select @SUBSELINTOSQL02 = @SUBSELINTOSQL02 + ', convert(numeric(18, 0), isnull(sum(' + @n보험사명 + '_당월_월납P), 0)) as ' + @n보험사명 + '_당월_월납P'

				select @SUBSELINTOSQL02 = @SUBSELINTOSQL02 + ', isnull(sum(' + @n보험사명 + '_전월_건수), 0) as ' + @n보험사명 + '_전월_건수'
				select @SUBSELINTOSQL02 = @SUBSELINTOSQL02 + ', convert(numeric(18, 4), 0) as ' + @n보험사명 + '_전월_건수_순증'
				select @SUBSELINTOSQL02 = @SUBSELINTOSQL02 + ', convert(numeric(18, 0), isnull(sum(' + @n보험사명 + '_전월_월납P), 0)) as ' + @n보험사명 + '_전월_월납P'
				select @SUBSELINTOSQL02 = @SUBSELINTOSQL02 + ', convert(numeric(18, 4), 0) as ' + @n보험사명 + '_전월_월납P_순증'

				select @SUBSELINTOSQL02 = @SUBSELINTOSQL02 + ', isnull(sum(' + @n보험사명 + '_전전월_건수), 0) as ' + @n보험사명 + '_전전월_건수'
				select @SUBSELINTOSQL02 = @SUBSELINTOSQL02 + ', convert(numeric(18, 4), 0) as ' + @n보험사명 + '_전전월_건수_순증'
				select @SUBSELINTOSQL02 = @SUBSELINTOSQL02 + ', convert(numeric(18, 0), isnull(sum(' + @n보험사명 + '_전전월_월납P), 0)) as ' + @n보험사명 + '_전전월_월납P'
				select @SUBSELINTOSQL02 = @SUBSELINTOSQL02 + ', convert(numeric(18, 4), 0) as ' + @n보험사명 + '_전전월_월납P_순증'

				select @SUBSELINTOSQL02 = @SUBSELINTOSQL02 + ', isnull(sum(' + @n보험사명 + '_전년_건수), 0) as ' + @n보험사명 + '_전년_건수'
				select @SUBSELINTOSQL02 = @SUBSELINTOSQL02 + ', convert(numeric(18, 4), 0) as ' + @n보험사명 + '_전년_건수_순증'
				select @SUBSELINTOSQL02 = @SUBSELINTOSQL02 + ', convert(numeric(18, 0), isnull(sum(' + @n보험사명 + '_전년_월납P), 0)) as ' + @n보험사명 + '_전년_월납P'
				select @SUBSELINTOSQL02 = @SUBSELINTOSQL02 + ', convert(numeric(18, 4), 0) as ' + @n보험사명 + '_전년_월납P_순증'
			end -- end of else
		end -- end of else

		select @SUBUPDATESQL = @SUBUPDATESQL + ', ' + @n보험사명 + '_전월_건수_순증 = round(convert(numeric(18, 4), 100 * dbo.F_비율_조회(' + @n보험사명 + '_당월_건수, ' + @n보험사명 + '_전월_건수)), 2)'
		select @SUBUPDATESQL = @SUBUPDATESQL + ', ' + @n보험사명 + '_전전월_건수_순증 = round(convert(numeric(18, 4), 100 * dbo.F_비율_조회(' + @n보험사명 + '_당월_건수, ' + @n보험사명 + '_전전월_건수)), 2)'
		select @SUBUPDATESQL = @SUBUPDATESQL + ', ' + @n보험사명 + '_전년_건수_순증 = round(convert(numeric(18, 4), 100 * dbo.F_비율_조회(' + @n보험사명 + '_당월_건수, ' + @n보험사명 + '_전년_건수)), 2)'

		select @SUBUPDATESQL = @SUBUPDATESQL + ', ' + @n보험사명 + '_전월_월납P_순증 = round(convert(numeric(18, 4), 100 * dbo.F_비율_조회(' + @n보험사명 + '_당월_월납P, ' + @n보험사명 + '_전월_월납P)), 2)'
		select @SUBUPDATESQL = @SUBUPDATESQL + ', ' + @n보험사명 + '_전전월_월납P_순증 = round(convert(numeric(18, 4), 100 * dbo.F_비율_조회(' + @n보험사명 + '_당월_월납P, ' + @n보험사명 + '_전전월_월납P)), 2)'
		select @SUBUPDATESQL = @SUBUPDATESQL + ', ' + @n보험사명 + '_전년_월납P_순증 = round(convert(numeric(18, 4), 100 * dbo.F_비율_조회(' + @n보험사명 + '_당월_월납P, ' + @n보험사명 + '_전년_월납P)), 2)'

		FETCH 보험사코드 INTO @n보험사코드, @n보험사명
	end -- end of while @@fetch_status <> -1

	CLOSE 보험사코드;
	deallocate 보험사코드;


	-- 계약업로드 자료 집계용 Table 생성 쿼리 문장(Part 1)
	select @CREATEBEGINSQL		= @CREATEBEGINSQL		+ 'create table #계약_장기신계약업로드_자료('
	select @CREATEBEGINSQL		= @CREATEBEGINSQL		+ '	본부코드			varchar(10)'
	select @CREATEBEGINSQL		= @CREATEBEGINSQL		+ '	, 지사코드			varchar(10)'
	select @CREATEBEGINSQL		= @CREATEBEGINSQL		+ '	, 지점코드			varchar(10)'
	select @CREATEBEGINSQL		= @CREATEBEGINSQL		+ '	, 팀코드			varchar(10)'
	select @CREATEBEGINSQL		= @CREATEBEGINSQL		+ '	, 본부명			varchar(50)'
	select @CREATEBEGINSQL		= @CREATEBEGINSQL		+ '	, 지사명			varchar(50)'
	select @CREATEBEGINSQL		= @CREATEBEGINSQL		+ '	, 지점명			varchar(50)'
	select @CREATEBEGINSQL		= @CREATEBEGINSQL		+ '	, 팀명				varchar(50)'
	select @CREATEBEGINSQL		= @CREATEBEGINSQL		+ '	, 사원코드			varchar(10)'
	select @CREATEBEGINSQL		= @CREATEBEGINSQL		+ '	, 사원명			varchar(50)'

	-- 계약업로드 자료 집계용 Table 생성 쿼리 문장(Part 2)
	select @CREATEENDSQL		= @CREATEENDSQL			+ '	, 전체_당월_건수	int'
	select @CREATEENDSQL		= @CREATEENDSQL			+ '	, 전체_당월_월납P	numeric(18, 0)'
	select @CREATEENDSQL		= @CREATEENDSQL			+ '	, 전체_전월_건수	int'
	select @CREATEENDSQL		= @CREATEENDSQL			+ '	, 전체_전월_월납P	numeric(18, 0)'
	select @CREATEENDSQL		= @CREATEENDSQL			+ '	, 전체_전전월_건수	int'
	select @CREATEENDSQL		= @CREATEENDSQL			+ '	, 전체_전전월_월납P	numeric(18, 0)'
	select @CREATEENDSQL		= @CREATEENDSQL			+ '	, 전체_전년_건수	int'
	select @CREATEENDSQL		= @CREATEENDSQL			+ '	, 전체_전년_월납P	numeric(18, 0)'

	select @CREATEENDSQL		= @CREATEENDSQL			+ '	, 순서3				numeric(18, 0)'
	select @CREATEENDSQL		= @CREATEENDSQL			+ '	, 순서4				int'
	select @CREATEENDSQL		= @CREATEENDSQL			+ ')'


	-- 계약 업로드 자료 집계 Insert -> Select 쿼리 문장(Part 1)
	select @INSERTBEGINSQL		= @INSERTBEGINSQL		+ 'insert into #계약_장기신계약업로드_자료(사원코드'
	
	-- 계약 업로드 자료 집계 Insert -> Select 쿼리 문장(Part 2)
	select @INSERTENDSQL		= @INSERTENDSQL			+ ', 전체_당월_건수, 전체_당월_월납P'
	select @INSERTENDSQL		= @INSERTENDSQL			+ ', 전체_전월_건수, 전체_전월_월납P'
	select @INSERTENDSQL		= @INSERTENDSQL			+ ', 전체_전전월_건수, 전체_전전월_월납P'
	select @INSERTENDSQL		= @INSERTENDSQL			+ ', 전체_전년_건수, 전체_전년_월납P'
	select @INSERTENDSQL		= @INSERTENDSQL			+ ', 순서3, 순서4'
	select @INSERTENDSQL		= @INSERTENDSQL			+ ')'

	-- 계약 업로드 자료 집계 Insert -> Select 쿼리 문장(Part 3)
	select @SELECTBEGINSQL	= @SELECTBEGINSQL		+ ' select	사원코드 '

	-- 계약 업로드 자료 집계 Insert -> Select 쿼리 문장(Part 4)
	select @SELECTENDSQL		= @SELECTENDSQL			+ '			, isnull(sum(case when 계약일자 like ''' + @n조회년월 + '%'' then 1 else 0 end), 0) as 전체_당월_건수 '
	select @SELECTENDSQL		= @SELECTENDSQL			+ '			, isnull(sum(case when 계약일자 like ''' + @n조회년월 + '%'' then 월납P else 0 end), 0) as 전체_당월_월납P '
	select @SELECTENDSQL		= @SELECTENDSQL			+ '			, isnull(sum(case when 계약일자 like ''' + @n조회전월 + '%'' then 1 else 0 end), 0) as 전체_전월_건수 '
	select @SELECTENDSQL		= @SELECTENDSQL			+ '			, isnull(sum(case when 계약일자 like ''' + @n조회전월 + '%'' then 월납P else 0 end), 0) as 전체_전월_월납P '
	select @SELECTENDSQL		= @SELECTENDSQL			+ '			, isnull(sum(case when 계약일자 like ''' + @n조회전전월 + '%'' then 1 else 0 end), 0) as 전체_전전월_건수 '
	select @SELECTENDSQL		= @SELECTENDSQL			+ '			, isnull(sum(case when 계약일자 like ''' + @n조회전전월 + '%'' then 월납P else 0 end), 0) as 전체_전전월_월납P '
	select @SELECTENDSQL		= @SELECTENDSQL			+ '			, isnull(sum(case when 계약일자 like ''' + @n조회전년 + '%'' then 1 else 0 end), 0) as 전체_전년_건수 '
	select @SELECTENDSQL		= @SELECTENDSQL			+ '			, isnull(sum(case when 계약일자 like ''' + @n조회전년 + '%'' then 월납P else 0 end), 0) as 전체_전년_월납P '
	select @SELECTENDSQL		= @SELECTENDSQL			+ '			, 순서3, 순서4 '
	select @SELECTENDSQL		= @SELECTENDSQL			+ ' from	#계약_장기신계약업로드 '
	select @SELECTENDSQL		= @SELECTENDSQL			+ ' group by 사원코드, 순서3, 순서4 '

	-- 계약 업로드 자료에 조직코드 및 조직명 Update 쿼리 문장
	select @UPDATESQL			= @UPDATESQL			+ ' update	a '
	select @UPDATESQL			= @UPDATESQL			+ ' set		본부코드	= b.본부 '
	select @UPDATESQL			= @UPDATESQL			+ '			, 지사코드	= b.지사 '
	select @UPDATESQL			= @UPDATESQL			+ '			, 지점코드	= b.지점 '
	select @UPDATESQL			= @UPDATESQL			+ '			, 팀코드	= b.팀 '
	select @UPDATESQL			= @UPDATESQL			+ '			, 본부명	= b.본부명 '
	select @UPDATESQL			= @UPDATESQL			+ '			, 지사명	= b.지사명 '
	select @UPDATESQL			= @UPDATESQL			+ '			, 지점명	= b.지점명 '
	select @UPDATESQL			= @UPDATESQL			+ '			, 팀명		= b.팀명 '
	select @UPDATESQL			= @UPDATESQL			+ '			, 사원명	= b.사원명 '
	select @UPDATESQL			= @UPDATESQL			+ ' from	#계약_장기신계약업로드_자료 as a '
	select @UPDATESQL			= @UPDATESQL			+ '			inner join #사원마스터v as b '
	select @UPDATESQL			= @UPDATESQL			+ '			on a.사원코드 = b.사원코드'


	-- 회사계 집계 Select into 쿼리 문장(Part 1)
	select @ALLSELBEGINSQL		= @ALLSELBEGINSQL		+ ' select	'''' as 본부코드, '''' as 지사코드, '''' as 지점코드, '''' as 팀코드 '
	select @ALLSELBEGINSQL		= @ALLSELBEGINSQL		+ '			, ''회사계'' as 본부명, '''' as 지사명, '''' as 지점명, '''' as 팀명, '''' as 사원코드, '''' as 사원명 '
	
	-- 회사계 집계 Select into 쿼리 문장(Part 2)
	select @ALLSELENDSQL		= @ALLSELENDSQL			+ '			, isnull(sum(전체_당월_건수), 0) as 전체_당월_건수 '
	select @ALLSELENDSQL		= @ALLSELENDSQL			+ '			, convert(numeric(18, 0), isnull(sum(전체_당월_월납P), 0)) as 전체_당월_월납P '

	select @ALLSELENDSQL		= @ALLSELENDSQL			+ '			, isnull(sum(전체_전월_건수), 0) as 전체_전월_건수 '
	select @ALLSELENDSQL		= @ALLSELENDSQL			+ '			, convert(numeric(18, 4), 0) as 전체_전월_건수_순증 '
	select @ALLSELENDSQL		= @ALLSELENDSQL			+ '			, convert(numeric(18, 0), isnull(sum(전체_전월_월납P), 0)) as 전체_전월_월납P '
	select @ALLSELENDSQL		= @ALLSELENDSQL			+ '			, convert(numeric(18, 4), 0) as 전체_전월_월납P_순증 '

	select @ALLSELENDSQL		= @ALLSELENDSQL			+ '			, isnull(sum(전체_전전월_건수), 0) as 전체_전전월_건수 '
	select @ALLSELENDSQL		= @ALLSELENDSQL			+ '			, convert(numeric(18, 4), 0) as 전체_전전월_건수_순증 '
	select @ALLSELENDSQL		= @ALLSELENDSQL			+ '			, convert(numeric(18, 0), isnull(sum(전체_전전월_월납P), 0)) as 전체_전전월_월납P '
	select @ALLSELENDSQL		= @ALLSELENDSQL			+ '			, convert(numeric(18, 4), 0) as 전체_전전월_월납P_순증 '

	select @ALLSELENDSQL		= @ALLSELENDSQL			+ '			, isnull(sum(전체_전년_건수), 0) as 전체_전년_건수 '
	select @ALLSELENDSQL		= @ALLSELENDSQL			+ '			, convert(numeric(18, 4), 0) as 전체_전년_건수_순증 '
	select @ALLSELENDSQL		= @ALLSELENDSQL			+ '			, convert(numeric(18, 0), isnull(sum(전체_전년_월납P), 0)) as 전체_전년_월납P '
	select @ALLSELENDSQL		= @ALLSELENDSQL			+ '			, convert(numeric(18, 4), 0) as 전체_전년_월납P_순증 '

	select @ALLSELENDSQL		= @ALLSELENDSQL			+ '			, convert(numeric(18, 0), 0) as 순서3, 0 as 순서4 '
	select @ALLSELENDSQL		= @ALLSELENDSQL			+ ' into	#회사 '
	select @ALLSELENDSQL		= @ALLSELENDSQL			+ ' from	#계약_장기신계약업로드_자료 '

	-- 회사계 집계 Update 쿼리 문장
	select @ALLUPDATEBEGINSQL	= @ALLUPDATEBEGINSQL	+ ' update	a'
	select @ALLUPDATEBEGINSQL	= @ALLUPDATEBEGINSQL	+ ' set		전체_전월_건수_순증			= round(convert(numeric(18, 4), 100 * dbo.F_비율_조회(전체_당월_건수, 전체_전월_건수)), 2) '
	select @ALLUPDATEBEGINSQL	= @ALLUPDATEBEGINSQL	+ '			, 전체_전전월_건수_순증		= round(convert(numeric(18, 4), 100 * dbo.F_비율_조회(전체_당월_건수, 전체_전전월_건수)), 2) '
	select @ALLUPDATEBEGINSQL	= @ALLUPDATEBEGINSQL	+ '			, 전체_전년_건수_순증		= round(convert(numeric(18, 4), 100 * dbo.F_비율_조회(전체_당월_건수, 전체_전년_건수)), 2) '
	select @ALLUPDATEBEGINSQL	= @ALLUPDATEBEGINSQL	+ ' 		, 전체_전월_월납P_순증		= round(convert(numeric(18, 4), 100 * dbo.F_비율_조회(전체_당월_월납P, 전체_전월_월납P)), 2) '
	select @ALLUPDATEBEGINSQL	= @ALLUPDATEBEGINSQL	+ '			, 전체_전전월_월납P_순증	= round(convert(numeric(18, 4), 100 * dbo.F_비율_조회(전체_당월_월납P, 전체_전전월_월납P)), 2) '
	select @ALLUPDATEBEGINSQL	= @ALLUPDATEBEGINSQL	+ '			, 전체_전년_월납P_순증		= round(convert(numeric(18, 4), 100 * dbo.F_비율_조회(전체_당월_월납P, 전체_전년_월납P)), 2) '
	select @ALLUPDATEENDSQL		= @ALLUPDATEENDSQL		+ ' from	#회사 a '


	-- 본부 집계 Select into 쿼리 문장(Part 1)
	select @BONBUSELBEGINSQL	= @BONBUSELBEGINSQL		+ ' select	본부코드, '''' as 지사코드, '''' as 지점코드, '''' as 팀코드 '
	select @BONBUSELBEGINSQL	= @BONBUSELBEGINSQL		+ '			, 본부명, '''' as 지사명, '''' as 지점명, '''' as 팀명, '''' as 사원코드, '''' as 사원명 '
	
	-- 본부 집계 Select into 쿼리 문장(Part 2)
	select @BONBUSELENDSQL		= @BONBUSELENDSQL		+ '			, isnull(sum(전체_당월_건수), 0) as 전체_당월_건수 '
	select @BONBUSELENDSQL		= @BONBUSELENDSQL		+ '			, convert(numeric(18, 0), isnull(sum(전체_당월_월납P), 0)) as 전체_당월_월납P '

	select @BONBUSELENDSQL		= @BONBUSELENDSQL		+ '			, isnull(sum(전체_전월_건수), 0) as 전체_전월_건수 '
	select @BONBUSELENDSQL		= @BONBUSELENDSQL		+ '			, convert(numeric(18, 4), 0) as 전체_전월_건수_순증 '
	select @BONBUSELENDSQL		= @BONBUSELENDSQL		+ '			, convert(numeric(18, 0), isnull(sum(전체_전월_월납P), 0)) as 전체_전월_월납P '
	select @BONBUSELENDSQL		= @BONBUSELENDSQL		+ '			, convert(numeric(18, 4), 0) as 전체_전월_월납P_순증 '

	select @BONBUSELENDSQL		= @BONBUSELENDSQL		+ '			, isnull(sum(전체_전전월_건수), 0) as 전체_전전월_건수 '
	select @BONBUSELENDSQL		= @BONBUSELENDSQL		+ '			, convert(numeric(18, 4), 0) as 전체_전전월_건수_순증 '
	select @BONBUSELENDSQL		= @BONBUSELENDSQL		+ '			, convert(numeric(18, 0), isnull(sum(전체_전전월_월납P), 0)) as 전체_전전월_월납P '
	select @BONBUSELENDSQL		= @BONBUSELENDSQL		+ '			, convert(numeric(18, 4), 0) as 전체_전전월_월납P_순증 '

	select @BONBUSELENDSQL		= @BONBUSELENDSQL		+ '			, isnull(sum(전체_전년_건수), 0) as 전체_전년_건수 '
	select @BONBUSELENDSQL		= @BONBUSELENDSQL		+ '			, convert(numeric(18, 4), 0) as 전체_전년_건수_순증 '
	select @BONBUSELENDSQL		= @BONBUSELENDSQL		+ '			, convert(numeric(18, 0), isnull(sum(전체_전년_월납P), 0)) as 전체_전년_월납P '
	select @BONBUSELENDSQL		= @BONBUSELENDSQL		+ '			, convert(numeric(18, 4), 0) as 전체_전년_월납P_순증 '

	select @BONBUSELENDSQL		= @BONBUSELENDSQL		+ '			, convert(numeric(18, 0), 0) as 순서3, 1 as 순서4 '
	select @BONBUSELENDSQL		= @BONBUSELENDSQL		+ ' into	#본부 '
	select @BONBUSELENDSQL		= @BONBUSELENDSQL		+ ' from	#계약_장기신계약업로드_자료 '
	select @BONBUSELENDSQL		= @BONBUSELENDSQL		+ ' group by 본부코드, 본부명 '

	-- 본부 집계 Update 쿼리 문장
	select @BONBUUPDATEBEGINSQL	= @BONBUUPDATEBEGINSQL	+ ' update	a'
	select @BONBUUPDATEBEGINSQL	= @BONBUUPDATEBEGINSQL	+ ' set		전체_전월_건수_순증			= round(convert(numeric(18, 4), 100 * dbo.F_비율_조회(전체_당월_건수, 전체_전월_건수)), 2) '
	select @BONBUUPDATEBEGINSQL	= @BONBUUPDATEBEGINSQL	+ '			, 전체_전전월_건수_순증		= round(convert(numeric(18, 4), 100 * dbo.F_비율_조회(전체_당월_건수, 전체_전전월_건수)), 2) '
	select @BONBUUPDATEBEGINSQL	= @BONBUUPDATEBEGINSQL	+ '			, 전체_전년_건수_순증		= round(convert(numeric(18, 4), 100 * dbo.F_비율_조회(전체_당월_건수, 전체_전년_건수)), 2) '
	select @BONBUUPDATEBEGINSQL	= @BONBUUPDATEBEGINSQL	+ ' 		, 전체_전월_월납P_순증		= round(convert(numeric(18, 4), 100 * dbo.F_비율_조회(전체_당월_월납P, 전체_전월_월납P)), 2) '
	select @BONBUUPDATEBEGINSQL	= @BONBUUPDATEBEGINSQL	+ '			, 전체_전전월_월납P_순증	= round(convert(numeric(18, 4), 100 * dbo.F_비율_조회(전체_당월_월납P, 전체_전전월_월납P)), 2) '
	select @BONBUUPDATEBEGINSQL	= @BONBUUPDATEBEGINSQL	+ '			, 전체_전년_월납P_순증		= round(convert(numeric(18, 4), 100 * dbo.F_비율_조회(전체_당월_월납P, 전체_전년_월납P)), 2) '
	select @BONBUUPDATEENDSQL	= @BONBUUPDATEENDSQL	+ ' from	#본부 a '

	select @BONBUUPDATESQL		= @BONBUUPDATESQL		+ ' update	a'
	select @BONBUUPDATESQL		= @BONBUUPDATESQL		+ ' set		순서3 = b.순서3 '
	select @BONBUUPDATESQL		= @BONBUUPDATESQL		+ ' from	#본부 a '
	select @BONBUUPDATESQL		= @BONBUUPDATESQL		+ '			inner join #점포 as b '
	select @BONBUUPDATESQL		= @BONBUUPDATESQL		+ '			on a.본부코드 = b.점포코드 '


	-- 지사 집계 Select into 쿼리 문장(Part 1)
	select @JISASELBEGINSQL		= @JISASELBEGINSQL		+ ' select	본부코드, 지사코드, '''' as 지점코드, '''' as 팀코드 '
	select @JISASELBEGINSQL		= @JISASELBEGINSQL		+ '			, 본부명, 지사명, '''' as 지점명, '''' as 팀명, '''' as 사원코드, '''' as 사원명 '
	
	-- 지사 집계 Select into 쿼리 문장(Part 2)
	select @JISASELENDSQL		= @JISASELENDSQL		+ '			, isnull(sum(전체_당월_건수), 0) as 전체_당월_건수 '
	select @JISASELENDSQL		= @JISASELENDSQL		+ '			, convert(numeric(18, 0), isnull(sum(전체_당월_월납P), 0)) as 전체_당월_월납P '

	select @JISASELENDSQL		= @JISASELENDSQL		+ '			, isnull(sum(전체_전월_건수), 0) as 전체_전월_건수 '
	select @JISASELENDSQL		= @JISASELENDSQL		+ '			, convert(numeric(18, 4), 0) as 전체_전월_건수_순증 '
	select @JISASELENDSQL		= @JISASELENDSQL		+ '			, convert(numeric(18, 0), isnull(sum(전체_전월_월납P), 0)) as 전체_전월_월납P '
	select @JISASELENDSQL		= @JISASELENDSQL		+ '			, convert(numeric(18, 4), 0) as 전체_전월_월납P_순증 '

	select @JISASELENDSQL		= @JISASELENDSQL		+ '			, isnull(sum(전체_전전월_건수), 0) as 전체_전전월_건수 '
	select @JISASELENDSQL		= @JISASELENDSQL		+ '			, convert(numeric(18, 4), 0) as 전체_전전월_건수_순증 '
	select @JISASELENDSQL		= @JISASELENDSQL		+ '			, convert(numeric(18, 0), isnull(sum(전체_전전월_월납P), 0)) as 전체_전전월_월납P '
	select @JISASELENDSQL		= @JISASELENDSQL		+ '			, convert(numeric(18, 4), 0) as 전체_전전월_월납P_순증 '

	select @JISASELENDSQL		= @JISASELENDSQL		+ '			, isnull(sum(전체_전년_건수), 0) as 전체_전년_건수 '
	select @JISASELENDSQL		= @JISASELENDSQL		+ '			, convert(numeric(18, 4), 0) as 전체_전년_건수_순증 '
	select @JISASELENDSQL		= @JISASELENDSQL		+ '			, convert(numeric(18, 0), isnull(sum(전체_전년_월납P), 0)) as 전체_전년_월납P '
	select @JISASELENDSQL		= @JISASELENDSQL		+ '			, convert(numeric(18, 4), 0) as 전체_전년_월납P_순증 '

	select @JISASELENDSQL		= @JISASELENDSQL		+ '			, convert(numeric(18, 0), 0) as 순서3, 2 as 순서4 '
	select @JISASELENDSQL		= @JISASELENDSQL		+ ' into	#지사 '
	select @JISASELENDSQL		= @JISASELENDSQL		+ ' from	#계약_장기신계약업로드_자료 '
	select @JISASELENDSQL		= @JISASELENDSQL		+ ' group by 본부코드, 본부명, 지사코드, 지사명 '

	-- 지사 집계 Update 쿼리 문장
	select @JISAUPDATEBEGINSQL	= @JISAUPDATEBEGINSQL	+ ' update	a'
	select @JISAUPDATEBEGINSQL	= @JISAUPDATEBEGINSQL	+ ' set		전체_전월_건수_순증			= round(convert(numeric(18, 4), 100 * dbo.F_비율_조회(전체_당월_건수, 전체_전월_건수)), 2) '
	select @JISAUPDATEBEGINSQL	= @JISAUPDATEBEGINSQL	+ '			, 전체_전전월_건수_순증		= round(convert(numeric(18, 4), 100 * dbo.F_비율_조회(전체_당월_건수, 전체_전전월_건수)), 2) '
	select @JISAUPDATEBEGINSQL	= @JISAUPDATEBEGINSQL	+ '			, 전체_전년_건수_순증		= round(convert(numeric(18, 4), 100 * dbo.F_비율_조회(전체_당월_건수, 전체_전년_건수)), 2) '
	select @JISAUPDATEBEGINSQL	= @JISAUPDATEBEGINSQL	+ ' 		, 전체_전월_월납P_순증		= round(convert(numeric(18, 4), 100 * dbo.F_비율_조회(전체_당월_월납P, 전체_전월_월납P)), 2) '
	select @JISAUPDATEBEGINSQL	= @JISAUPDATEBEGINSQL	+ '			, 전체_전전월_월납P_순증	= round(convert(numeric(18, 4), 100 * dbo.F_비율_조회(전체_당월_월납P, 전체_전전월_월납P)), 2) '
	select @JISAUPDATEBEGINSQL	= @JISAUPDATEBEGINSQL	+ '			, 전체_전년_월납P_순증		= round(convert(numeric(18, 4), 100 * dbo.F_비율_조회(전체_당월_월납P, 전체_전년_월납P)), 2) '
	select @JISAUPDATEENDSQL	= @JISAUPDATEENDSQL		+ ' from	#지사 a '

	select @JISAUPDATESQL		= @JISAUPDATESQL		+ ' update	a'
	select @JISAUPDATESQL		= @JISAUPDATESQL		+ ' set		순서3 = b.순서3 '
	select @JISAUPDATESQL		= @JISAUPDATESQL		+ ' from	#지사 a '
	select @JISAUPDATESQL		= @JISAUPDATESQL		+ '			inner join #점포 as b '
	select @JISAUPDATESQL		= @JISAUPDATESQL		+ '			on a.지사코드 = b.점포코드 '


	-- 지점 집계 Select into 쿼리 문장(Part 1)
	select @JIJUMSELBEGINSQL	= @JIJUMSELBEGINSQL		+ ' select	본부코드, 지사코드, 지점코드, '''' as 팀코드 '
	select @JIJUMSELBEGINSQL	= @JIJUMSELBEGINSQL		+ '			, 본부명, 지사명, 지점명, '''' as 팀명, '''' as 사원코드, '''' as 사원명 '
	
	-- 지점 집계 Select into 쿼리 문장(Part 2)
	select @JIJUMSELENDSQL		= @JIJUMSELENDSQL		+ '			, isnull(sum(전체_당월_건수), 0) as 전체_당월_건수 '
	select @JIJUMSELENDSQL		= @JIJUMSELENDSQL		+ '			, convert(numeric(18, 0), isnull(sum(전체_당월_월납P), 0)) as 전체_당월_월납P '

	select @JIJUMSELENDSQL		= @JIJUMSELENDSQL		+ '			, isnull(sum(전체_전월_건수), 0) as 전체_전월_건수 '
	select @JIJUMSELENDSQL		= @JIJUMSELENDSQL		+ '			, convert(numeric(18, 4), 0) as 전체_전월_건수_순증 '
	select @JIJUMSELENDSQL		= @JIJUMSELENDSQL		+ '			, convert(numeric(18, 0), isnull(sum(전체_전월_월납P), 0)) as 전체_전월_월납P '
	select @JIJUMSELENDSQL		= @JIJUMSELENDSQL		+ '			, convert(numeric(18, 4), 0) as 전체_전월_월납P_순증 '

	select @JIJUMSELENDSQL		= @JIJUMSELENDSQL		+ '			, isnull(sum(전체_전전월_건수), 0) as 전체_전전월_건수 '
	select @JIJUMSELENDSQL		= @JIJUMSELENDSQL		+ '			, convert(numeric(18, 4), 0) as 전체_전전월_건수_순증 '
	select @JIJUMSELENDSQL		= @JIJUMSELENDSQL		+ '			, convert(numeric(18, 0), isnull(sum(전체_전전월_월납P), 0)) as 전체_전전월_월납P '
	select @JIJUMSELENDSQL		= @JIJUMSELENDSQL		+ '			, convert(numeric(18, 4), 0) as 전체_전전월_월납P_순증 '

	select @JIJUMSELENDSQL		= @JIJUMSELENDSQL		+ '			, isnull(sum(전체_전년_건수), 0) as 전체_전년_건수 '
	select @JIJUMSELENDSQL		= @JIJUMSELENDSQL		+ '			, convert(numeric(18, 4), 0) as 전체_전년_건수_순증 '
	select @JIJUMSELENDSQL		= @JIJUMSELENDSQL		+ '			, convert(numeric(18, 0), isnull(sum(전체_전년_월납P), 0)) as 전체_전년_월납P '
	select @JIJUMSELENDSQL		= @JIJUMSELENDSQL		+ '			, convert(numeric(18, 4), 0) as 전체_전년_월납P_순증 '

	select @JIJUMSELENDSQL		= @JIJUMSELENDSQL		+ '			, convert(numeric(18, 0), 0) as 순서3, 3 as 순서4 '
	select @JIJUMSELENDSQL		= @JIJUMSELENDSQL		+ ' into	#지점 '
	select @JIJUMSELENDSQL		= @JIJUMSELENDSQL		+ ' from	#계약_장기신계약업로드_자료 '
	select @JIJUMSELENDSQL		= @JIJUMSELENDSQL		+ ' group by 본부코드, 본부명, 지사코드, 지사명, 지점코드, 지점명 '

	-- 지점 집계 Update 쿼리 문장
	select @JIJUMUPDATEBEGINSQL	= @JIJUMUPDATEBEGINSQL	+ ' update	a'
	select @JIJUMUPDATEBEGINSQL	= @JIJUMUPDATEBEGINSQL	+ ' set		전체_전월_건수_순증			= round(convert(numeric(18, 4), 100 * dbo.F_비율_조회(전체_당월_건수, 전체_전월_건수)), 2) '
	select @JIJUMUPDATEBEGINSQL	= @JIJUMUPDATEBEGINSQL	+ '			, 전체_전전월_건수_순증		= round(convert(numeric(18, 4), 100 * dbo.F_비율_조회(전체_당월_건수, 전체_전전월_건수)), 2) '
	select @JIJUMUPDATEBEGINSQL	= @JIJUMUPDATEBEGINSQL	+ '			, 전체_전년_건수_순증		= round(convert(numeric(18, 4), 100 * dbo.F_비율_조회(전체_당월_건수, 전체_전년_건수)), 2) '
	select @JIJUMUPDATEBEGINSQL	= @JIJUMUPDATEBEGINSQL	+ ' 		, 전체_전월_월납P_순증		= round(convert(numeric(18, 4), 100 * dbo.F_비율_조회(전체_당월_월납P, 전체_전월_월납P)), 2) '
	select @JIJUMUPDATEBEGINSQL	= @JIJUMUPDATEBEGINSQL	+ '			, 전체_전전월_월납P_순증	= round(convert(numeric(18, 4), 100 * dbo.F_비율_조회(전체_당월_월납P, 전체_전전월_월납P)), 2) '
	select @JIJUMUPDATEBEGINSQL	= @JIJUMUPDATEBEGINSQL	+ '			, 전체_전년_월납P_순증		= round(convert(numeric(18, 4), 100 * dbo.F_비율_조회(전체_당월_월납P, 전체_전년_월납P)), 2) '
	select @JIJUMUPDATEENDSQL	= @JIJUMUPDATEENDSQL	+ ' from	#지점 a '

	select @JIJUMUPDATESQL		= @JIJUMUPDATESQL		+ ' update	a'
	select @JIJUMUPDATESQL		= @JIJUMUPDATESQL		+ ' set		순서3 = b.순서3 '
	select @JIJUMUPDATESQL		= @JIJUMUPDATESQL		+ ' from	#지점 a '
	select @JIJUMUPDATESQL		= @JIJUMUPDATESQL		+ '			inner join #점포 as b '
	select @JIJUMUPDATESQL		= @JIJUMUPDATESQL		+ '			on a.지점코드 = b.점포코드 '


	-- 팀 집계 Select into 쿼리 문장(Part 1)
	select @TEAMSELBEGINSQL		= @TEAMSELBEGINSQL		+ ' select	본부코드, 지사코드, 지점코드, 팀코드 '
	select @TEAMSELBEGINSQL		= @TEAMSELBEGINSQL		+ '			, 본부명, 지사명, 지점명, 팀명, '''' as 사원코드, '''' as 사원명 '
	
	-- 팀 집계 Select into 쿼리 문장(Part 2)
	select @TEAMSELENDSQL		= @TEAMSELENDSQL		+ '			, isnull(sum(전체_당월_건수), 0) as 전체_당월_건수 '
	select @TEAMSELENDSQL		= @TEAMSELENDSQL		+ '			, convert(numeric(18, 0), isnull(sum(전체_당월_월납P), 0)) as 전체_당월_월납P '

	select @TEAMSELENDSQL		= @TEAMSELENDSQL		+ '			, isnull(sum(전체_전월_건수), 0) as 전체_전월_건수 '
	select @TEAMSELENDSQL		= @TEAMSELENDSQL		+ '			, convert(numeric(18, 4), 0) as 전체_전월_건수_순증 '
	select @TEAMSELENDSQL		= @TEAMSELENDSQL		+ '			, convert(numeric(18, 0), isnull(sum(전체_전월_월납P), 0)) as 전체_전월_월납P '
	select @TEAMSELENDSQL		= @TEAMSELENDSQL		+ '			, convert(numeric(18, 4), 0) as 전체_전월_월납P_순증 '

	select @TEAMSELENDSQL		= @TEAMSELENDSQL		+ '			, isnull(sum(전체_전전월_건수), 0) as 전체_전전월_건수 '
	select @TEAMSELENDSQL		= @TEAMSELENDSQL		+ '			, convert(numeric(18, 4), 0) as 전체_전전월_건수_순증 '
	select @TEAMSELENDSQL		= @TEAMSELENDSQL		+ '			, convert(numeric(18, 0), isnull(sum(전체_전전월_월납P), 0)) as 전체_전전월_월납P '
	select @TEAMSELENDSQL		= @TEAMSELENDSQL		+ '			, convert(numeric(18, 4), 0) as 전체_전전월_월납P_순증 '

	select @TEAMSELENDSQL		= @TEAMSELENDSQL		+ '			, isnull(sum(전체_전년_건수), 0) as 전체_전년_건수 '
	select @TEAMSELENDSQL		= @TEAMSELENDSQL		+ '			, convert(numeric(18, 4), 0) as 전체_전년_건수_순증 '
	select @TEAMSELENDSQL		= @TEAMSELENDSQL		+ '			, convert(numeric(18, 0), isnull(sum(전체_전년_월납P), 0)) as 전체_전년_월납P '
	select @TEAMSELENDSQL		= @TEAMSELENDSQL		+ '			, convert(numeric(18, 4), 0) as 전체_전년_월납P_순증 '

	select @TEAMSELENDSQL		= @TEAMSELENDSQL		+ '			, convert(numeric(18, 0), 0) as 순서3, 3 as 순서4 '
	select @TEAMSELENDSQL		= @TEAMSELENDSQL		+ ' into	#팀 '
	select @TEAMSELENDSQL		= @TEAMSELENDSQL		+ ' from	#계약_장기신계약업로드_자료 '
	select @TEAMSELENDSQL		= @TEAMSELENDSQL		+ ' group by 본부코드, 본부명, 지사코드, 지사명, 지점코드, 지점명, 팀코드, 팀명 '

	-- 팀 집계 Update 쿼리 문장
	select @TEAMUPDATEBEGINSQL	= @TEAMUPDATEBEGINSQL	+ ' update	a'
	select @TEAMUPDATEBEGINSQL	= @TEAMUPDATEBEGINSQL	+ ' set		전체_전월_건수_순증			= round(convert(numeric(18, 4), 100 * dbo.F_비율_조회(전체_당월_건수, 전체_전월_건수)), 2) '
	select @TEAMUPDATEBEGINSQL	= @TEAMUPDATEBEGINSQL	+ '			, 전체_전전월_건수_순증		= round(convert(numeric(18, 4), 100 * dbo.F_비율_조회(전체_당월_건수, 전체_전전월_건수)), 2) '
	select @TEAMUPDATEBEGINSQL	= @TEAMUPDATEBEGINSQL	+ '			, 전체_전년_건수_순증		= round(convert(numeric(18, 4), 100 * dbo.F_비율_조회(전체_당월_건수, 전체_전년_건수)), 2) '
	select @TEAMUPDATEBEGINSQL	= @TEAMUPDATEBEGINSQL	+ ' 		, 전체_전월_월납P_순증		= round(convert(numeric(18, 4), 100 * dbo.F_비율_조회(전체_당월_월납P, 전체_전월_월납P)), 2) '
	select @TEAMUPDATEBEGINSQL	= @TEAMUPDATEBEGINSQL	+ '			, 전체_전전월_월납P_순증	= round(convert(numeric(18, 4), 100 * dbo.F_비율_조회(전체_당월_월납P, 전체_전전월_월납P)), 2) '
	select @TEAMUPDATEBEGINSQL	= @TEAMUPDATEBEGINSQL	+ '			, 전체_전년_월납P_순증		= round(convert(numeric(18, 4), 100 * dbo.F_비율_조회(전체_당월_월납P, 전체_전년_월납P)), 2) '
	select @TEAMUPDATEENDSQL	= @TEAMUPDATEENDSQL		+ ' from	#팀 a '

	select @TEAMUPDATESQL		= @TEAMUPDATESQL		+ ' update	a'
	select @TEAMUPDATESQL		= @TEAMUPDATESQL		+ ' set		순서3 = b.순서3 '
	select @TEAMUPDATESQL		= @TEAMUPDATESQL		+ ' from	#팀 a '
	select @TEAMUPDATESQL		= @TEAMUPDATESQL		+ '			inner join #점포 as b '
	select @TEAMUPDATESQL		= @TEAMUPDATESQL		+ '			on a.팀코드 = b.점포코드 '


	if @n레벨 = '0'
	begin
		-- 변수에 담은 전체 쿼리 한 번에 실행
		exec(
			@CREATEBEGINSQL + @SUBCREATESQL01 + @CREATEENDSQL														-- 계약업로드 자료 집계용 Table 생성 쿼리 문장

			+ ' ' + @INSERTBEGINSQL + @SUBINSERTSQL01 + @INSERTENDSQL
			+ @SELECTBEGINSQL + @SUBSELECTSQL01 + @SUBSELECTSQL02 + @SUBSELECTSQL03 + @SELECTENDSQL					-- 계약 업로드 자료 집계 Insert -> Select 쿼리 문장
			+ ' ' + @UPDATESQL																						-- 계약 업로드 자료에 조직코드 및 조직명 Update 쿼리 문장

			+ ' ' + @ALLSELBEGINSQL + @SUBSELINTOSQL01 + @SUBSELINTOSQL02 + @SUBSELINTOSQL03 + @ALLSELENDSQL		-- 회사계 집계 Select into 쿼리 문장
			+ ' ' + @ALLUPDATEBEGINSQL + @SUBUPDATESQL + @ALLUPDATEENDSQL											-- 회사계 집계 Update 쿼리 문장

			+ ' ' + @BONBUSELBEGINSQL + @SUBSELINTOSQL01 + @SUBSELINTOSQL02 + @SUBSELINTOSQL03 + @BONBUSELENDSQL	-- 본부별 집계 Select into 쿼리 문장
			+ ' ' + @BONBUUPDATEBEGINSQL + @SUBUPDATESQL + @BONBUUPDATEENDSQL
			+ ' ' + @BONBUUPDATESQL																					-- 본부별 집계 Update 쿼리 문장
		
			+ ' ' + 'select * from ('
			+ ' ' + '	select * from #본부 '
			+ ' ' + '	union '
			+ ' ' + '	select * from #회사 '
			+ ' ' + ') AA '
			+ ' ' + 'order by 순서3, 순서4'																			-- 전체 결과 쿼리 문장
		)
	end

	if @n레벨 = '2'
	begin
		-- 변수에 담은 전체 쿼리 한 번에 실행
		exec(
			@CREATEBEGINSQL + @SUBCREATESQL01 + @CREATEENDSQL														-- 계약업로드 자료 집계용 Table 생성 쿼리 문장

			+ ' ' + @INSERTBEGINSQL + @SUBINSERTSQL01 + @INSERTENDSQL
			+ @SELECTBEGINSQL + @SUBSELECTSQL01 + @SUBSELECTSQL02 + @SUBSELECTSQL03 + @SELECTENDSQL					-- 계약 업로드 자료 집계 Insert -> Select 쿼리 문장
			+ ' ' + @UPDATESQL																						-- 계약 업로드 자료에 조직코드 및 조직명 Update 쿼리 문장

			+ ' ' + @ALLSELBEGINSQL + @SUBSELINTOSQL01 + @SUBSELINTOSQL02 + @SUBSELINTOSQL03 + @ALLSELENDSQL		-- 회사계 집계 Select into 쿼리 문장
			+ ' ' + @ALLUPDATEBEGINSQL + @SUBUPDATESQL + @ALLUPDATEENDSQL											-- 회사계 집계 Update 쿼리 문장

			+ ' ' + @BONBUSELBEGINSQL + @SUBSELINTOSQL01 + @SUBSELINTOSQL02 + @SUBSELINTOSQL03 + @BONBUSELENDSQL	-- 본부별 집계 Select into 쿼리 문장
			+ ' ' + @BONBUUPDATEBEGINSQL + @SUBUPDATESQL + @BONBUUPDATEENDSQL
			+ ' ' + @BONBUUPDATESQL																					-- 본부별 집계 Update 쿼리 문장
		
			+ ' ' + 'select * from ('
			+ ' ' + '	select * from #본부 '
			+ ' ' + '	union '
			+ ' ' + '	select * from #회사 '
			+ ' ' + ') AA '
			+ ' ' + 'order by 순서3, 순서4'																			-- 전체 결과 쿼리 문장
		)
	end

	if @n레벨 = '4'
	begin
		-- 변수에 담은 전체 쿼리 한 번에 실행
		exec(
			@CREATEBEGINSQL + @SUBCREATESQL01 + @CREATEENDSQL														-- 계약업로드 자료 집계용 Table 생성 쿼리 문장

			+ ' ' + @INSERTBEGINSQL + @SUBINSERTSQL01 + @INSERTENDSQL
			+ @SELECTBEGINSQL + @SUBSELECTSQL01 + @SUBSELECTSQL02 + @SUBSELECTSQL03 + @SELECTENDSQL					-- 계약 업로드 자료 집계 Insert -> Select 쿼리 문장
			+ ' ' + @UPDATESQL																						-- 계약 업로드 자료에 조직코드 및 조직명 Update 쿼리 문장

			+ ' ' + @ALLSELBEGINSQL + @SUBSELINTOSQL01 + @SUBSELINTOSQL02 + @SUBSELINTOSQL03 + @ALLSELENDSQL		-- 회사계 집계 Select into 쿼리 문장
			+ ' ' + @ALLUPDATEBEGINSQL + @SUBUPDATESQL + @ALLUPDATEENDSQL											-- 회사계 집계 Update 쿼리 문장

			+ ' ' + @JISASELBEGINSQL + @SUBSELINTOSQL01 + @SUBSELINTOSQL02 + @SUBSELINTOSQL03 + @JISASELENDSQL		-- 지사별 집계 Select into 쿼리 문장
			+ ' ' + @JISAUPDATEBEGINSQL + ' ' + @SUBUPDATESQL + ' ' + @JISAUPDATEENDSQL				
			+ ' ' + @JISAUPDATESQL																					-- 지사별 집계 Update 쿼리 문장
		
			+ ' ' + 'select * from ('
			+ ' ' + '	select * from #지사 '
			+ ' ' + '	union '
			+ ' ' + '	select * from #회사 '
			+ ' ' + ') AA '
			+ ' ' + 'order by 순서3, 순서4'																			-- 전체 결과 쿼리 문장
		)
	end

	if @n레벨 = '5'
	begin
		-- 변수에 담은 전체 쿼리 한 번에 실행
		exec(
			@CREATEBEGINSQL + @SUBCREATESQL01 + @CREATEENDSQL														-- 계약업로드 자료 집계용 Table 생성 쿼리 문장

			+ ' ' + @INSERTBEGINSQL + @SUBINSERTSQL01 + @INSERTENDSQL
			+ @SELECTBEGINSQL + @SUBSELECTSQL01 + @SUBSELECTSQL02 + @SUBSELECTSQL03 + @SELECTENDSQL					-- 계약 업로드 자료 집계 Insert -> Select 쿼리 문장
			+ ' ' + @UPDATESQL																						-- 계약 업로드 자료에 조직코드 및 조직명 Update 쿼리 문장

			+ ' ' + @ALLSELBEGINSQL + @SUBSELINTOSQL01 + @SUBSELINTOSQL02 + @SUBSELINTOSQL03 + @ALLSELENDSQL		-- 회사계 집계 Select into 쿼리 문장
			+ ' ' + @ALLUPDATEBEGINSQL + @SUBUPDATESQL + @ALLUPDATEENDSQL											-- 회사계 집계 Update 쿼리 문장

			+ ' ' + @JIJUMSELBEGINSQL + @SUBSELINTOSQL01 + @SUBSELINTOSQL02 + @SUBSELINTOSQL03 + @JIJUMSELENDSQL	-- 지점별 집계 Select into 쿼리 문장
			+ ' ' + @JIJUMUPDATEBEGINSQL + @SUBUPDATESQL + @JIJUMUPDATEENDSQL
			+ ' ' + @JIJUMUPDATESQL																					-- 지점별 집계 Update 쿼리 문장
		
			+ ' ' + 'select * from ('
			+ ' ' + '	select * from #지점 '
			+ ' ' + '	union '
			+ ' ' + '	select * from #회사 '
			+ ' ' + ') AA '
			+ ' ' + 'order by 순서3, 순서4'																			-- 전체 결과 쿼리 문장
		)
	end

	if @n레벨 = '6'
	begin
		-- 변수에 담은 전체 쿼리 한 번에 실행
		exec(
			@CREATEBEGINSQL + @SUBCREATESQL01 + @CREATEENDSQL														-- 계약업로드 자료 집계용 Table 생성 쿼리 문장

			+ ' ' + @INSERTBEGINSQL + @SUBINSERTSQL01 + @INSERTENDSQL
			+ @SELECTBEGINSQL + @SUBSELECTSQL01 + @SUBSELECTSQL02 + @SUBSELECTSQL03 + @SELECTENDSQL					-- 계약 업로드 자료 집계 Insert -> Select 쿼리 문장
			+ ' ' + @UPDATESQL																						-- 계약 업로드 자료에 조직코드 및 조직명 Update 쿼리 문장

			+ ' ' + @ALLSELBEGINSQL + @SUBSELINTOSQL01 + @SUBSELINTOSQL02 + @SUBSELINTOSQL03 + @ALLSELENDSQL		-- 회사계 집계 Select into 쿼리 문장
			+ ' ' + @ALLUPDATEBEGINSQL + @SUBUPDATESQL + @ALLUPDATEENDSQL											-- 회사계 집계 Update 쿼리 문장																				-- 지점별 집계 Update 쿼리 문장

			+ ' ' + @TEAMSELBEGINSQL + @SUBSELINTOSQL01 + @SUBSELINTOSQL02 + @SUBSELINTOSQL03 + @TEAMSELENDSQL		-- 팀별 집계 Select into 쿼리 문장
			+ ' ' + @TEAMUPDATEBEGINSQL + @SUBUPDATESQL + @TEAMUPDATEENDSQL
			+ ' ' + @TEAMUPDATESQL																					-- 팀별 집계 Update 쿼리 문장
		
			+ ' ' + 'select * from ('
			+ ' ' + '	select * from #팀 '
			+ ' ' + '	union '
			+ ' ' + '	select * from #회사 '
			+ ' ' + ') AA '
			+ ' ' + 'order by 순서3, 순서4'																			-- 전체 결과 쿼리 문장
		)
	end
END

