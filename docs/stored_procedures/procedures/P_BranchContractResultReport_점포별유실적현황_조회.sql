-- =============================================
-- Author:		오종민, edit : IC,kim
-- Create date: 2016.08.05
-- Description:	점포별 유실적현황 - 유실적내역 

-- exec P_BranchContractResultReport_점포별유실적현황_조회 '0000000001', '20170101', '20170124', '', '201701'
-- =============================================
CREATE PROCEDURE [dbo].[P_BranchContractResultReport_점포별유실적현황_조회](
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
		@n본부코드		varchar(10) = ''
		, @n지사코드	varchar(10) = ''
		, @n지점코드	varchar(10) = ''
		, @n팀코드		varchar(10) = ''

	select	@접수상태		= isnull(@접수상태, '')

	-- 해당 검색한 점포의 본부, 지사, 지점, 팀 각 코드 구하기
	select	@n본부코드		= isnull(본부, '')
			, @n지사코드	= isnull(지사, '')
			, @n지점코드	= isnull(지점, '')
			, @n팀코드		= isnull(팀, '')
	from	점포마스터v(nolock)
	where	점포코드 = @점포코드


	-- 계약업로드 기본 자료 집계용 TABLE 생성
	-- drop table #계약_신계약업로드
	/*create table #계약_신계약업로드(
		계약구분			  varchar(10)
		, 사원코드			  varchar(10)
		, 건수                numeric(18, 0) default 0
		, 자동차_유실적용건수 numeric(18, 0) default 0
		, 보험료			  numeric(18, 0) default 0
		, 월납P				  numeric(18, 0) default 0
	)

	CREATE NONCLUSTERED INDEX idx_계약_신계약업로드 on #계약_신계약업로드(사원코드);
	*/

	-- 점포 부분 집계
	select	점포코드, 점포영업유무, 순서3
	into	#점포
	from	F_ORG_TopDown('0000000001')  --F_ORG_TopDown_과거시점조직연동('0000000001',@업적년월)
	
	CREATE NONCLUSTERED INDEX idx_계약_점포 on #점포(점포코드);

	-- 사원마스터v 집계
	select	a.본부, a.지사, a.지점, a.팀, a.단축본부명 as 본부명, a.지사명, a.지점명, a.팀명, a.사원코드, a.사원명,a.NM_JOBRES as 직책코드, a.직책, a.퇴직여부, b.순서3
	into	#사원마스터 -- drop table #사원마스터
	 from	사원마스터V as a (nolock)
			inner join #점포 as b
			on a.직상점포코드 = b.점포코드

	CREATE NONCLUSTERED INDEX idx_#사원마스터 on #사원마스터(사원코드);
	 

	select	a.본부, a.지사, a.지점, a.팀, a.본부명, a.지사명, a.지점명, a.팀명, a.사원코드, a.사원명, a.직책, j.재적수, j.특별위촉여부, a.순서3
	into	#사원마스터v -- drop table #사원마스터v	
	from	F_재적기준_사용인코드_전체기준(@계약종료일자) as j
			inner join #사원마스터 as a (nolock)
			on j.사원코드 = a.사원코드
   
   CREATE NONCLUSTERED INDEX idx_#사원마스터v on #사원마스터v(사원코드);
    

	-- 조직별 재적 집계
	select	본부, 지사, 지점, 팀, 본부명, 지사명, 지점명, 팀명,사원코드, sum(a.재적수) as 재적수, sum(a.특별위촉여부) as 특별위촉재적수
	 into	#조직별재적  -- drop table #조직별재적
	from	#사원마스터v as a 
	group by 본부, 지사, 지점, 팀, 본부명, 지사명, 지점명, 팀명, 사원코드
	 

	CREATE NONCLUSTERED INDEX idx_#조직별재적 on #조직별재적(본부,지사,지점,팀,사원코드);

	  
	--///////  1.계약업로드  장기 집계 ///////////////////////////////////////////////////////////
	

	-- 계약업로드 기본 중간 집계용 TABLE 생성
	 -- drop table #계약_신계약업로드_결과
	create table #계약_신계약업로드_결과( 
		 
		 사원코드       	 varchar(10)
		, 유실적건수         numeric(18, 0) default 0

		, 장기_건수          numeric(18, 0) default 0
		, 장기_보험료        numeric(18, 0) default 0
		, 장기_월납P         numeric(18, 0) default 0

		, 자동차_건수        numeric(18, 0) default 0
		, 자동차유실적용건수 numeric(18, 0) default 0
		, 자동차_보험료      numeric(18, 0) default 0

		, 일반_건수          numeric(18, 0) default 0
		, 일반_보험료		 numeric(18, 0) default 0
	)

	 -- 장기신계약
	insert into #계약_신계약업로드_결과( 사원코드, 장기_건수, 장기_보험료, 장기_월납P )
	select J.사원코드,J.전체건수,J.보험료,J.월납P  from dbo.F_계약_유실적_장기(@계약시작일자,@계약종료일자,@접수상태) J 

	-- 자동차
	insert into #계약_신계약업로드_결과( 사원코드, 자동차_건수, 자동차유실적용건수, 자동차_보험료 ) 
	select  사원코드,전체건수,유실적용건수,보험료 from dbo.F_계약_유실적_자동차(@계약시작일자,@계약종료일자,left(@계약종료일자,6)) C

	-- 일반화재
	insert into #계약_신계약업로드_결과( 사원코드, 일반_건수, 일반_보험료  )
	 select  사원코드,전체건수,보험료  from dbo.F_계약_유실적_일반(@계약시작일자,@계약종료일자,@접수상태) E 


	 select 사원코드 
	       --, sum(case when 장기_건수 + 자동차유실적용건수 + 일반_건수 = 0 then 0 else 1 end) as 유실적건수
	       , sum(장기_건수)     as 장기_건수 
		   , sum(장기_보험료)   as 장기_보험료
	       , sum(장기_월납P)    as 장기_월납P

		   , sum(자동차_건수)   as 자동차_건수
		   , sum(case when 자동차유실적용건수 > 0 then 1 else 0 end ) as 자동차유실적
		   , sum(자동차_보험료) as 자동차_보험료

		   , sum(일반_건수)     as 일반_건수 
		   , sum(일반_보험료)   as 일반_보험료
     
	   into #tmp_중간집계
	 
	   from #계약_신계약업로드_결과
	group by 사원코드 

	
	CREATE NONCLUSTERED INDEX idx_계약_신계약업로드_결과 on #계약_신계약업로드_결과(사원코드);
	 

	-- 계약업로드 자료 집계용 Table 생성
	-- drop table #계약_신계약업로드_자료
	create table #계약_신계약업로드_자료(
		  본부코드		varchar(10)
		, 지사코드		varchar(10)
		, 지점코드		varchar(10)
		, 팀코드		varchar(10)
		, 본부명		varchar(50)
		, 지사명		varchar(50)
		, 지점명		varchar(50)
		, 팀명			varchar(50)

		, 사원코드		varchar(10)
		, 사원명		varchar(50)
		, 직책명		varchar(50)
		, 직책코드      varchar(10)
		, 재적			int	default 0
		 
		, 전체_실적		int	default 0
		, 장기_실적		int	default 0
		, 자동차_실적	int	default 0
		, 일반_실적		int	default 0

		, 장기_건수		int
		, 장기_월납P	numeric(18, 0)
		, 장기_보험료   numeric(18, 0)

		, 자동차_건수	int
		, 자동차_보험료	numeric(18, 0)

		, 일반_건수		int
		, 일반_보험료	numeric(18, 0)
		, 순서3			numeric(18, 0)
		, 순서4			int
	)


	insert into #계약_신계약업로드_자료(사원코드, 재적, 전체_실적, 장기_실적, 자동차_실적, 일반_실적
				, 장기_건수, 장기_월납P, 장기_보험료, 
				자동차_건수, 자동차_보험료, 일반_건수, 일반_보험료
				, 순서3, 순서4)

    select    a.사원코드 , a.재적수
	       , case when (장기_건수+자동차유실적+일반_건수) > 0 then 1 else 0 end 
		   , (case when 장기_건수    > 0 then 1 else 0 end) 장기유실적
		   , (case when 자동차유실적 > 0 then 1 else 0 end) 자동차유실적
		   , (case when 일반_건수    > 0 then 1 else 0 end) 일반유실적

		   , isnull(장기_건수,0)   , isnull(장기_월납P,0)    , isnull(장기_보험료,0)
		   , isnull(자동차_건수,0) , isnull(자동차_보험료,0)
		   , isnull(일반_건수,0)   , isnull(일반_보험료,0) 
		   , 0 순서3, 10 as 순서4

	 from #조직별재적  a
	   left outer join #tmp_중간집계 b on a.사원코드 = b.사원코드 
	 
	 
	-- 계약업로드 자료 집계용 Table index 생성
	CREATE NONCLUSTERED INDEX idx_계약_신계약업로드_자료 on #계약_신계약업로드_자료(사원코드);
 

	update	a
	set		본부코드	= b.본부
			, 지사코드	= b.지사
			, 지점코드	= b.지점
			, 팀코드	= b.팀
			, 본부명	= b.본부명
			, 지사명	= b.지사명
			, 지점명	= b.지점명
			, 팀명		= b.팀명
			, 사원명	= b.사원명
			, 직책명	= b.직책
			, 직책코드  = b.직책코드
			, 순서3		= b.순서3
	from	#계약_신계약업로드_자료 as a
			inner join #사원마스터 as b
			on a.사원코드 = b.사원코드 
			 

	-- 회사계
	select	'' as 본부코드, '' as 지사코드, '' as 지점코드, '' as 팀코드
			, '회사계' as 본부명, '' as 지사명, '' as 지점명, '' as 팀명
			, '' as 사원코드, '' as 사원명, '' as 직책명, '' as 직책코드
			, (select sum(재적수) from #조직별재적) as 재적

			 , isnull(sum(전체_실적), 0) as 전체_실적 
			, isnull(sum(장기_실적), 0) as 장기_실적
			, isnull(sum(자동차_실적), 0) as 자동차_실적
			, isnull(sum(일반_실적), 0) as 일반_실적

			, isnull(sum(장기_건수), 0) as 장기_건수
			, isnull(sum(장기_월납P), 0) as 장기_월납P
			, isnull(sum(장기_보험료), 0) as 장기_보험료

			, isnull(sum(자동차_건수), 0) as 자동차_건수
			, isnull(sum(자동차_보험료), 0) as 자동차_보험료

			, isnull(sum(일반_건수), 0) as 일반_건수
			, isnull(sum(일반_보험료), 0) as 일반_보험료

			, convert(numeric(18, 0), 0) as 순서3, 0 as 순서4
	 into	#회사  -- drop table #회사
	from	#계약_신계약업로드_자료
	 

	-- 본부
	select	본부코드, '' as 지사코드, '' as 지점코드, '' as 팀코드
			, 본부명, '' as 지사명, '' as 지점명, '' as 팀명
			, '' as 사원코드, '' as 사원명, '' as 직책명, '' as 직책코드
			, 0 as 재적

			, isnull(sum(전체_실적), 0) as 전체_실적
			, isnull(sum(장기_실적), 0) as 장기_실적
			, isnull(sum(자동차_실적), 0) as 자동차_실적
			, isnull(sum(일반_실적), 0) as 일반_실적

			, isnull(sum(장기_건수), 0) as 장기_건수
			, isnull(sum(장기_월납P), 0) as 장기_월납P
			, isnull(sum(장기_보험료), 0) as 장기_보험료

			, isnull(sum(자동차_건수), 0) as 자동차_건수
			, isnull(sum(자동차_보험료), 0) as 자동차_보험료

			, isnull(sum(일반_건수), 0) as 일반_건수
			, isnull(sum(일반_보험료), 0) as 일반_보험료

			, convert(numeric(18, 0), 0) as 순서3, 1 as 순서4
	into	#본부  -- drop table #본부
	from	#계약_신계약업로드_자료
	where	본부코드 like @n본부코드 + '%'
	group by 본부코드, 본부명

	update	a
	set		재적 = isnull(b.재적수, 0)
	from	#본부 as a
			left outer join (
				select	본부, sum(재적수) as 재적수
				from	#조직별재적
				where	본부 like @n본부코드 + '%'
				group by 본부
			) as b
			on a.본부코드 = b.본부

	update	a
	set		순서3 = b.순서3
	from	#본부 a
			inner join #점포 as b
			on a.본부코드 = b.점포코드 


	-- 지사
	select	본부코드, 지사코드, '' as 지점코드, '' as 팀코드
			, 본부명, 지사명, '' as 지점명, '' as 팀명
			, '' as 사원코드, '' as 사원명, '' as 직책명, '' as 직책코드
			, 0 as 재적

			, isnull(sum(전체_실적), 0) as 전체_실적
			, isnull(sum(장기_실적), 0) as 장기_실적
			, isnull(sum(자동차_실적), 0) as 자동차_실적
			, isnull(sum(일반_실적), 0) as 일반_실적

			, isnull(sum(장기_건수), 0) as 장기_건수
			, isnull(sum(장기_월납P), 0) as 장기_월납P
			, isnull(sum(장기_보험료), 0) as 장기_보험료

			, isnull(sum(자동차_건수), 0) as 자동차_건수
			, isnull(sum(자동차_보험료), 0) as 자동차_보험료

			, isnull(sum(일반_건수), 0) as 일반_건수
			, isnull(sum(일반_보험료), 0) as 일반_보험료

			, convert(numeric(18, 0), 0) as 순서3, 2 as 순서4
	into	#지사  -- drop table #지사
	from	#계약_신계약업로드_자료
	 where	본부코드 like @n본부코드 + '%'
	 and		지사코드 like @n지사코드 + '%'
	group by 본부코드, 본부명, 지사코드, 지사명

	update	a
	set		재적 = isnull(b.재적수, 0)
	from	#지사 as a
			left outer join (
				select	본부, 지사, sum(재적수) as 재적수
				from	#조직별재적
				where	본부 like @n본부코드 + '%'
				and		지사 like @n지사코드 + '%'
				group by 본부, 지사
			) as b
			on a.본부코드 = b.본부
			and a.지사코드 = b.지사

	update	a
	set		순서3 = b.순서3
	from	#지사 a
			inner join #점포 as b
			on a.지사코드 = b.점포코드


	-- 지점
	select	본부코드, 지사코드, 지점코드, '' as 팀코드
			, 본부명, 지사명, 지점명, '' as 팀명
			, '' as 사원코드, '' as 사원명, '' as 직책명, '' as 직책코드
			, 0 as 재적

			, isnull(sum(전체_실적), 0) as 전체_실적
			, isnull(sum(장기_실적), 0) as 장기_실적
			, isnull(sum(자동차_실적), 0) as 자동차_실적
			, isnull(sum(일반_실적), 0) as 일반_실적

			, isnull(sum(장기_건수), 0) as 장기_건수
			, isnull(sum(장기_월납P), 0) as 장기_월납P
			, isnull(sum(장기_보험료), 0) as 장기_보험료

			, isnull(sum(자동차_건수), 0) as 자동차_건수
			, isnull(sum(자동차_보험료), 0) as 자동차_보험료

			, isnull(sum(일반_건수), 0) as 일반_건수
			, isnull(sum(일반_보험료), 0) as 일반_보험료

			, convert(numeric(18, 0), 0) as 순서3, 3 as 순서4
	into	#지점
	from	#계약_신계약업로드_자료
	where	본부코드 like @n본부코드 + '%'
	and		지사코드 like @n지사코드 + '%'
	and		지점코드 like @n지점코드 + '%'
	group by 본부코드, 본부명, 지사코드, 지사명, 지점코드, 지점명

	update	a
	set		재적 = isnull(b.재적수, 0)
	from	#지점 as a
			left outer join (
				select	본부, 지사, 지점, sum(재적수) as 재적수
				from	#조직별재적
				where	본부 like @n본부코드 + '%'
				and		지사 like @n지사코드 + '%'
				and		지점 like @n지점코드 + '%'
				group by 본부, 지사, 지점
			) as b
			on a.본부코드 = b.본부
			and a.지사코드 = b.지사
			and a.지점코드 = b.지점

	update	a
	set		순서3 = b.순서3
	from	#지점 a
			inner join #점포 as b
			on a.지점코드 = b.점포코드


	-- 팀
	select	본부코드, 지사코드, 지점코드, 팀코드
			, 본부명, 지사명, 지점명, 팀명
			, '' as 사원코드, '' as 사원명, '' as 직책명, '' as 직책코드
			, 0 as 재적

			, isnull(sum(전체_실적), 0) as 전체_실적
			, isnull(sum(장기_실적), 0) as 장기_실적
			, isnull(sum(자동차_실적), 0) as 자동차_실적
			, isnull(sum(일반_실적), 0) as 일반_실적

			, isnull(sum(장기_건수), 0) as 장기_건수
			, isnull(sum(장기_월납P), 0) as 장기_월납P
			, isnull(sum(장기_보험료), 0) as 장기_보험료

			, isnull(sum(자동차_건수), 0) as 자동차_건수
			, isnull(sum(자동차_보험료), 0) as 자동차_보험료

			, isnull(sum(일반_건수), 0) as 일반_건수
			, isnull(sum(일반_보험료), 0) as 일반_보험료

			, convert(numeric(18, 0), 0) as 순서3, 4 as 순서4
	into	#팀
	from	#계약_신계약업로드_자료
	where	본부코드 like @n본부코드 + '%'
	and		지사코드 like @n지사코드 + '%'
	and		지점코드 like @n지점코드 + '%'
	and		팀코드 like @n팀코드 + '%'
	group by 본부코드, 본부명, 지사코드, 지사명, 지점코드, 지점명, 팀코드, 팀명

	update	a
	set		재적 = isnull(b.재적수, 0)
	from	#팀 as a
			left outer join (
				select	본부, 지사, 지점, 팀, sum(재적수) as 재적수
				from	#조직별재적
				where	본부 like @n본부코드 + '%'
				and		지사 like @n지사코드 + '%'
				and		지점 like @n지점코드 + '%'
				and		팀 like @n팀코드 + '%'
				group by 본부, 지사, 지점, 팀
			) as b
			on a.본부코드 = b.본부
			and a.지사코드 = b.지사
			and a.지점코드 = b.지점
			and a.팀코드 = b.팀

	update	a
	set		순서3 = b.순서3
	from	#팀 a
			inner join #점포 as b
			on a.팀코드 = b.점포코드
			 
/*
    update a 
	   set 재적 = b.재적수 
	from #계약_신계약업로드_자료 a
	   inner join 	#조직별재적 b on a.사원코드 = b.사원코드 
	*/    

	select *,'1' sup_본부,'1' sup_지사,'1' sup_지점,'1' sup_팀 from (
		select * from #본부
		union 
		select * from #지사
		union 
	 	select * from #지점
		union 
		select * from #팀
		union 
		select * from #회사
		union
		select * from #계약_신계약업로드_자료 where	본부코드 like @n본부코드 + '%' and isnull(지사코드,'') like @n지사코드 + '%' and isnull(지점코드,'') like @n지점코드 + '%' and isnull(팀코드,'') like @n팀코드 + '%'
	) AA
	where 본부코드 is not null
	order by 순서3, 순서4, 직책코드, 사원명
END

