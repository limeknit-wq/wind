-- =============================================
-- Author:		오종민
-- Create date: 2016.07.13
-- Description:	보유계약 유지율 조직별 조회

-- exec P_ContractContinueRatePer_보유계약유지율_조직별_조회 '0000000015', '', '201702', 'B', 'E', 'A','A'
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractContinueRatePer_보유계약유지율_조직별_조회](
	@점포코드			varchar(10)	= ''
	, @사원코드			varchar(10)	= ''

	, @기준년월			varchar(6)	= ''
	, @당월연체구분		varchar(1)	= ''
	, @회차구분			varchar(1)	= ''
	, @보험료금액구분	varchar(1)	= ''
	, @조회구분			varchar(1)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n조회시작회차		int
		, @n조회종료회차	int

		, @n통산명			varchar(10)

		, @n사원코드		varchar(20)

		, @CREATESQL01		varchar(max)	= ''
		, @CREATESQL02		varchar(max)	= ''
		, @SUBCREATESQL01	varchar(max)	= ''
		, @SUBCREATESQL02	varchar(max)	= ''

		, @INSERTSQL01		varchar(max)	= ''
		, @INSERTSQL02		varchar(max)	= ''
		, @SUBINSERTSQL01	varchar(max)	= ''
		, @SUBINSERTSQL02	varchar(max)	= ''

		, @SELECTSQL01		varchar(max)	= ''
		, @SELECTSQL02		varchar(max)	= ''
		, @SUBSELECTSQL01	varchar(max)	= ''
		, @SUBSELECTSQL02	varchar(max)	= ''
		, @SUBSELECTSQL03	varchar(max)	= ''

		, @UPDATESQL_01		varchar(max)	= ''
		, @SUBUPDATESQL		varchar(max)	= ''
		, @UPDATESQL_02		varchar(max)	= ''

		, @SUBSELSQL01		varchar(max)	= ''
		, @SUBSELSQL02		varchar(max)	= ''
		, @SUBSELSQL03		varchar(max)	= ''

		, @EMPSELSQL01		varchar(max)	= ''
		, @EMPSELSQL02		varchar(max)	= ''
		, @EMPUPDATESQL01	varchar(max)	= ''
		, @EMPUPDATESQL02	varchar(max)	= ''

		, @BONBUSELSQL01	varchar(max)	= ''
		, @BONBUSELSQL02	varchar(max)	= ''
		, @BONBUUPDATESQL01	varchar(max)	= ''
		, @BONBUUPDATESQL02	varchar(max)	= ''
		, @BONBUSELSQL03	varchar(max)	= ''
		, @BONBUSELSQL04	varchar(max)	= ''
		, @BONBUUPDATESQL03	varchar(max)	= ''
		, @BONBUUPDATESQL04	varchar(max)	= ''

		, @JISASELSQL01		varchar(max)	= ''
		, @JISASELSQL02		varchar(max)	= ''
		, @JISAUPDATESQL01	varchar(max)	= ''
		, @JISAUPDATESQL02	varchar(max)	= ''
		, @JISASELSQL03		varchar(max)	= ''
		, @JISASELSQL04		varchar(max)	= ''
		, @JISAUPDATESQL03	varchar(max)	= ''
		, @JISAUPDATESQL04	varchar(max)	= ''

		, @JIJUMSELSQL01	varchar(max)	= ''
		, @JIJUMSELSQL02	varchar(max)	= ''
		, @JIJUMUPDATESQL01	varchar(max)	= ''
		, @JIJUMUPDATESQL02	varchar(max)	= ''
		, @JIJUMSELSQL03	varchar(max)	= ''
		, @JIJUMSELSQL04	varchar(max)	= ''
		, @JIJUMUPDATESQL03	varchar(max)	= ''
		, @JIJUMUPDATESQL04	varchar(max)	= ''

		, @TEAMSELSQL01		varchar(max)	= ''
		, @TEAMSELSQL02		varchar(max)	= ''
		, @TEAMUPDATESQL01	varchar(max)	= ''
		, @TEAMUPDATESQL02	varchar(max)	= ''
		, @TEAMSELSQL03		varchar(max)	= ''
		, @TEAMSELSQL04		varchar(max)	= ''
		, @TEAMUPDATESQL03	varchar(max)	= ''
		, @TEAMUPDATESQL04	varchar(max)	= ''

		, @보험사코드		varchar(10)		= ''
		, @보험사명			varchar(50)		= ''

	select @n조회시작회차	= case when @회차구분 in ('A', 'B', 'C', 'E') then '2'
	                               when @회차구분 = 'D' then '14'
								   when @회차구분 in ('F','H') then '3'
							  else '3' end
	select @n조회종료회차	= case when @회차구분 = 'A' then '6'
	                               when @회차구분 = 'B' then '13'
								   when @회차구분 = 'C' then '18'
								   when @회차구분 in ('D', 'E') then '25'
								   when @회차구분 = 'F' then '14'
								   when @회차구분 = 'H' then '26'
							  else '19' end

	select @n통산명			= convert(varchar(2), @n조회시작회차) + '~' + convert(varchar(2), @n조회종료회차) + '통산'
	select @n사원코드		= case when isnull(@사원코드, '') <> '' then '%' + @사원코드 + '%' else '%%' end


	create table #계약마스터_일자별유지내역(
		본부코드		varchar(10)
		, 지사코드		varchar(10)
		, 지점코드		varchar(10)
		, 팀코드		varchar(10)

		, 본부명		varchar(50)
		, 지사명		varchar(50)
		, 지점명		varchar(50)
		, 팀명			varchar(50)

		, 사원코드		varchar(10)

		, 보험사코드	varchar(10)
		, 보험사명		varchar(50)

		, 유지회차		varchar(10)
		, 성립월		varchar(6)
		, 성립료전체	numeric(18, 0)
		, 유지료전체	numeric(18, 0)

		, 순서3			numeric(18, 0)
		, 순서4			int
	)


	-- 계약 일자별 유지내역 기본 자료 집계(조직 및 사원을 시점별로)
	insert into #계약마스터_일자별유지내역(본부코드, 지사코드, 지점코드, 팀코드
				, 본부명, 지사명, 지점명, 팀명
				, 사원코드, 보험사코드, 보험사명
				, 유지회차, 성립월, 성립료전체, 유지료전체
				, 순서3, 순서4)
	select	b.본부 as 본부코드, b.지사 as 지사코드, b.지점 as 지점코드, b.팀 as 팀코드
			, b.단축본부명, b.지사명, b.지점명, b.팀명
			, a.사원코드, a.보험사코드, isnull(s1.NM_CODE, '') as 보험사명
			, a.유지회차
			, case when 당월연체구분 = 'A' -- A:당월, B:연체
			       then substring(convert(varchar, dateadd(MM, -(유지회차 - 1), convert(datetime, 기준년월 + '01')), 112), 1, 6)
              else substring(convert(varchar, dateadd(MM, -(유지회차), convert(datetime, 기준년월 + '01')), 112), 1, 6)
              end as 성립월
			, isnull(성립료전체, 0) as 성립료전체, isnull(유지료전체, 0) as 유지료전체
			, c.순서3, 10 as 순서4
	from	계약마스터_일자별유지내역 as a (nolock)
			inner join 사원마스터v as b (nolock) on a.사원코드 = b.사원코드
			inner join F_ORG_TopDown(@점포코드) as c on b.직상점포코드 = c.점포코드
			left outer join SY_HRCODE as s1
			on s1.CD_CODE = a.보험사코드
			and s1.CL_CODE = 'IS01'
	where	a.기준년월 = @기준년월
	and		a.사원코드 like @n사원코드
	--and		@기준년월 between left(b.시작년월, 6) and left(b.종료년월, 6)
	and		a.유지회차 between @n조회시작회차 and @n조회종료회차
	and		a.당월연체구분 = @당월연체구분
	and		a.보험료금액구분 = @보험료금액구분
	order by 순서3

	CREATE NONCLUSTERED INDEX BB_IDX on #계약마스터_일자별유지내역(본부코드, 지사코드, 지점코드, 팀코드, 사원코드, 보험사코드)


	-- 현재 사용되는 보험사코드 Cursor 생성
	declare 보험사코드 CURSOR FOR

		select CD_CODE as 보험사코드, NM_CODE as 보험사명
		from SY_HRCODE
		where CL_CODE = 'IS01'
		and CD_CODE not in ('*','CAR')
		and YN_USE = 'T' 

		union all

		select CD_CODE as 보험사코드, NM_CODE as 보험사명
		from SY_HRCODE
		where CL_CODE = 'IS01'
		and CD_CODE in ('ISR100', 'ISR200') 

	OPEN 보험사코드;

	FETCH 보험사코드 INTO @보험사코드, @보험사명

	-- Cursor로 집계된 보험사 만큼 Loop 하여 보험사별 집계용 쿼리를 변수에 할당
	while @@fetch_status <> -1
	begin
		-- 계약 일자별 유지내역 자료 집계용 Table 생성에 사용될 쿼리 문장
		select @SUBCREATESQL01 = @SUBCREATESQL01 + ', ' + @보험사명 + '_성립료전체	numeric(18, 0)	default 0'
		select @SUBCREATESQL01 = @SUBCREATESQL01 + ', ' + @보험사명 + '_유지료전체	numeric(18, 0)	default 0'
		select @SUBCREATESQL01 = @SUBCREATESQL01 + ', ' + @보험사명 + '_유지율		numeric(18, 4)	default 0.0'

		-- 계약 일자별 유지내역 자료 집계 Insert에 사용될 쿼리 문장
		select @SUBINSERTSQL01 = @SUBINSERTSQL01 + ', ' + @보험사명 + '_성립료전체, ' + @보험사명 + '_유지료전체'


		-- 계약 일자별 유지내역 자료 집계 Insert -> Select에 사용될 쿼리 문장
		if @보험사코드 in ('ISR100', 'ISR200') -- 생보전체, 손보전체
		begin
			select @SUBSELECTSQL03 = @SUBSELECTSQL03 + ', sum(case when left(보험사코드, 4) = ''' + left(@보험사코드, 4) + ''' then 성립료전체 else 0 end) as ' + @보험사명 + '_성립료전체'
			select @SUBSELECTSQL03 = @SUBSELECTSQL03 + ', sum(case when left(보험사코드, 4) = ''' + left(@보험사코드, 4) + ''' then 유지료전체 else 0 end) as ' + @보험사명 + '_유지료전체'
		end -- end of if @보험사코드 in ('ISR100', 'ISR200')
		else -- 생보 및 손보
		begin
			if left(@보험사코드, 4) = 'ISR1' -- 보험사가 생보인 경우
			begin
				select @SUBSELECTSQL01 = @SUBSELECTSQL01 + ', sum(case when 보험사코드 = ''' + @보험사코드 + ''' then 성립료전체 else 0 end) as ' + @보험사명 + '_성립료전체'
				select @SUBSELECTSQL01 = @SUBSELECTSQL01 + ', sum(case when 보험사코드 = ''' + @보험사코드 + ''' then 유지료전체 else 0 end) as ' + @보험사명 + '_유지료전체'
			end -- end of if left(@보험사코드, 4) = 'ISR1'
			else -- 보험사가 손보인 경우
			begin
				select @SUBSELECTSQL02 = @SUBSELECTSQL02 + ', sum(case when 보험사코드 = ''' + @보험사코드 + ''' then 성립료전체 else 0 end) as ' + @보험사명 + '_성립료전체'
				select @SUBSELECTSQL02 = @SUBSELECTSQL02 + ', sum(case when 보험사코드 = ''' + @보험사코드 + ''' then 유지료전체 else 0 end) as ' + @보험사명 + '_유지료전체'
			end -- end of else
		end -- end of else

		select @SUBUPDATESQL = @SUBUPDATESQL + ', ' + @보험사명 + '_유지율 = case when isnull(' + @보험사명 + '_유지료전체, 0) > isnull(' + @보험사명 + '_성립료전체, 0) then 100'
		select @SUBUPDATESQL = @SUBUPDATESQL + '                             else case when isnull(' + @보험사명 + '_성립료전체, 0) = 0 then 0'
		select @SUBUPDATESQL = @SUBUPDATESQL + '                                  else round(isnull(' + @보험사명 + '_유지료전체, 0) / isnull(' + @보험사명 + '_성립료전체, 0) * 100, 4) end'
		select @SUBUPDATESQL = @SUBUPDATESQL + '                             end '


		-- 회사계, 본부별, 지사별, 지점별, 팀별 집계 Select into 문장에 사용되어질 쿼리
		if @보험사코드 in ('ISR100', 'ISR200') -- 생보전체, 손보전체
		begin
			select @SUBSELSQL03 = @SUBSELSQL03 + ', convert(numeric(18, 0), isnull(sum(' + @보험사명 + '_성립료전체), 0)) as ' + @보험사명 + '_성립료전체'
			select @SUBSELSQL03 = @SUBSELSQL03 + ', convert(numeric(18, 0), isnull(sum(' + @보험사명 + '_유지료전체), 0)) as ' + @보험사명 + '_유지료전체'
			select @SUBSELSQL03 = @SUBSELSQL03 + ', convert(numeric(18, 4), (case when isnull(sum(' + @보험사명 + '_유지료전체), 0) > isnull(sum(' + @보험사명 + '_성립료전체), 0) then 100 '
			select @SUBSELSQL03 = @SUBSELSQL03 + '                           else case when isnull(sum(' + @보험사명 + '_성립료전체), 0) = 0 then 0 '
			select @SUBSELSQL03 = @SUBSELSQL03 + '                                else round(isnull(sum(' + @보험사명 + '_유지료전체), 0) / isnull(sum(' + @보험사명 + '_성립료전체), 0) * 100, 4) end '
			select @SUBSELSQL03 = @SUBSELSQL03 + '                           end)) as ' + @보험사명 + '_유지율'
		end -- end of if @보험사코드 in ('ISR100', 'ISR200')
		else -- 생보 및 손보
		begin
			if left(@보험사코드, 4) = 'ISR1' -- 보험사가 생보인 경우
			begin
				select @SUBSELSQL01 = @SUBSELSQL01 + ', convert(numeric(18, 0), isnull(sum(' + @보험사명 + '_성립료전체), 0)) as ' + @보험사명 + '_성립료전체'
				select @SUBSELSQL01 = @SUBSELSQL01 + ', convert(numeric(18, 0), isnull(sum(' + @보험사명 + '_유지료전체), 0)) as ' + @보험사명 + '_유지료전체'
				select @SUBSELSQL01 = @SUBSELSQL01 + ', convert(numeric(18, 4), (case when isnull(sum(' + @보험사명 + '_유지료전체), 0) > isnull(sum(' + @보험사명 + '_성립료전체), 0) then 100 '
				select @SUBSELSQL01 = @SUBSELSQL01 + '                           else case when isnull(sum(' + @보험사명 + '_성립료전체), 0) = 0 then 0 '
				select @SUBSELSQL01 = @SUBSELSQL01 + '                                else round(isnull(sum(' + @보험사명 + '_유지료전체), 0) / isnull(sum(' + @보험사명 + '_성립료전체), 0) * 100, 4) end '
				select @SUBSELSQL01 = @SUBSELSQL01 + '                           end)) as ' + @보험사명 + '_유지율'
			end -- end of if left(@보험사코드, 4) = 'ISR1'
			else -- 보험사가 손보인 경우
			begin
				select @SUBSELSQL02 = @SUBSELSQL02 + ', convert(numeric(18, 0), isnull(sum(' + @보험사명 + '_성립료전체), 0)) as ' + @보험사명 + '_성립료전체'
				select @SUBSELSQL02 = @SUBSELSQL02 + ', convert(numeric(18, 0), isnull(sum(' + @보험사명 + '_유지료전체), 0)) as ' + @보험사명 + '_유지료전체'
				select @SUBSELSQL02 = @SUBSELSQL02 + ', convert(numeric(18, 4), (case when isnull(sum(' + @보험사명 + '_유지료전체), 0) > isnull(sum(' + @보험사명 + '_성립료전체), 0) then 100 '
				select @SUBSELSQL02 = @SUBSELSQL02 + '                           else case when isnull(sum(' + @보험사명 + '_성립료전체), 0) = 0 then 0 '
				select @SUBSELSQL02 = @SUBSELSQL02 + '                                else round(isnull(sum(' + @보험사명 + '_유지료전체), 0) / isnull(sum(' + @보험사명 + '_성립료전체), 0) * 100, 4) end '
				select @SUBSELSQL02 = @SUBSELSQL02 + '                           end)) as ' + @보험사명 + '_유지율'
			end -- end of else
		end -- end of else

		FETCH 보험사코드 INTO @보험사코드, @보험사명
	end -- end of while @@fetch_status <> -1

	CLOSE 보험사코드;
	deallocate 보험사코드;


	-- 계약 일자별 유지내역 자료 집계용 Table 생성 쿼리 문장(Part 1)
	select @CREATESQL01 = @CREATESQL01 + 'create table #계약마스터_일자별유지내역_자료('
	select @CREATESQL01 = @CREATESQL01 + '	본부코드			varchar(10)'
	select @CREATESQL01 = @CREATESQL01 + '	, 지사코드			varchar(10)'
	select @CREATESQL01 = @CREATESQL01 + '	, 지점코드			varchar(10)'
	select @CREATESQL01 = @CREATESQL01 + '	, 팀코드			varchar(10)'
	select @CREATESQL01 = @CREATESQL01 + '	, 본부명			varchar(50)'
	select @CREATESQL01 = @CREATESQL01 + '	, 지사명			varchar(50)'
	select @CREATESQL01 = @CREATESQL01 + '	, 지점명			varchar(50)'
	select @CREATESQL01 = @CREATESQL01 + '	, 팀명				varchar(50)'

	select @CREATESQL01 = @CREATESQL01 + '	, 사원코드			varchar(10)'
	select @CREATESQL01 = @CREATESQL01 + '	, 사원명			varchar(50)'
	select @CREATESQL01 = @CREATESQL01 + '	, 유지회차			varchar(10)'
	select @CREATESQL01 = @CREATESQL01 + '	, 성립월			varchar(8)'

	-- 계약 일자별 유지내역 자료 집계용 Table 생성 쿼리 문장(Part 2)
	select @CREATESQL02 = @CREATESQL02 + '	, 전체_성립료전체	numeric(18, 0)'
	select @CREATESQL02 = @CREATESQL02 + '	, 전체_유지료전체	numeric(18, 0)'
	select @CREATESQL02 = @CREATESQL02 + '	, 전체_유지율		numeric(18, 4)'
	select @CREATESQL02 = @CREATESQL02 + '	, 순서3				numeric(18, 0)'
	select @CREATESQL02 = @CREATESQL02 + '	, 순서4				int'
	select @CREATESQL02 = @CREATESQL02 + ')'


	-- 계약 일자별 유지내역 자료 집계 Insert -> Select 쿼리 문장(Part 1)
	select @INSERTSQL01 = @INSERTSQL01 + 'insert into #계약마스터_일자별유지내역_자료(본부코드, 지사코드, 지점코드, 팀코드, 본부명, 지사명, 지점명, 팀명'
	select @INSERTSQL01 = @INSERTSQL01 + ', 사원코드, 유지회차, 성립월'

	-- 계약 일자별 유지내역 자료 집계 Insert -> Select 쿼리 문장(Part 2)
	select @INSERTSQL02 = @INSERTSQL02 + ', 전체_성립료전체, 전체_유지료전체, 전체_유지율'
	select @INSERTSQL02 = @INSERTSQL02 + ', 순서3, 순서4'
	select @INSERTSQL02 = @INSERTSQL02 + ')'

	-- 계약 일자별 유지내역 자료 집계 Insert -> Select 쿼리 문장(Part 3)
	select @SELECTSQL01 = @SELECTSQL01 + ' select	'''' as 본부코드, '''' as 지사코드, '''' as 지점코드, '''' as 팀코드 '
	select @SELECTSQL01 = @SELECTSQL01 + '			, '''' as 본부명, '''' as 지사명, '''' as 지점명, '''' as 팀명 '
	select @SELECTSQL01 = @SELECTSQL01 + '			, 사원코드, 유지회차, 성립월 '

	-- 계약 일자별 유지내역 자료 집계 Insert -> Select 쿼리 문장(Part 4)
	select @SELECTSQL02 = @SELECTSQL02 + '			, isnull(sum(성립료전체), 0) as 전체_성립료전체 '
	select @SELECTSQL02 = @SELECTSQL02 + '			, isnull(sum(유지료전체), 0) as 전체_유지료전체 '
	select @SELECTSQL02 = @SELECTSQL02 + '			, convert(numeric(18, 4), 0.0) as 전체_유지율 '
	select @SELECTSQL02 = @SELECTSQL02 + '			, 순서3, 순서4 '
	select @SELECTSQL02 = @SELECTSQL02 + ' from		#계약마스터_일자별유지내역 '
	select @SELECTSQL02 = @SELECTSQL02 + ' group by 사원코드, 유지회차, 성립월, 순서3, 순서4 '

	-- 계약 일자별 유지내역 자료에 조직코드 및 조직명, 전체_수금율 Update 쿼리 문장
	select @UPDATESQL_01 = @UPDATESQL_01 + ' update	a '
	select @UPDATESQL_01 = @UPDATESQL_01 + ' set	본부코드	= b.본부 '
	select @UPDATESQL_01 = @UPDATESQL_01 + '		, 지사코드	= b.지사 '
	select @UPDATESQL_01 = @UPDATESQL_01 + '		, 지점코드	= b.지점 '
	select @UPDATESQL_01 = @UPDATESQL_01 + '		, 팀코드	= b.팀 '
	select @UPDATESQL_01 = @UPDATESQL_01 + '		, 본부명	= b.단축본부명 '
	select @UPDATESQL_01 = @UPDATESQL_01 + '		, 지사명	= b.지사명 '
	select @UPDATESQL_01 = @UPDATESQL_01 + '		, 지점명	= b.지점명 '
	select @UPDATESQL_01 = @UPDATESQL_01 + '		, 팀명		= b.팀명 '
	select @UPDATESQL_01 = @UPDATESQL_01 + '		, 사원명	= b.사원명 '

	select @UPDATESQL_02 = @UPDATESQL_02 + '		, 전체_유지율 = case when isnull(전체_유지료전체, 0) > isnull(전체_성립료전체, 0) then 100 '
	select @UPDATESQL_02 = @UPDATESQL_02 + '                        else case when isnull(전체_성립료전체, 0) = 0 then 0 '
	select @UPDATESQL_02 = @UPDATESQL_02 + '                             else round(isnull(전체_유지료전체, 0) / isnull(전체_성립료전체, 0) * 100, 4) end '
	select @UPDATESQL_02 = @UPDATESQL_02 + '                        end '
	select @UPDATESQL_02 = @UPDATESQL_02 + ' from	#계약마스터_일자별유지내역_자료 as a '
	select @UPDATESQL_02 = @UPDATESQL_02 + '		inner join 사원마스터v as b '
	select @UPDATESQL_02 = @UPDATESQL_02 + '		on a.사원코드 = b.사원코드'


	-- 사원별 집계 Select into 쿼리 문장(Part 1)
	select @EMPSELSQL01 = @EMPSELSQL01 + ' select	본부코드, 지사코드, 지점코드, 팀코드 '
	select @EMPSELSQL01 = @EMPSELSQL01 + '			, 본부명, 지사명, 지점명, 팀명, 사원코드, 사원명 '
	select @EMPSELSQL01 = @EMPSELSQL01 + '			, ''' + @n통산명 + ''' as 유지회차, '''' as 성립월 '

	-- 사원별 집계 Select into 쿼리 문장(Part 2)
	select @EMPSELSQL02 = @EMPSELSQL02 + '			, convert(numeric(18, 0), isnull(sum(전체_성립료전체), 0)) as 전체_성립료전체 '
	select @EMPSELSQL02 = @EMPSELSQL02 + '			, convert(numeric(18, 0), isnull(sum(전체_유지료전체), 0)) as 전체_유지료전체 '
	select @EMPSELSQL02 = @EMPSELSQL02 + '			, convert(numeric(18, 4), 0.0) as 전체_유지율 '
	select @EMPSELSQL02 = @EMPSELSQL02 + '			, 순서3, 10 as 순서4 '
	select @EMPSELSQL02 = @EMPSELSQL02 + ' into		#사원 '
	select @EMPSELSQL02 = @EMPSELSQL02 + ' from		#계약마스터_일자별유지내역_자료 '
	select @EMPSELSQL02 = @EMPSELSQL02 + ' group by 본부코드, 지사코드, 지점코드, 팀코드, 본부명, 지사명, 지점명, 팀명, 사원코드, 사원명, 순서3 '

	-- 사원별 집계 Update 쿼리 문장
	select @EMPUPDATESQL01 = @EMPUPDATESQL01 + ' update	a '
	select @EMPUPDATESQL01 = @EMPUPDATESQL01 + ' set	전체_유지율 = case when isnull(전체_유지료전체, 0) > isnull(전체_성립료전체, 0) then 100 '
	select @EMPUPDATESQL01 = @EMPUPDATESQL01 + '                           else case when isnull(전체_성립료전체, 0) = 0 then 0 '
	select @EMPUPDATESQL01 = @EMPUPDATESQL01 + '                                else round(isnull(전체_유지료전체, 0) / isnull(전체_성립료전체, 0) * 100, 4) end '
	select @EMPUPDATESQL01 = @EMPUPDATESQL01 + '                           end '
	select @EMPUPDATESQL01 = @EMPUPDATESQL01 + ' from	#사원 a '


	-- 본부별 성립월별 집계 Select into 쿼리 문장(Part 1)
	select @BONBUSELSQL01 = @BONBUSELSQL01 + ' select	본부코드, '''' as 지사코드, '''' as 지점코드, '''' as 팀코드 '
	select @BONBUSELSQL01 = @BONBUSELSQL01 + '			, 본부명, '''' as 지사명, '''' as 지점명, '''' as 팀명, '''' as 사원코드, '''' as 사원명 '
	select @BONBUSELSQL01 = @BONBUSELSQL01 + '			, 유지회차, 성립월 '

	-- 본부별 성립월별 집계 Select into 쿼리 문장(Part 2)
	select @BONBUSELSQL02 = @BONBUSELSQL02 + '			, convert(numeric(18, 0), isnull(sum(전체_성립료전체), 0)) as 전체_성립료전체 '
	select @BONBUSELSQL02 = @BONBUSELSQL02 + '			, convert(numeric(18, 0), isnull(sum(전체_유지료전체), 0)) as 전체_유지료전체 '
	select @BONBUSELSQL02 = @BONBUSELSQL02 + '			, convert(numeric(18, 4), 0.0) as 전체_유지율 '
	select @BONBUSELSQL02 = @BONBUSELSQL02 + '			, convert(numeric(18, 0), 0) as 순서3, 1 as 순서4 '
	select @BONBUSELSQL02 = @BONBUSELSQL02 + ' into		#본부_성립월별 '
	select @BONBUSELSQL02 = @BONBUSELSQL02 + ' from		#계약마스터_일자별유지내역_자료 '
	select @BONBUSELSQL02 = @BONBUSELSQL02 + ' group by 본부코드, 본부명, 유지회차, 성립월 '

	-- 본부별 성립월별 집계 Update 쿼리 문장
	select @BONBUUPDATESQL01 = @BONBUUPDATESQL01 + ' update	a '
	select @BONBUUPDATESQL01 = @BONBUUPDATESQL01 + ' set	전체_유지율 = case when isnull(전체_유지료전체, 0) > isnull(전체_성립료전체, 0) then 100 '
	select @BONBUUPDATESQL01 = @BONBUUPDATESQL01 + '                      else case when isnull(전체_성립료전체, 0) = 0 then 0 '
	select @BONBUUPDATESQL01 = @BONBUUPDATESQL01 + '                           else round(isnull(전체_유지료전체, 0) / isnull(전체_성립료전체, 0) * 100, 4) end '
	select @BONBUUPDATESQL01 = @BONBUUPDATESQL01 + '                      end '
	select @BONBUUPDATESQL01 = @BONBUUPDATESQL01 + ' from	#본부_성립월별 a '

	select @BONBUUPDATESQL02 = @BONBUUPDATESQL02 + ' update	a '
	select @BONBUUPDATESQL02 = @BONBUUPDATESQL02 + ' set	순서3 = b.순서3 '
	select @BONBUUPDATESQL02 = @BONBUUPDATESQL02 + ' from	#본부_성립월별 a '
	select @BONBUUPDATESQL02 = @BONBUUPDATESQL02 + '		inner join 점포마스터 as b (nolock) '
	select @BONBUUPDATESQL02 = @BONBUUPDATESQL02 + '		on a.본부코드 = b.점포코드 '

	-- 본부별 집계 Select into 쿼리 문장(Part 1)
	select @BONBUSELSQL03 = @BONBUSELSQL03 + ' select	본부코드, '''' as 지사코드, '''' as 지점코드, '''' as 팀코드 '
	select @BONBUSELSQL03 = @BONBUSELSQL03 + '			, 본부명, '''' as 지사명, '''' as 지점명, '''' as 팀명, '''' as 사원코드, '''' as 사원명 '
	select @BONBUSELSQL03 = @BONBUSELSQL03 + '			, ''' + @n통산명 + ''' as 유지회차, '''' as 성립월 '

	-- 본부별 집계 Select into 쿼리 문장(Part 2)
	select @BONBUSELSQL04 = @BONBUSELSQL04 + '			, convert(numeric(18, 0), isnull(sum(전체_성립료전체), 0)) as 전체_성립료전체 '
	select @BONBUSELSQL04 = @BONBUSELSQL04 + '			, convert(numeric(18, 0), isnull(sum(전체_유지료전체), 0)) as 전체_유지료전체 '
	select @BONBUSELSQL04 = @BONBUSELSQL04 + '			, convert(numeric(18, 4), 0.0) as 전체_유지율 '
	select @BONBUSELSQL04 = @BONBUSELSQL04 + '			, convert(numeric(18, 0), 0) as 순서3, 2 as 순서4 '
	select @BONBUSELSQL04 = @BONBUSELSQL04 + ' into		#본부 '
	select @BONBUSELSQL04 = @BONBUSELSQL04 + ' from		#계약마스터_일자별유지내역_자료 '
	select @BONBUSELSQL04 = @BONBUSELSQL04 + ' group by 본부코드, 본부명 '

	-- 본부별 집계 Update 쿼리 문장
	select @BONBUUPDATESQL03 = @BONBUUPDATESQL03 + ' update	a '
	select @BONBUUPDATESQL03 = @BONBUUPDATESQL03 + ' set	전체_유지율 = case when isnull(전체_유지료전체, 0) > isnull(전체_성립료전체, 0) then 100 '
	select @BONBUUPDATESQL03 = @BONBUUPDATESQL03 + '                      else case when isnull(전체_성립료전체, 0) = 0 then 0 '
	select @BONBUUPDATESQL03 = @BONBUUPDATESQL03 + '                           else round(isnull(전체_유지료전체, 0) / isnull(전체_성립료전체, 0) * 100, 4) end '
	select @BONBUUPDATESQL03 = @BONBUUPDATESQL03 + '                      end '
	select @BONBUUPDATESQL03 = @BONBUUPDATESQL03 + ' from	#본부 a '

	select @BONBUUPDATESQL04 = @BONBUUPDATESQL04 + ' update	a '
	select @BONBUUPDATESQL04 = @BONBUUPDATESQL04 + ' set	순서3 = b.순서3 '
	select @BONBUUPDATESQL04 = @BONBUUPDATESQL04 + ' from	#본부 a '
	select @BONBUUPDATESQL04 = @BONBUUPDATESQL04 + '		inner join 점포마스터 as b (nolock) '
	select @BONBUUPDATESQL04 = @BONBUUPDATESQL04 + '		on a.본부코드 = b.점포코드 '


	-- 지사별 성립월별 집계 Select into 쿼리 문장(Part 1)
	select @JISASELSQL01 = @JISASELSQL01 + ' select		본부코드, 지사코드, '''' as 지점코드, '''' as 팀코드 '
	select @JISASELSQL01 = @JISASELSQL01 + '			, 본부명, 지사명, '''' as 지점명, '''' as 팀명, '''' as 사원코드, '''' as 사원명 '
	select @JISASELSQL01 = @JISASELSQL01 + '			, 유지회차, 성립월 '

	-- 지사별 성립월별 집계 Select into 쿼리 문장(Part 2)
	select @JISASELSQL02 = @JISASELSQL02 + '			, convert(numeric(18, 0), isnull(sum(전체_성립료전체), 0)) as 전체_성립료전체 '
	select @JISASELSQL02 = @JISASELSQL02 + '			, convert(numeric(18, 0), isnull(sum(전체_유지료전체), 0)) as 전체_유지료전체 '
	select @JISASELSQL02 = @JISASELSQL02 + '			, convert(numeric(18, 4), 0.0) as 전체_유지율 '
	select @JISASELSQL02 = @JISASELSQL02 + '			, convert(numeric(18, 0), 0) as 순서3, 3 as 순서4 '
	select @JISASELSQL02 = @JISASELSQL02 + ' into		#지사_성립월별 '
	select @JISASELSQL02 = @JISASELSQL02 + ' from		#계약마스터_일자별유지내역_자료 '
	select @JISASELSQL02 = @JISASELSQL02 + ' group by 본부코드, 본부명, 지사코드, 지사명, 유지회차, 성립월 '

	-- 지사별 성립월별 집계 Update 쿼리 문장
	select @JISAUPDATESQL01 = @JISAUPDATESQL01 + ' update	a '
	select @JISAUPDATESQL01 = @JISAUPDATESQL01 + ' set		전체_유지율 = case when isnull(전체_유지료전체, 0) > isnull(전체_성립료전체, 0) then 100 '
	select @JISAUPDATESQL01 = @JISAUPDATESQL01 + '                        else case when isnull(전체_성립료전체, 0) = 0 then 0 '
	select @JISAUPDATESQL01 = @JISAUPDATESQL01 + '                             else round(isnull(전체_유지료전체, 0) / isnull(전체_성립료전체, 0) * 100, 4) end '
	select @JISAUPDATESQL01 = @JISAUPDATESQL01 + '                        end '
	select @JISAUPDATESQL01 = @JISAUPDATESQL01 + ' from		#지사_성립월별 a '

	select @JISAUPDATESQL02 = @JISAUPDATESQL02 + ' update	a '
	select @JISAUPDATESQL02 = @JISAUPDATESQL02 + ' set		순서3 = b.순서3 '
	select @JISAUPDATESQL02 = @JISAUPDATESQL02 + ' from		#지사_성립월별 a '
	select @JISAUPDATESQL02 = @JISAUPDATESQL02 + '			inner join 점포마스터 as b (nolock) '
	select @JISAUPDATESQL02 = @JISAUPDATESQL02 + '			on a.지사코드 = b.점포코드 '

	-- 지사별 집계 Select into 쿼리 문장(Part 1)
	select @JISASELSQL03 = @JISASELSQL03 + ' select		본부코드, 지사코드, '''' as 지점코드, '''' as 팀코드 '
	select @JISASELSQL03 = @JISASELSQL03 + '			, 본부명, 지사명, '''' as 지점명, '''' as 팀명, '''' as 사원코드, '''' as 사원명 '
	select @JISASELSQL03 = @JISASELSQL03 + '			, ''' + @n통산명 + ''' as 유지회차, '''' as 성립월 '

	-- 지사별 집계 Select into 쿼리 문장(Part 2)
	select @JISASELSQL04 = @JISASELSQL04 + '			, convert(numeric(18, 0), isnull(sum(전체_성립료전체), 0)) as 전체_성립료전체 '
	select @JISASELSQL04 = @JISASELSQL04 + '			, convert(numeric(18, 0), isnull(sum(전체_유지료전체), 0)) as 전체_유지료전체 '
	select @JISASELSQL04 = @JISASELSQL04 + '			, convert(numeric(18, 4), 0.0) as 전체_유지율 '
	select @JISASELSQL04 = @JISASELSQL04 + '			, convert(numeric(18, 0), 0) as 순서3, 4 as 순서4 '
	select @JISASELSQL04 = @JISASELSQL04 + ' into		#지사 '
	select @JISASELSQL04 = @JISASELSQL04 + ' from		#계약마스터_일자별유지내역_자료 '
	select @JISASELSQL04 = @JISASELSQL04 + ' group by 본부코드, 본부명, 지사코드, 지사명 '

	-- 지사별 집계 Update 쿼리 문장
	select @JISAUPDATESQL03 = @JISAUPDATESQL03 + ' update	a '
	select @JISAUPDATESQL03 = @JISAUPDATESQL03 + ' set		전체_유지율 = case when isnull(전체_유지료전체, 0) > isnull(전체_성립료전체, 0) then 100 '
	select @JISAUPDATESQL03 = @JISAUPDATESQL03 + '                        else case when isnull(전체_성립료전체, 0) = 0 then 0 '
	select @JISAUPDATESQL03 = @JISAUPDATESQL03 + '                             else round(isnull(전체_유지료전체, 0) / isnull(전체_성립료전체, 0) * 100, 4) end '
	select @JISAUPDATESQL03 = @JISAUPDATESQL03 + '                        end '
	select @JISAUPDATESQL03 = @JISAUPDATESQL03 + ' from		#지사 a '

	select @JISAUPDATESQL04 = @JISAUPDATESQL04 + ' update	a '
	select @JISAUPDATESQL04 = @JISAUPDATESQL04 + ' set		순서3 = b.순서3 '
	select @JISAUPDATESQL04 = @JISAUPDATESQL04 + ' from		#지사 a '
	select @JISAUPDATESQL04 = @JISAUPDATESQL04 + '			inner join 점포마스터 as b (nolock) '
	select @JISAUPDATESQL04 = @JISAUPDATESQL04 + '			on a.지사코드 = b.점포코드 '


	-- 지점별 성립월별 집계 Select into 쿼리 문장(Part 1)
	select @JIJUMSELSQL01 = @JIJUMSELSQL01 + ' select	본부코드, 지사코드, 지점코드, '''' as 팀코드 '
	select @JIJUMSELSQL01 = @JIJUMSELSQL01 + '			, 본부명, 지사명, 지점명, '''' as 팀명, '''' as 사원코드, '''' as 사원명 '
	select @JIJUMSELSQL01 = @JIJUMSELSQL01 + '			, 유지회차, 성립월 '

	-- 지점별 성립월별 집계 Select into 쿼리 문장(Part 2)
	select @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			, convert(numeric(18, 0), isnull(sum(전체_성립료전체), 0)) as 전체_성립료전체 '
	select @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			, convert(numeric(18, 0), isnull(sum(전체_유지료전체), 0)) as 전체_유지료전체 '
	select @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			, convert(numeric(18, 4), 0.0) as 전체_유지율 '
	select @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			, convert(numeric(18, 0), 0) as 순서3, 5 as 순서4 '
	select @JIJUMSELSQL02 = @JIJUMSELSQL02 + ' into		#지점_성립월별 '
	select @JIJUMSELSQL02 = @JIJUMSELSQL02 + ' from		#계약마스터_일자별유지내역_자료 '
	select @JIJUMSELSQL02 = @JIJUMSELSQL02 + ' group by 본부코드, 본부명, 지사코드, 지사명, 지점코드, 지점명, 유지회차, 성립월 '

	-- 지점별 성립월별 집계 Update 쿼리 문장
	select @JIJUMUPDATESQL01 = @JIJUMUPDATESQL01 + ' update	a '
	select @JIJUMUPDATESQL01 = @JIJUMUPDATESQL01 + ' set	전체_유지율 = case when isnull(전체_유지료전체, 0) > isnull(전체_성립료전체, 0) then 100 '
	select @JIJUMUPDATESQL01 = @JIJUMUPDATESQL01 + '                      else case when isnull(전체_성립료전체, 0) = 0 then 0 '
	select @JIJUMUPDATESQL01 = @JIJUMUPDATESQL01 + '                           else round(isnull(전체_유지료전체, 0) / isnull(전체_성립료전체, 0) * 100, 4) end '
	select @JIJUMUPDATESQL01 = @JIJUMUPDATESQL01 + '                      end '
	select @JIJUMUPDATESQL01 = @JIJUMUPDATESQL01 + ' from	#지점_성립월별 a '

	select @JIJUMUPDATESQL02 = @JIJUMUPDATESQL02 + ' update	a '
	select @JIJUMUPDATESQL02 = @JIJUMUPDATESQL02 + ' set	순서3 = b.순서3 '
	select @JIJUMUPDATESQL02 = @JIJUMUPDATESQL02 + ' from	#지점_성립월별 a '
	select @JIJUMUPDATESQL02 = @JIJUMUPDATESQL02 + '		inner join 점포마스터 as b (nolock) '
	select @JIJUMUPDATESQL02 = @JIJUMUPDATESQL02 + '		on a.지점코드 = b.점포코드 '

	-- 지점별 집계 Select into 쿼리 문장(Part 1)
	select @JIJUMSELSQL03 = @JIJUMSELSQL03 + ' select	본부코드, 지사코드, 지점코드, '''' as 팀코드 '
	select @JIJUMSELSQL03 = @JIJUMSELSQL03 + '			, 본부명, 지사명, 지점명, '''' as 팀명, '''' as 사원코드, '''' as 사원명 '
	select @JIJUMSELSQL03 = @JIJUMSELSQL03 + '			, ''' + @n통산명 + ''' as 유지회차, '''' as 성립월 '

	-- 지점별 집계 Select into 쿼리 문장(Part 2)
	select @JIJUMSELSQL04 = @JIJUMSELSQL04 + '			, convert(numeric(18, 0), isnull(sum(전체_성립료전체), 0)) as 전체_성립료전체 '
	select @JIJUMSELSQL04 = @JIJUMSELSQL04 + '			, convert(numeric(18, 0), isnull(sum(전체_유지료전체), 0)) as 전체_유지료전체 '
	select @JIJUMSELSQL04 = @JIJUMSELSQL04 + '			, convert(numeric(18, 4), 0.0) as 전체_유지율 '
	select @JIJUMSELSQL04 = @JIJUMSELSQL04 + '			, convert(numeric(18, 0), 0) as 순서3, 6 as 순서4 '
	select @JIJUMSELSQL04 = @JIJUMSELSQL04 + ' into		#지점 '
	select @JIJUMSELSQL04 = @JIJUMSELSQL04 + ' from		#계약마스터_일자별유지내역_자료 '
	select @JIJUMSELSQL04 = @JIJUMSELSQL04 + ' group by 본부코드, 본부명, 지사코드, 지사명, 지점코드, 지점명 '

	-- 지점별 집계 Update 쿼리 문장
	select @JIJUMUPDATESQL03 = @JIJUMUPDATESQL03 + ' update	a '
	select @JIJUMUPDATESQL03 = @JIJUMUPDATESQL03 + ' set	전체_유지율 = case when isnull(전체_유지료전체, 0) > isnull(전체_성립료전체, 0) then 100 '
	select @JIJUMUPDATESQL03 = @JIJUMUPDATESQL03 + '                      else case when isnull(전체_성립료전체, 0) = 0 then 0 '
	select @JIJUMUPDATESQL03 = @JIJUMUPDATESQL03 + '                           else round(isnull(전체_유지료전체, 0) / isnull(전체_성립료전체, 0) * 100, 4) end '
	select @JIJUMUPDATESQL03 = @JIJUMUPDATESQL03 + '                      end '
	select @JIJUMUPDATESQL03 = @JIJUMUPDATESQL03 + ' from	#지점 a '

	select @JIJUMUPDATESQL04 = @JIJUMUPDATESQL04 + ' update	a '
	select @JIJUMUPDATESQL04 = @JIJUMUPDATESQL04 + ' set	순서3 = b.순서3 '
	select @JIJUMUPDATESQL04 = @JIJUMUPDATESQL04 + ' from	#지점 a '
	select @JIJUMUPDATESQL04 = @JIJUMUPDATESQL04 + '		inner join 점포마스터 as b (nolock) '
	select @JIJUMUPDATESQL04 = @JIJUMUPDATESQL04 + '		on a.지점코드 = b.점포코드 '


	-- 팀별 성립월별 집계 Select into 쿼리 문장(Part 1)
	select @TEAMSELSQL01 = @TEAMSELSQL01 + ' select		본부코드, 지사코드, 지점코드, 팀코드 '
	select @TEAMSELSQL01 = @TEAMSELSQL01 + '			, 본부명, 지사명, 지점명, 팀명, '''' as 사원코드, '''' as 사원명 '
	select @TEAMSELSQL01 = @TEAMSELSQL01 + '			, 유지회차, 성립월 '

	-- 팀별 성립월별 집계 Select into 쿼리 문장(Part 2)
	select @TEAMSELSQL02 = @TEAMSELSQL02 + '			, convert(numeric(18, 0), isnull(sum(전체_성립료전체), 0)) as 전체_성립료전체 '
	select @TEAMSELSQL02 = @TEAMSELSQL02 + '			, convert(numeric(18, 0), isnull(sum(전체_유지료전체), 0)) as 전체_유지료전체 '
	select @TEAMSELSQL02 = @TEAMSELSQL02 + '			, convert(numeric(18, 4), 0.0) as 전체_유지율 '
	select @TEAMSELSQL02 = @TEAMSELSQL02 + '			, convert(numeric(18, 0), 0) as 순서3, 7 as 순서4 '
	select @TEAMSELSQL02 = @TEAMSELSQL02 + ' into		#팀_성립월별 '
	select @TEAMSELSQL02 = @TEAMSELSQL02 + ' from		#계약마스터_일자별유지내역_자료 '
	select @TEAMSELSQL02 = @TEAMSELSQL02 + ' group by 본부코드, 본부명, 지사코드, 지사명, 지점코드, 지점명, 팀코드, 팀명, 유지회차, 성립월 '

	-- 팀별 성립월별 집계 Update 쿼리 문장
	select @TEAMUPDATESQL01 = @TEAMUPDATESQL01 + ' update	a '
	select @TEAMUPDATESQL01 = @TEAMUPDATESQL01 + ' set		전체_유지율 = case when isnull(전체_유지료전체, 0) > isnull(전체_성립료전체, 0) then 100 '
	select @TEAMUPDATESQL01 = @TEAMUPDATESQL01 + '                        else case when isnull(전체_성립료전체, 0) = 0 then 0 '
	select @TEAMUPDATESQL01 = @TEAMUPDATESQL01 + '                             else round(isnull(전체_유지료전체, 0) / isnull(전체_성립료전체, 0) * 100, 4) end '
	select @TEAMUPDATESQL01 = @TEAMUPDATESQL01 + '                        end '
	select @TEAMUPDATESQL01 = @TEAMUPDATESQL01 + ' from		#팀_성립월별 a '

	select @TEAMUPDATESQL02 = @TEAMUPDATESQL02 + ' update	a '
	select @TEAMUPDATESQL02 = @TEAMUPDATESQL02 + ' set		순서3 = b.순서3 '
	select @TEAMUPDATESQL02 = @TEAMUPDATESQL02 + ' from		#팀_성립월별 a '
	select @TEAMUPDATESQL02 = @TEAMUPDATESQL02 + '			inner join 점포마스터 as b (nolock) '
	select @TEAMUPDATESQL02 = @TEAMUPDATESQL02 + '			on a.팀코드 = b.점포코드 '

	-- 팀별 집계 Select into 쿼리 문장(Part 1)
	select @TEAMSELSQL03 = @TEAMSELSQL03 + ' select		본부코드, 지사코드, 지점코드, 팀코드 '
	select @TEAMSELSQL03 = @TEAMSELSQL03 + '			, 본부명, 지사명, 지점명, 팀명, '''' as 사원코드, '''' as 사원명 '
	select @TEAMSELSQL03 = @TEAMSELSQL03 + '			, ''' + @n통산명 + ''' as 유지회차, '''' as 성립월 '

	-- 팀별 집계 Select into 쿼리 문장(Part 2)
	select @TEAMSELSQL04 = @TEAMSELSQL04 + '			, convert(numeric(18, 0), isnull(sum(전체_성립료전체), 0)) as 전체_성립료전체 '
	select @TEAMSELSQL04 = @TEAMSELSQL04 + '			, convert(numeric(18, 0), isnull(sum(전체_유지료전체), 0)) as 전체_유지료전체 '
	select @TEAMSELSQL04 = @TEAMSELSQL04 + '			, convert(numeric(18, 4), 0.0) as 전체_유지율 '
	select @TEAMSELSQL04 = @TEAMSELSQL04 + '			, convert(numeric(18, 0), 0) as 순서3, 8 as 순서4 '
	select @TEAMSELSQL04 = @TEAMSELSQL04 + ' into		#팀 '
	select @TEAMSELSQL04 = @TEAMSELSQL04 + ' from		#계약마스터_일자별유지내역_자료 '
	select @TEAMSELSQL04 = @TEAMSELSQL04 + ' group by 본부코드, 본부명, 지사코드, 지사명, 지점코드, 지점명, 팀코드, 팀명 '

	-- 팀별 집계 Update 쿼리 문장
	select @TEAMUPDATESQL03 = @TEAMUPDATESQL03 + ' update	a '
	select @TEAMUPDATESQL03 = @TEAMUPDATESQL03 + ' set		전체_유지율 = case when isnull(전체_유지료전체, 0) > isnull(전체_성립료전체, 0) then 100 '
	select @TEAMUPDATESQL03 = @TEAMUPDATESQL03 + '                        else case when isnull(전체_성립료전체, 0) = 0 then 0 '
	select @TEAMUPDATESQL03 = @TEAMUPDATESQL03 + '                             else round(isnull(전체_유지료전체, 0) / isnull(전체_성립료전체, 0) * 100, 4) end '
	select @TEAMUPDATESQL03 = @TEAMUPDATESQL03 + '                        end '
	select @TEAMUPDATESQL03 = @TEAMUPDATESQL03 + ' from		#팀 a '

	select @TEAMUPDATESQL04 = @TEAMUPDATESQL04 + ' update	a '
	select @TEAMUPDATESQL04 = @TEAMUPDATESQL04 + ' set		순서3 = b.순서3 '
	select @TEAMUPDATESQL04 = @TEAMUPDATESQL04 + ' from		#팀 a '
	select @TEAMUPDATESQL04 = @TEAMUPDATESQL04 + '			inner join 점포마스터 as b (nolock) '
	select @TEAMUPDATESQL04 = @TEAMUPDATESQL04 + '			on a.팀코드 = b.점포코드 '


	-- 변수에 담은 전체 쿼리 한 번에 실행
	if @조회구분 = 'A' -- 본부별
	begin
		exec(
			@CREATESQL01 + @SUBCREATESQL01 + @CREATESQL02											-- 계약 일자별 유지내역 자료 집계용 Table 생성 쿼리 문장

			+ ' ' + @INSERTSQL01 + @SUBINSERTSQL01 + @INSERTSQL02
			+ @SELECTSQL01 + @SUBSELECTSQL01 + @SUBSELECTSQL02 + @SUBSELECTSQL03 + @SELECTSQL02		-- 계약 일자별 유지내역 자료 집계 Insert -> Select 쿼리 문장
			+ ' ' + @UPDATESQL_01 + @SUBUPDATESQL + @UPDATESQL_02									-- 계약 일자별 유지내역 자료에 조직코드 및 조직명 Update 쿼리 문장

			+ ' ' + @BONBUSELSQL01 + @SUBSELSQL01 + @SUBSELSQL02 + @SUBSELSQL03 + @BONBUSELSQL02	-- 본부별 성립월별 집계 Select into 쿼리 문장
			+ ' ' + @BONBUUPDATESQL01 + ' ' + @BONBUUPDATESQL02										-- 본부별 성립월별 집계 Update 쿼리 문장
			+ ' ' + @BONBUSELSQL03 + @SUBSELSQL01 + @SUBSELSQL02 + @SUBSELSQL03 + @BONBUSELSQL04	-- 본부별 집계 Select into 쿼리 문장
			+ ' ' + @BONBUUPDATESQL03 + ' ' + @BONBUUPDATESQL04										-- 본부별 집계 Update 쿼리 문장
		
			+ ' ' + 'select * from ('
			+ ' ' + '	select * from #본부 '
			+ ' ' + '	union '
			+ ' ' + '	select * from #본부_성립월별 '
			+ ' ' + ') AA '
			+ ' ' + ' where not (순서3 = 0 and 본부명 <> ''회사전체'')  '
			+ ' ' + 'order by 순서3, 순서4, 사원명, 성립월 desc '									-- 전체 결과 쿼리 문장
		)
	end

	if @조회구분 = 'B' -- 지사별
	begin
		exec(
			@CREATESQL01 + @SUBCREATESQL01 + @CREATESQL02											-- 계약 일자별 유지내역 자료 집계용 Table 생성 쿼리 문장

			+ ' ' + @INSERTSQL01 + @SUBINSERTSQL01 + @INSERTSQL02
			+ @SELECTSQL01 + @SUBSELECTSQL01 + @SUBSELECTSQL02 + @SUBSELECTSQL03 + @SELECTSQL02		-- 계약 일자별 유지내역 자료 집계 Insert -> Select 쿼리 문장
			+ ' ' + @UPDATESQL_01 + @SUBUPDATESQL + @UPDATESQL_02									-- 계약 일자별 유지내역 자료에 조직코드 및 조직명 Update 쿼리 문장

			+ ' ' + @JISASELSQL01 + @SUBSELSQL01 + @SUBSELSQL02 + @SUBSELSQL03 + @JISASELSQL02		-- 지사별 성립월별 집계 Select into 쿼리 문장
			+ ' ' + @JISAUPDATESQL01 + ' ' + @JISAUPDATESQL02										-- 지사별 성립월별 집계 Update 쿼리 문장
			+ ' ' + @JISASELSQL03 + @SUBSELSQL01 + @SUBSELSQL02 + @SUBSELSQL03 + @JISASELSQL04		-- 지사별 집계 Select into 쿼리 문장
			+ ' ' + @JISAUPDATESQL03 + ' ' + @JISAUPDATESQL04										-- 지사별 집계 Update 쿼리 문장
		
			+ ' ' + 'select * from ('
			+ ' ' + '	select * from #지사 '
			+ ' ' + '	union '
			+ ' ' + '	select * from #지사_성립월별 '
			+ ' ' + ') AA '
			+ ' ' + ' where not (순서3 = 0 and 본부명 <> ''회사전체'')  '
			+ ' ' + 'order by 순서3, 순서4, 사원명, 성립월 desc '									-- 전체 결과 쿼리 문장
		)
	end

	if @조회구분 = 'C' -- 지점별
	begin
		exec(
			@CREATESQL01 + @SUBCREATESQL01 + @CREATESQL02											-- 계약 일자별 유지내역 자료 집계용 Table 생성 쿼리 문장

			+ ' ' + @INSERTSQL01 + @SUBINSERTSQL01 + @INSERTSQL02
			+ @SELECTSQL01 + @SUBSELECTSQL01 + @SUBSELECTSQL02 + @SUBSELECTSQL03 + @SELECTSQL02		-- 계약 일자별 유지내역 자료 집계 Insert -> Select 쿼리 문장
			+ ' ' + @UPDATESQL_01 + @SUBUPDATESQL + @UPDATESQL_02									-- 계약 일자별 유지내역 자료에 조직코드 및 조직명 Update 쿼리 문장

			+ ' ' + @JIJUMSELSQL01 + @SUBSELSQL01 + @SUBSELSQL02 + @SUBSELSQL03 + @JIJUMSELSQL02	-- 지점별 성립월별 집계 Select into 쿼리 문장
			+ ' ' + @JIJUMUPDATESQL01 + ' ' + @JIJUMUPDATESQL02										-- 지점별 성립월별 집계 Update 쿼리 문장
			+ ' ' + @JIJUMSELSQL03 + @SUBSELSQL01 + @SUBSELSQL02 + @SUBSELSQL03 + @JIJUMSELSQL04	-- 지점별 집계 Select into 쿼리 문장
			+ ' ' + @JIJUMUPDATESQL03 + ' ' + @JIJUMUPDATESQL04										-- 지점별 집계 Update 쿼리 문장
		
			+ ' ' + 'select * from ('
			+ ' ' + '	select * from #지점 '
			+ ' ' + '	union '
			+ ' ' + '	select * from #지점_성립월별 '
			+ ' ' + ') AA '
			+ ' ' + ' where not (순서3 = 0 and 본부명 <> ''회사전체'')  '
			+ ' ' + 'order by 순서3, 순서4, 사원명, 성립월 desc '									-- 전체 결과 쿼리 문장
		)
	end

	if @조회구분 = 'D' -- 사원별
	begin
		exec(
			@CREATESQL01 + @SUBCREATESQL01 + @CREATESQL02											-- 계약 일자별 유지내역 자료 집계용 Table 생성 쿼리 문장

			+ ' ' + @INSERTSQL01 + @SUBINSERTSQL01 + @INSERTSQL02
			+ @SELECTSQL01 + @SUBSELECTSQL01 + @SUBSELECTSQL02 + @SUBSELECTSQL03 + @SELECTSQL02		-- 계약 일자별 유지내역 자료 집계 Insert -> Select 쿼리 문장
			+ ' ' + @UPDATESQL_01 + @SUBUPDATESQL + @UPDATESQL_02									-- 계약 일자별 유지내역 자료에 조직코드 및 조직명 Update 쿼리 문장

			+ ' ' + @EMPSELSQL01 + @SUBSELSQL01 + @SUBSELSQL02 + @SUBSELSQL03 + @EMPSELSQL02		-- 사원별 집계 Select into 쿼리 문장
			+ ' ' + @EMPUPDATESQL01																	-- 사원별 집계 Update 쿼리 문장
		
			+ ' ' + 'select * from ('
			+ ' ' + '	select * from #계약마스터_일자별유지내역_자료 '
			+ ' ' + '	union '
			+ ' ' + '	select * from #사원 '
			+ ' ' + ') AA '
			+ ' ' + ' where not (순서3 = 0 and 본부명 <> ''회사전체'')  '
			+ ' ' + 'order by 순서3, 순서4, 사원명, 성립월 desc '									-- 전체 결과 쿼리 문장
		)
	end
END

