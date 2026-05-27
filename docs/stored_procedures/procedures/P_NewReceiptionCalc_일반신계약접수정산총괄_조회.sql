-- =============================================
-- Author:		오종민
-- Create date: 2016.05.31
-- Description:	신계약 접수정산(총괄), 보험사별 - 일반 보험

-- exec P_NewReceiptionCalc_일반신계약접수정산총괄_조회 '0000000001', '20171201', '20171212'
-- =============================================
CREATE PROCEDURE [dbo].[P_NewReceiptionCalc_일반신계약접수정산총괄_조회](
	@점포코드		varchar(10) = ''
	, @계약시작일자	varchar(8)	= ''
	, @계약종료일자	varchar(8)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@CREATESQL01		varchar(max)	= ''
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

		, @UPDATESQL		varchar(max)	= ''
		, @UPDATESQL01		varchar(max)	= ''
		, @UPDATESQL01_1	varchar(max)	= ''
		, @UPDATESQL02		varchar(max)	= ''
		, @UPDATESQL02_1	varchar(max)	= ''
		, @UPDATESQL02_2	varchar(max)	= ''
		, @UPDATESQL03		varchar(max)	= ''
		, @UPDATESQL03_1	varchar(max)	= ''
		, @UPDATESQL03_2	varchar(max)	= ''
		, @UPDATESQL04		varchar(max)	= ''
		, @UPDATESQL04_1	varchar(max)	= ''
		, @UPDATESQL04_2	varchar(max)	= ''
		, @UPDATESQL05		varchar(max)	= ''
		, @UPDATESQL05_1	varchar(max)	= ''
		, @UPDATESQL05_2	varchar(max)	= ''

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

		, @n본부코드		varchar(10)		= ''
		, @n지사코드		varchar(10)		= ''
		, @n지점코드		varchar(10)		= ''
		, @n팀코드			varchar(10)		= ''

	select @계약시작일자 = isnull(@계약시작일자, '00000000')
	select @계약종료일자 = isnull(@계약종료일자, '99991231')

	-- 해당 검색한 점포의 본부, 지사, 지점, 팀 각 코드 구하기
	select	@n본부코드		= isnull(본부, '')
			, @n지사코드	= isnull(지사, '')
			, @n지점코드	= isnull(지점, '')
			, @n팀코드		= isnull(팀, '')
	from	점포마스터_시점별v
	where	점포코드 = @점포코드
	and		left(@계약종료일자, 6) between 시작년월 and 종료년월


	create table #계약_일반계약업로드(
		본부코드		varchar(10)
		, 지사코드		varchar(10)
		, 지점코드		varchar(10)
		, 팀코드		varchar(10)

		, 본부명		varchar(50)
		, 지사명		varchar(50)
		, 지점명		varchar(50)
		, 팀명			varchar(50)

		, 보험사코드	varchar(10)
		, 보험사명		varchar(50)
		, 보험료		numeric(18, 0)
		, 모집사원코드	varchar(10)

		, 순서3			numeric(18, 0)
		, 순서4			int
	)


	-- 점포 부분 집계
	select	점포코드, 점포영업유무, 순서3
	into	#점포
	from	F_ORG_TopDown('0000000001') --, left(@계약종료일자,6))


	-- 사원마스터v 집계
	select	a.본부, a.지사, a.지점, a.팀, a.단축본부명 as 본부명, a.지사명, a.지점명, a.팀명, a.사원코드, a.사원명, a.퇴직여부, b.순서3
	into	#사원마스터
	from	사원마스터V as a (nolock)		--사원마스터_시점별v
			inner join #점포 as b on a.직상점포코드 = b.점포코드   
	CREATE NONCLUSTERED INDEX idx_#사원마스터 on #사원마스터(사원코드);


	  

/*
	select	a.본부, a.지사, a.지점, a.팀, a.본부명, a.지사명, a.지점명, a.팀명, a.사원코드, a.사원명, a.순서3
	into	#사원마스터v	
	from	F_재적기준_사용인코드_전체기준(@계약종료일자) as j
			inner join #사원마스터 as a
			on j.사원코드 = a.사원코드

	-- 조직별 재적 집계
	select	본부, 지사, 지점, 팀, 본부명, 지사명, 지점명, 팀명, count(사원코드) as 재적수
	into	#조직별재적
	from	#사원마스터v
	group by 본부, 지사, 지점, 팀, 본부명, 지사명, 지점명, 팀명

	*/
	-- 계약업로드 기본 자료 집계
	insert into #계약_일반계약업로드(본부코드, 지사코드, 지점코드, 팀코드
				, 본부명, 지사명, 지점명, 팀명
				, 보험사코드, 보험사명, 보험료, 모집사원코드
				, 순서3, 순서4)
	select	isnull(본부,'')  as 본부코드, isnull(지사,'') as 지사코드, isnull(지점,'') as 지점코드, isnull(팀,'') as 팀코드
			, isnull(본부명,'') 본부명, isnull(지사명,'') 지사명, isnull(지점명,'') 지점명, isnull(팀명,'') 팀명
			, 보험사코드, 보험사명, isnull(원보험료, 0) as 보험료, 모집인사원코드
			, 0 as 순서3, 10 as 순서4
	from	계약_일반계약업로드_시점별조직V
	where	영수일자 between @계약시작일자 and @계약종료일자
	 -- and   ISNULL(모집인사원코드,'') <> ''			--모집인사원코드 is not null
	order by 순서3


	-- 현재 사용되는 보험사코드 Cursor 생성
	declare 보험사코드 CURSOR FOR

		select	CD_CODE as 보험사코드, NM_CODE as 보험사명
		from	SY_HRCODE (nolock)
		where	CL_CODE = 'IS01'
		and		CD_CODE like 'ISR2%'
		and		YN_USE = 'T'

		union all

		select	CD_CODE as 보험사코드, NM_CODE as 보험사명
		from	SY_HRCODE (nolock)
		where	CL_CODE = 'IS01'
		and		CD_CODE = 'ISR200'

	OPEN 보험사코드;

	FETCH 보험사코드 INTO @보험사코드, @보험사명

	-- Cursor로 집계된 보험사 만큼 Loop 하여 보험사별 집계용 쿼리를 변수에 할당
	while @@fetch_status <> -1
	begin
		-- 계약업로드 자료 집계용 Table 생성에 사용될 쿼리 문장
		select @SUBCREATESQL01 = @SUBCREATESQL01 + ', ' + @보험사명 + '_건수		numeric(18, 0)	default 0.0'
		select @SUBCREATESQL01 = @SUBCREATESQL01 + ', ' + @보험사명 + '_보험료		numeric(18, 0)	default 0.0'

		-- 계약 업로드 자료 집계 Insert에 사용될 쿼리 문장
		select @SUBINSERTSQL01 = @SUBINSERTSQL01 + ', ' + @보험사명 + '_건수, ' + @보험사명 + '_보험료'

		-- 계약 업로드 자료 집계 Insert -> Select에 사용될 쿼리 문장
		if @보험사코드 in ('ISR200') -- 생보전체, 손보전체
		begin
			select @SUBSELECTSQL03 = @SUBSELECTSQL03 + ', sum(case when left(보험사코드, 4) = ''' + left(@보험사코드, 4) + ''' then 1 else 0 end) as ' + @보험사명 + '_건수'
			select @SUBSELECTSQL03 = @SUBSELECTSQL03 + ', sum(case when left(보험사코드, 4) = ''' + left(@보험사코드, 4) + ''' then 보험료 else 0 end) as ' + @보험사명 + '_보험료'
		end -- end of if @보험사코드 in ('ISR200')
		else -- 생보 및 손보
		begin
			if left(@보험사코드, 4) = 'ISR2' -- 보험사가 손보인 경우
			begin
				select @SUBSELECTSQL01 = @SUBSELECTSQL01 + ', sum(case when 보험사코드 = ''' + @보험사코드 + ''' then 1 else 0 end) as ' + @보험사명 + '_건수'
				select @SUBSELECTSQL01 = @SUBSELECTSQL01 + ', sum(case when 보험사코드 = ''' + @보험사코드 + ''' then 보험료 else 0 end) as ' + @보험사명 + '_보험료'
			end -- end of if left(@보험사코드, 4) = 'ISR2'
		end -- end of else

		-- 회사계, 본부별, 지사별, 지점별, 팀별 집계 Select into 문장에 사용되어질 쿼리
		if @보험사코드 in ('ISR200') -- 생보전체, 손보전체
		begin
			select @SUBSELSQL03 = @SUBSELSQL03 + ', isnull(sum(' + @보험사명 + '_건수), 0) as ' + @보험사명 + '_건수'
			select @SUBSELSQL03 = @SUBSELSQL03 + ', convert(numeric(18, 0), isnull(sum(' + @보험사명 + '_보험료), 0)) as ' + @보험사명 + '_보험료'
		end -- end of if @보험사코드 in ('ISR100', 'ISR200')
		else -- 생보 및 손보
		begin
			if left(@보험사코드, 4) = 'ISR2' -- 보험사가 손보인 경우
			begin
				select @SUBSELSQL01 = @SUBSELSQL01 + ', isnull(sum(' + @보험사명 + '_건수), 0) as ' + @보험사명 + '_건수'
				select @SUBSELSQL01 = @SUBSELSQL01 + ', convert(numeric(18, 0), isnull(sum(' + @보험사명 + '_보험료), 0)) as ' + @보험사명 + '_보험료'
			end -- end of if left(@보험사코드, 4) = 'ISR2'
		end -- end of else

		FETCH 보험사코드 INTO @보험사코드, @보험사명
	end -- end of while @@fetch_status <> -1

	CLOSE 보험사코드;
	deallocate 보험사코드;


	-- 계약업로드 자료 집계용 Table 생성 쿼리 문장(Part 1)
	select @CREATESQL01 = @CREATESQL01 + 'create table #계약_일반계약업로드_자료('
	select @CREATESQL01 = @CREATESQL01 + '	본부코드			varchar(10)'
	select @CREATESQL01 = @CREATESQL01 + '	, 지사코드			varchar(10)'
	select @CREATESQL01 = @CREATESQL01 + '	, 지점코드			varchar(10)'
	select @CREATESQL01 = @CREATESQL01 + '	, 팀코드			varchar(10)'
	select @CREATESQL01 = @CREATESQL01 + '	, 본부명			varchar(50)'
	select @CREATESQL01 = @CREATESQL01 + '	, 지사명			varchar(50)'
	select @CREATESQL01 = @CREATESQL01 + '	, 지점명			varchar(50)'
	select @CREATESQL01 = @CREATESQL01 + '	, 팀명				varchar(50)'
	select @CREATESQL01 = @CREATESQL01 + '	, 사원코드			varchar(10)'

	select @CREATESQL01 = @CREATESQL01 + '	, 재적				int'
	select @CREATESQL01 = @CREATESQL01 + '	, 실적전체인원		int'

	-- 계약업로드 자료 집계용 Table 생성 쿼리 문장(Part 2)
	select @CREATESQL02 = @CREATESQL02 + '	, 전체_건수			int'
	select @CREATESQL02 = @CREATESQL02 + '	, 전체_보험료		numeric(18, 0)'
	select @CREATESQL02 = @CREATESQL02 + '	, 순서3				numeric(18, 0)'
	select @CREATESQL02 = @CREATESQL02 + '	, 순서4				int'
	select @CREATESQL02 = @CREATESQL02 + ')'

	
	-- 계약 업로드 자료 집계 Insert -> Select 쿼리 문장(Part 1)
	select @INSERTSQL01 = @INSERTSQL01 + 'insert into #계약_일반계약업로드_자료(본부코드, 지사코드, 지점코드, 팀코드, 본부명, 지사명, 지점명, 팀명, 사원코드'
	select @INSERTSQL02 = @INSERTSQL02 + ', 전체_건수, 전체_보험료'

	-- 계약 업로드 자료 집계 Insert -> Select 쿼리 문장(Part 2)
	select @INSERTSQL02 = @INSERTSQL02 + ', 순서3, 순서4'
	select @INSERTSQL02 = @INSERTSQL02 + ')'

	-- 계약 업로드 자료 집계 Insert -> Select 쿼리 문장(Part 3)
	select @SELECTSQL01 = @SELECTSQL01 + ' select	'''' as 본부코드, '''' as 지사코드, '''' as 지점코드, '''' as 팀코드 '
	select @SELECTSQL01 = @SELECTSQL01 + '			, '''' as 본부명, '''' as 지사명, '''' as 지점명, '''' as 팀명, 모집사원코드 as 사원코드 '

	-- 계약 업로드 자료 집계 Insert -> Select 쿼리 문장(Part 4)
	select @SELECTSQL02 = @SELECTSQL02 + '			, count(보험사코드) as 전체_건수 '
	select @SELECTSQL02 = @SELECTSQL02 + '			, isnull(sum(보험료), 0) as 전체_보험료 '
	select @SELECTSQL02 = @SELECTSQL02 + '			, 순서3, 순서4 '
	select @SELECTSQL02 = @SELECTSQL02 + ' from		#계약_일반계약업로드 '
	select @SELECTSQL02 = @SELECTSQL02 + ' group by 모집사원코드, 순서3, 순서4 '

	-- 계약 업로드 자료에 조직코드 및 조직명 Update 쿼리 문장
	select @UPDATESQL = @UPDATESQL + ' update	a '
	select @UPDATESQL = @UPDATESQL + ' set		본부코드	= b.본부 '
	select @UPDATESQL = @UPDATESQL + '			, 지사코드	= b.지사 '
	select @UPDATESQL = @UPDATESQL + '			, 지점코드	= b.지점 '
	select @UPDATESQL = @UPDATESQL + '			, 팀코드	= b.팀 '
	select @UPDATESQL = @UPDATESQL + '			, 본부명	= b.본부명 '
	select @UPDATESQL = @UPDATESQL + '			, 지사명	= b.지사명 '
	select @UPDATESQL = @UPDATESQL + '			, 지점명	= b.지점명 '
	select @UPDATESQL = @UPDATESQL + '			, 팀명		= b.팀명 '
	select @UPDATESQL = @UPDATESQL + '			, 순서3		= b.순서3 '
	select @UPDATESQL = @UPDATESQL + ' from		#계약_일반계약업로드_자료 as a '
	select @UPDATESQL = @UPDATESQL + '			inner join #사원마스터 as b '
	select @UPDATESQL = @UPDATESQL + '			on a.사원코드 = b.사원코드'


	-- 회사계 집계 Select into 쿼리 문장(Part 1)
	select @ALLSELSQL01 = @ALLSELSQL01 + ' select	'''' as 본부코드, '''' as 지사코드, '''' as 지점코드, '''' as 팀코드 '
	select @ALLSELSQL01 = @ALLSELSQL01 + '			, ''회사계'' as 본부명, '''' as 지사명, '''' as 지점명, '''' as 팀명, '''' as 사원코드 '
	select @ALLSELSQL01 = @ALLSELSQL01 + '			, 0 as 재적 '
	select @ALLSELSQL01 = @ALLSELSQL01 + '			, count(사원코드) as 실적전체인원 '
	
	-- 회사계 집계 Select into 쿼리 문장(Part 2)
	select @ALLSELSQL02 = @ALLSELSQL02 + '			, isnull(sum(전체_건수), 0) as 전체_건수 '
	select @ALLSELSQL02 = @ALLSELSQL02 + '			, convert(numeric(18, 0), isnull(sum(전체_보험료), 0)) as 전체_보험료 '
	select @ALLSELSQL02 = @ALLSELSQL02 + '			, convert(numeric(18, 0), 0) as 순서3, 0 as 순서4 '
	select @ALLSELSQL02 = @ALLSELSQL02 + ' into		#회사 '
	select @ALLSELSQL02 = @ALLSELSQL02 + ' from		#계약_일반계약업로드_자료 '


	-- 본부별 집계 Select into 쿼리 문장(Part 1)
	select @BONBUSELSQL01 = @BONBUSELSQL01 + ' select	본부코드, '''' as 지사코드, '''' as 지점코드, '''' as 팀코드 '
	select @BONBUSELSQL01 = @BONBUSELSQL01 + '			, a.본부명, '''' as 지사명, '''' as 지점명, '''' as 팀명, '''' as 사원코드 '
	select @BONBUSELSQL01 = @BONBUSELSQL01 + '			, 0 as 재적 '
	select @BONBUSELSQL01 = @BONBUSELSQL01 + '			, count(사원코드) as 실적전체인원 '

	-- 본부별 집계 Select into 쿼리 문장(Part 2)
	select @BONBUSELSQL02 = @BONBUSELSQL02 + '			, isnull(sum(전체_건수), 0) as 전체_건수 '
	select @BONBUSELSQL02 = @BONBUSELSQL02 + '			, convert(numeric(18, 0), isnull(sum(전체_보험료), 0)) as 전체_보험료 '
	select @BONBUSELSQL02 = @BONBUSELSQL02 + '			, convert(numeric(18, 0), 0) as 순서3, 1 as 순서4 '
	select @BONBUSELSQL02 = @BONBUSELSQL02 + ' into		#본부 '
	select @BONBUSELSQL02 = @BONBUSELSQL02 + ' from		#계약_일반계약업로드_자료 as a '
	select @BONBUSELSQL02 = @BONBUSELSQL02 + '	where   a.본부코드 like ''' + @n본부코드 + '%''  and 본부코드 <> '''' '
	select @BONBUSELSQL02 = @BONBUSELSQL02 + ' group by a.본부코드, a.본부명 '

	-- 본부별 집계 Update 쿼리 문장
	--select @UPDATESQL02 = @UPDATESQL02 + ' update	a '
	--select @UPDATESQL02 = @UPDATESQL02 + ' set		재적 = (select sum(재적수) from #조직별재적 where 본부 = a.본부코드) '
	--select @UPDATESQL02 = @UPDATESQL02 + '			, 실적전체인원 = (select count(사원코드) from #계약_일반계약업로드_자료 where 본부코드 = a.본부코드) '
	--select @UPDATESQL02 = @UPDATESQL02 + ' from		#본부 a '

	select @UPDATESQL02_2 = @UPDATESQL02_2 + ' update	a '
	select @UPDATESQL02_2 = @UPDATESQL02_2 + ' set		순서3 = b.순서3 '
	select @UPDATESQL02_2 = @UPDATESQL02_2 + ' from		#본부 a '
	select @UPDATESQL02_2 = @UPDATESQL02_2 + '			inner join #점포 as b '
	select @UPDATESQL02_2 = @UPDATESQL02_2 + '			on a.본부코드 = b.점포코드 '


	-- 지사별 집계 Select into 쿼리 문장(Part 1)
	select @JISASELSQL01 = @JISASELSQL01 + ' select		본부코드, 지사코드, '''' as 지점코드, '''' as 팀코드 '
	select @JISASELSQL01 = @JISASELSQL01 + '			, a.본부명, a.지사명, '''' as 지점명, '''' as 팀명, '''' as 사원코드 '
	select @JISASELSQL01 = @JISASELSQL01 + '			, 0 as 재적 '
	select @JISASELSQL01 = @JISASELSQL01 + '			, count(사원코드) as 실적전체인원 '

	-- 지사별 집계 Select into 쿼리 문장(Part 2)
	select @JISASELSQL02 = @JISASELSQL02 + '			, isnull(sum(전체_건수), 0) as 전체_건수 '
	select @JISASELSQL02 = @JISASELSQL02 + '			, convert(numeric(18, 0), isnull(sum(전체_보험료), 0)) as 전체_보험료 '
	select @JISASELSQL02 = @JISASELSQL02 + '			, convert(numeric(18, 0), 0) as 순서3, 2 as 순서4 '
	select @JISASELSQL02 = @JISASELSQL02 + ' into		#지사 '
	select @JISASELSQL02 = @JISASELSQL02 + ' from		#계약_일반계약업로드_자료 as a '
	select @JISASELSQL02 = @JISASELSQL02 + ' where      a.본부코드 like ''' + @n본부코드 + '%'' and 본부코드 <> '''' '
	select @JISASELSQL02 = @JISASELSQL02 + '			and a.지사코드 like ''' + @n지사코드 + '%'' '
	select @JISASELSQL02 = @JISASELSQL02 + ' group by a.본부코드, a.본부명, a.지사코드, a.지사명 '

	-- 지사별 집계 Update 쿼리 문장
	--select @UPDATESQL03 = @UPDATESQL03 + ' update	a '
	--select @UPDATESQL03 = @UPDATESQL03 + ' set		재적 = (select sum(재적수) from #조직별재적 where 본부 = a.본부코드 and 지사 = a.지사코드) '
	--select @UPDATESQL03 = @UPDATESQL03 + '			, 실적전체인원 = (select count(사원코드) from #계약_일반계약업로드_자료 where 본부코드 = a.본부코드 and 지사코드 = a.지사코드) '
	--select @UPDATESQL03 = @UPDATESQL03 + ' from		#지사 a '

	select @UPDATESQL03_2 = @UPDATESQL03_2 + ' update	a '
	select @UPDATESQL03_2 = @UPDATESQL03_2 + ' set		순서3 = b.순서3 '
	select @UPDATESQL03_2 = @UPDATESQL03_2 + ' from		#지사 a '
	select @UPDATESQL03_2 = @UPDATESQL03_2 + '			inner join #점포 as b '
	select @UPDATESQL03_2 = @UPDATESQL03_2 + '			on a.지사코드 = b.점포코드 '


	-- 지점별 집계 Select into 쿼리 문장(Part 1)
	select @JIJUMSELSQL01 = @JIJUMSELSQL01 + ' select	본부코드, 지사코드, 지점코드, '''' as 팀코드 '
	select @JIJUMSELSQL01 = @JIJUMSELSQL01 + '			, a.본부명, a.지사명, a.지점명, '''' as 팀명, '''' as 사원코드 '
	select @JIJUMSELSQL01 = @JIJUMSELSQL01 + '			, 0 as 재적 '
	select @JIJUMSELSQL01 = @JIJUMSELSQL01 + '			, count(사원코드) as 실적전체인원 '

	-- 지점별 집계 Select into 쿼리 문장(Part 2)
	select @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			, isnull(sum(전체_건수), 0) as 전체_건수 '
	select @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			, convert(numeric(18, 0), isnull(sum(전체_보험료), 0)) as 전체_보험료 '
	select @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			, convert(numeric(18, 0), 0) as 순서3, 3 as 순서4 '
	select @JIJUMSELSQL02 = @JIJUMSELSQL02 + ' into		#지점 '
	select @JIJUMSELSQL02 = @JIJUMSELSQL02 + ' from		#계약_일반계약업로드_자료 as a '
	select @JIJUMSELSQL02 = @JIJUMSELSQL02 + ' where    a.본부코드 like ''' + @n본부코드 + '%'' and 본부코드 <> '''' '
	select @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			and a.지사코드 like ''' + @n지사코드 + '%'' '
	select @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			and a.지점코드 like ''' + @n지점코드 + '%'' '
	select @JIJUMSELSQL02 = @JIJUMSELSQL02 + ' group by a.본부코드, a.본부명, a.지사코드, a.지사명, a.지점코드, a.지점명 '

	-- 지점별 집계 Update 쿼리 문장
	--select @UPDATESQL04 = @UPDATESQL04 + ' update	a '
	--select @UPDATESQL04 = @UPDATESQL04 + ' set		재적 = (select sum(재적수) from #조직별재적 where 본부 = a.본부코드 and 지사 = a.지사코드 and 지점 = a.지점코드) '
	--select @UPDATESQL04 = @UPDATESQL04 + '			, 실적전체인원 = (select count(사원코드) from #계약_일반계약업로드_자료 where 본부코드 = a.본부코드 and 지사코드 = a.지사코드 and 지점코드 = a.지점코드) '
	--select @UPDATESQL04 = @UPDATESQL04 + ' from		#지점 a '

	select @UPDATESQL04_2 = @UPDATESQL04_2 + ' update	a '
	select @UPDATESQL04_2 = @UPDATESQL04_2 + ' set		순서3 = b.순서3 '
	select @UPDATESQL04_2 = @UPDATESQL04_2 + ' from		#지점 a '
	select @UPDATESQL04_2 = @UPDATESQL04_2 + '			inner join #점포 as b '
	select @UPDATESQL04_2 = @UPDATESQL04_2 + '			on a.지점코드 = b.점포코드 '


	-- 팀별 집계 Select into 쿼리 문장(Part 1)
	select @TEAMSELSQL01 = @TEAMSELSQL01 + ' select		본부코드, 지사코드, 지점코드, 팀코드 '
	select @TEAMSELSQL01 = @TEAMSELSQL01 + '			, a.본부명, a.지사명, a.지점명, a.팀명, '''' as 사원코드 '
	select @TEAMSELSQL01 = @TEAMSELSQL01 + '			, 0 as 재적 '
	select @TEAMSELSQL01 = @TEAMSELSQL01 + '			, count(사원코드) as 실적전체인원 '

	-- 팀별 집계 Select into 쿼리 문장(Part 2)
	select @TEAMSELSQL02 = @TEAMSELSQL02 + '			, isnull(sum(전체_건수), 0) as 전체_건수 '
	select @TEAMSELSQL02 = @TEAMSELSQL02 + '			, convert(numeric(18, 0), isnull(sum(전체_보험료), 0)) as 전체_보험료 '
	select @TEAMSELSQL02 = @TEAMSELSQL02 + '			, convert(numeric(18, 0), 0) as 순서3, 4 as 순서4 '
	select @TEAMSELSQL02 = @TEAMSELSQL02 + ' into		#팀 '
	select @TEAMSELSQL02 = @TEAMSELSQL02 + ' from		#계약_일반계약업로드_자료 as a '
	select @TEAMSELSQL02 = @TEAMSELSQL02 + ' where      a.본부코드 like ''' + @n본부코드 + '%''  and 본부코드 <> '''' '
	select @TEAMSELSQL02 = @TEAMSELSQL02 + '			and a.지사코드 like ''' + @n지사코드 + '%'' '
	select @TEAMSELSQL02 = @TEAMSELSQL02 + '			and a.지점코드 like ''' + @n지점코드 + '%'' '
	select @TEAMSELSQL02 = @TEAMSELSQL02 + '			and a.팀코드 like ''' + @n팀코드 + '%'' '
	select @TEAMSELSQL02 = @TEAMSELSQL02 + ' group by a.본부코드, a.본부명, a.지사코드, a.지사명, a.지점코드, a.지점명, a.팀코드, a.팀명 '

	-- 팀별 집계 Update 쿼리 문장
	--select @UPDATESQL05 = @UPDATESQL05 + ' update	a '
	--select @UPDATESQL05 = @UPDATESQL05 + ' set		재적 = (select sum(재적수) from #조직별재적 where 본부 = a.본부코드 and 지사 = a.지사코드 and 지점 = a.지점코드 and 팀 = a.팀코드) '
	--select @UPDATESQL05 = @UPDATESQL05 + '			, 실적전체인원 = (select count(사원코드) from #계약_일반계약업로드_자료 where 본부코드 = a.본부코드 and 지사코드 = a.지사코드 and 지점코드 = a.지점코드 and 팀코드 = a.팀코드) '
	--select @UPDATESQL05 = @UPDATESQL05 + ' from		#팀 a '

	select @UPDATESQL05_2 = @UPDATESQL05_2 + ' update	a '
	select @UPDATESQL05_2 = @UPDATESQL05_2 + ' set		순서3 = b.순서3 '
	select @UPDATESQL05_2 = @UPDATESQL05_2 + ' from		#팀 a '
	select @UPDATESQL05_2 = @UPDATESQL05_2 + '			inner join #점포 as b '
	select @UPDATESQL05_2 = @UPDATESQL05_2 + '			on a.팀코드 = b.점포코드 '


	-- 변수에 담은 전체 쿼리 한 번에 실행
	exec(
		@CREATESQL01 + @SUBCREATESQL01 + @CREATESQL02											-- 계약업로드 자료 집계용 Table 생성 쿼리 문장

		+ ' ' + @INSERTSQL01 + @SUBINSERTSQL01 + @INSERTSQL02
		+ @SELECTSQL01 + @SUBSELECTSQL01 + @SUBSELECTSQL02 + @SUBSELECTSQL03 + @SELECTSQL02		-- 계약 업로드 자료 집계 Insert -> Select 쿼리 문장
		+ ' ' + @UPDATESQL																		-- 계약 업로드 자료에 조직코드 및 조직명 Update 쿼리 문장

		+ ' ' + @ALLSELSQL01 + @SUBSELSQL01 + @SUBSELSQL02 + @SUBSELSQL03 + @ALLSELSQL02		-- 회사계 집계 Select into 쿼리 문장
		+ ' ' + @UPDATESQL01																	-- 회사계 집계 Update 쿼리 문장

		+ ' ' + @BONBUSELSQL01 + @SUBSELSQL01 + @SUBSELSQL02 + @SUBSELSQL03 + @BONBUSELSQL02	-- 본부별 집계 Select into 쿼리 문장
		+ ' ' + @UPDATESQL02 + ' ' + @UPDATESQL02_1 + ' ' + @UPDATESQL02_2						-- 본부별 집계 Update 쿼리 문장

		/*
		+ ' ' + @JISASELSQL01 + @SUBSELSQL01 + @SUBSELSQL02 + @SUBSELSQL03 + @JISASELSQL02		-- 지사별 집계 Select into 쿼리 문장
		+ ' ' + @UPDATESQL03 + ' ' + @UPDATESQL03_1 + ' ' + @UPDATESQL03_2						-- 지사별 집계 Update 쿼리 문장
		*/

		+ ' ' + @JIJUMSELSQL01 + @SUBSELSQL01 + @SUBSELSQL02 + @SUBSELSQL03 + @JIJUMSELSQL02	-- 지점별 집계 Select into 쿼리 문장
		+ ' ' + @UPDATESQL04 + ' ' + @UPDATESQL04_1 + ' ' + @UPDATESQL04_2						-- 지점별 집계 Update 쿼리 문장

		+ ' ' + @TEAMSELSQL01 + @SUBSELSQL01 + @SUBSELSQL02 + @SUBSELSQL03 + @TEAMSELSQL02		-- 팀별 집계 Select into 쿼리 문장
		+ ' ' + @UPDATESQL05 + ' ' + @UPDATESQL05_1 + ' ' + @UPDATESQL05_2						-- 팀별 집계 Update 쿼리 문장
		
		+ ' ' + 'select *,''1'' sup_본부,''1'' sup_지사,''1'' sup_지점,''1'' sup_팀 from ('
		+ ' ' + '	select * from #본부 where 순서3 <> 0'
		/*
		+ ' ' + '	union '
		+ ' ' + '	select * from #지사 where 순서3 <> 0'
		*/
		+ ' ' + '	union '
		+ ' ' + '	select * from #지점 where 순서3 <> 0'
		+ ' ' + '	union '
		+ ' ' + '	select * from #팀 where 순서3 <> 0'
		+ ' ' + '	union '
		+ ' ' + '	select * from #회사 '
		+ ' ' + ') AA '
		+ ' ' + 'order by 순서3, 순서4'															-- 전체 결과 쿼리 문장
	)
END

