-- =============================================
-- Author:		오종민
-- Create date: 2016.07.12
-- Description:	수금율 사원별 조회

-- exec P_CollectRate_수금율사원별_조회 '201807', '0000000212', ''
-- =============================================
CREATE PROCEDURE [dbo].[P_CollectRate_수금율사원별_조회](
	@업적년월		varchar(6)	= ''
	, @점포코드		varchar(10)	= ''
	, @사원코드		varchar(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n사원코드			varchar(20)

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

		, @UPDATESQL01		varchar(max)	= ''
		, @UPDATESQL02		varchar(max)	= ''
		, @UPDATESQL02_1	varchar(max)	= ''
		, @UPDATESQL03		varchar(max)	= ''
		, @UPDATESQL03_1	varchar(max)	= ''
		, @UPDATESQL04		varchar(max)	= ''
		, @UPDATESQL04_1	varchar(max)	= ''
		, @UPDATESQL05		varchar(max)	= ''
		, @UPDATESQL05_1	varchar(max)	= ''

		, @ALLSELSQL01		varchar(max)	= ''
		, @ALLSELSQL02		varchar(max)	= ''
		, @SUBSELSQL01		varchar(max)	= ''
		, @SUBSELSQL02		varchar(max)	= ''
		, @SUBSELSQL03		varchar(max)	= ''
		, @BONBUSELSQL01	varchar(max)	= ''
		, @BONBUSELSQL02	varchar(max)	= ''
		, @JISASELSQL01		varchar(max)	= ''
		, @JISASELSQL02		varchar(max)	= ''
		, @JIJUMSELSQL01	varchar(max)	= ''
		, @JIJUMSELSQL02	varchar(max)	= ''
		, @TEAMSELSQL01		varchar(max)	= ''
		, @TEAMSELSQL02		varchar(max)	= ''

		, @보험사코드		varchar(10)		= ''
		, @보험사명			varchar(50)		= ''

	select @n사원코드 = case when isnull(@사원코드, '') <> '' then '%' + @사원코드 + '%' else '%%' end


	create table #계약_수금마스터_일자별내역(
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

		, 책임보험료	numeric(26, 0)
		, 입금보험료	numeric(26, 0)

		, 순서3			numeric(26, 0)
		, 순서4			int
	)


	-- 점포 부분 집계
	select	점포코드, 점포영업유무, 순서3
	into	#점포
	from	F_ORG_TopDown_과거시점조직연동(@점포코드, @업적년월)

	-- 사원마스터v 집계
/*	select	a.본부, a.지사, a.지점, a.팀, a.단축본부명 as 본부명, a.지사명, a.지점명, a.팀명, a.사원코드, a.사원명, a.퇴직여부, b.순서3
	into	#사원마스터
	from	사원마스터_시점별v as a (nolock)
			inner join #점포 as b
			on a.팀 = b.점포코드
	where	@업적년월 between left(a.시작년월, 6) and left(a.종료년월, 6)
*/
	-- 사원마스터v 집계
	select	a.본부, a.지사, a.지점, a.팀, a.단축본부명 as 본부명, a.지사명, a.지점명, a.팀명, a.사원코드, a.사원명, a.직책, a.퇴직여부 , b.순서3, b.직상점포코드
	into	#사원마스터 -- drop table #사원마스터
	from	사원마스터V as a (nolock)
			inner join F_ORG_TopDown(@점포코드) as b
			on a.직상점포코드 = b.점포코드

	CREATE NONCLUSTERED INDEX idx_#사원마스터 on #사원마스터(사원코드);


	-- 수금마스터이력 기본 자료 집계(조직 및 사원을 시점별로)
	insert into #계약_수금마스터_일자별내역(본부코드, 지사코드, 지점코드, 팀코드
				, 본부명, 지사명, 지점명, 팀명
				, 사원코드, 보험사코드, 보험사명, 책임보험료, 입금보험료
				, 순서3, 순서4)
	select	b.본부 as 본부코드, b.지사 as 지사코드, b.지점 as 지점코드, b.팀 as 팀코드
			, b.본부명, b.지사명, b.지점명, b.팀명
			, a.사원코드, a.보험사코드, isnull(s1.NM_CODE, '') as 보험사명, isnull(책임보험료, 0) as 책임보험료, isnull(당월입금보험료, 0) as 입금보험료
			, 순서3 --case when b.본부 = '0000000010' then 순서3 * 99999999 else 순서3 end as 순서3
			, 10 as 순서4
	from	계약_수금마스터_일자별내역 as a (nolock)
			inner join #사원마스터 as b
			on a.사원코드 = b.사원코드

			left outer join SY_HRCODE as s1 (nolock)
			on s1.CD_CODE = a.보험사코드
			and s1.CL_CODE = 'IS01'
	where	a.업적년월 = @업적년월
	and		a.사원코드 like @n사원코드
	--AND     b.본부 NOT IN ('0000000010')
	-- order by 순서3

	CREATE NONCLUSTERED INDEX BB_IDX on #계약_수금마스터_일자별내역(본부코드, 지사코드, 지점코드, 팀코드, 사원코드, 보험사코드)
	 
   select	a.본부, a.지사, a.지점, a.팀, a.단축본부명 as 본부명, a.지사명, a.지점명, a.팀명, a.사원코드, a.사원명, a.직책, a.퇴직여부 , b.순서3
	into	#사원마스터_점포 -- drop table #사원마스터
	from	사원마스터V as a (nolock)
			inner join #점포 as b
			on a.직상점포코드 = b.점포코드

	CREATE NONCLUSTERED INDEX idx_#사원마스터_점포 on #사원마스터_점포(사원코드);

	-- 조직별 재적 집계
	--select	본부, 지사, 지점, 팀, 본부명, 지사명, 지점명, 팀명, count(사원코드) as 재적수
	--into	#조직별재적
	--from	#사원마스터
	--where	퇴직여부 <> 'T'
	--group by 본부, 지사, 지점, 팀, 본부명, 지사명, 지점명, 팀명


	-- 현재 사용되는 보험사코드 Cursor 생성
	declare 보험사코드 CURSOR FOR

		select CD_CODE as 보험사코드, NM_CODE as 보험사명
		from SY_HRCODE (nolock)
		where CL_CODE = 'IS01'
		and CD_CODE NOT IN ( '*','CAR')
		and YN_USE = 'T'

		union all

		select CD_CODE as 보험사코드, NM_CODE as 보험사명
		from SY_HRCODE (nolock)
		where CL_CODE = 'IS01'
		and CD_CODE in ('ISR100', 'ISR200') 

	OPEN 보험사코드;

	FETCH 보험사코드 INTO @보험사코드, @보험사명

	-- Cursor로 집계된 보험사 만큼 Loop 하여 보험사별 집계용 쿼리를 변수에 할당
	while @@fetch_status <> -1
	begin
		-- 수금마스터이력 자료 집계용 Table 생성에 사용될 쿼리 문장
		select @SUBCREATESQL01 = @SUBCREATESQL01 + ', ' + @보험사명 + '_책임보험료	numeric(26, 0)	default 0'
		select @SUBCREATESQL01 = @SUBCREATESQL01 + ', ' + @보험사명 + '_입금보험료	numeric(26, 0)	default 0'
		select @SUBCREATESQL01 = @SUBCREATESQL01 + ', ' + @보험사명 + '_수금율		numeric(26, 1)	default 0.0'

		-- 수금마스터이력 자료 집계 Insert에 사용될 쿼리 문장
		select @SUBINSERTSQL01 = @SUBINSERTSQL01 + ', ' + @보험사명 + '_책임보험료, ' + @보험사명 + '_입금보험료'

		-- 수금마스터 이력 자료 집계 Insert -> Select에 사용될 쿼리 문장
		if @보험사코드 in ('ISR100', 'ISR200') -- 생보전체, 손보전체
		begin
			select @SUBSELECTSQL03 = @SUBSELECTSQL03 + ', sum(case when left(보험사코드, 4) = ''' + left(@보험사코드, 4) + ''' then 책임보험료 else 0 end) as ' + @보험사명 + '_책임보험료'
			select @SUBSELECTSQL03 = @SUBSELECTSQL03 + ', sum(case when left(보험사코드, 4) = ''' + left(@보험사코드, 4) + ''' then 입금보험료 else 0 end) as ' + @보험사명 + '_입금보험료'
		end -- end of if @보험사코드 in ('ISR100', 'ISR200')
		else -- 생보 및 손보
		begin
			if left(@보험사코드, 4) = 'ISR1' -- 보험사가 생보인 경우
			begin
				select @SUBSELECTSQL01 = @SUBSELECTSQL01 + ', sum(case when 보험사코드 = ''' + @보험사코드 + ''' then 책임보험료 else 0 end) as ' + @보험사명 + '_책임보험료'
				select @SUBSELECTSQL01 = @SUBSELECTSQL01 + ', sum(case when 보험사코드 = ''' + @보험사코드 + ''' then 입금보험료 else 0 end) as ' + @보험사명 + '_입금보험료'
			end -- end of if left(@보험사코드, 4) = 'ISR1'
			else -- 보험사가 손보인 경우
			begin
				select @SUBSELECTSQL02 = @SUBSELECTSQL02 + ', sum(case when 보험사코드 = ''' + @보험사코드 + ''' then 책임보험료 else 0 end) as ' + @보험사명 + '_책임보험료'
				select @SUBSELECTSQL02 = @SUBSELECTSQL02 + ', sum(case when 보험사코드 = ''' + @보험사코드 + ''' then 입금보험료 else 0 end) as ' + @보험사명 + '_입금보험료'
			end -- end of else
		end -- end of else

		select @SUBUPDATESQL = @SUBUPDATESQL + ', ' + @보험사명 + '_수금율 = case when isnull(' + @보험사명 + '_책임보험료, 0) = 0 then 0 else isnull(' + @보험사명 + '_입금보험료, 0) / isnull(' + @보험사명 + '_책임보험료, 0) * 100 end '


		-- 회사계, 본부별, 지사별, 지점별, 팀별 집계 Select into 문장에 사용되어질 쿼리
		if @보험사코드 in ('ISR100', 'ISR200') -- 생보전체, 손보전체
		begin
			select @SUBSELSQL03 = @SUBSELSQL03 + ', convert(numeric(26, 0), isnull(sum(' + @보험사명 + '_책임보험료), 0)) as ' + @보험사명 + '_책임보험료'
			select @SUBSELSQL03 = @SUBSELSQL03 + ', convert(numeric(26, 0), isnull(sum(' + @보험사명 + '_입금보험료), 0)) as ' + @보험사명 + '_입금보험료'
			select @SUBSELSQL03 = @SUBSELSQL03 + ', convert(numeric(26, 1), case when isnull(sum(' + @보험사명 + '_책임보험료), 0) = 0 then 0 else isnull(sum(' + @보험사명 + '_입금보험료), 0) / isnull(sum(' + @보험사명 + '_책임보험료), 0) * 100 end) as ' + @보험사명 + '_수금율'
		end -- end of if @보험사코드 in ('ISR100', 'ISR200')
		else -- 생보 및 손보
		begin
			if left(@보험사코드, 4) = 'ISR1' -- 보험사가 생보인 경우
			begin
				select @SUBSELSQL01 = @SUBSELSQL01 + ', convert(numeric(26, 0), isnull(sum(' + @보험사명 + '_책임보험료), 0)) as ' + @보험사명 + '_책임보험료'
				select @SUBSELSQL01 = @SUBSELSQL01 + ', convert(numeric(26, 0), isnull(sum(' + @보험사명 + '_입금보험료), 0)) as ' + @보험사명 + '_입금보험료'
				select @SUBSELSQL01 = @SUBSELSQL01 + ', convert(numeric(26, 1), case when isnull(sum(' + @보험사명 + '_책임보험료), 0) = 0 then 0 else isnull(sum(' + @보험사명 + '_입금보험료), 0) / isnull(sum(' + @보험사명 + '_책임보험료), 0) * 100 end) as ' + @보험사명 + '_수금율'
			end -- end of if left(@보험사코드, 4) = 'ISR1'
			else -- 보험사가 손보인 경우
			begin
				select @SUBSELSQL02 = @SUBSELSQL02 + ', convert(numeric(26, 0), isnull(sum(' + @보험사명 + '_책임보험료), 0)) as ' + @보험사명 + '_책임보험료'
				select @SUBSELSQL02 = @SUBSELSQL02 + ', convert(numeric(26, 0), isnull(sum(' + @보험사명 + '_입금보험료), 0)) as ' + @보험사명 + '_입금보험료'
				select @SUBSELSQL02 = @SUBSELSQL02 + ', convert(numeric(26, 1), case when isnull(sum(' + @보험사명 + '_책임보험료), 0) = 0 then 0 else isnull(sum(' + @보험사명 + '_입금보험료), 0) / isnull(sum(' + @보험사명 + '_책임보험료), 0) * 100 end) as ' + @보험사명 + '_수금율'
			end -- end of else
		end -- end of else

		FETCH 보험사코드 INTO @보험사코드, @보험사명
	end -- end of while @@fetch_status <> -1

	CLOSE 보험사코드;
	deallocate 보험사코드;


	-- 수금마스터이력 자료 집계용 Table 생성 쿼리 문장(Part 1)
	select @CREATESQL01 = @CREATESQL01 + 'create table #계약_수금마스터_일자별내역_자료('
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

	-- 수금마스터이력 자료 집계용 Table 생성 쿼리 문장(Part 2)
	select @CREATESQL02 = @CREATESQL02 + '	, 전체_책임보험료	numeric(26, 0)'
	select @CREATESQL02 = @CREATESQL02 + '	, 전체_입금보험료	numeric(26, 0)'
	select @CREATESQL02 = @CREATESQL02 + '	, 전체_수금율		numeric(26, 1)'
	select @CREATESQL02 = @CREATESQL02 + '	, 순서3				numeric(26, 0)'
	select @CREATESQL02 = @CREATESQL02 + '	, 순서4				int'
	select @CREATESQL02 = @CREATESQL02 + ')'


	-- 수금마스터이력 자료 집계 Insert -> Select 쿼리 문장(Part 1)
	select @INSERTSQL01 = @INSERTSQL01 + 'insert into #계약_수금마스터_일자별내역_자료(본부코드, 지사코드, 지점코드, 팀코드, 본부명, 지사명, 지점명, 팀명, 사원코드'
	select @INSERTSQL02 = @INSERTSQL02 + ', 전체_책임보험료, 전체_입금보험료, 전체_수금율'

	-- 수금마스터이력 자료 집계 Insert -> Select 쿼리 문장(Part 2)
	select @INSERTSQL02 = @INSERTSQL02 + ', 순서3, 순서4'
	select @INSERTSQL02 = @INSERTSQL02 + ')'

	-- 수금마스터이력 자료 집계 Insert -> Select 쿼리 문장(Part 3)
	select @SELECTSQL01 = @SELECTSQL01 + ' select	'''' as 본부코드, '''' as 지사코드, '''' as 지점코드, '''' as 팀코드 '
	select @SELECTSQL01 = @SELECTSQL01 + '			, '''' as 본부명, '''' as 지사명, '''' as 지점명, '''' as 팀명, 사원코드 '

	-- 수금마스터이력 자료 집계 Insert -> Select 쿼리 문장(Part 4)
	select @SELECTSQL02 = @SELECTSQL02 + '			, isnull(sum(책임보험료), 0) as 전체_책임보험료 '
	select @SELECTSQL02 = @SELECTSQL02 + '			, isnull(sum(입금보험료), 0) as 전체_입금보험료 '
	select @SELECTSQL02 = @SELECTSQL02 + '			, convert(numeric(26, 1), 0.0) as 전체_수금율 '
	select @SELECTSQL02 = @SELECTSQL02 + '			, 순서3, 순서4 '
	select @SELECTSQL02 = @SELECTSQL02 + ' from		#계약_수금마스터_일자별내역 '
	select @SELECTSQL02 = @SELECTSQL02 + ' group by 사원코드, 순서3, 순서4 '

	-- 수금마스터이력 자료에 조직코드 및 조직명, 전체_수금율 Update 쿼리 문장
	select @UPDATESQL_01 = @UPDATESQL_01 + ' update		a '
	select @UPDATESQL_01 = @UPDATESQL_01 + ' set		본부코드	= b.본부 '
	select @UPDATESQL_01 = @UPDATESQL_01 + '			, 지사코드	= b.지사 '
	select @UPDATESQL_01 = @UPDATESQL_01 + '			, 지점코드	= b.지점 '
	select @UPDATESQL_01 = @UPDATESQL_01 + '			, 팀코드	= b.팀 '
	select @UPDATESQL_01 = @UPDATESQL_01 + '			, 본부명	= b.본부명 '
	select @UPDATESQL_01 = @UPDATESQL_01 + '			, 지사명	= b.지사명 '
	select @UPDATESQL_01 = @UPDATESQL_01 + '			, 지점명	= b.지점명 '
	select @UPDATESQL_01 = @UPDATESQL_01 + '			, 팀명		= b.팀명 '
	select @UPDATESQL_01 = @UPDATESQL_01 + '			, 사원명	= b.사원명 '

	select @UPDATESQL_02 = @UPDATESQL_02 + '			, 전체_수금율 = case when isnull(전체_책임보험료, 0) = 0 then 0 else convert(numeric(26, 1), round((전체_입금보험료 / 전체_책임보험료) * 100, 1)) end '
	select @UPDATESQL_02 = @UPDATESQL_02 + ' from		#계약_수금마스터_일자별내역_자료 as a '
	select @UPDATESQL_02 = @UPDATESQL_02 + '			inner join #사원마스터 as b '
	select @UPDATESQL_02 = @UPDATESQL_02 + '			on a.사원코드 = b.사원코드'


	-- 회사계 집계 Select into 쿼리 문장(Part 1)
	select @ALLSELSQL01 = @ALLSELSQL01 + ' select	'''' as 본부코드, '''' as 지사코드, '''' as 지점코드, '''' as 팀코드 '
	select @ALLSELSQL01 = @ALLSELSQL01 + '			, ''회사계'' as 본부명, '''' as 지사명, '''' as 지점명, '''' as 팀명, '''' as 사원코드, '''' as 사원명 '
	
	-- 회사계 집계 Select into 쿼리 문장(Part 2)
	select @ALLSELSQL02 = @ALLSELSQL02 + '			, convert(numeric(26, 0), isnull(sum(전체_책임보험료), 0)) as 전체_책임보험료 '
	select @ALLSELSQL02 = @ALLSELSQL02 + '			, convert(numeric(26, 0), isnull(sum(전체_입금보험료), 0)) as 전체_입금보험료 '
	select @ALLSELSQL02 = @ALLSELSQL02 + '			, convert(numeric(26, 1), 0.0) as 전체_수금율 '
	select @ALLSELSQL02 = @ALLSELSQL02 + '			, convert(numeric(26, 0), 0) as 순서3, 0 as 순서4 '
	select @ALLSELSQL02 = @ALLSELSQL02 + ' into		#회사 '
	select @ALLSELSQL02 = @ALLSELSQL02 + ' from		#계약_수금마스터_일자별내역_자료 '

	-- 회사계 집계 Update 쿼리 문장
	select @UPDATESQL01 = @UPDATESQL01 + ' update	a '
	select @UPDATESQL01 = @UPDATESQL01 + ' set		전체_수금율 = case when isnull(전체_책임보험료, 0) = 0 then 0 else convert(numeric(26, 1), round((전체_입금보험료 / 전체_책임보험료) * 100, 1)) end '
	select @UPDATESQL01 = @UPDATESQL01 + ' from		#회사 a '


	-- 본부별 집계 Select into 쿼리 문장(Part 1)
	select @BONBUSELSQL01 = @BONBUSELSQL01 + ' select	a.본부코드, '''' as 지사코드, '''' as 지점코드, '''' as 팀코드 '
	select @BONBUSELSQL01 = @BONBUSELSQL01 + '			, a.본부명, '''' as 지사명, '''' as 지점명, '''' as 팀명, '''' as 사원코드, '''' as 사원명 '

	-- 본부별 집계 Select into 쿼리 문장(Part 2)
	select @BONBUSELSQL02 = @BONBUSELSQL02 + '			, convert(numeric(26, 0), isnull(sum(전체_책임보험료), 0)) as 전체_책임보험료 '
	select @BONBUSELSQL02 = @BONBUSELSQL02 + '			, convert(numeric(26, 0), isnull(sum(전체_입금보험료), 0)) as 전체_입금보험료 '
	select @BONBUSELSQL02 = @BONBUSELSQL02 + '			, convert(numeric(26, 1), 0.0) as 전체_수금율 '
	select @BONBUSELSQL02 = @BONBUSELSQL02 + '			, convert(numeric(26, 0), 0) as 순서3, 1 as 순서4 '
	select @BONBUSELSQL02 = @BONBUSELSQL02 + ' into		#본부 '
	select @BONBUSELSQL02 = @BONBUSELSQL02 + ' from		(select	본부, 본부명 from #사원마스터_점포 group by 본부, 본부명) as b '
	select @BONBUSELSQL02 = @BONBUSELSQL02 + '			inner join #계약_수금마스터_일자별내역_자료 as a '
	select @BONBUSELSQL02 = @BONBUSELSQL02 + '			on b.본부 = a.본부코드 '
	select @BONBUSELSQL02 = @BONBUSELSQL02 + ' group by a.본부코드, a.본부명 '

	-- 본부별 집계 Update 쿼리 문장
	select @UPDATESQL02 = @UPDATESQL02 + ' update	a '
	select @UPDATESQL02 = @UPDATESQL02 + ' set		전체_수금율 = case when isnull(전체_책임보험료, 0) = 0 then 0 else convert(numeric(26, 1), round((전체_입금보험료 / 전체_책임보험료) * 100, 1)) end '
	select @UPDATESQL02 = @UPDATESQL02 + ' from		#본부 a '

	select @UPDATESQL02_1 = @UPDATESQL02_1 + ' update	a '
	select @UPDATESQL02_1 = @UPDATESQL02_1 + ' set		순서3 = b.순서3 '
	select @UPDATESQL02_1 = @UPDATESQL02_1 + ' from		#본부 a '
	select @UPDATESQL02_1 = @UPDATESQL02_1 + '			inner join #점포 as b '
	select @UPDATESQL02_1 = @UPDATESQL02_1 + '			on a.본부코드 = b.점포코드 '


	-- 지사별 집계 Select into 쿼리 문장(Part 1)
	select @JISASELSQL01 = @JISASELSQL01 + ' select		a.본부코드, a.지사코드, '''' as 지점코드, '''' as 팀코드 '
	select @JISASELSQL01 = @JISASELSQL01 + '			, a.본부명, a.지사명, '''' as 지점명, '''' as 팀명, '''' as 사원코드, '''' as 사원명 '

	-- 지사별 집계 Select into 쿼리 문장(Part 2)
	select @JISASELSQL02 = @JISASELSQL02 + '			, convert(numeric(26, 0), isnull(sum(전체_책임보험료), 0)) as 전체_책임보험료 '
	select @JISASELSQL02 = @JISASELSQL02 + '			, convert(numeric(26, 0), isnull(sum(전체_입금보험료), 0)) as 전체_입금보험료 '
	select @JISASELSQL02 = @JISASELSQL02 + '			, convert(numeric(26, 1), 0.0) as 전체_수금율 '
	select @JISASELSQL02 = @JISASELSQL02 + '			, convert(numeric(26, 0), 0) as 순서3, 2 as 순서4 '
	select @JISASELSQL02 = @JISASELSQL02 + ' into		#지사 '
	select @JISASELSQL02 = @JISASELSQL02 + ' from		 (select	본부, 본부명, 지사, 지사명 from #사원마스터_점포 group by 본부, 본부명, 지사, 지사명) as b '
	select @JISASELSQL02 = @JISASELSQL02 + '		    inner join	#계약_수금마스터_일자별내역_자료 as a '
	select @JISASELSQL02 = @JISASELSQL02 + '			on b.본부 = a.본부코드 '
	select @JISASELSQL02 = @JISASELSQL02 + '			and b.지사 = a.지사코드 '
	select @JISASELSQL02 = @JISASELSQL02 + ' group by a.본부코드, a.본부명, a.지사코드, a.지사명 '

	-- 지사별 집계 Update 쿼리 문장
	select @UPDATESQL03 = @UPDATESQL03 + ' update	a '
	select @UPDATESQL03 = @UPDATESQL03 + ' set		전체_수금율 = case when isnull(전체_책임보험료, 0) = 0 then 0 else convert(numeric(26, 1), round((전체_입금보험료 / 전체_책임보험료) * 100, 1)) end '
	select @UPDATESQL03 = @UPDATESQL03 + ' from		#지사 a '

	select @UPDATESQL03_1 = @UPDATESQL03_1 + ' update	a '
	select @UPDATESQL03_1 = @UPDATESQL03_1 + ' set		순서3 = b.순서3 '
	select @UPDATESQL03_1 = @UPDATESQL03_1 + ' from		#지사 a '
	select @UPDATESQL03_1 = @UPDATESQL03_1 + '			inner join #점포 as b '
	select @UPDATESQL03_1 = @UPDATESQL03_1 + '			on a.지사코드 = b.점포코드 '


	-- 지점별 집계 Select into 쿼리 문장(Part 1)
	select @JIJUMSELSQL01 = @JIJUMSELSQL01 + ' select	a.본부코드, a.지사코드 as 지사코드, a.지점코드 as 지점코드, '''' as 팀코드 '
	select @JIJUMSELSQL01 = @JIJUMSELSQL01 + '			, a.본부명, a.지사명, a.지점명, '''' as 팀명, '''' as 사원코드, '''' as 사원명 '

	-- 지점별 집계 Select into 쿼리 문장(Part 2)
	select @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			, convert(numeric(26, 0), isnull(sum(전체_책임보험료), 0)) as 전체_책임보험료 '
	select @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			, convert(numeric(26, 0), isnull(sum(전체_입금보험료), 0)) as 전체_입금보험료 '
	select @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			, convert(numeric(26, 1), 0.0) as 전체_수금율 '
	select @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			, convert(numeric(26, 0), 0) as 순서3, 3 as 순서4 '
	select @JIJUMSELSQL02 = @JIJUMSELSQL02 + ' into		#지점 '
	select @JIJUMSELSQL02 = @JIJUMSELSQL02 + ' from		(select	본부, 본부명, 지사, 지사명, 지점, 지점명 from #사원마스터_점포 group by 본부, 본부명, 지사, 지사명, 지점, 지점명) as b '
	select @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			inner join #계약_수금마스터_일자별내역_자료 as a '
	select @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			on b.본부 = a.본부코드 '
	select @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			and b.지사 = a.지사코드 '
	select @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			and b.지점 = a.지점코드 '
	select @JIJUMSELSQL02 = @JIJUMSELSQL02 + ' group by a.본부코드, a.본부명, a.지사코드, a.지사명, a.지점코드, a.지점명 '

	-- 지점별 집계 Update 쿼리 문장
	select @UPDATESQL04 = @UPDATESQL04 + ' update	a '
	select @UPDATESQL04 = @UPDATESQL04 + ' set		전체_수금율 = case when isnull(전체_책임보험료, 0) = 0 then 0 else convert(numeric(26, 1), round((전체_입금보험료 / 전체_책임보험료) * 100, 1)) end '
	select @UPDATESQL04 = @UPDATESQL04 + ' from		#지점 a '

	select @UPDATESQL04_1 = @UPDATESQL04_1 + ' update	a '
	select @UPDATESQL04_1 = @UPDATESQL04_1 + ' set		순서3 = b.순서3 '
	select @UPDATESQL04_1 = @UPDATESQL04_1 + ' from		#지점 a '
	select @UPDATESQL04_1 = @UPDATESQL04_1 + '			inner join #점포 as b '
	select @UPDATESQL04_1 = @UPDATESQL04_1 + '			on a.지점코드 = b.점포코드 '


	-- 팀별 집계 Select into 쿼리 문장(Part 1)
	select @TEAMSELSQL01 = @TEAMSELSQL01 + ' select		a.본부코드, a.지사코드 as 지사코드, a.지점코드 as 지점코드, a.팀코드 as 팀코드 '
	select @TEAMSELSQL01 = @TEAMSELSQL01 + '			, a.본부명, a.지사명, a.지점명, a.팀명, '''' as 사원코드, '''' as 사원명 '

	-- 팀별 집계 Select into 쿼리 문장(Part 2)
	select @TEAMSELSQL02 = @TEAMSELSQL02 + '			, convert(numeric(26, 0), isnull(sum(전체_책임보험료), 0)) as 전체_책임보험료 '
	select @TEAMSELSQL02 = @TEAMSELSQL02 + '			, convert(numeric(26, 0), isnull(sum(전체_입금보험료), 0)) as 전체_입금보험료 '
	select @TEAMSELSQL02 = @TEAMSELSQL02 + '			, convert(numeric(26, 1), 0.0) as 전체_수금율 '
	select @TEAMSELSQL02 = @TEAMSELSQL02 + '			, convert(numeric(26, 0), 0) as 순서3, 4 as 순서4 '
	select @TEAMSELSQL02 = @TEAMSELSQL02 + ' into		#팀 '
	select @TEAMSELSQL02 = @TEAMSELSQL02 + ' from		(select	본부, 본부명, 지사, 지사명, 지점, 지점명, 팀, 팀명 from #사원마스터_점포 group by 본부, 본부명, 지사, 지사명, 지점, 지점명, 팀, 팀명) as b '
	select @TEAMSELSQL02 = @TEAMSELSQL02 + '			inner join #계약_수금마스터_일자별내역_자료 as a '
	select @TEAMSELSQL02 = @TEAMSELSQL02 + '			on b.본부 =  a.본부코드 '
	select @TEAMSELSQL02 = @TEAMSELSQL02 + '			and b.지사 = a.지사코드 '
	select @TEAMSELSQL02 = @TEAMSELSQL02 + '			and b.지점 = a.지점코드 '
	select @TEAMSELSQL02 = @TEAMSELSQL02 + '			and b.팀   = a.팀코드 '
	select @TEAMSELSQL02 = @TEAMSELSQL02 + ' group by a.본부코드, a.본부명, a.지사코드, a.지사명, a.지점코드, a.지점명, a.팀코드, a.팀명 '

	-- 팀별 집계 Update 쿼리 문장
	select @UPDATESQL05 = @UPDATESQL05 + ' update	a '
	select @UPDATESQL05 = @UPDATESQL05 + ' set		전체_수금율 = case when isnull(전체_책임보험료, 0) = 0 then 0 else convert(numeric(26, 1), round((전체_입금보험료 / 전체_책임보험료) * 100, 1)) end '
	select @UPDATESQL05 = @UPDATESQL05 + ' from		#팀 a '

	select @UPDATESQL05_1 = @UPDATESQL05_1 + ' update	a '
	select @UPDATESQL05_1 = @UPDATESQL05_1 + ' set		순서3 = b.순서3 '
	select @UPDATESQL05_1 = @UPDATESQL05_1 + ' from		#팀 a '
	select @UPDATESQL05_1 = @UPDATESQL05_1 + '			inner join #점포 as b '
	select @UPDATESQL05_1 = @UPDATESQL05_1 + '			on a.팀코드 = b.점포코드 '
	 

									

	-- 변수에 담은 전체 쿼리 한 번에 실행
	 exec(
		@CREATESQL01 + @SUBCREATESQL01 + @CREATESQL02											-- 수금마스터이력 자료 집계용 Table 생성 쿼리 문장

		+ ' ' + @INSERTSQL01 + @SUBINSERTSQL01 + @INSERTSQL02
		+ @SELECTSQL01 + @SUBSELECTSQL01 + @SUBSELECTSQL02 + @SUBSELECTSQL03 + @SELECTSQL02		-- 수금마스터이력 자료 집계 Insert -> Select 쿼리 문장
		+ ' ' + @UPDATESQL_01 + @SUBUPDATESQL + @UPDATESQL_02									-- 수금마스터이력 자료에 조직코드 및 조직명 Update 쿼리 문장

		+ ' ' + @ALLSELSQL01 + @SUBSELSQL01 + @SUBSELSQL02 + @SUBSELSQL03 + @ALLSELSQL02		-- 회사계 집계 Select into 쿼리 문장
		+ ' ' + @UPDATESQL01																	-- 회사계 집계 Update 쿼리 문장

		+ ' ' + @BONBUSELSQL01 + @SUBSELSQL01 + @SUBSELSQL02 + @SUBSELSQL03 + @BONBUSELSQL02	-- 본부별 집계 Select into 쿼리 문장
		+ ' ' + @UPDATESQL02 + ' ' + @UPDATESQL02_1												-- 본부별 집계 Update 쿼리 문장

		+ ' ' + @JISASELSQL01 + @SUBSELSQL01 + @SUBSELSQL02 + @SUBSELSQL03 + @JISASELSQL02		-- 지사별 집계 Select into 쿼리 문장
		+ ' ' + @UPDATESQL03 + ' ' + @UPDATESQL03_1												-- 지사별 집계 Update 쿼리 문장

		+ ' ' + @JIJUMSELSQL01 + @SUBSELSQL01 + @SUBSELSQL02 + @SUBSELSQL03 + @JIJUMSELSQL02	-- 지점별 집계 Select into 쿼리 문장
		+ ' ' + @UPDATESQL04 + ' ' + @UPDATESQL04_1												-- 지점별 집계 Update 쿼리 문장

		+ ' ' + @TEAMSELSQL01 + @SUBSELSQL01 + @SUBSELSQL02 + @SUBSELSQL03 + @TEAMSELSQL02		-- 팀별 집계 Select into 쿼리 문장
		+ ' ' + @UPDATESQL05 + ' ' + @UPDATESQL05_1												-- 팀별 집계 Update 쿼리 문장
		
	 

		+ ' ' + 'select * from ('
		+ ' ' + '	select * from #본부 '
		+ ' ' + '	union '
		+ ' ' + '	select * from #지사 '
		+ ' ' + '	union '
		+ ' ' + '	select * from #지점 '
		+ ' ' + '	union '
		+ ' ' + '	select * from #팀 '
		+ ' ' + '	union '
		+ ' ' + '	select * from #회사 '
		+ ' ' + '	union '
		+ ' ' + '	select a.* from #계약_수금마스터_일자별내역_자료 a inner join #사원마스터_점포 b on a.사원코드 = b.사원코드 '
		+ ' ' + ') AA '
		+ ' ' + ' where not (순서3 = 0 and 본부명 <> ''회사계'')  '
		+ ' ' + 'order by 순서3, 순서4'															-- 전체 결과 쿼리 문장
	) 
END

