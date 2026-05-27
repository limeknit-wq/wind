-- =============================================
-- Author:		오종민
-- Create date: 2016.08.05
-- Description:	점포별 유실적현황 - 자동차 보험

-- exec P_BranchContractResultReport_점포별유실적현황_자동차_조회 '0000000001', '20180928', '20160731', '접수', '201607'
-- =============================================
CREATE PROCEDURE [dbo].[P_BranchContractResultReport_점포별유실적현황_자동차_조회](
	@점포코드		varchar(10) = ''
	, @계약시작일자	varchar(8)	= ''
	, @계약종료일자	varchar(8)	= ''
	, @접수상태		varchar(10)	= ''
	, @업적년월		varchar(8)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n보험사코드		varchar(10)		= ''
		, @n보험사명		varchar(50)		= ''

		-- 자료 집계 테이블 생성 쿼리문
		, @CREATEBEGINSQL	varchar(max)	= ''
		, @SUBCREATESQL01	varchar(max)	= ''
		, @SUBCREATESQL02	varchar(max)	= ''
		, @CREATEENDSQL		varchar(max)	= ''
		, @INDEXSQL			varchar(max)	= ''

		-- 자료 집계 테이블 INSERT 쿼리문
		, @INSERTBEGINSQL	varchar(max)	= ''
		, @SUBINSERTSQL01	varchar(max)	= ''
		, @SUBINSERTSQL02	varchar(max)	= ''
		, @INSERTENDSQL		varchar(max)	= ''

		-- 자료 집계 INSERT 대상 SELECT 쿼리문
		, @SELECTBEGINSQL	varchar(max)	= ''
		, @SUBSELECTSQL01	varchar(max)	= ''
		, @SUBSELECTSQL02	varchar(max)	= ''
		, @SUBSELECTSQL03	varchar(max)	= ''
		, @SELECTENDSQL		varchar(max)	= ''

		-- 자료 집계 일괄 UPDATE 쿼리문
		, @UPDATESQL		varchar(max)	= ''

		-- 회사전체, 본부, 지사, 지점, 팀 집계에 들어가는 SELECT 쿼리문
		, @SUBSELSQL01		varchar(max)	= ''
		, @SUBSELSQL02		varchar(max)	= ''
		, @SUBSELSQL03		varchar(max)	= ''

		-- 회사전체 SELECT, UPDATE 쿼리문
		, @ALLSELBEGINSQL	varchar(max)	= ''
		, @ALLSELENDSQL		varchar(max)	= ''
		, @ALLUPDATESQL		varchar(max)	= ''

		-- 본부 SELECT, UPDATE 쿼리문
		, @BONBUSELBEGINSQL	varchar(max)	= ''
		, @BONBUSELENDSQL	varchar(max)	= ''
		, @BONBUINDEXSQL	varchar(max)	= ''
		, @BONBUUPDATESQL01	varchar(max)	= ''
		, @BONBUUPDATESQL02	varchar(max)	= ''
		, @BONBUUPDATESQL03	varchar(max)	= ''

		-- 지사 SELECT, UPDATE 쿼리문
		, @JISASELBEGINSQL	varchar(max)	= ''
		, @JISASELENDSQL	varchar(max)	= ''
		, @JISAINDEXSQL		varchar(max)	= ''
		, @JISAUPDATESQL01	varchar(max)	= ''
		, @JISAUPDATESQL02	varchar(max)	= ''
		, @JISAUPDATESQL03	varchar(max)	= ''

		-- 지점 SELECT, UPDATE 쿼리문
		, @JIJUMSELBEGINSQL	varchar(max)	= ''
		, @JIJUMSELENDSQL	varchar(max)	= ''
		, @JIJUMINDEXSQL	varchar(max)	= ''
		, @JIJUMUPDATESQL01	varchar(max)	= ''
		, @JIJUMUPDATESQL02	varchar(max)	= ''
		, @JIJUMUPDATESQL03	varchar(max)	= ''

		-- 팀 SELECT, UPDATE 쿼리문
		, @TEAMSELBEGINSQL	varchar(max)	= ''
		, @TEAMSELENDSQL	varchar(max)	= ''
		, @TEAMINDEXSQL		varchar(max)	= ''
		, @TEAMUPDATESQL01	varchar(max)	= ''
		, @TEAMUPDATESQL02	varchar(max)	= ''
		, @TEAMUPDATESQL03	varchar(max)	= ''

		, @n본부코드		varchar(10)		= ''
		, @n지사코드		varchar(10)		= ''
		, @n지점코드		varchar(10)		= ''
		, @n팀코드			varchar(10)		= ''

	-- 해당 검색한 점포의 본부, 지사, 지점, 팀 각 코드 구하기
	select	@n본부코드		= isnull(본부, '')
			, @n지사코드	= isnull(지사, '')
			, @n지점코드	= isnull(지점, '')
			, @n팀코드		= isnull(팀, '')
	from	점포마스터v
	where	점포코드 = @점포코드


	-- 계약업로드 기본 자료 집계용 TABLE 생성
	create table #계약_자동차신계약업로드(
		사원코드	varchar(10)

		, 보험사코드	varchar(10)
		, 보험사명		varchar(50)
		, 보험료		numeric(18, 0)
		, 유실적용건수  int
		, 순서3			numeric(18, 0)
		, 순서4			int
	)

	CREATE NONCLUSTERED INDEX idx_계약_자동차신계약업로드 on #계약_자동차신계약업로드(사원코드, 보험사코드);

	-- 점포 부분 집계
	select	점포코드, 점포영업유무, 순서3
	into	#점포
	from	F_ORG_TopDown_과거시점조직연동('0000000001',left(@계약종료일자,6))

	-- 사원마스터v 집계
	select	a.본부, a.지사, a.지점, a.팀, a.단축본부명 as 본부명, a.지사명, a.지점명, a.팀명, a.사원코드, a.사원명, a.직책, a.퇴직여부, b.순서3
	into	#사원마스터
	from	사원마스터V as a (nolock)
			inner join #점포 as b
			on a.직상점포코드 = b.점포코드
    CREATE NONCLUSTERED INDEX idx_#사원마스터 on #사원마스터(사원코드);
	/*	
	select	a.본부, a.지사, a.지점, a.팀, a.본부명, a.지사명, a.지점명, a.팀명, a.사원코드, a.사원명, a.직책, a.순서3
	into	#사원마스터v	
	from	F_재적기준_사용인코드_전체기준(@계약종료일자) as j
			inner join #사원마스터 as a (nolock)
			on j.사원코드 = a.사원코드
    CREATE NONCLUSTERED INDEX idx_#사원마스터v on #사원마스터v(사원코드);

	-- 조직별 재적 집계
	select	본부, 지사, 지점, 팀, 본부명, 지사명, 지점명, 팀명, count(사원코드) as 재적수
	into	#조직별재적
	from	#사원마스터v
	group by 본부, 지사, 지점, 팀, 본부명, 지사명, 지점명, 팀명
	CREATE NONCLUSTERED INDEX idx_#조직별재적 on #조직별재적(본부,지사,지점,팀);
	*/
	/*
	-- 계약업로드 기본 자료 집계
	insert into #계약_자동차신계약업로드(사원코드, 보험사코드, 보험사명, 보험료
				, 순서3, 순서4)
				 
	select	모집사원코드, 보험사코드, isnull(s1.NM_CODE, '') as 보험사명, isnull(보험료, 0) as 보험료
			, 순서3, 10 as 순서4			
	from	계약_자동차신계약업로드 as a (nolock)

			full join #사원마스터 as b
			on a.모집사원코드 = b.사원코드

			left outer join SY_HRCODE as s1 (nolock)
			on s1.CL_CODE = 'IS01'
			and s1.CD_CODE = a.보험사코드
	where	영수일자 between @계약시작일자 and @계약종료일자
	and		업적년월 = @업적년월
	order by 순서3
 */
   insert into #계약_자동차신계약업로드(사원코드, 보험사코드, 보험사명, 보험료, 유실적용건수
				, 순서3, 순서4) 	

   select	모집사원코드, 보험사코드, 보험사명, isnull(최종보험료, 0) as 보험료, 1 as 유실적용건수
			--CASE WHEN (isnull(배서여부,'')='Y' or isnull(계속보험료여부,'')='Y') THEN 0 ELSE 1 END as 유실적용건수
			, 0 as 순서3, 10 as 순서4
	--from	계약_자동차신계약업로드_시점별조직V
	from 자동차_계약마스터V
	where	계약일자 between @계약시작일자 and @계약종료일자
	--and		업적년월 = @업적년월
	order by 순서3
	

	-- 순서3이 비어있는 것들 Update
	update	a
	set		순서3 = b.순서3
	from	#계약_자동차신계약업로드 as a
			inner join #사원마스터 as b
			on a.사원코드 = b.사원코드
	where	isnull(a.순서3, 0) = 0
	/*
	-- 유실적용... 자동차 
	select  사원코드,전체건수 as 자동차_건수, 유실적용건수 as 자동차유실적용건수, 보험료 as 자동차_보험료
	  into #자동차_신계약_유실적
	  from dbo.F_계약_유실적_자동차(@계약시작일자,@계약종료일자,@업적년월) C

	 select 사원코드, sum(case when 자동차유실적용건수 > 0 then 1 else 0 end ) as 자동차유실적
	   into #tmp_자동차유실적
	  from #자동차_신계약_유실적
	  group by 사원코드 

    */
	-- 현재 사용되는 보험사코드 Cursor 생성
	declare 보험사코드 CURSOR FOR

		select CD_CODE as 보험사코드, NM_CODE as 보험사명
		from SY_HRCODE (nolock)
		where CL_CODE = 'IS01'
		and CD_CODE like 'ISR2%'
		and YN_USE = 'T'

		union all

		select CD_CODE as 보험사코드, NM_CODE as 보험사명
		from SY_HRCODE (nolock)
		where CL_CODE = 'IS01'
		and CD_CODE = 'ISR200'

	OPEN 보험사코드;

	FETCH 보험사코드 INTO @n보험사코드, @n보험사명

	-- Cursor로 집계된 보험사 만큼 Loop 하여 보험사별 집계용 쿼리를 변수에 할당
	while @@fetch_status <> -1
	begin
		-- 계약업로드 자료 집계용 Table 생성에 사용될 쿼리 문장
		select @SUBCREATESQL01 = @SUBCREATESQL01 + ', ' + @n보험사명 + '_건수		int				default 0'
		select @SUBCREATESQL01 = @SUBCREATESQL01 + ', ' + @n보험사명 + '_보험료		numeric(18, 0)	default 0'

		-- 계약 업로드 자료 집계 Insert에 사용될 쿼리 문장
		select @SUBINSERTSQL01 = @SUBINSERTSQL01 + ', ' + @n보험사명 + '_건수, ' + @n보험사명 + '_보험료'

		-- 계약 업로드 자료 집계 Insert -> Select에 사용될 쿼리 문장
		if @n보험사코드 in ('ISR200') -- 손보전체
		begin
			select @SUBSELECTSQL03 = @SUBSELECTSQL03 + ', sum(case when left(보험사코드, 4) = ''' + left(@n보험사코드, 4) + ''' then 1 else 0 end) as ' + @n보험사명 + '_건수'
			select @SUBSELECTSQL03 = @SUBSELECTSQL03 + ', sum(case when left(보험사코드, 4) = ''' + left(@n보험사코드, 4) + ''' then 보험료 else 0 end) as ' + @n보험사명 + '_보험료'
		end -- end of if @n보험사코드 in ('ISR200')
		else -- 생보 및 손보
		begin
			if left(@n보험사코드, 4) = 'ISR2' -- 보험사가 손보인 경우
			begin
				select @SUBSELECTSQL01 = @SUBSELECTSQL01 + ', sum(case when 보험사코드 = ''' + @n보험사코드 + ''' then 1 else 0 end) as ' + @n보험사명 + '_건수'
				select @SUBSELECTSQL01 = @SUBSELECTSQL01 + ', sum(case when 보험사코드 = ''' + @n보험사코드 + ''' then 보험료 else 0 end) as ' + @n보험사명 + '_보험료'
			end
		end -- end of else

		-- 회사계, 본부별, 지사별, 지점별, 팀별 집계 Select into 문장에 사용되어질 쿼리
		if @n보험사코드 in ('ISR200') -- 손보전체
		begin
			select @SUBSELSQL03 = @SUBSELSQL03 + ', isnull(sum(' + @n보험사명 + '_건수), 0) as ' + @n보험사명 + '_건수'
			select @SUBSELSQL03 = @SUBSELSQL03 + ', convert(numeric(18, 0), isnull(sum(' + @n보험사명 + '_보험료), 0)) as ' + @n보험사명 + '_보험료'
		end -- end of if @n보험사코드 in ('ISR200')
		else -- 생보 및 손보
		begin
			if left(@n보험사코드, 4) = 'ISR2' -- 보험사가 손보인 경우
			begin
				select @SUBSELSQL01 = @SUBSELSQL01 + ', isnull(sum(' + @n보험사명 + '_건수), 0) as ' + @n보험사명 + '_건수'
				select @SUBSELSQL01 = @SUBSELSQL01 + ', convert(numeric(18, 0), isnull(sum(' + @n보험사명 + '_보험료), 0)) as ' + @n보험사명 + '_보험료'
			end -- end of if left(@n보험사코드, 4) = 'ISR2'
		end -- end of else

		FETCH 보험사코드 INTO @n보험사코드, @n보험사명
	end -- end of while @@fetch_status <> -1

	CLOSE 보험사코드;
	deallocate 보험사코드;


	-- 계약업로드 자료 집계용 Table 생성 쿼리 문장(Part 1)
	select @CREATEBEGINSQL		= @CREATEBEGINSQL	+ 'create table #계약_자동차신계약업로드_자료('
	select @CREATEBEGINSQL		= @CREATEBEGINSQL	+ '	본부코드			varchar(10)'
	select @CREATEBEGINSQL		= @CREATEBEGINSQL	+ '	, 지사코드			varchar(10)'
	select @CREATEBEGINSQL		= @CREATEBEGINSQL	+ '	, 지점코드			varchar(10)'
	select @CREATEBEGINSQL		= @CREATEBEGINSQL	+ '	, 팀코드			varchar(10)'
	select @CREATEBEGINSQL		= @CREATEBEGINSQL	+ '	, 본부명			varchar(50)'
	select @CREATEBEGINSQL		= @CREATEBEGINSQL	+ '	, 지사명			varchar(50)'
	select @CREATEBEGINSQL		= @CREATEBEGINSQL	+ '	, 지점명			varchar(50)'
	select @CREATEBEGINSQL		= @CREATEBEGINSQL	+ '	, 팀명				varchar(50)'
	select @CREATEBEGINSQL		= @CREATEBEGINSQL	+ '	, 사원코드			varchar(10)'
	select @CREATEBEGINSQL		= @CREATEBEGINSQL	+ '	, 사원명			varchar(50)'

	select @CREATEBEGINSQL		= @CREATEBEGINSQL	+ '	, 재적				int	default 0'
	select @CREATEBEGINSQL		= @CREATEBEGINSQL	+ '	, 실적인원			int	default 0'
	select @CREATEBEGINSQL		= @CREATEBEGINSQL	+ '	, 유실적인원		int	default 0'
	
	-- 계약업로드 자료 집계용 Table 생성 쿼리 문장(Part 2)
	select @CREATEENDSQL		= @CREATEENDSQL		+ '	, 전체_건수			int'
	select @CREATEENDSQL		= @CREATEENDSQL		+ '	, 전체_보험료		numeric(18, 0)'
	select @CREATEENDSQL		= @CREATEENDSQL		+ '	, 순서3				numeric(18, 0)'
	select @CREATEENDSQL		= @CREATEENDSQL		+ '	, 순서4				int'
	select @CREATEENDSQL		= @CREATEENDSQL		+ ')'

	-- 계약업로드 자료 집계용 Table index 생성 쿼리 문장
	select @INDEXSQL			= @INDEXSQL			+ 'CREATE NONCLUSTERED INDEX idx_계약_자동차신계약업로드_자료 on #계약_자동차신계약업로드_자료(사원코드);'

	
	-- 계약 업로드 자료 집계 Insert -> Select 쿼리 문장(Part 1)
	select @INSERTBEGINSQL		= @INSERTBEGINSQL	+ 'insert into #계약_자동차신계약업로드_자료(사원코드'

	-- 계약 업로드 자료 집계 Insert -> Select 쿼리 문장(Part 2)
	select @INSERTENDSQL		= @INSERTENDSQL		+ ', 전체_건수, 전체_보험료'
	select @INSERTENDSQL		= @INSERTENDSQL		+ ', 순서3, 순서4, 유실적인원 '
	select @INSERTENDSQL		= @INSERTENDSQL		+ ')'

	-- 계약 업로드 자료 집계 Insert -> Select 쿼리 문장(Part 3)
	select @SELECTBEGINSQL		= @SELECTBEGINSQL	+ ' select	사원코드 '

	-- 계약 업로드 자료 집계 Insert -> Select 쿼리 문장(Part 4)
	select @SELECTENDSQL		= @SELECTENDSQL		+ '			, count(보험사코드) as 전체_건수 '
	select @SELECTENDSQL		= @SELECTENDSQL		+ '			, isnull(sum(보험료), 0) as 전체_보험료 '
	select @SELECTENDSQL		= @SELECTENDSQL		+ '			, 순서3, 10 as 순서4 , 1 as 유실적인원'   -- CASE WHEN SUM(유실적용건수) > 0 THEN 1 ELSE 0 END as 유실적인원'
	select @SELECTENDSQL		= @SELECTENDSQL		+ ' from	#계약_자동차신계약업로드 '
	select @SELECTENDSQL		= @SELECTENDSQL		+ ' group by 사원코드, 순서3 '

	-- 계약 업로드 자료에 조직코드 및 조직명 Update 쿼리 문장
	select @UPDATESQL			= @UPDATESQL		+ ' update	a '
	select @UPDATESQL			= @UPDATESQL		+ ' set		본부코드		= b.본부 '
	select @UPDATESQL			= @UPDATESQL		+ '			, 지사코드		= b.지사 '
	select @UPDATESQL			= @UPDATESQL		+ '			, 지점코드		= b.지점 '
	select @UPDATESQL			= @UPDATESQL		+ '			, 팀코드		= b.팀 '
	select @UPDATESQL			= @UPDATESQL		+ '			, 본부명		= b.본부명 '
	select @UPDATESQL			= @UPDATESQL		+ '			, 지사명		= b.지사명 '
	select @UPDATESQL			= @UPDATESQL		+ '			, 지점명		= b.지점명 '
	select @UPDATESQL			= @UPDATESQL		+ '			, 팀명			= b.팀명 '
	select @UPDATESQL			= @UPDATESQL		+ '			, 사원명		= b.사원명 '
	--select @UPDATESQL			= @UPDATESQL		+ '			, 유실적인원		= isnull(c.자동차유실적,0) '
	select @UPDATESQL			= @UPDATESQL		+ ' from	#계약_자동차신계약업로드_자료 as a '
	select @UPDATESQL			= @UPDATESQL		+ '			inner join #사원마스터 as b '
	select @UPDATESQL			= @UPDATESQL		+ '			on a.사원코드 = b.사원코드 '
	--select @UPDATESQL			= @UPDATESQL		+ '         left outer join #tmp_자동차유실적 c on a.사원코드 = c.사원코드 '

	 

	-- 회사계 집계 Select into 쿼리 문장(Part 1)
	select @ALLSELBEGINSQL		= @ALLSELBEGINSQL	+ ' select	'''' as 본부코드, '''' as 지사코드, '''' as 지점코드, '''' as 팀코드 '
	select @ALLSELBEGINSQL		= @ALLSELBEGINSQL	+ '			, ''회사계'' as 본부명, '''' as 지사명, '''' as 지점명, '''' as 팀명 '
	select @ALLSELBEGINSQL		= @ALLSELBEGINSQL	+ '			, '''' as 사원코드, '''' as 사원명 '
	select @ALLSELBEGINSQL		= @ALLSELBEGINSQL	+ '			, 0 as 재적 '
	select @ALLSELBEGINSQL		= @ALLSELBEGINSQL	+ '			, count(사원코드) as 실적인원 '
	select @ALLSELBEGINSQL		= @ALLSELBEGINSQL	+ '			, sum(유실적인원)  as 유실적인원 '
	
	-- 회사계 집계 Select into 쿼리 문장(Part 2)
	select @ALLSELENDSQL		= @ALLSELENDSQL		+ '			, isnull(sum(전체_건수), 0) as 전체_건수 '
	select @ALLSELENDSQL		= @ALLSELENDSQL		+ '			, isnull(sum(전체_보험료), 0) as 전체_보험료 '
	select @ALLSELENDSQL		= @ALLSELENDSQL		+ '			, convert(numeric(18, 0), 0) as 순서3, 0 as 순서4 '
	select @ALLSELENDSQL		= @ALLSELENDSQL		+ ' into	#회사 '
	select @ALLSELENDSQL		= @ALLSELENDSQL		+ ' from	#계약_자동차신계약업로드_자료 '


	-- 본부별 집계 Select into 쿼리 문장(Part 1)
	select @BONBUSELBEGINSQL	= @BONBUSELBEGINSQL	+ ' select	본부코드, '''' as 지사코드, '''' as 지점코드, '''' as 팀코드 '
	select @BONBUSELBEGINSQL	= @BONBUSELBEGINSQL	+ '			, 본부명, '''' as 지사명, '''' as 지점명, '''' as 팀명 '
	select @BONBUSELBEGINSQL	= @BONBUSELBEGINSQL	+ '			, '''' as 사원코드, '''' as 사원명 '
	select @BONBUSELBEGINSQL	= @BONBUSELBEGINSQL + '			, 0 as 재적 '
	select @BONBUSELBEGINSQL	= @BONBUSELBEGINSQL + '			, count(사원코드) as 실적인원 '
	select @BONBUSELBEGINSQL	= @BONBUSELBEGINSQL + '			, sum(유실적인원) as 유실적인원 '

	-- 본부별 집계 Select into 쿼리 문장(Part 2)
	select @BONBUSELENDSQL		= @BONBUSELENDSQL	+ '			, isnull(sum(전체_건수), 0) as 전체_건수 '
	select @BONBUSELENDSQL		= @BONBUSELENDSQL	+ '			, isnull(sum(전체_보험료), 0) as 전체_보험료 '
	select @BONBUSELENDSQL		= @BONBUSELENDSQL	+ '			, convert(numeric(18, 0), 0) as 순서3, 1 as 순서4 '
	select @BONBUSELENDSQL		= @BONBUSELENDSQL	+ ' into	#본부 '
	select @BONBUSELENDSQL		= @BONBUSELENDSQL	+ ' from	#계약_자동차신계약업로드_자료 as a '
	select @BONBUSELENDSQL		= @BONBUSELENDSQL	+ ' where	본부코드 like ''' + @n본부코드 + '%'' '
	select @BONBUSELENDSQL		= @BONBUSELENDSQL	+ ' group by 본부코드, 본부명 '

	-- 본부별 집계 index 생성 쿼리 문장
	select @BONBUINDEXSQL		= @BONBUINDEXSQL	+ ' CREATE NONCLUSTERED INDEX idx_본부 on #본부(본부코드); '

	-- 본부별 집계 Update 쿼리 문장
	/*select @BONBUUPDATESQL01	= @BONBUUPDATESQL01 + ' update	a '
	select @BONBUUPDATESQL01	= @BONBUUPDATESQL01 + ' set		재적 = isnull(b.재적수, 0) '
	select @BONBUUPDATESQL01	= @BONBUUPDATESQL01 + ' from	#본부 as a '
	select @BONBUUPDATESQL01	= @BONBUUPDATESQL01 + '			left outer join ( '
	select @BONBUUPDATESQL01	= @BONBUUPDATESQL01 + '				select	본부, sum(재적수) as 재적수 '
	select @BONBUUPDATESQL01	= @BONBUUPDATESQL01 + '				from	#조직별재적 '
	select @BONBUUPDATESQL01	= @BONBUUPDATESQL01 + '				where	본부 like ''' + @n본부코드 + '%'' '
	select @BONBUUPDATESQL01	= @BONBUUPDATESQL01 + '				group by 본부 '
	select @BONBUUPDATESQL01	= @BONBUUPDATESQL01 + '			) as b '
	select @BONBUUPDATESQL01	= @BONBUUPDATESQL01 + '			on a.본부코드 = b.본부 '
	*/
	select @BONBUUPDATESQL03	= @BONBUUPDATESQL03 + ' update	a '
	select @BONBUUPDATESQL03	= @BONBUUPDATESQL03 + ' set		순서3 = b.순서3 '
	select @BONBUUPDATESQL03	= @BONBUUPDATESQL03 + ' from	#본부 a '
	select @BONBUUPDATESQL03	= @BONBUUPDATESQL03 + '			inner join #점포 as b '
	select @BONBUUPDATESQL03	= @BONBUUPDATESQL03 + '			on a.본부코드 = b.점포코드 '


	-- 지사별 집계 Select into 쿼리 문장(Part 1)
	select @JISASELBEGINSQL		= @JISASELBEGINSQL	+ ' select	본부코드, 지사코드, '''' as 지점코드, '''' as 팀코드 '
	select @JISASELBEGINSQL		= @JISASELBEGINSQL	+ '			, 본부명, 지사명, '''' as 지점명, '''' as 팀명 '
	select @JISASELBEGINSQL		= @JISASELBEGINSQL	+ '			, '''' as 사원코드, '''' as 사원명 '
	select @JISASELBEGINSQL		= @JISASELBEGINSQL	+ '			, 0 as 재적 '
	select @JISASELBEGINSQL		= @JISASELBEGINSQL	+ '			, count(사원코드) as 실적인원 '
	select @JISASELBEGINSQL		= @JISASELBEGINSQL	+ '			, sum(유실적인원) as 유실적인원 '

	-- 지사별 집계 Select into 쿼리 문장(Part 2)
	select @JISASELENDSQL		= @JISASELENDSQL	+ '			, isnull(sum(전체_건수), 0) as 전체_건수 '
	select @JISASELENDSQL		= @JISASELENDSQL	+ '			, isnull(sum(전체_보험료), 0) as 전체_보험료 '
	select @JISASELENDSQL		= @JISASELENDSQL	+ '			, convert(numeric(18, 0), 0) as 순서3, 2 as 순서4 '
	select @JISASELENDSQL		= @JISASELENDSQL	+ ' into	#지사 '
	select @JISASELENDSQL		= @JISASELENDSQL	+ ' from	#계약_자동차신계약업로드_자료 '
	select @JISASELENDSQL		= @JISASELENDSQL	+ ' where	본부코드 like ''' + @n본부코드 + '%'' '
	select @JISASELENDSQL		= @JISASELENDSQL	+ ' and		지사코드 like ''' + @n지사코드 + '%'' '
	select @JISASELENDSQL		= @JISASELENDSQL	+ ' group by 본부코드, 본부명, 지사코드, 지사명 '

	-- 지사별 집계 index 생성 쿼리 문장
	select @JISAINDEXSQL		= @JISAINDEXSQL		+ ' CREATE NONCLUSTERED INDEX idx_지사 on #지사(본부코드, 지사코드); '

	-- 지사별 집계 Update 쿼리 문장
	/*select @JISAUPDATESQL01		= @JISAUPDATESQL01	+ ' update	a '
	select @JISAUPDATESQL01		= @JISAUPDATESQL01	+ ' set		재적 = isnull(b.재적수, 0) '
	select @JISAUPDATESQL01		= @JISAUPDATESQL01	+ ' from	#지사 as a '
	select @JISAUPDATESQL01		= @JISAUPDATESQL01	+ '			left outer join ( '
	select @JISAUPDATESQL01		= @JISAUPDATESQL01	+ '				select	본부, 지사, sum(재적수) as 재적수 '
	select @JISAUPDATESQL01		= @JISAUPDATESQL01	+ '				from	#조직별재적 '
	select @JISAUPDATESQL01		= @JISAUPDATESQL01	+ '				where	본부 like ''' + @n본부코드 + '%'' '
	select @JISAUPDATESQL01		= @JISAUPDATESQL01	+ '				and		지사 like ''' + @n지사코드 + '%'' '
	select @JISAUPDATESQL01		= @JISAUPDATESQL01	+ '				group by 본부, 지사 '
	select @JISAUPDATESQL01		= @JISAUPDATESQL01	+ '			) as b '
	select @JISAUPDATESQL01		= @JISAUPDATESQL01	+ '			on a.본부코드 = b.본부 '
	select @JISAUPDATESQL01		= @JISAUPDATESQL01	+ '			and a.지사코드 = b.지사 '
	*/
	select @JISAUPDATESQL03		= @JISAUPDATESQL03	+ ' update	a '
	select @JISAUPDATESQL03		= @JISAUPDATESQL03	+ ' set		순서3 = b.순서3 '
	select @JISAUPDATESQL03		= @JISAUPDATESQL03	+ ' from	#지사 a '
	select @JISAUPDATESQL03		= @JISAUPDATESQL03	+ '			inner join #점포 as b '
	select @JISAUPDATESQL03		= @JISAUPDATESQL03	+ '			on a.지사코드 = b.점포코드 '


	-- 지점별 집계 Select into 쿼리 문장(Part 1)
	select @JIJUMSELBEGINSQL	= @JIJUMSELBEGINSQL	+ ' select	본부코드, 지사코드, 지점코드, '''' as 팀코드 '
	select @JIJUMSELBEGINSQL	= @JIJUMSELBEGINSQL	+ '			, 본부명, 지사명, 지점명, '''' as 팀명 '
	select @JIJUMSELBEGINSQL	= @JIJUMSELBEGINSQL	+ '			, '''' as 사원코드, '''' as 사원명 '
	select @JIJUMSELBEGINSQL	= @JIJUMSELBEGINSQL	+ '			, 0 as 재적 '
	select @JIJUMSELBEGINSQL	= @JIJUMSELBEGINSQL	+ '			, count(사원코드) as 실적인원 '
	select @JIJUMSELBEGINSQL	= @JIJUMSELBEGINSQL	+ '			, sum(유실적인원) as 유실적인원 '

	-- 지점별 집계 Select into 쿼리 문장(Part 2)
	select @JIJUMSELENDSQL		= @JIJUMSELENDSQL	+ '			, isnull(sum(전체_건수), 0) as 전체_건수 '
	select @JIJUMSELENDSQL		= @JIJUMSELENDSQL	+ '			, isnull(sum(전체_보험료), 0) as 전체_보험료 '
	select @JIJUMSELENDSQL		= @JIJUMSELENDSQL	+ '			, convert(numeric(18, 0), 0) as 순서3, 3 as 순서4 '
	select @JIJUMSELENDSQL		= @JIJUMSELENDSQL	+ ' into	#지점 '
	select @JIJUMSELENDSQL		= @JIJUMSELENDSQL	+ ' from	#계약_자동차신계약업로드_자료 '
	select @JIJUMSELENDSQL		= @JIJUMSELENDSQL	+ ' where	본부코드 like ''' + @n본부코드 + '%'' '
	select @JIJUMSELENDSQL		= @JIJUMSELENDSQL	+ ' and		지사코드 like ''' + @n지사코드 + '%'' '
	select @JIJUMSELENDSQL		= @JIJUMSELENDSQL	+ ' and		지점코드 like ''' + @n지점코드 + '%'' '
	select @JIJUMSELENDSQL		= @JIJUMSELENDSQL	+ ' group by 본부코드, 본부명, 지사코드, 지사명, 지점코드, 지점명 '

	-- 지점별 집계 index 생성 쿼리 문장
	select @JIJUMINDEXSQL		= @JIJUMINDEXSQL	+ ' CREATE NONCLUSTERED INDEX idx_지점 on #지점(본부코드, 지사코드, 지점코드); '

	-- 지점별 집계 Update 쿼리 문장
	/*select @JIJUMUPDATESQL01	= @JIJUMUPDATESQL01	+ ' update	a '
	select @JIJUMUPDATESQL01	= @JIJUMUPDATESQL01	+ ' set		재적 = isnull(b.재적수, 0) '
	select @JIJUMUPDATESQL01	= @JIJUMUPDATESQL01 + ' from	#지점 as a '
	select @JIJUMUPDATESQL01	= @JIJUMUPDATESQL01	+ '			left outer join ( '
	select @JIJUMUPDATESQL01	= @JIJUMUPDATESQL01	+ '				select	본부, 지사, 지점, sum(재적수) as 재적수 '
	select @JIJUMUPDATESQL01	= @JIJUMUPDATESQL01	+ '				from	#조직별재적 '
	select @JIJUMUPDATESQL01	= @JIJUMUPDATESQL01	+ '				where	본부 like ''' + @n본부코드 + '%'' '
	select @JIJUMUPDATESQL01	= @JIJUMUPDATESQL01	+ '				and		지사 like ''' + @n지사코드 + '%'' '
	select @JIJUMUPDATESQL01	= @JIJUMUPDATESQL01	+ '				and		지점 like ''' + @n지점코드 + '%'' '
	select @JIJUMUPDATESQL01	= @JIJUMUPDATESQL01	+ '				group by 본부, 지사, 지점 '
	select @JIJUMUPDATESQL01	= @JIJUMUPDATESQL01	+ '			) as b '
	select @JIJUMUPDATESQL01	= @JIJUMUPDATESQL01	+ '			on a.본부코드 = b.본부 '
	select @JIJUMUPDATESQL01	= @JIJUMUPDATESQL01	+ '			and a.지사코드 = b.지사 '
	select @JIJUMUPDATESQL01	= @JIJUMUPDATESQL01	+ '			and a.지점코드 = b.지점 '
	*/
	select @JIJUMUPDATESQL03	= @JIJUMUPDATESQL03 + ' update	a '
	select @JIJUMUPDATESQL03	= @JIJUMUPDATESQL03 + ' set		순서3 = b.순서3 '
	select @JIJUMUPDATESQL03	= @JIJUMUPDATESQL03 + ' from	#지점 a '
	select @JIJUMUPDATESQL03	= @JIJUMUPDATESQL03 + '			inner join #점포 as b '
	select @JIJUMUPDATESQL03	= @JIJUMUPDATESQL03 + '			on a.지점코드 = b.점포코드 '


	-- 팀별 집계 Select into 쿼리 문장(Part 1)
	select @TEAMSELBEGINSQL		= @TEAMSELBEGINSQL	+ ' select	본부코드, 지사코드, 지점코드, 팀코드 '
	select @TEAMSELBEGINSQL		= @TEAMSELBEGINSQL	+ '			, 본부명, 지사명, 지점명, 팀명 '
	select @TEAMSELBEGINSQL		= @TEAMSELBEGINSQL	+ '			, '''' as 사원코드, '''' as 사원명 '
	select @TEAMSELBEGINSQL		= @TEAMSELBEGINSQL	+ '			, 0 as 재적 '
	select @TEAMSELBEGINSQL		= @TEAMSELBEGINSQL	+ '			, count(사원코드) as 실적인원 '
	select @TEAMSELBEGINSQL		= @TEAMSELBEGINSQL	+ '			, sum(유실적인원) as 유실적인원 '

	-- 팀별 집계 Select into 쿼리 문장(Part 2)
	select @TEAMSELENDSQL		= @TEAMSELENDSQL	+ '			, isnull(sum(전체_건수), 0) as 전체_건수 '
	select @TEAMSELENDSQL		= @TEAMSELENDSQL	+ '			, isnull(sum(전체_보험료), 0) as 전체_보험료 '
	select @TEAMSELENDSQL		= @TEAMSELENDSQL	+ '			, convert(numeric(18, 0), 0) as 순서3, 4 as 순서4 '
	select @TEAMSELENDSQL		= @TEAMSELENDSQL	+ ' into	#팀 '
	select @TEAMSELENDSQL		= @TEAMSELENDSQL	+ ' from	#계약_자동차신계약업로드_자료 '
	select @TEAMSELENDSQL		= @TEAMSELENDSQL	+ ' where	본부코드 like ''' + @n본부코드 + '%'' '
	select @TEAMSELENDSQL		= @TEAMSELENDSQL	+ ' and		지사코드 like ''' + @n지사코드 + '%'' '
	select @TEAMSELENDSQL		= @TEAMSELENDSQL	+ ' and		지점코드 like ''' + @n지점코드 + '%'' '
	select @TEAMSELENDSQL		= @TEAMSELENDSQL	+ ' and		팀코드 like ''' + @n팀코드 + '%'' '
	select @TEAMSELENDSQL		= @TEAMSELENDSQL	+ ' group by 본부코드, 본부명, 지사코드, 지사명, 지점코드, 지점명, 팀코드, 팀명 '

	-- 팀별 집계 index 생성 쿼리 문장
	select @TEAMINDEXSQL		= @TEAMINDEXSQL		+ ' CREATE NONCLUSTERED INDEX idx_팀 on #팀(본부코드, 지사코드, 지점코드, 팀코드); '

	-- 팀별 집계 Update 쿼리 문장
	/*select @TEAMUPDATESQL01		= @TEAMUPDATESQL01	+ ' update	a '
	select @TEAMUPDATESQL01		= @TEAMUPDATESQL01	+ ' set		재적 = isnull(b.재적수, 0) '
	select @TEAMUPDATESQL01		= @TEAMUPDATESQL01	+ ' from	#팀 as a '
	select @TEAMUPDATESQL01		= @TEAMUPDATESQL01	+ '			left outer join ( '
	select @TEAMUPDATESQL01		= @TEAMUPDATESQL01	+ '				select	본부, 지사, 지점, 팀, sum(재적수) as 재적수 '
	select @TEAMUPDATESQL01		= @TEAMUPDATESQL01	+ '				from	#조직별재적 '
	select @TEAMUPDATESQL01		= @TEAMUPDATESQL01	+ '				where	본부 like ''' + @n본부코드 + '%'' '
	select @TEAMUPDATESQL01		= @TEAMUPDATESQL01	+ '				and		지사 like ''' + @n지사코드 + '%'' '
	select @TEAMUPDATESQL01		= @TEAMUPDATESQL01	+ '				and		지점 like ''' + @n지점코드 + '%'' '
	select @TEAMUPDATESQL01		= @TEAMUPDATESQL01	+ '				and		팀 like ''' + @n팀코드 + '%'' '
	select @TEAMUPDATESQL01		= @TEAMUPDATESQL01	+ '				group by 본부, 지사, 지점, 팀 '
	select @TEAMUPDATESQL01		= @TEAMUPDATESQL01	+ '			) as b '
	select @TEAMUPDATESQL01		= @TEAMUPDATESQL01	+ '			on a.본부코드 = b.본부 '
	select @TEAMUPDATESQL01		= @TEAMUPDATESQL01	+ '			and a.지사코드 = b.지사 '
	select @TEAMUPDATESQL01		= @TEAMUPDATESQL01	+ '			and a.지점코드 = b.지점 '
	select @TEAMUPDATESQL01		= @TEAMUPDATESQL01	+ '			and a.팀코드 = b.팀 '
	*/
	select @TEAMUPDATESQL03		= @TEAMUPDATESQL03	+ ' update	a '
	select @TEAMUPDATESQL03		= @TEAMUPDATESQL03	+ ' set		순서3 = b.순서3 '
	select @TEAMUPDATESQL03		= @TEAMUPDATESQL03	+ ' from	#팀 a '
	select @TEAMUPDATESQL03		= @TEAMUPDATESQL03	+ '			inner join #점포 as b '
	select @TEAMUPDATESQL03		= @TEAMUPDATESQL03	+ '			on a.팀코드 = b.점포코드 '


	-- 변수에 담은 전체 쿼리 한 번에 실행
	exec(
		@CREATEBEGINSQL + @SUBCREATESQL01 + @CREATEENDSQL											-- 계약업로드 자료 집계용 Table 생성 쿼리 문장
		+ ' ' + @INDEXSQL																			-- 계약업로드 자료 집계용 Table Index 생성 쿼리 문장

		+ ' ' + @INSERTBEGINSQL + @SUBINSERTSQL01 + @INSERTENDSQL
		+ @SELECTBEGINSQL + @SUBSELECTSQL01 + @SUBSELECTSQL02 + @SUBSELECTSQL03 + @SELECTENDSQL		-- 계약 업로드 자료 집계 Insert -> Select 쿼리 문장
		+ ' ' + @UPDATESQL																			-- 계약 업로드 자료에 조직코드 및 조직명 Update 쿼리 문장

		+ ' ' + @ALLSELBEGINSQL + @SUBSELSQL01 + @SUBSELSQL02 + @SUBSELSQL03 + @ALLSELENDSQL		-- 회사계 집계 Select into 쿼리 문장
		+ ' ' + @ALLUPDATESQL																		-- 회사계 집계 Update 쿼리 문장

		+ ' ' + @BONBUSELBEGINSQL + @SUBSELSQL01 + @SUBSELSQL02 + @SUBSELSQL03 + @BONBUSELENDSQL	-- 본부별 집계 Select into 쿼리 문장
		+ ' ' + @BONBUINDEXSQL																		-- 본부별 집계 Index 생성 쿼리 문장
		+ ' ' + @BONBUUPDATESQL01 + ' ' + @BONBUUPDATESQL02 + ' ' + @BONBUUPDATESQL03				-- 본부별 집계 Update 쿼리 문장

		+ ' ' + @JISASELBEGINSQL + @SUBSELSQL01 + @SUBSELSQL02 + @SUBSELSQL03 + @JISASELENDSQL		-- 지사별 집계 Select into 쿼리 문장
		+ ' ' + @JISAINDEXSQL																		-- 지사별 집계 Index 생성 쿼리 문장
		+ ' ' + @JISAUPDATESQL01 + ' ' + @JISAUPDATESQL02 + ' ' + @JISAUPDATESQL03					-- 지사별 집계 Update 쿼리 문장

		+ ' ' + @JIJUMSELBEGINSQL + @SUBSELSQL01 + @SUBSELSQL02 + @SUBSELSQL03 + @JIJUMSELENDSQL	-- 지점별 집계 Select into 쿼리 문장
		+ ' ' + @JIJUMINDEXSQL																		-- 지점별 집계 Index 생성 쿼리 문장
		+ ' ' + @JIJUMUPDATESQL01 + ' ' + @JIJUMUPDATESQL02 + ' ' + @JIJUMUPDATESQL03				-- 지점별 집계 Update 쿼리 문장
		
		+ ' ' + @TEAMSELBEGINSQL + @SUBSELSQL01 + @SUBSELSQL02 + @SUBSELSQL03 + @TEAMSELENDSQL		-- 팀별 집계 Select into 쿼리 문장
		+ ' ' + @TEAMINDEXSQL																		-- 팀별 집계 Index 생성 쿼리 문장
		+ ' ' + @TEAMUPDATESQL01 + ' ' + @TEAMUPDATESQL02 + ' ' + @TEAMUPDATESQL03					-- 팀별 집계 Update 쿼리 문장
		
		+ ' ' + 'select *,''1'' sup_본부,''1'' sup_지사,''1'' sup_지점,''1'' sup_팀 from ('
		+ ' ' + '	select * from #본부 '
		+ ' ' + '	union '
		+ ' ' + '	select * from #지사 '
		+ ' ' + '	union '
		+ ' ' + '	select * from #지점 '
		+ ' ' + '	union '
		+ ' ' + '	select * from #팀 '
		+ ' ' + '	union '
		+ ' ' + '	select * from #회사 '
		+ ' ' + '   union '
		+ ' ' + '	select * from #계약_자동차신계약업로드_자료 where 본부코드 like ''' + @n본부코드 + '%'' and isnull(지사코드,'''') like ''' + @n지사코드 + '%'' and isnull(지점코드,'''') like ''' + @n지점코드 + '%'' and isnull(팀코드,'''') like ''' + @n팀코드 + '%'' '
		+ ' ' + ') AA '
		+ ' ' + 'where 본부코드 is not null '
		+ ' ' + 'order by 순서3, 순서4'															-- 전체 결과 쿼리 문장
	)
END

