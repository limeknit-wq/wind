-- =============================================
-- Author:		오종민
-- Create date: 2016.08.10
-- Description:	보유계약현황(점포별) 조회 - 장기 보험

-- exec P_ContractTotalList_장기보유계약현황점포별_조회 '0000000001', '', '%', '20161101', '20161130'
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractTotalList_장기보유계약현황점포별_조회](
	@점포코드		varchar(10)	= ''
	, @사원코드		varchar(10)	= ''
	, @접수상태		varchar(10)	= ''
	, @조회시작일자	varchar(8)	= ''
	, @조회종료일자	varchar(8)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	select @사원코드		= isnull(@사원코드, '')
	select @접수상태		= isnull(@접수상태, '')
	select @조회시작일자	= isnull(@조회시작일자, '00000000')
	select @조회종료일자	= isnull(@조회종료일자, '99991231')

	declare
		@보험사코드			varchar(10)		= ''
		, @보험사명			varchar(50)		= ''

		, @CREATEBEGINSQL	varchar(max)	= ''
		, @SUBCREATESQL01	varchar(max)	= ''
		, @SUBCREATESQL02	varchar(max)	= ''
		, @CREATEENDSQL		varchar(max)	= ''

		, @INSERTBEGINSQL	varchar(max)	= ''
		, @SUBINSERTSQL01	varchar(max)	= ''
		, @SUBINSERTSQL02	varchar(max)	= ''
		, @INSERTENDSQL		varchar(max)	= ''

		, @SELECTBEGINSQL	varchar(max)	= ''
		, @SUBSELECTSQL01	varchar(max)	= ''
		, @SUBSELECTSQL02	varchar(max)	= ''
		, @SUBSELECTSQL03	varchar(max)	= ''
		, @SELECTENDSQL		varchar(max)	= ''

		, @UPDATESQL		varchar(max)	= ''

		, @ALLSELBEGINSQL	varchar(max)	= ''
		, @ALLSELENDSQL		varchar(max)	= ''

		, @BONBUSELBEGINSQL	varchar(max)	= ''
		, @BONBUSELENDSQL	varchar(max)	= ''
		, @BONBUUPDATESQL	varchar(max)	= ''

		, @JISASELBEGINSQL	varchar(max)	= ''
		, @JISASELENDSQL	varchar(max)	= ''
		, @JISAUPDATESQL	varchar(max)	= ''

		, @JIJUMSELBEGINSQL	varchar(max)	= ''
		, @JIJUMSELENDSQL	varchar(max)	= ''
		, @JIJUMUPDATESQL	varchar(max)	= ''

		, @TEAMSELBEGINSQL	varchar(max)	= ''
		, @TEAMSELENDSQL	varchar(max)	= ''
		, @TEAMUPDATESQL	varchar(max)	= ''

		, @SUBSELSQL01		varchar(max)	= ''
		, @SUBSELSQL02		varchar(max)	= ''
		, @SUBSELSQL03		varchar(max)	= ''

		, @n본부코드		varchar(10)		= ''
		, @n지사코드		varchar(10)		= ''
		, @n지점코드		varchar(10)		= ''
		, @n팀코드			varchar(10)		= ''

	-- 해당 검색한 점포의 본부, 지사, 지점, 팀 각 코드 구하기
	select	@n본부코드		= isnull(본부, '')
			, @n지사코드	= isnull(지사, '')
			, @n지점코드	= isnull(지점, '')
			, @n팀코드		= isnull(팀, '')
	from	점포마스터_시점별v
	where	left(@조회종료일자, 6) between 시작년월 and 종료년월
	and		점포코드 = @점포코드


	create table #계약마스터(
		사원코드		varchar(10)
		, 보험사코드	varchar(10)
		, 납입방법		varchar(10)

		, 보험료		numeric(18, 0)
		, 월납P			numeric(18, 0)
		, 월납환산P		numeric(18, 0)

		, 순서3			numeric(18, 0)
		, 순서4			int
	)

	-- 점포 부분 집계
	select	점포코드, 점포영업유무, 순서3
	into	#점포
	from	F_ORG_TopDown('0000000001')--, left(@조회종료일자, 6))

	-- 사원마스터v 집계
	select	a.본부, a.지사, a.지점, a.팀, a.단축본부명 as 본부명, a.지사명, a.지점명, a.팀명, a.사원코드, a.사원명, a.직책, a.퇴직여부, b.순서3
	into	#사원마스터
	from	사원마스터V as a (nolock)
			inner join #점포 as b
			on a.직상점포 = b.점포코드


	CREATE NONCLUSTERED INDEX idx_#사원마스터 on #사원마스터(사원코드);
 
	select	a.본부, a.지사, a.지점, a.팀, a.본부명, a.지사명, a.지점명, a.팀명, a.사원코드, a.사원명, a.직책, j.재적수, j.특별위촉여부, a.순서3
	into	#사원마스터v	
	from	F_재적기준_사용인코드_전체기준(@조회종료일자) as j
			inner join #사원마스터 as a (nolock)
			on j.사원코드 = a.사원코드
    
	CREATE NONCLUSTERED INDEX idx_#사원마스터v on #사원마스터v(사원코드);

	-- 조직별 재적 집계
	select	본부, 지사, 지점, 팀, 본부명, 지사명, 지점명, 팀명,사원코드, sum(a.재적수) as 재적수, sum(a.특별위촉여부) as 특별위촉재적수
	 into	#조직별재적  -- drop table #조직별재적
	from	#사원마스터v as a 
	group by 본부, 지사, 지점, 팀, 본부명, 지사명, 지점명, 팀명, 사원코드
	 
	CREATE NONCLUSTERED INDEX idx_#조직별재적 on #조직별재적(본부,지사,지점,팀);
	 
	/*
	-- 조직별 재적 집계
	select	본부, 지사, 지점, 팀, 본부명, 지사명, 지점명, 팀명, count(사원코드) as 재적수
	into	#조직별재적
	from	#사원마스터v
	where	퇴직여부 <> 'T'
	group by 본부, 지사, 지점, 팀, 본부명, 지사명, 지점명, 팀명
	*/

	-- 계약 기본 자료 집계
	insert into #계약마스터(사원코드, 보험사코드, 납입방법, 보험료, 월납P, 월납환산P, 순서3, 순서4)
	select	수금사원코드, 보험사코드, isnull(납입주기,'')
			, isnull(원보험료, 0) as 보험료, isnull(월납P, 0) as 월납P, isnull(월납환산P, 0) as 월납환산P
			, 0 as 순서3, 10 as 순서4
	  from	계약마스터_시점별2v as a (nolock)
	-- from	계약마스터2v as a (nolock)
	where	계약일자 between @조회시작일자 and @조회종료일자
	and		접수상태 like @접수상태 + '%'   -- %:접수, S:정산 A:미정산
	and		수금사원코드 like @사원코드 + '%'
	and		(계약구분 = '장기' or isnull(보종코드, '없음') in ('없음','생종','생보','생연','생저','생단','손보','손연','손저','손재','손실','일시','기타','일반'))
	--and 수금사원코드 ='206326'
	-- 현재 사용되는 보험사코드 Cursor 생성
	declare 보험사코드 CURSOR FOR

		select	CD_CODE as 보험사코드, NM_CODE as 보험사명
		from	SY_HRCODE (nolock)
		where	CL_CODE = 'IS01'
		and		CD_CODE not in ( '*','CAR')
		and		YN_USE = 'T'

		union all

		select	CD_CODE as 보험사코드, NM_CODE as 보험사명
		from	SY_HRCODE (nolock)
		where	CL_CODE = 'IS01'
		and		CD_CODE in ('ISR100', 'ISR200') 


  -- select * from #계약마스터 where 사원코드 ='206326'

	OPEN 보험사코드;

	FETCH 보험사코드 INTO @보험사코드, @보험사명

	-- Cursor로 집계된 보험사 만큼 Loop 하여 보험사별 집계용 쿼리를 변수에 할당
	while @@fetch_status <> -1
	begin
		-- 계약 자료 집계용 Table 생성에 사용될 쿼리 문장
		select @SUBCREATESQL01 = @SUBCREATESQL01 + ', ' + @보험사명 + '_건수_합계		int	default 0'
		select @SUBCREATESQL01 = @SUBCREATESQL01 + ', ' + @보험사명 + '_보험료_합계		numeric(18, 0)	default 0.0'
		select @SUBCREATESQL01 = @SUBCREATESQL01 + ', ' + @보험사명 + '_월납_건수		int	default 0'
		select @SUBCREATESQL01 = @SUBCREATESQL01 + ', ' + @보험사명 + '_월납_보험료		numeric(18, 0)	default 0.0'
		select @SUBCREATESQL01 = @SUBCREATESQL01 + ', ' + @보험사명 + '_비월납_건수		int	default 0'
		select @SUBCREATESQL01 = @SUBCREATESQL01 + ', ' + @보험사명 + '_비월납_보험료	numeric(18, 0)	default 0.0'
		select @SUBCREATESQL01 = @SUBCREATESQL01 + ', ' + @보험사명 + '_일시납_건수		int	default 0'
		select @SUBCREATESQL01 = @SUBCREATESQL01 + ', ' + @보험사명 + '_일시납_보험료	numeric(18, 0)	default 0.0'

		-- 계약 자료 집계 Insert에 사용될 쿼리 문장
		select @SUBINSERTSQL01 = @SUBINSERTSQL01 + ', ' + @보험사명 + '_건수_합계, ' + @보험사명 + '_보험료_합계'
		select @SUBINSERTSQL01 = @SUBINSERTSQL01 + ', ' + @보험사명 + '_월납_건수, ' + @보험사명 + '_월납_보험료'
		select @SUBINSERTSQL01 = @SUBINSERTSQL01 + ', ' + @보험사명 + '_비월납_건수, ' + @보험사명 + '_비월납_보험료'
		select @SUBINSERTSQL01 = @SUBINSERTSQL01 + ', ' + @보험사명 + '_일시납_건수, ' + @보험사명 + '_일시납_보험료'

		-- 계약 자료 집계 Insert -> Select에 사용될 쿼리 문장
		if @보험사코드 in ('ISR100', 'ISR200') -- 생보전체, 손보전체
		begin
			select @SUBSELECTSQL03 = @SUBSELECTSQL03 + ', sum(case when left(보험사코드, 4) = ''' + left(@보험사코드, 4) + ''' then 1 else 0 end) as ' + @보험사명 + '_건수_합계'
			select @SUBSELECTSQL03 = @SUBSELECTSQL03 + ', sum(case when left(보험사코드, 4) = ''' + left(@보험사코드, 4) + ''' then 보험료 else 0 end) as ' + @보험사명 + '_보험료_합계'
			select @SUBSELECTSQL03 = @SUBSELECTSQL03 + ', sum(case when left(보험사코드, 4) = ''' + left(@보험사코드, 4) + ''' and isnull(납입방법, '''') in ('''', ''월납'') then 1 else 0 end) as ' + @보험사명 + '_월납_건수'
			select @SUBSELECTSQL03 = @SUBSELECTSQL03 + ', sum(case when left(보험사코드, 4) = ''' + left(@보험사코드, 4) + ''' and isnull(납입방법, '''') in ('''', ''월납'') then 월납P else 0 end) as ' + @보험사명 + '_월납_보험료'
			select @SUBSELECTSQL03 = @SUBSELECTSQL03 + ', sum(case when left(보험사코드, 4) = ''' + left(@보험사코드, 4) + ''' and isnull(납입방법, '''') not in ('''', ''월납'', ''일시납'') then 1 else 0 end) as ' + @보험사명 + '_비월납_건수'
			select @SUBSELECTSQL03 = @SUBSELECTSQL03 + ', sum(case when left(보험사코드, 4) = ''' + left(@보험사코드, 4) + ''' and isnull(납입방법, '''') not in ('''', ''월납'', ''일시납'') then 월납환산P else 0 end) as ' + @보험사명 + '_비월납_보험료'
			select @SUBSELECTSQL03 = @SUBSELECTSQL03 + ', sum(case when left(보험사코드, 4) = ''' + left(@보험사코드, 4) + ''' and 납입방법 = ''일시납'' then 1 else 0 end) as ' + @보험사명 + '_일시납_건수'
			select @SUBSELECTSQL03 = @SUBSELECTSQL03 + ', sum(case when left(보험사코드, 4) = ''' + left(@보험사코드, 4) + ''' and 납입방법 = ''일시납'' then 보험료 else 0 end) as ' + @보험사명 + '_일시납_보험료'
		end -- end of if @보험사코드 in ('ISR100', 'ISR200')
		else -- 생보 및 손보
		begin
			if left(@보험사코드, 4) = 'ISR1' -- 보험사가 생보인 경우
			begin
				select @SUBSELECTSQL01 = @SUBSELECTSQL01 + ', sum(case when 보험사코드 = ''' + @보험사코드 + ''' then 1 else 0 end) as ' + @보험사명 + '_건수_합계'
				select @SUBSELECTSQL01 = @SUBSELECTSQL01 + ', sum(case when 보험사코드 = ''' + @보험사코드 + ''' then 보험료 else 0 end) as ' + @보험사명 + '_보험료_합계'
				select @SUBSELECTSQL01 = @SUBSELECTSQL01 + ', sum(case when 보험사코드 = ''' + @보험사코드 + ''' and isnull(납입방법, '''') in ('''', ''월납'') then 1 else 0 end) as ' + @보험사명 + '_월납_건수'
				select @SUBSELECTSQL01 = @SUBSELECTSQL01 + ', sum(case when 보험사코드 = ''' + @보험사코드 + ''' and isnull(납입방법, '''') in ('''', ''월납'') then 월납P else 0 end) as ' + @보험사명 + '_월납_보험료'
				select @SUBSELECTSQL01 = @SUBSELECTSQL01 + ', sum(case when 보험사코드 = ''' + @보험사코드 + ''' and isnull(납입방법, '''') not in ('''', ''월납'', ''일시납'') then 1 else 0 end) as ' + @보험사명 + '_비월납_건수'
				select @SUBSELECTSQL01 = @SUBSELECTSQL01 + ', sum(case when 보험사코드 = ''' + @보험사코드 + ''' and isnull(납입방법, '''') not in ('''', ''월납'', ''일시납'') then 월납환산P else 0 end) as ' + @보험사명 + '_비월납_보험료'
				select @SUBSELECTSQL01 = @SUBSELECTSQL01 + ', sum(case when 보험사코드 = ''' + @보험사코드 + ''' and 납입방법 = ''일시납'' then 1 else 0 end) as ' + @보험사명 + '_일시납_건수'
				select @SUBSELECTSQL01 = @SUBSELECTSQL01 + ', sum(case when 보험사코드 = ''' + @보험사코드 + ''' and 납입방법 = ''일시납'' then 보험료 else 0 end) as ' + @보험사명 + '_일시납_보험료'
			end -- end of if left(@보험사코드, 4) = 'ISR1'
			else -- 보험사가 손보인 경우
			begin
				select @SUBSELECTSQL02 = @SUBSELECTSQL02 + ', sum(case when 보험사코드 = ''' + @보험사코드 + ''' then 1 else 0 end) as ' + @보험사명 + '_건수_합계'
				select @SUBSELECTSQL02 = @SUBSELECTSQL02 + ', sum(case when 보험사코드 = ''' + @보험사코드 + ''' then 보험료 else 0 end) as ' + @보험사명 + '_보험료_합계'
				select @SUBSELECTSQL02 = @SUBSELECTSQL02 + ', sum(case when 보험사코드 = ''' + @보험사코드 + ''' and isnull(납입방법, '''') in ('''', ''월납'') then 1 else 0 end) as ' + @보험사명 + '_월납_건수'
				select @SUBSELECTSQL02 = @SUBSELECTSQL02 + ', sum(case when 보험사코드 = ''' + @보험사코드 + ''' and isnull(납입방법, '''') in ('''', ''월납'') then 월납P else 0 end) as ' + @보험사명 + '_월납_보험료'
				select @SUBSELECTSQL02 = @SUBSELECTSQL02 + ', sum(case when 보험사코드 = ''' + @보험사코드 + ''' and isnull(납입방법, '''') not in ('''', ''월납'', ''일시납'') then 1 else 0 end) as ' + @보험사명 + '_비월납_건수'
				select @SUBSELECTSQL02 = @SUBSELECTSQL02 + ', sum(case when 보험사코드 = ''' + @보험사코드 + ''' and isnull(납입방법, '''') not in ('''', ''월납'', ''일시납'') then 월납환산P else 0 end) as ' + @보험사명 + '_비월납_보험료'
				select @SUBSELECTSQL02 = @SUBSELECTSQL02 + ', sum(case when 보험사코드 = ''' + @보험사코드 + ''' and 납입방법 = ''일시납'' then 1 else 0 end) as ' + @보험사명 + '_일시납_건수'
				select @SUBSELECTSQL02 = @SUBSELECTSQL02 + ', sum(case when 보험사코드 = ''' + @보험사코드 + ''' and 납입방법 = ''일시납'' then 보험료 else 0 end) as ' + @보험사명 + '_일시납_보험료'
			end -- end of else
		end -- end of else

		-- 회사계, 본부별, 지사별, 지점별, 팀별 집계 Select into 문장에 사용되어질 쿼리
		if @보험사코드 in ('ISR100', 'ISR200') -- 생보전체, 손보전체
		begin
			select @SUBSELSQL03 = @SUBSELSQL03 + ', isnull(sum(' + @보험사명 + '_건수_합계), 0) as ' + @보험사명 + '_건수_합계'
			select @SUBSELSQL03 = @SUBSELSQL03 + ', convert(numeric(18, 0), isnull(sum(' + @보험사명 + '_보험료_합계), 0)) as ' + @보험사명 + '_보험료_합계'
			select @SUBSELSQL03 = @SUBSELSQL03 + ', isnull(sum(' + @보험사명 + '_월납_건수), 0) as ' + @보험사명 + '_월납_건수'
			select @SUBSELSQL03 = @SUBSELSQL03 + ', convert(numeric(18, 0), isnull(sum(' + @보험사명 + '_월납_보험료), 0)) as ' + @보험사명 + '_월납_보험료'
			select @SUBSELSQL03 = @SUBSELSQL03 + ', isnull(sum(' + @보험사명 + '_비월납_건수), 0) as ' + @보험사명 + '_비월납_건수'
			select @SUBSELSQL03 = @SUBSELSQL03 + ', convert(numeric(18, 0), isnull(sum(' + @보험사명 + '_비월납_보험료), 0)) as ' + @보험사명 + '_비월납_보험료'
			select @SUBSELSQL03 = @SUBSELSQL03 + ', isnull(sum(' + @보험사명 + '_일시납_건수), 0) as ' + @보험사명 + '_일시납_건수'
			select @SUBSELSQL03 = @SUBSELSQL03 + ', convert(numeric(18, 0), isnull(sum(' + @보험사명 + '_일시납_보험료), 0)) as ' + @보험사명 + '_일시납_보험료'
		end -- end of if @보험사코드 in ('ISR100', 'ISR200')
		else -- 생보 및 손보
		begin
			if left(@보험사코드, 4) = 'ISR1' -- 보험사가 생보인 경우
			begin
				select @SUBSELSQL01 = @SUBSELSQL01 + ', isnull(sum(' + @보험사명 + '_건수_합계), 0) as ' + @보험사명 + '_건수_합계'
				select @SUBSELSQL01 = @SUBSELSQL01 + ', convert(numeric(18, 0), isnull(sum(' + @보험사명 + '_보험료_합계), 0)) as ' + @보험사명 + '_보험료_합계'
				select @SUBSELSQL01 = @SUBSELSQL01 + ', isnull(sum(' + @보험사명 + '_월납_건수), 0) as ' + @보험사명 + '_월납_건수'
				select @SUBSELSQL01 = @SUBSELSQL01 + ', convert(numeric(18, 0), isnull(sum(' + @보험사명 + '_월납_보험료), 0)) as ' + @보험사명 + '_월납_보험료'
				select @SUBSELSQL01 = @SUBSELSQL01 + ', isnull(sum(' + @보험사명 + '_비월납_건수), 0) as ' + @보험사명 + '_비월납_건수'
				select @SUBSELSQL01 = @SUBSELSQL01 + ', convert(numeric(18, 0), isnull(sum(' + @보험사명 + '_비월납_보험료), 0)) as ' + @보험사명 + '_비월납_보험료'
				select @SUBSELSQL01 = @SUBSELSQL01 + ', isnull(sum(' + @보험사명 + '_일시납_건수), 0) as ' + @보험사명 + '_일시납_건수'
				select @SUBSELSQL01 = @SUBSELSQL01 + ', convert(numeric(18, 0), isnull(sum(' + @보험사명 + '_일시납_보험료), 0)) as ' + @보험사명 + '_일시납_보험료'
			end -- end of if left(@보험사코드, 4) = 'ISR1'
			else -- 보험사가 손보인 경우
			begin
				select @SUBSELSQL02 = @SUBSELSQL02 + ', isnull(sum(' + @보험사명 + '_건수_합계), 0) as ' + @보험사명 + '_건수_합계'
				select @SUBSELSQL02 = @SUBSELSQL02 + ', convert(numeric(18, 0), isnull(sum(' + @보험사명 + '_보험료_합계), 0)) as ' + @보험사명 + '_보험료_합계'
				select @SUBSELSQL02 = @SUBSELSQL02 + ', isnull(sum(' + @보험사명 + '_월납_건수), 0) as ' + @보험사명 + '_월납_건수'
				select @SUBSELSQL02 = @SUBSELSQL02 + ', convert(numeric(18, 0), isnull(sum(' + @보험사명 + '_월납_보험료), 0)) as ' + @보험사명 + '_월납_보험료'
				select @SUBSELSQL02 = @SUBSELSQL02 + ', isnull(sum(' + @보험사명 + '_비월납_건수), 0) as ' + @보험사명 + '_비월납_건수'
				select @SUBSELSQL02 = @SUBSELSQL02 + ', convert(numeric(18, 0), isnull(sum(' + @보험사명 + '_비월납_보험료), 0)) as ' + @보험사명 + '_비월납_보험료'
				select @SUBSELSQL02 = @SUBSELSQL02 + ', isnull(sum(' + @보험사명 + '_일시납_건수), 0) as ' + @보험사명 + '_일시납_건수'
				select @SUBSELSQL02 = @SUBSELSQL02 + ', convert(numeric(18, 0), isnull(sum(' + @보험사명 + '_일시납_보험료), 0)) as ' + @보험사명 + '_일시납_보험료'
			end -- end of else
		end -- end of else

		FETCH 보험사코드 INTO @보험사코드, @보험사명
	end -- end of while @@fetch_status <> -1

	CLOSE 보험사코드;
	deallocate 보험사코드;

	-- 계약 자료 집계용 Table 생성 쿼리 문장(Part 1)
	select @CREATEBEGINSQL		= @CREATEBEGINSQL	+ 'create table #계약마스터_자료('
	select @CREATEBEGINSQL		= @CREATEBEGINSQL	+ '	본부코드				varchar(10)'
	select @CREATEBEGINSQL		= @CREATEBEGINSQL	+ '	, 지사코드				varchar(10)'
	select @CREATEBEGINSQL		= @CREATEBEGINSQL	+ '	, 지점코드				varchar(10)'
	select @CREATEBEGINSQL		= @CREATEBEGINSQL	+ '	, 팀코드				varchar(10)'
	select @CREATEBEGINSQL		= @CREATEBEGINSQL	+ '	, 본부명				varchar(50)'
	select @CREATEBEGINSQL		= @CREATEBEGINSQL	+ '	, 지사명				varchar(50)'
	select @CREATEBEGINSQL		= @CREATEBEGINSQL	+ '	, 지점명				varchar(50)'
	select @CREATEBEGINSQL		= @CREATEBEGINSQL	+ '	, 팀명					varchar(50)'
	select @CREATEBEGINSQL		= @CREATEBEGINSQL	+ '	, 사원코드				varchar(10)'
	select @CREATEBEGINSQL		= @CREATEBEGINSQL	+ '	, 사원명				varchar(50)'

	-- 계약 자료 집계용 Table 생성 쿼리 문장(Part 2)
	select @CREATEENDSQL		= @CREATEENDSQL		+ '	, 전체_건수_합계		int				default 0'
	select @CREATEENDSQL		= @CREATEENDSQL		+ '	, 전체_보험료_합계		numeric(18, 0)	default 0.0'
	select @CREATEENDSQL		= @CREATEENDSQL		+ '	, 전체_월납_건수		int'
	select @CREATEENDSQL		= @CREATEENDSQL		+ '	, 전체_월납_보험료		numeric(18, 0)'
	select @CREATEENDSQL		= @CREATEENDSQL		+ '	, 전체_비월납_건수		int'
	select @CREATEENDSQL		= @CREATEENDSQL		+ '	, 전체_비월납_보험료	numeric(18, 0)'
	select @CREATEENDSQL		= @CREATEENDSQL		+ '	, 전체_일시납_건수		int'
	select @CREATEENDSQL		= @CREATEENDSQL		+ '	, 전체_일시납_보험료	numeric(18, 0)'

	select @CREATEENDSQL		= @CREATEENDSQL		+ '	, 순서3					numeric(18, 0)'
	select @CREATEENDSQL		= @CREATEENDSQL		+ '	, 순서4					int'
	select @CREATEENDSQL		= @CREATEENDSQL		+ ')'

	-- 계약 자료 집계 Insert -> Select 쿼리 문장(Part 1)
	select @INSERTBEGINSQL		= @INSERTBEGINSQL	+ 'insert into #계약마스터_자료(사원코드'

	-- 계약 자료 집계 Insert -> Select 쿼리 문장(Part 2)
	select @INSERTENDSQL		= @INSERTENDSQL		+ ', 전체_건수_합계, 전체_보험료_합계'
	select @INSERTENDSQL		= @INSERTENDSQL		+ ', 전체_월납_건수, 전체_월납_보험료'
	select @INSERTENDSQL		= @INSERTENDSQL		+ ', 전체_비월납_건수, 전체_비월납_보험료'
	select @INSERTENDSQL		= @INSERTENDSQL		+ ', 전체_일시납_건수, 전체_일시납_보험료'
	select @INSERTENDSQL		= @INSERTENDSQL		+ ', 순서3, 순서4'
	select @INSERTENDSQL		= @INSERTENDSQL		+ ')'

	-- 계약 자료 집계 Insert -> Select 쿼리 문장(Part 3)
	select @SELECTBEGINSQL		= @SELECTBEGINSQL	+ ' select	사원코드 '

	-- 계약 자료 집계 Insert -> Select 쿼리 문장(Part 4)
	select @SELECTENDSQL		= @SELECTENDSQL		+ '			, sum(1) as 전체_건수_합계 '
	select @SELECTENDSQL		= @SELECTENDSQL		+ '			, sum(보험료) as 전체_보험료_합계 '
	select @SELECTENDSQL		= @SELECTENDSQL		+ '			, sum(case when isnull(납입방법, '''') in ('''', ''월납'') then 1 else 0 end) as 전체_월납_건수 '
	select @SELECTENDSQL		= @SELECTENDSQL		+ '			, sum(case when isnull(납입방법, '''') in ('''', ''월납'') then 월납P else 0 end) as 전체_월납_보험료 '
	select @SELECTENDSQL		= @SELECTENDSQL		+ '			, sum(case when isnull(납입방법, '''') not in ('''', ''월납'', ''일시납'') then 1 else 0 end) as 전체_비월납_건수 '
	select @SELECTENDSQL		= @SELECTENDSQL		+ '			, sum(case when isnull(납입방법, '''') not in ('''', ''월납'', ''일시납'') then 월납환산P else 0 end) as 전체_비월납_보험료 '
	select @SELECTENDSQL		= @SELECTENDSQL		+ '			, sum(case when 납입방법 = ''일시납'' then 1 else 0 end) as 전체_일시납_건수 '
	select @SELECTENDSQL		= @SELECTENDSQL		+ '			, sum(case when 납입방법 = ''일시납'' then 보험료 else 0 end) as 전체_일시납_보험료 '

	select @SELECTENDSQL		= @SELECTENDSQL		+ '			, 순서3, 순서4 '
	select @SELECTENDSQL		= @SELECTENDSQL		+ ' from	#계약마스터 '
	select @SELECTENDSQL		= @SELECTENDSQL		+ ' group by 사원코드, 순서3, 순서4 '

	-- 계약 자료에 조직코드 및 조직명, 사원명 Update 쿼리 문장
	select @UPDATESQL			= @UPDATESQL		+ ' update	a '
	select @UPDATESQL			= @UPDATESQL		+ ' set		본부코드	= b.본부 '
	select @UPDATESQL			= @UPDATESQL		+ '			, 지사코드	= b.지사 '
	select @UPDATESQL			= @UPDATESQL		+ '			, 지점코드	= b.지점 '
	select @UPDATESQL			= @UPDATESQL		+ '			, 팀코드	= b.팀 '
	select @UPDATESQL			= @UPDATESQL		+ '			, 본부명	= b.본부명 '
	select @UPDATESQL			= @UPDATESQL		+ '			, 지사명	= b.지사명 '
	select @UPDATESQL			= @UPDATESQL		+ '			, 지점명	= b.지점명 '
	select @UPDATESQL			= @UPDATESQL		+ '			, 팀명		= b.팀명 '
	select @UPDATESQL			= @UPDATESQL		+ '			, 사원명	= b.사원명 '
	select @UPDATESQL			= @UPDATESQL		+ '			, 순서3		= b.순서3 '
	select @UPDATESQL			= @UPDATESQL		+ ' from	#계약마스터_자료 as a '
	select @UPDATESQL			= @UPDATESQL		+ '			inner join #사원마스터 as b '
	select @UPDATESQL			= @UPDATESQL		+ '			on a.사원코드 = b.사원코드 '


	-- 회사계 집계 Select into 쿼리 문장(Part 1)
	select @ALLSELBEGINSQL		= @ALLSELBEGINSQL	+ ' select	'''' as 본부코드, '''' as 지사코드, '''' as 지점코드, '''' as 팀코드 '
	select @ALLSELBEGINSQL		= @ALLSELBEGINSQL	+ '			, ''회사계'' as 본부명, '''' as 지사명, '''' as 지점명, '''' as 팀명, '''' as 사원코드, '''' as 사원명 '
	
	-- 회사계 집계 Select into 쿼리 문장(Part 2)
	select @ALLSELENDSQL		= @ALLSELENDSQL		+ '			, isnull(sum(전체_건수_합계), 0) as 전체_건수_합계'
	select @ALLSELENDSQL		= @ALLSELENDSQL		+ '			, convert(numeric(18, 0), isnull(sum(전체_보험료_합계), 0)) as 전체_보험료_합계'
	select @ALLSELENDSQL		= @ALLSELENDSQL		+ '			, isnull(sum(전체_월납_건수), 0) as 전체_월납_건수'
	select @ALLSELENDSQL		= @ALLSELENDSQL		+ '			, convert(numeric(18, 0), isnull(sum(전체_월납_보험료), 0)) as 전체_월납_보험료'
	select @ALLSELENDSQL		= @ALLSELENDSQL		+ '			, isnull(sum(전체_비월납_건수), 0) as 전체_비월납_건수'
	select @ALLSELENDSQL		= @ALLSELENDSQL		+ '			, convert(numeric(18, 0), isnull(sum(전체_비월납_보험료), 0)) as 전체_비월납_보험료'
	select @ALLSELENDSQL		= @ALLSELENDSQL		+ '			, isnull(sum(전체_일시납_건수), 0) as 전체_일시납_건수'
	select @ALLSELENDSQL		= @ALLSELENDSQL		+ '			, convert(numeric(18, 0), isnull(sum(전체_일시납_보험료), 0)) as 전체_일시납_보험료'

	select @ALLSELENDSQL		= @ALLSELENDSQL		+ '			, convert(numeric(18, 0), 0) as 순서3, 0 as 순서4 '
	select @ALLSELENDSQL		= @ALLSELENDSQL		+ ' into	#회사 '
	select @ALLSELENDSQL		= @ALLSELENDSQL		+ ' from	#계약마스터_자료 '


	-- 본부별 집계 Select into 쿼리 문장(Part 1)
	select @BONBUSELBEGINSQL	= @BONBUSELBEGINSQL	+ ' select	본부코드, '''' as 지사코드, '''' as 지점코드, '''' as 팀코드 '
	select @BONBUSELBEGINSQL	= @BONBUSELBEGINSQL	+ '			, 본부명, '''' as 지사명, '''' as 지점명, '''' as 팀명, '''' as 사원코드, '''' as 사원명 '

	-- 본부별 집계 Select into 쿼리 문장(Part 2)
	select @BONBUSELENDSQL		= @BONBUSELENDSQL	+ '			, isnull(sum(전체_건수_합계), 0) as 전체_건수_합계'
	select @BONBUSELENDSQL		= @BONBUSELENDSQL	+ '			, convert(numeric(18, 0), isnull(sum(전체_보험료_합계), 0)) as 전체_보험료_합계'
	select @BONBUSELENDSQL		= @BONBUSELENDSQL	+ '			, isnull(sum(전체_월납_건수), 0) as 전체_월납_건수'
	select @BONBUSELENDSQL		= @BONBUSELENDSQL	+ '			, convert(numeric(18, 0), isnull(sum(전체_월납_보험료), 0)) as 전체_월납_보험료'
	select @BONBUSELENDSQL		= @BONBUSELENDSQL	+ '			, isnull(sum(전체_비월납_건수), 0) as 전체_비월납_건수'
	select @BONBUSELENDSQL		= @BONBUSELENDSQL	+ '			, convert(numeric(18, 0), isnull(sum(전체_비월납_보험료), 0)) as 전체_비월납_보험료'
	select @BONBUSELENDSQL		= @BONBUSELENDSQL	+ '			, isnull(sum(전체_일시납_건수), 0) as 전체_일시납_건수'
	select @BONBUSELENDSQL		= @BONBUSELENDSQL	+ '			, convert(numeric(18, 0), isnull(sum(전체_일시납_보험료), 0)) as 전체_일시납_보험료'

	select @BONBUSELENDSQL		= @BONBUSELENDSQL	+ '			, convert(numeric(18, 0), 0) as 순서3, 1 as 순서4 '
	select @BONBUSELENDSQL		= @BONBUSELENDSQL	+ ' into	#본부 '
	select @BONBUSELENDSQL		= @BONBUSELENDSQL	+ ' from	#계약마스터_자료 '
	select @BONBUSELENDSQL		= @BONBUSELENDSQL	+ ' where	본부코드 like ''' + @n본부코드 + '%'' '
	select @BONBUSELENDSQL		= @BONBUSELENDSQL	+ ' group by 본부코드, 본부명 '

	-- 본부별 집계 Update 쿼리 문장
	select @BONBUUPDATESQL		= @BONBUUPDATESQL	+ ' update	a '
	select @BONBUUPDATESQL		= @BONBUUPDATESQL	+ ' set		순서3 = b.순서3 '
	select @BONBUUPDATESQL		= @BONBUUPDATESQL	+ ' from	#본부 a '
	select @BONBUUPDATESQL		= @BONBUUPDATESQL	+ '			inner join #점포 as b '
	select @BONBUUPDATESQL		= @BONBUUPDATESQL	+ '			on a.본부코드 = b.점포코드 '


	-- 지사별 집계 Select into 쿼리 문장(Part 1)
	select @JISASELBEGINSQL		= @JISASELBEGINSQL	+ ' select	본부코드, 지사코드, '''' as 지점코드, '''' as 팀코드 '
	select @JISASELBEGINSQL		= @JISASELBEGINSQL	+ '			, 본부명, 지사명, '''' as 지점명, '''' as 팀명, '''' as 사원코드, '''' as 사원명 '

	-- 지사별 집계 Select into 쿼리 문장(Part 2)
	select @JISASELENDSQL		= @JISASELENDSQL	+ '			, isnull(sum(전체_건수_합계), 0) as 전체_건수_합계'
	select @JISASELENDSQL		= @JISASELENDSQL	+ '			, convert(numeric(18, 0), isnull(sum(전체_보험료_합계), 0)) as 전체_보험료_합계'
	select @JISASELENDSQL		= @JISASELENDSQL	+ '			, isnull(sum(전체_월납_건수), 0) as 전체_월납_건수'
	select @JISASELENDSQL		= @JISASELENDSQL	+ '			, convert(numeric(18, 0), isnull(sum(전체_월납_보험료), 0)) as 전체_월납_보험료'
	select @JISASELENDSQL		= @JISASELENDSQL	+ '			, isnull(sum(전체_비월납_건수), 0) as 전체_비월납_건수'
	select @JISASELENDSQL		= @JISASELENDSQL	+ '			, convert(numeric(18, 0), isnull(sum(전체_비월납_보험료), 0)) as 전체_비월납_보험료'
	select @JISASELENDSQL		= @JISASELENDSQL	+ '			, isnull(sum(전체_일시납_건수), 0) as 전체_일시납_건수'
	select @JISASELENDSQL		= @JISASELENDSQL	+ '			, convert(numeric(18, 0), isnull(sum(전체_일시납_보험료), 0)) as 전체_일시납_보험료'

	select @JISASELENDSQL		= @JISASELENDSQL	+ '			, convert(numeric(18, 0), 0) as 순서3, 2 as 순서4 '
	select @JISASELENDSQL		= @JISASELENDSQL	+ ' into	#지사 '
	select @JISASELENDSQL		= @JISASELENDSQL	+ ' from	#계약마스터_자료 '
	select @JISASELENDSQL		= @JISASELENDSQL	+ ' where	본부코드 like ''' + @n본부코드 + '%'' '
	select @JISASELENDSQL		= @JISASELENDSQL	+ ' and		지사코드 like ''' + @n지사코드 + '%'' '
	select @JISASELENDSQL		= @JISASELENDSQL	+ ' group by 본부코드, 본부명, 지사코드, 지사명 '

	-- 지사별 집계 Update 쿼리 문장
	select @JISAUPDATESQL		= @JISAUPDATESQL	+ ' update	a '
	select @JISAUPDATESQL		= @JISAUPDATESQL	+ ' set		순서3 = b.순서3 '
	select @JISAUPDATESQL		= @JISAUPDATESQL	+ ' from	#지사 a '
	select @JISAUPDATESQL		= @JISAUPDATESQL	+ '			inner join #점포 as b '
	select @JISAUPDATESQL		= @JISAUPDATESQL	+ '			on a.지사코드 = b.점포코드 '


	-- 지점별 집계 Select into 쿼리 문장(Part 1)
	select @JIJUMSELBEGINSQL	= @JIJUMSELBEGINSQL	+ ' select	본부코드, 지사코드, 지점코드, '''' as 팀코드 '
	select @JIJUMSELBEGINSQL	= @JIJUMSELBEGINSQL	+ '			, 본부명, 지사명, 지점명, '''' as 팀명, '''' as 사원코드, '''' as 사원명 '

	-- 지점별 집계 Select into 쿼리 문장(Part 2)
	select @JIJUMSELENDSQL		= @JIJUMSELENDSQL	+ '			, isnull(sum(전체_건수_합계), 0) as 전체_건수_합계'
	select @JIJUMSELENDSQL		= @JIJUMSELENDSQL	+ '			, convert(numeric(18, 0), isnull(sum(전체_보험료_합계), 0)) as 전체_보험료_합계'
	select @JIJUMSELENDSQL		= @JIJUMSELENDSQL	+ '			, isnull(sum(전체_월납_건수), 0) as 전체_월납_건수'
	select @JIJUMSELENDSQL		= @JIJUMSELENDSQL	+ '			, convert(numeric(18, 0), isnull(sum(전체_월납_보험료), 0)) as 전체_월납_보험료'
	select @JIJUMSELENDSQL		= @JIJUMSELENDSQL	+ '			, isnull(sum(전체_비월납_건수), 0) as 전체_비월납_건수'
	select @JIJUMSELENDSQL		= @JIJUMSELENDSQL	+ '			, convert(numeric(18, 0), isnull(sum(전체_비월납_보험료), 0)) as 전체_비월납_보험료'
	select @JIJUMSELENDSQL		= @JIJUMSELENDSQL	+ '			, isnull(sum(전체_일시납_건수), 0) as 전체_일시납_건수'
	select @JIJUMSELENDSQL		= @JIJUMSELENDSQL	+ '			, convert(numeric(18, 0), isnull(sum(전체_일시납_보험료), 0)) as 전체_일시납_보험료'

	select @JIJUMSELENDSQL		= @JIJUMSELENDSQL	+ '			, convert(numeric(18, 0), 0) as 순서3, 3 as 순서4 '
	select @JIJUMSELENDSQL		= @JIJUMSELENDSQL	+ ' into	#지점 '
	select @JIJUMSELENDSQL		= @JIJUMSELENDSQL	+ ' from	#계약마스터_자료 '
	select @JIJUMSELENDSQL		= @JIJUMSELENDSQL	+ ' where	본부코드 like ''' + @n본부코드 + '%'' '
	select @JIJUMSELENDSQL		= @JIJUMSELENDSQL	+ ' and		지사코드 like ''' + @n지사코드 + '%'' '
	select @JIJUMSELENDSQL		= @JIJUMSELENDSQL	+ ' and		지점코드 like ''' + @n지점코드 + '%'' '
	select @JIJUMSELENDSQL		= @JIJUMSELENDSQL	+ ' group by 본부코드, 본부명, 지사코드, 지사명, 지점코드, 지점명 '

	-- 지점별 집계 Update 쿼리 문장
	select @JIJUMUPDATESQL		= @JIJUMUPDATESQL	+ ' update	a '
	select @JIJUMUPDATESQL		= @JIJUMUPDATESQL	+ ' set		순서3 = b.순서3 '
	select @JIJUMUPDATESQL		= @JIJUMUPDATESQL	+ ' from	#지점 a '
	select @JIJUMUPDATESQL		= @JIJUMUPDATESQL	+ '			inner join #점포 as b '
	select @JIJUMUPDATESQL		= @JIJUMUPDATESQL	+ '			on a.지점코드 = b.점포코드 '


	-- 팀별 집계 Select into 쿼리 문장(Part 1)
	select @TEAMSELBEGINSQL		= @TEAMSELBEGINSQL	+ ' select	본부코드, 지사코드, 지점코드, 팀코드 '
	select @TEAMSELBEGINSQL		= @TEAMSELBEGINSQL	+ '			, 본부명, 지사명, 지점명, 팀명, '''' as 사원코드, '''' as 사원명 '

	-- 팀별 집계 Select into 쿼리 문장(Part 2)
	select @TEAMSELENDSQL		= @TEAMSELENDSQL	+ '			, isnull(sum(전체_건수_합계), 0) as 전체_건수_합계'
	select @TEAMSELENDSQL		= @TEAMSELENDSQL	+ '			, convert(numeric(18, 0), isnull(sum(전체_보험료_합계), 0)) as 전체_보험료_합계'
	select @TEAMSELENDSQL		= @TEAMSELENDSQL	+ '			, isnull(sum(전체_월납_건수), 0) as 전체_월납_건수'
	select @TEAMSELENDSQL		= @TEAMSELENDSQL	+ '			, convert(numeric(18, 0), isnull(sum(전체_월납_보험료), 0)) as 전체_월납_보험료'
	select @TEAMSELENDSQL		= @TEAMSELENDSQL	+ '			, isnull(sum(전체_비월납_건수), 0) as 전체_비월납_건수'
	select @TEAMSELENDSQL		= @TEAMSELENDSQL	+ '			, convert(numeric(18, 0), isnull(sum(전체_비월납_보험료), 0)) as 전체_비월납_보험료'
	select @TEAMSELENDSQL		= @TEAMSELENDSQL	+ '			, isnull(sum(전체_일시납_건수), 0) as 전체_일시납_건수'
	select @TEAMSELENDSQL		= @TEAMSELENDSQL	+ '			, convert(numeric(18, 0), isnull(sum(전체_일시납_보험료), 0)) as 전체_일시납_보험료'

	select @TEAMSELENDSQL		= @TEAMSELENDSQL	+ '			, convert(numeric(18, 0), 0) as 순서3, 4 as 순서4 '
	select @TEAMSELENDSQL		= @TEAMSELENDSQL	+ ' into	#팀 '
	select @TEAMSELENDSQL		= @TEAMSELENDSQL	+ ' from	#계약마스터_자료 '
	select @TEAMSELENDSQL		= @TEAMSELENDSQL	+ ' where	본부코드 like ''' + @n본부코드 + '%'' '
	select @TEAMSELENDSQL		= @TEAMSELENDSQL	+ ' and		지사코드 like ''' + @n지사코드 + '%'' '
	select @TEAMSELENDSQL		= @TEAMSELENDSQL	+ ' and		지점코드 like ''' + @n지점코드 + '%'' '
	select @TEAMSELENDSQL		= @TEAMSELENDSQL	+ ' and		팀코드 like ''' + @n팀코드 + '%'' '
	select @TEAMSELENDSQL		= @TEAMSELENDSQL	+ ' group by 본부코드, 본부명, 지사코드, 지사명, 지점코드, 지점명, 팀코드, 팀명 '

	-- 팀별 집계 Update 쿼리 문장
	select @TEAMUPDATESQL		= @TEAMUPDATESQL	+ ' update	a '
	select @TEAMUPDATESQL		= @TEAMUPDATESQL	+ ' set		순서3 = b.순서3 '
	select @TEAMUPDATESQL		= @TEAMUPDATESQL	+ ' from	#팀 a '
	select @TEAMUPDATESQL		= @TEAMUPDATESQL	+ '			inner join #점포 as b '
	select @TEAMUPDATESQL		= @TEAMUPDATESQL	+ '			on a.팀코드 = b.점포코드 '


	-- 변수에 담은 전체 쿼리 한 번에 실행
	exec(
		@CREATEBEGINSQL + @SUBCREATESQL01 + @CREATEENDSQL												-- 계약 자료 집계용 Table 생성 쿼리 문장

		+ ' ' + @INSERTBEGINSQL + @SUBINSERTSQL01 + @INSERTENDSQL
		+ @SELECTBEGINSQL + @SUBSELECTSQL01 + @SUBSELECTSQL02 + @SUBSELECTSQL03 + @SELECTENDSQL			-- 계약 자료 집계 Insert -> Select 쿼리 문장
		+ ' ' + @UPDATESQL																				-- 계약 자료에 조직코드 및 조직명, 사원명 Update 쿼리 문장

		+ ' ' + @ALLSELBEGINSQL + @SUBSELSQL01 + @SUBSELSQL02 + @SUBSELSQL03 + @ALLSELENDSQL			-- 회사계 집계 Select into 쿼리 문장

		+ ' ' + @BONBUSELBEGINSQL + @SUBSELSQL01 + @SUBSELSQL02 + @SUBSELSQL03 + @BONBUSELENDSQL		-- 본부별 집계 Select into 쿼리 문장
		+ ' ' + @BONBUUPDATESQL																			-- 본부별 집계 Update 쿼리 문장

		+ ' ' + @JISASELBEGINSQL + @SUBSELSQL01 + @SUBSELSQL02 + @SUBSELSQL03 + @JISASELENDSQL			-- 지사별 집계 Select into 쿼리 문장
		+ ' ' + @JISAUPDATESQL																			-- 지사별 집계 Update 쿼리 문장

		+ ' ' + @JIJUMSELBEGINSQL + @SUBSELSQL01 + @SUBSELSQL02 + @SUBSELSQL03 + @JIJUMSELENDSQL		-- 지점별 집계 Select into 쿼리 문장
		+ ' ' + @JIJUMUPDATESQL																			-- 지점별 집계 Update 쿼리 문장

		+ ' ' + @TEAMSELBEGINSQL + @SUBSELSQL01 + @SUBSELSQL02 + @SUBSELSQL03 + @TEAMSELENDSQL			-- 팀별 집계 Select into 쿼리 문장
		+ ' ' + @TEAMUPDATESQL																			-- 팀별 집계 Update 쿼리 문장
		
		+ ' ' + 'select * from ('
		+ ' ' + '	select * from #계약마스터_자료 where 본부코드 like ''' + @n본부코드 + '%'' and 지사코드 like ''' + @n지사코드 + '%'' and 지점코드 like ''' + @n지점코드 + '%'' and 팀코드 like ''' + @n팀코드 + '%'' '
		+ ' ' + '	union '
		+ ' ' + '	select * from #본부 '
		+ ' ' + '	union '
		+ ' ' + '	select * from #지사 '
		+ ' ' + '	union '
		+ ' ' + '	select * from #지점 '
		+ ' ' + '	union '
		+ ' ' + '	select * from #팀 '
		+ ' ' + '	union '
		+ ' ' + '	select * from #회사 '
		+ ' ' + ') AA '
		+ ' ' + 'order by 순서3, 순서4'																	-- 전체 결과 쿼리 문장
	)
END

