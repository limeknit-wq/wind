-- =============================================
-- Author:		오종민
-- Create date: 2016.08.23
-- Description:	점포별 업적 현황 조회

-- exec P_ContractFluctuateReport_점포별업적현황_조회 '0000000210', '201701'
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractFluctuateReport_점포별업적현황_조회](
	@점포코드	varchar(10)	= ''
	, @조회년월	varchar(6)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n기준월				varchar(6)		= ''
		, @n기준전월			varchar(6)		= ''
		, @n기준전전월			varchar(6)		= ''
		, @n기준전전전월		varchar(6)		= ''
		, @n기준전년			varchar(6)		= ''

		, @n보험사코드			varchar(10)		= ''
		, @n보험사명			varchar(50)		= ''

		-- 자료 집계 테이블 생성 쿼리문
		, @CREATEBEGINSQL1		varchar(max)	= ''
		, @CREATEBEGINSQL2		varchar(max)	= ''
		, @CREATEBEGINSQL3		varchar(max)	= ''
		, @CREATEBEGINSQL4		varchar(max)	= ''
		, @CREATEBEGINSQL5		varchar(max)	= ''
		, @SUBCREATESQL1		varchar(max)	= ''
		, @SUBCREATESQL2		varchar(max)	= ''
		, @CREATEENDSQL			varchar(max)	= ''
		, @INDEXSQL				varchar(max)	= ''

		-- 자료 집계 테이블 INSERT 쿼리문
		, @INSERTBEGINSQL1		varchar(max)	= ''
		, @SUBINSERTSQL1		varchar(max)	= ''
		, @SUBINSERTSQL2		varchar(max)	= ''
		, @INSERTENDSQL			varchar(max)	= ''

		-- 자료 집계 INSERT 대상 SELECT 쿼리문
		, @SELECTBEGINSQL1		varchar(max)	= ''
		, @SUBSELECTSQL1		varchar(max)	= ''
		, @SUBSELECTSQL2		varchar(max)	= ''
		, @SUBSELECTSQL3		varchar(max)	= ''
		, @SELECTENDSQL			varchar(max)	= ''

		-- 자료 집계 일괄 UPDATE 쿼리문
		, @UPDATESQL1			varchar(max)	= ''
		, @UPDATESQL2			varchar(max)	= ''
		, @UPDATESQL3			varchar(max)	= ''
		, @UPDATESQL4			varchar(max)	= ''
		, @UPDATESQL5			varchar(max)	= ''
		, @UPDATESQL6			varchar(max)	= ''
		, @UPDATESQL7			varchar(max)	= ''

		-- 회사전체, 본부, 지사, 지점, 팀 집계에 들어가는 SELECT 쿼리문
		, @SUBSELSQL1			varchar(max)	= ''
		, @SUBSELSQL2			varchar(max)	= ''
		, @SUBSELSQL3			varchar(max)	= ''

		-- 회사전체 SELECT, UPDATE 쿼리문
		, @ALLSELBEGINSQL1		varchar(max)	= ''
		, @ALLSELBEGINSQL2		varchar(max)	= ''
		, @ALLSELBEGINSQL3		varchar(max)	= ''
		, @ALLSELBEGINSQL4		varchar(max)	= ''
		, @ALLSELBEGINSQL5		varchar(max)	= ''
		, @ALLSELENDSQL			varchar(max)	= ''
		, @ALLUPDATESQL			varchar(max)	= ''

		-- 본부 SELECT, UPDATE 쿼리문
		, @BONBUSELBEGINSQL1	varchar(max)	= ''
		, @BONBUSELBEGINSQL2	varchar(max)	= ''
		, @BONBUSELBEGINSQL3	varchar(max)	= ''
		, @BONBUSELBEGINSQL4	varchar(max)	= ''
		, @BONBUSELBEGINSQL5	varchar(max)	= ''
		, @BONBUSELENDSQL		varchar(max)	= ''
		, @BONBUINDEXSQL		varchar(max)	= ''
		, @BONBUUPDATESQL1		varchar(max)	= ''
		, @BONBUUPDATESQL2		varchar(max)	= ''
		, @BONBUUPDATESQL3		varchar(max)	= ''
		, @BONBUUPDATESQL4		varchar(max)	= ''
		, @BONBUUPDATESQL5		varchar(max)	= ''

		-- 지사 SELECT, UPDATE 쿼리문
		, @JISASELBEGINSQL1		varchar(max)	= ''
		, @JISASELBEGINSQL2		varchar(max)	= ''
		, @JISASELBEGINSQL3		varchar(max)	= ''
		, @JISASELBEGINSQL4		varchar(max)	= ''
		, @JISASELBEGINSQL5		varchar(max)	= ''
		, @JISASELENDSQL		varchar(max)	= ''
		, @JISAINDEXSQL			varchar(max)	= ''
		, @JISAUPDATESQL1		varchar(max)	= ''
		, @JISAUPDATESQL2		varchar(max)	= ''
		, @JISAUPDATESQL3		varchar(max)	= ''
		, @JISAUPDATESQL4		varchar(max)	= ''
		, @JISAUPDATESQL5		varchar(max)	= ''

		-- 지점 SELECT, UPDATE 쿼리문
		, @JIJUMSELBEGINSQL1	varchar(max)	= ''
		, @JIJUMSELBEGINSQL2	varchar(max)	= ''
		, @JIJUMSELBEGINSQL3	varchar(max)	= ''
		, @JIJUMSELBEGINSQL4	varchar(max)	= ''
		, @JIJUMSELBEGINSQL5	varchar(max)	= ''
		, @JIJUMSELENDSQL		varchar(max)	= ''
		, @JIJUMINDEXSQL		varchar(max)	= ''
		, @JIJUMUPDATESQL1		varchar(max)	= ''
		, @JIJUMUPDATESQL2		varchar(max)	= ''
		, @JIJUMUPDATESQL3		varchar(max)	= ''
		, @JIJUMUPDATESQL4		varchar(max)	= ''
		, @JIJUMUPDATESQL5		varchar(max)	= ''

		-- 팀 SELECT, UPDATE 쿼리문
		, @TEAMSELBEGINSQL1		varchar(max)	= ''
		, @TEAMSELBEGINSQL2		varchar(max)	= ''
		, @TEAMSELBEGINSQL3		varchar(max)	= ''
		, @TEAMSELBEGINSQL4		varchar(max)	= ''
		, @TEAMSELBEGINSQL5		varchar(max)	= ''
		, @TEAMSELENDSQL		varchar(max)	= ''
		, @TEAMINDEXSQL			varchar(max)	= ''
		, @TEAMUPDATESQL1		varchar(max)	= ''
		, @TEAMUPDATESQL2		varchar(max)	= ''
		, @TEAMUPDATESQL3		varchar(max)	= ''
		, @TEAMUPDATESQL4		varchar(max)	= ''
		, @TEAMUPDATESQL5		varchar(max)	= ''

	select @n기준월			= convert(varchar(8), dateadd(DD, -1, convert(varchar(8), dateadd(MM, 1, @조회년월 + '01'), 112)), 112)

	select @n기준전월		= substring(convert(varchar(8), dateadd(month, -1, @조회년월 + '01'), 112), 1, 6)
	select @n기준전전월		= substring(convert(varchar(8), dateadd(month, -2, @조회년월 + '01'), 112), 1, 6)
	select @n기준전전전월	= substring(convert(varchar(8), dateadd(month, -3, @조회년월 + '01'), 112), 1, 6)
	select @n기준전년		= substring(convert(varchar(8), dateadd(year, -1, @조회년월 + '01'), 112), 1, 6)

	-- 계약업로드 당월 기본 자료 집계용 TABLE 생성
	create table #계약_장기신계약업로드_당월(
		사원코드			varchar(10)
		, 보험사코드		varchar(10)
		, 보험사명			varchar(50)
		, 월납P				numeric(18, 0)	default 0
		, 환산성적			numeric(18, 0)	default 0
		, 순서3				numeric(18, 0)	default 0
		, 순서4				int				default 0
	)

	-- 계약업로드 전월 기본 자료 집계용 TABLE 생성
	create table #계약_장기신계약업로드_전월(
		사원코드			varchar(10)
		, 건수				int				default 0
		, 월납P				numeric(18, 0)	default 0
		, 환산성적			numeric(18, 0)	default 0
	)

	-- 계약업로드 전전월 기본 자료 집계용 TABLE 생성
	create table #계약_장기신계약업로드_전전월(
		사원코드			varchar(10)
		, 건수				int				default 0
		, 월납P				numeric(18, 0)	default 0
		, 환산성적			numeric(18, 0)	default 0
	)

	-- 계약업로드 전전전월 기본 자료 집계용 TABLE 생성
	create table #계약_장기신계약업로드_전전전월(
		사원코드			varchar(10)
		, 건수				int				default 0
		, 월납P				numeric(18, 0)	default 0
		, 환산성적			numeric(18, 0)	default 0
	)

	-- 계약업로드 전년 기본 자료 집계용 TABLE 생성
	create table #계약_장기신계약업로드_전년(
		사원코드			varchar(10)
		, 건수				int				default 0
		, 월납P				numeric(18, 0)	default 0
		, 환산성적			numeric(18, 0)	default 0
	)

	-- FP입보 기본 자료 집계용 TABLE 생성
	create table #FP입보_임시(
		사원코드			varchar(10)
		, 보증보험			int				default 0
		, 보증보험_금액		numeric(18, 0)	default 0
		, 어음공증			int				default 0
		, 어음공증_금액		numeric(18, 0)	default 0
		, 근저당설정		int				default 0
		, 근저당설정_금액	numeric(18, 0)	default 0
		, 질권설정			int				default 0
		, 질권설정_금액		numeric(18, 0)	default 0
		, 현금예치			int				default 0
		, 현금예치_금액		numeric(18, 0)	default 0
		, 기타				int				default 0
		, 기타_금액			numeric(18, 0)	default 0
	)

	create table #FP입보(
		사원코드			varchar(10)
		, 보증보험			int				default 0
		, 보증보험_금액		numeric(18, 0)	default 0
		, 어음공증			int				default 0
		, 어음공증_금액		numeric(18, 0)	default 0
		, 근저당설정		int				default 0
		, 근저당설정_금액	numeric(18, 0)	default 0
		, 질권설정			int				default 0
		, 질권설정_금액		numeric(18, 0)	default 0
		, 현금예치			int				default 0
		, 현금예치_금액		numeric(18, 0)	default 0
		, 기타				int				default 0
		, 기타_금액			numeric(18, 0)	default 0
	)

	-- 수수료 기본 자료 집계용 TABLE 생성
	create table #수수료(
		점포코드			varchar(10)
		, 총수수료			numeric(18, 0)	default 0
	)

	-- 임차현황 기본 자료 집계용 TABLE 생성
	create table #임차현황(
		점포코드			varchar(10)
		, 보험사명			varchar(50)
		, 임차년월			varchar(8)
		, 임차면적			numeric(18, 0)	default 0
		, 전용면적			numeric(18, 0)	default 0
		, 보증금			numeric(18, 0)	default 0
		, 월임차료			numeric(18, 0)	default 0
		, 월관리비			numeric(18, 0)	default 0
		, 집기				numeric(18, 0)	default 0
		, 인테리어			numeric(18, 0)	default 0
		, 목표계			numeric(18, 0)	default 0
	)

	CREATE NONCLUSTERED INDEX idx_계약_장기신계약업로드_당월 on #계약_장기신계약업로드_당월(사원코드, 보험사코드);
	CREATE NONCLUSTERED INDEX idx_계약_장기신계약업로드_전월 on #계약_장기신계약업로드_전월(사원코드);
	CREATE NONCLUSTERED INDEX idx_계약_장기신계약업로드_전전월 on #계약_장기신계약업로드_전전월(사원코드);
	CREATE NONCLUSTERED INDEX idx_계약_장기신계약업로드_전전전월 on #계약_장기신계약업로드_전전전월(사원코드);
	CREATE NONCLUSTERED INDEX idx_계약_장기신계약업로드_전년 on #계약_장기신계약업로드_전년(사원코드);
	CREATE NONCLUSTERED INDEX idx_FP입보_임시 on #FP입보_임시(사원코드);
	CREATE NONCLUSTERED INDEX idx_FP입보 on #FP입보(사원코드);
	CREATE NONCLUSTERED INDEX idx_수수료 on #수수료(점포코드);
	CREATE NONCLUSTERED INDEX idx_임차현황 on #임차현황(점포코드);

	-- 점포 부분 집계
	select	점포코드, 점포영업유무, 순서3
	into	#점포
	from	F_ORG_TopDown(@점포코드)
	
	/*
	-- 사원마스터v 집계
	select	a.본부, a.지사, a.지점, a.팀, a.단축본부명 as 본부명, a.지사명, a.지점명, a.팀명, a.사원코드, a.사원명, a.퇴직여부, b.순서3
	into	#사원마스터v
	from	사원마스터v as a (nolock)
			inner join #점포 as b
			on a.팀 = b.점포코드

	*/
 
	-- 사원마스터v 집계
	select	a.본부, a.지사, a.지점, a.팀, a.단축본부명 as 본부명, a.지사명, a.지점명, a.팀명, a.사원코드, a.사원명, a.직책, a.퇴직여부, b.순서3
	into	#사원마스터
	from	사원마스터V as a (nolock)
			inner join #점포 as b
			on a.직상점포코드 = b.점포코드
	
	CREATE NONCLUSTERED INDEX idx_#사원마스터 on #사원마스터(본부,지사,지점,팀,사원코드);

	select	a.본부, a.지사, a.지점, a.팀, a.본부명, a.지사명, a.지점명, a.팀명, a.사원코드, a.사원명, a.직책, j.재적수, j.특별위촉여부, 0 순서3
	into	#사원마스터v	
	from	F_재적기준_사용인코드_전체기준(@조회년월+'31') as j
			inner join 사원마스터v as a (nolock)
			on j.사원코드 = a.사원코드
    
	CREATE NONCLUSTERED INDEX idx_#사원마스터v on #사원마스터v(사원코드);

	/*
	select	a.본부, a.지사, a.지점, a.팀, a.단축본부명 as 본부명, a.지사명, a.지점명, a.팀명, a.사원코드, a.사원명, a.직책, a.퇴직여부, b.순서3
	into	#사원마스터
	from	사원마스터V as a (nolock)
			inner join #점포 as b
			on a.직상점포 = b.점포코드
	CREATE NONCLUSTERED INDEX idx_#사원마스터 on #사원마스터(사원코드);

	select	a.본부, a.지사, a.지점, a.팀, a.본부명, a.지사명, a.지점명, a.팀명, a.사원코드, a.사원명, a.직책, a.퇴직여부, a.순서3
	into	#사원마스터v	
	from	F_재적기준_사용인코드_전체기준(@조회년월+'31') as j
			inner join #사원마스터 as a (nolock)
			on j.사원코드 = a.사원코드
    CREATE NONCLUSTERED INDEX idx_#사원마스터v on #사원마스터v(사원코드);
	*/
	/*
	-- 조직별 재적 집계
	select	본부, 지사, 지점, 팀, 본부명, 지사명, 지점명, 팀명, count(사원코드) as 재적수
	into	#조직별재적
	from	#사원마스터v
	group by 본부, 지사, 지점, 팀, 본부명, 지사명, 지점명, 팀명
	CREATE NONCLUSTERED INDEX idx_#조직별재적 on #조직별재적(본부,지사,지점,팀);
	*/

	-- 계약업로드 당월 기본 자료 집계
	insert into #계약_장기신계약업로드_당월(사원코드, 보험사코드, 보험사명, 월납P, 환산성적, 순서3, 순서4)
	select	모집인사원코드, 보험사코드, isnull(s1.NM_CODE, '') as 보험사명
			, isnull(월납P, 0) as 월납P  
			,  a.환산보험료  as 환산성적
			, 0 순서3, 10 as 순서4
	from	계약_장기신계약업로드 as a (nolock)

			inner join 사원마스터v as b(nolock)
			on a.모집인사원코드 = b.사원코드

			left outer join SY_HRCODE as s1(nolock)
			on s1.CL_CODE = 'IS01'
			and s1.CD_CODE = a.보험사코드
	where	계약일자 like @n기준월 + '%'
	--order by 순서3

	-- 계약업로드 전월 기본 자료 집계
	insert into #계약_장기신계약업로드_전월(사원코드, 건수, 월납P, 환산성적)
	select	모집인사원코드, count(보험사코드) as 건수, isnull(sum(월납P), 0) as 월납P, isnull(sum(환산보험료), 0) as 환산성적
	from	계약_장기신계약업로드 as a (nolock)

			inner join 사원마스터v as b(nolock)
			on a.모집인사원코드 = b.사원코드
	where	계약일자 like @n기준전월 + '%'
	group by 모집인사원코드

	-- 계약업로드 전전월 기본 자료 집계
	insert into #계약_장기신계약업로드_전전월(사원코드, 건수, 월납P, 환산성적)
	select	모집인사원코드, count(보험사코드) as 건수, isnull(sum(월납P), 0) as 월납P, isnull(sum(환산보험료), 0) as 환산성적
	from	계약_장기신계약업로드 as a (nolock)

			inner join 사원마스터v as b(nolock)
			on a.모집인사원코드 = b.사원코드
	where	계약일자 like @n기준전전월 + '%'
	group by 모집인사원코드

	-- 계약업로드 전전전월 기본 자료 집계
	insert into #계약_장기신계약업로드_전전전월(사원코드, 건수, 월납P, 환산성적)
	select	모집인사원코드, count(보험사코드) as 건수, isnull(sum(월납P), 0) as 월납P, isnull(sum(환산보험료), 0) as 환산성적
	from	계약_장기신계약업로드 as a (nolock)

			inner join 사원마스터v as b(nolock)
			on a.모집인사원코드 = b.사원코드
	where	계약일자 like @n기준전전전월 + '%'
	group by 모집인사원코드

	-- 계약업로드 전년 기본 자료 집계
	insert into #계약_장기신계약업로드_전년(사원코드, 건수, 월납P, 환산성적)
	select	모집인사원코드, count(보험사코드) as 건수, isnull(sum(월납P), 0) as 월납P, isnull(sum(환산보험료), 0) as 환산성적
	from	계약_장기신계약업로드 as a (nolock)

			inner join 사원마스터v as b(nolock)
			on a.모집인사원코드 = b.사원코드
	where	계약일자 like @n기준전년 + '%'
	group by 모집인사원코드

	-- FP입보 기본 자료 집계
	insert into #FP입보_임시(사원코드
				, 보증보험, 보증보험_금액, 어음공증, 어음공증_금액
				, 근저당설정, 근저당설정_금액, 질권설정, 질권설정_금액
				, 현금예치, 현금예치_금액, 기타, 기타_금액)
	select	a.사원코드
			, isnull(count(distinct(case when 가입방식 = 'A' then a.사원코드 else null end)), 0) as 보증보험
			, isnull(sum(case when 가입방식 = 'A' then isnull(가입금액, 0) else 0 end), 0) as 보증보험_금액

			, isnull(count(distinct(case when 가입방식 not in ('A', 'C', 'D') then a.사원코드 else null end)), 0) as 어음공증
			, isnull(sum(case when 가입방식 not in ('A', 'C', 'D') then isnull(가입금액, 0) else 0 end), 0) as 어음공증_금액

			, isnull(count(distinct(case when 가입방식 = 'C' then a.사원코드 else null end)), 0) as 근저당설정
			, isnull(sum(case when 가입방식 = 'C' then isnull(가입금액, 0) else 0 end), 0) as 근저당설정_금액

			, isnull(count(distinct(case when 가입방식 = 'D' then a.사원코드 else null end)), 0) as 질권설정
			, isnull(sum(case when 가입방식 = 'D' then isnull(가입금액, 0) else 0 end), 0) as 질권설정_금액

			, isnull(count(distinct(case when 가입방식 = 'E' then a.사원코드 else null end)), 0) as 현금예치
			, isnull(sum(case when 가입방식 = 'E' then isnull(가입금액, 0) else 0 end) , 0) as 현금예치_금액

			, isnull(count(distinct(case when 가입방식 = 'Z' then a.사원코드 else null end)), 0) as 기타
			, isnull(sum(case when 가입방식 = 'Z' then isnull(가입금액, 0) else 0 end), 0) as 기타_금액
	from	사원_FP입보관리 as a(nolock)

			inner join 사원마스터v as b(nolock)
			on a.사원코드 = b.사원코드
	where	심사상태 = 'S02'
	and		보험상태 = 'IS8701'
	and		CONVERT(NVARCHAR(8), GETDATE(), 112) between 보험시작일 and 보험종료일
	group by a.사원코드


	-- 2017.01.11 점포장 입보추가 
	insert into #FP입보_임시(사원코드
				, 보증보험, 보증보험_금액, 어음공증, 어음공증_금액
				, 근저당설정, 근저당설정_금액, 질권설정, 질권설정_금액
				, 현금예치, 현금예치_금액, 기타, 기타_금액)
	SELECT  B.협회등록지점장코드
	,		0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, ISNULL(SUM(A.입보총액),0)

	FROM	BR_GUARANTEE_SHORTS_BRANCH_VER3	A(nolock)
			LEFT OUTER JOIN 점포마스터		B(nolock) ON A.점포코드 = B.점포코드
			
	WHERE	A.업적년월 = @n기준전월
	AND		ISNULL(A.입보총액,0) <> 0 
	group by B.협회등록지점장코드


	insert into #FP입보(사원코드
				, 보증보험, 보증보험_금액, 어음공증, 어음공증_금액
				, 근저당설정, 근저당설정_금액, 질권설정, 질권설정_금액
				, 현금예치, 현금예치_금액, 기타, 기타_금액)
	SELECT	사원코드
	,		CASE WHEN ISNULL(SUM(보증보험),0) > 0 THEN 1 ELSE 0 END  
	,		ISNULL(SUM(보증보험_금액),0)

	,		CASE WHEN ISNULL(SUM(어음공증),0) > 0 THEN 1 ELSE 0 END  
	,		ISNULL(SUM(어음공증_금액),0)

	,		CASE WHEN ISNULL(SUM(근저당설정),0) > 0 THEN 1 ELSE 0 END  
	,		ISNULL(SUM(근저당설정_금액),0)

	,		CASE WHEN ISNULL(SUM(질권설정),0) > 0 THEN 1 ELSE 0 END
	,		ISNULL(SUM(질권설정_금액),0)
	
	,		CASE WHEN ISNULL(SUM(현금예치),0) > 0 THEN 1 ELSE 0 END
	,		ISNULL(SUM(현금예치_금액),0)

	,		CASE WHEN ISNULL(SUM(기타),0) > 0 THEN 1 ELSE 0 END
	,		ISNULL(SUM(기타_금액),0)
	FROM	#FP입보_임시

	GROUP BY 사원코드



	-- 수수료 기본 자료 집계
	insert into #수수료(점포코드, 총수수료)
	select	CD_COMPANY as 점포코드
			, isnull(sum(case when left(ISRCORPCD, 4) in ('ISR1', 'ISR2') then WIL_PAYMENT else 0 end), 0) as 총수수료
	from	IS_PAYINGOUT as a(nolock)
			--inner join #점포 as b
			--on a.CD_COMPANY = b.점포코드
	where	ACCYYMM = @n기준전월
	group by CD_COMPANY

	-- 임차현황 기본 자료 집계
	insert into #임차현황(점포코드, 보험사명, 임차년월, 임차면적, 전용면적, 보증금, 월임차료, 월관리비, 집기, 인테리어, 목표계)
	select	a.점포코드
			, case when count(보험사코드) > 1 then '복수' else max(s1.NM_CODE) end as 보험사명
			, case when count(보험사코드) > 1 then '' else max(a.임차개시일) end as 임차년월
			, isnull(sum(임차면적), 0) as 임차면적
			, isnull(sum(전용면적), 0) as 전용면적
			, isnull(sum(보증금), 0) as 보증금
			, isnull(sum(월임차료), 0) as 월임차료
			, isnull(sum(월관리비), 0) as 월관리비
			, isnull(sum(집기), 0) as 집기
			, isnull(sum(인테리어), 0) as 인테리어
			, isnull(sum(목표계), 0) as 목표계
	from	점포_임차정보 as a(nolock)

			--inner join #점포 as b
			--on a.점포코드 = b.점포코드

			left outer join SY_HRCODE as s1
			on s1.CL_CODE = 'IS01'
			and a.보험사코드 = s1.CD_CODE
	where	임차상태 = 'A'
	group by a.점포코드
	
	/*
	-- 조직별 재적 집계
	select	a.본부 as 본부코드, a.지사 as 지사코드, a.지점 as 지점코드, a.팀 as 팀코드
			, a.본부명, a.지사명, a.지점명, a.팀명
			, count(a.사원코드) as 재적수, count(c.사원코드) as 특별위촉재적수
	into	#조직별재적
	from	#사원마스터v as a
			left outer join 사원_상세1 as c	on a.사원코드 = c.사원코드 and c.특별위촉여부 = 'T'
	where	a.퇴직여부 <> 'T'
	group by a.본부, a.지사, a.지점, a.팀, a.본부명, a.지사명, a.지점명, a.팀명
	*/

	-- 조직별 재적 집계
	select	본부 AS 본부코드, 지사 as 지사코드, 지점  as 지점코드, 팀 as 팀코드, 본부명, 지사명, 지점명, 팀명,사원코드, sum(a.재적수) as 재적수, sum(a.특별위촉여부) as 특별위촉재적수
	 into	#조직별재적  -- drop table #조직별재적
	from	#사원마스터v as a 
	group by 본부, 지사, 지점, 팀, 본부명, 지사명, 지점명, 팀명, 사원코드
	 
	CREATE NONCLUSTERED INDEX idx_#조직별재적 on #조직별재적(본부코드,지사코드,지점코드,팀코드);
	  


	-- 현재 사용되는 보험사코드 Cursor 생성
	declare 보험사코드 CURSOR FOR

		select CD_CODE as 보험사코드, NM_CODE as 보험사명
		from SY_HRCODE
		where CL_CODE = 'IS01'
		and CD_CODE <> '*'
		and YN_USE = 'T'

		union all

		select CD_CODE as 보험사코드, NM_CODE as 보험사명
		from SY_HRCODE
		where CL_CODE = 'IS01'
		and CD_CODE in ('ISR100', 'ISR200') 

	OPEN 보험사코드;

	FETCH 보험사코드 INTO @n보험사코드, @n보험사명

	-- Cursor로 집계된 보험사 만큼 Loop 하여 보험사별 집계용 쿼리를 변수에 할당
	while @@fetch_status <> -1
	begin
		-- 계약업로드 자료 집계용 Table 생성에 사용될 쿼리 문장
		select @SUBCREATESQL1 = @SUBCREATESQL1 + ', ' + @n보험사명 + '_건수		numeric(18, 0)	default 0.0'
		select @SUBCREATESQL1 = @SUBCREATESQL1 + ', ' + @n보험사명 + '_월납P	numeric(18, 0)	default 0.0'
		select @SUBCREATESQL1 = @SUBCREATESQL1 + ', ' + @n보험사명 + '_환산성적	numeric(18, 0)	default 0.0'

		-- 계약 업로드 자료 집계 Insert에 사용될 쿼리 문장
		select @SUBINSERTSQL1 = @SUBINSERTSQL1 + ', ' + @n보험사명 + '_건수, ' + @n보험사명 + '_월납P, ' + @n보험사명 + '_환산성적'

		-- 계약 업로드 자료 집계 Insert -> Select에 사용될 쿼리 문장
		if @n보험사코드 in ('ISR100', 'ISR200') -- 생보전체, 손보전체
		begin
			select @SUBSELECTSQL3 = @SUBSELECTSQL3 + ', sum(case when left(보험사코드, 4) = ''' + left(@n보험사코드, 4) + ''' then 1 else 0 end) as ' + @n보험사명 + '_건수'
			select @SUBSELECTSQL3 = @SUBSELECTSQL3 + ', sum(case when left(보험사코드, 4) = ''' + left(@n보험사코드, 4) + ''' then 월납P else 0 end) as ' + @n보험사명 + '_월납P'
			select @SUBSELECTSQL3 = @SUBSELECTSQL3 + ', sum(case when left(보험사코드, 4) = ''' + left(@n보험사코드, 4) + ''' then 환산성적 else 0 end) as ' + @n보험사명 + '_환산성적'
		end -- end of if @n보험사코드 in ('ISR100', 'ISR200')
		else -- 생보 및 손보
		begin
			if left(@n보험사코드, 4) = 'ISR1' -- 보험사가 생보인 경우
			begin
				select @SUBSELECTSQL1 = @SUBSELECTSQL1 + ', sum(case when 보험사코드 = ''' + @n보험사코드 + ''' then 1 else 0 end) as ' + @n보험사명 + '_건수'
				select @SUBSELECTSQL1 = @SUBSELECTSQL1 + ', sum(case when 보험사코드 = ''' + @n보험사코드 + ''' then 월납P else 0 end) as ' + @n보험사명 + '_월납P'
				select @SUBSELECTSQL1 = @SUBSELECTSQL1 + ', sum(case when 보험사코드 = ''' + @n보험사코드 + ''' then 환산성적 else 0 end) as ' + @n보험사명 + '_환산성적'
			end -- end of if left(@n보험사코드, 4) = 'ISR1'
			else -- 보험사가 손보인 경우
			begin
				select @SUBSELECTSQL2 = @SUBSELECTSQL2 + ', sum(case when 보험사코드 = ''' + @n보험사코드 + ''' then 1 else 0 end) as ' + @n보험사명 + '_건수'
				select @SUBSELECTSQL2 = @SUBSELECTSQL2 + ', sum(case when 보험사코드 = ''' + @n보험사코드 + ''' then 월납P else 0 end) as ' + @n보험사명 + '_월납P'
				select @SUBSELECTSQL2 = @SUBSELECTSQL2 + ', sum(case when 보험사코드 = ''' + @n보험사코드 + ''' then 환산성적 else 0 end) as ' + @n보험사명 + '_환산성적'
			end -- end of else
		end -- end of else

		-- 회사계, 본부별, 지사별, 지점별, 팀별 집계 Select into 문장에 사용되어질 쿼리
		if @n보험사코드 in ('ISR100', 'ISR200') -- 생보전체, 손보전체
		begin
			select @SUBSELSQL3 = @SUBSELSQL3 + ', isnull(sum(' + @n보험사명 + '_건수), 0) as ' + @n보험사명 + '_건수'
			select @SUBSELSQL3 = @SUBSELSQL3 + ', convert(numeric(18, 0), isnull(sum(' + @n보험사명 + '_월납P), 0)) as ' + @n보험사명 + '_월납P'
			select @SUBSELSQL3 = @SUBSELSQL3 + ', convert(numeric(18, 0), isnull(sum(' + @n보험사명 + '_환산성적), 0)) as ' + @n보험사명 + '_환산성적'
		end -- end of if @n보험사코드 in ('ISR100', 'ISR200')
		else -- 생보 및 손보
		begin
			if left(@n보험사코드, 4) = 'ISR1' -- 보험사가 생보인 경우
			begin
				select @SUBSELSQL1 = @SUBSELSQL1 + ', isnull(sum(' + @n보험사명 + '_건수), 0) as ' + @n보험사명 + '_건수'
				select @SUBSELSQL1 = @SUBSELSQL1 + ', convert(numeric(18, 0), isnull(sum(' + @n보험사명 + '_월납P), 0)) as ' + @n보험사명 + '_월납P'
				select @SUBSELSQL1 = @SUBSELSQL1 + ', convert(numeric(18, 0), isnull(sum(' + @n보험사명 + '_환산성적), 0)) as ' + @n보험사명 + '_환산성적'
			end -- end of if left(@n보험사코드, 4) = 'ISR1'
			else -- 보험사가 손보인 경우
			begin
				select @SUBSELSQL2 = @SUBSELSQL2 + ', isnull(sum(' + @n보험사명 + '_건수), 0) as ' + @n보험사명 + '_건수'
				select @SUBSELSQL2 = @SUBSELSQL2 + ', convert(numeric(18, 0), isnull(sum(' + @n보험사명 + '_월납P), 0)) as ' + @n보험사명 + '_월납P'
				select @SUBSELSQL2 = @SUBSELSQL2 + ', convert(numeric(18, 0), isnull(sum(' + @n보험사명 + '_환산성적), 0)) as ' + @n보험사명 + '_환산성적'
			end -- end of else
		end -- end of else

		FETCH 보험사코드 INTO @n보험사코드, @n보험사명
	end -- end of while @@fetch_status <> -1

	CLOSE 보험사코드;
	deallocate 보험사코드;


	-- 계약업로드 자료 집계용 Table 생성 쿼리 문장(Part 1)
	select @CREATEBEGINSQL1		= @CREATEBEGINSQL1		+ 'create table #계약_장기신계약업로드_자료('
	select @CREATEBEGINSQL1		= @CREATEBEGINSQL1		+ '	본부코드					varchar(10)'
	select @CREATEBEGINSQL1		= @CREATEBEGINSQL1		+ '	, 지사코드					varchar(10)'
	select @CREATEBEGINSQL1		= @CREATEBEGINSQL1		+ '	, 지점코드					varchar(10)'
	select @CREATEBEGINSQL1		= @CREATEBEGINSQL1		+ '	, 팀코드					varchar(10)'
	select @CREATEBEGINSQL1		= @CREATEBEGINSQL1		+ '	, 본부명					varchar(50)'
	select @CREATEBEGINSQL1		= @CREATEBEGINSQL1		+ '	, 지사명					varchar(50)'
	select @CREATEBEGINSQL1		= @CREATEBEGINSQL1		+ '	, 지점명					varchar(50)'
	select @CREATEBEGINSQL1		= @CREATEBEGINSQL1		+ '	, 팀명						varchar(50)'
	select @CREATEBEGINSQL1		= @CREATEBEGINSQL1		+ '	, 사원코드					varchar(10)'
	select @CREATEBEGINSQL1		= @CREATEBEGINSQL1		+ '	, 사원명					varchar(50)'

	select @CREATEBEGINSQL1		= @CREATEBEGINSQL1		+ '	, 영업유무					varchar(10)'
	select @CREATEBEGINSQL1		= @CREATEBEGINSQL1		+ '	, 특별위촉재적				varchar(10)'
	select @CREATEBEGINSQL1		= @CREATEBEGINSQL1		+ '	, 재적						int				default 0'
	select @CREATEBEGINSQL1		= @CREATEBEGINSQL1		+ '	, 실적인원					int				default 0'
	select @CREATEBEGINSQL1		= @CREATEBEGINSQL1		+ '	, 인당생산성				int				default 0'

	-- 계약업로드 자료 집계용 Table 생성 쿼리 문장(Part 2)
	select @CREATEBEGINSQL2		= @CREATEBEGINSQL2		+ '	, 보증보험					int				default 0'
	select @CREATEBEGINSQL2		= @CREATEBEGINSQL2		+ '	, 보증보험_금액				numeric(18, 0)	default 0'
	select @CREATEBEGINSQL2		= @CREATEBEGINSQL2		+ '	, 어음공증					int				default 0'
	select @CREATEBEGINSQL2		= @CREATEBEGINSQL2		+ '	, 어음공증_금액				numeric(18, 0)	default 0'
	select @CREATEBEGINSQL2		= @CREATEBEGINSQL2		+ '	, 근저당설정				int				default 0'
	select @CREATEBEGINSQL2		= @CREATEBEGINSQL2		+ '	, 근저당설정_금액			numeric(18, 0)	default 0'
	select @CREATEBEGINSQL2		= @CREATEBEGINSQL2		+ '	, 질권설정					int				default 0'
	select @CREATEBEGINSQL2		= @CREATEBEGINSQL2		+ '	, 질권설정_금액				numeric(18, 0)	default 0'
	select @CREATEBEGINSQL2		= @CREATEBEGINSQL2		+ '	, 현금예치					int				default 0'
	select @CREATEBEGINSQL2		= @CREATEBEGINSQL2		+ '	, 현금예치_금액				numeric(18, 0)	default 0'
	select @CREATEBEGINSQL2		= @CREATEBEGINSQL2		+ '	, 기타						int				default 0'
	select @CREATEBEGINSQL2		= @CREATEBEGINSQL2		+ '	, 기타_금액					numeric(18, 0)	default 0'
	select @CREATEBEGINSQL2		= @CREATEBEGINSQL2		+ '	, FP입보현황계				int				default 0'
	select @CREATEBEGINSQL2		= @CREATEBEGINSQL2		+ '	, FP입보현황계_금액			numeric(18, 0)	default 0'
	select @CREATEBEGINSQL2		= @CREATEBEGINSQL2		+ '	, 미입보					int				default 0'
	select @CREATEBEGINSQL2		= @CREATEBEGINSQL2		+ '	, 입보율					numeric(18, 2)	default 0.00'

	-- 계약업로드 자료 집계용 Table 생성 쿼리 문장(Part 3)
	select @CREATEBEGINSQL3		= @CREATEBEGINSQL3		+ '	, 수수료					numeric(18, 0)	default 0'

	-- 계약업로드 자료 집계용 Table 생성 쿼리 문장(Part 4)
	select @CREATEBEGINSQL4		= @CREATEBEGINSQL4		+ '	, 보험사명					varchar(50)'
	select @CREATEBEGINSQL4		= @CREATEBEGINSQL4		+ '	, 임차년월					varchar(8)'
	select @CREATEBEGINSQL4		= @CREATEBEGINSQL4		+ '	, 임차면적					numeric(18, 0)	default 0'
	select @CREATEBEGINSQL4		= @CREATEBEGINSQL4		+ '	, 전용면적					numeric(18, 0)	default 0'
	select @CREATEBEGINSQL4		= @CREATEBEGINSQL4		+ '	, 보증금					numeric(18, 0)	default 0'
	select @CREATEBEGINSQL4		= @CREATEBEGINSQL4		+ '	, 월임차료					numeric(18, 0)	default 0'
	select @CREATEBEGINSQL4		= @CREATEBEGINSQL4		+ '	, 월관리비					numeric(18, 0)	default 0'
	select @CREATEBEGINSQL4		= @CREATEBEGINSQL4		+ '	, 집기						numeric(18, 0)	default 0'
	select @CREATEBEGINSQL4		= @CREATEBEGINSQL4		+ '	, 인테리어					numeric(18, 0)	default 0'
	select @CREATEBEGINSQL4		= @CREATEBEGINSQL4		+ '	, 목표계					numeric(18, 0)	default 0'

	-- 계약업로드 자료 집계용 Table 생성 쿼리 문장(Part 5)
	select @CREATEBEGINSQL5		= @CREATEBEGINSQL5		+ '	, 전년_건수					int				default 0'
	select @CREATEBEGINSQL5		= @CREATEBEGINSQL5		+ '	, 전년_월납P				numeric(18, 0)	default 0'
	select @CREATEBEGINSQL5		= @CREATEBEGINSQL5		+ '	, 전년_환산성적				numeric(18, 0)	default 0'

	select @CREATEBEGINSQL5		= @CREATEBEGINSQL5		+ '	, 전월_건수					int				default 0'
	select @CREATEBEGINSQL5		= @CREATEBEGINSQL5		+ '	, 전월_월납P				numeric(18, 0)	default 0'
	select @CREATEBEGINSQL5		= @CREATEBEGINSQL5		+ '	, 전월_환산성적				numeric(18, 0)	default 0'

	select @CREATEBEGINSQL5		= @CREATEBEGINSQL5		+ '	, 전전월_건수				int				default 0'
	select @CREATEBEGINSQL5		= @CREATEBEGINSQL5		+ '	, 전전월_월납P				numeric(18, 0)	default 0'
	select @CREATEBEGINSQL5		= @CREATEBEGINSQL5		+ '	, 전전월_환산성적			numeric(18, 0)	default 0'

	select @CREATEBEGINSQL5		= @CREATEBEGINSQL5		+ '	, 전전전월_건수				int				default 0'
	select @CREATEBEGINSQL5		= @CREATEBEGINSQL5		+ '	, 전전전월_월납P			numeric(18, 0)	default 0'
	select @CREATEBEGINSQL5		= @CREATEBEGINSQL5		+ '	, 전전전월_환산성적			numeric(18, 0)	default 0'

	select @CREATEBEGINSQL5		= @CREATEBEGINSQL5		+ '	, 직전3개월_평균_건수		int				default 0'
	select @CREATEBEGINSQL5		= @CREATEBEGINSQL5		+ '	, 직전3개월_평균_월납P		numeric(18, 0)	default 0'
	select @CREATEBEGINSQL5		= @CREATEBEGINSQL5		+ '	, 직전3개월_평균_환산성적	numeric(18, 0)	default 0'

	select @CREATEBEGINSQL5		= @CREATEBEGINSQL5		+ '	, 당월_건수					int				default 0'
	select @CREATEBEGINSQL5		= @CREATEBEGINSQL5		+ '	, 전월_건수_대비			numeric(18, 2)	default 0.00'
	select @CREATEBEGINSQL5		= @CREATEBEGINSQL5		+ '	, 전년_건수_대비			numeric(18, 2)	default 0.00'
	select @CREATEBEGINSQL5		= @CREATEBEGINSQL5		+ '	, 당월_월납P				numeric(18, 0)	default 0'
	select @CREATEBEGINSQL5		= @CREATEBEGINSQL5		+ '	, 전월_월납P_대비			numeric(18, 2)	default 0.00'
	select @CREATEBEGINSQL5		= @CREATEBEGINSQL5		+ '	, 전년_월납P_대비			numeric(18, 2)	default 0.00'
	select @CREATEBEGINSQL5		= @CREATEBEGINSQL5		+ '	, 당월_환산성적				numeric(18, 0)	default 0'
	select @CREATEBEGINSQL5		= @CREATEBEGINSQL5		+ '	, 전월_환산성적_대비		numeric(18, 2)	default 0.00'
	select @CREATEBEGINSQL5		= @CREATEBEGINSQL5		+ '	, 전년_환산성적_대비		numeric(18, 2)	default 0.00'

	-- 계약업로드 자료 집계용 Table 생성 쿼리 문장(Part 3)
	select @CREATEENDSQL		= @CREATEENDSQL			+ '	, 순서3						numeric(18, 0)	default 0'
	select @CREATEENDSQL		= @CREATEENDSQL			+ '	, 순서4						int				default 0'
	select @CREATEENDSQL		= @CREATEENDSQL			+ ')'

	-- 계약업로드 자료 집계용 Table index 생성 쿼리 문장
	select @INDEXSQL			= @INDEXSQL				+ 'CREATE NONCLUSTERED INDEX idx_계약_장기신계약업로드_자료 on #계약_장기신계약업로드_자료(사원코드);'


	-- 계약 업로드 자료 집계 Insert -> Select 쿼리 문장(Part 1)
	select @INSERTBEGINSQL1		= @INSERTBEGINSQL1		+ 'insert into #계약_장기신계약업로드_자료(사원코드, 실적인원'

	-- 계약 업로드 자료 집계 Insert -> Select 쿼리 문장(Part 2)
	select @INSERTENDSQL		= @INSERTENDSQL			+ ', 당월_건수, 당월_월납P, 당월_환산성적'
	select @INSERTENDSQL		= @INSERTENDSQL			+ ', 순서3, 순서4'
	select @INSERTENDSQL		= @INSERTENDSQL			+ ')'

	-- 계약 업로드 자료 집계 Insert -> Select 쿼리 문장(Part 3)
	select @SELECTBEGINSQL1		= @SELECTBEGINSQL1		+ ' select	a.사원코드, case when isnull(b.사원코드, '''') <> '''' then 1 else 0 end '

	-- 계약 업로드 자료 집계 Insert -> Select 쿼리 문장(Part 4)
	select @SELECTENDSQL		= @SELECTENDSQL			+ '			, count(보험사코드) as 당월_건수 '
	select @SELECTENDSQL		= @SELECTENDSQL			+ '			, isnull(sum(월납P), 0) as 당월_월납P '
	select @SELECTENDSQL		= @SELECTENDSQL			+ '			, isnull(sum(환산성적), 0) as 당월_환산성적 '
	select @SELECTENDSQL		= @SELECTENDSQL			+ '			, a.순서3, 10 as 순서4 '
	select @SELECTENDSQL		= @SELECTENDSQL			+ ' from	#사원마스터v as a '
	select @SELECTENDSQL		= @SELECTENDSQL			+ '			left outer join #계약_장기신계약업로드_당월 as b '
	select @SELECTENDSQL		= @SELECTENDSQL			+ '			on a.사원코드 = b.사원코드 '
	select @SELECTENDSQL		= @SELECTENDSQL			+ ' group by a.사원코드, b.사원코드, a.순서3 '

	-- 계약 업로드 자료에 조직코드 및 조직명, 특별위촉재적수 Update 쿼리 문장
	select @UPDATESQL1			= @UPDATESQL1			+ ' update	a '
	select @UPDATESQL1			= @UPDATESQL1			+ ' set		본부코드		= b.본부 '
	select @UPDATESQL1			= @UPDATESQL1			+ '			, 지사코드		= b.지사 '
	select @UPDATESQL1			= @UPDATESQL1			+ '			, 지점코드		= b.지점 '
	select @UPDATESQL1			= @UPDATESQL1			+ '			, 팀코드		= b.팀 '
	select @UPDATESQL1			= @UPDATESQL1			+ '			, 본부명		= b.본부명 '
	select @UPDATESQL1			= @UPDATESQL1			+ '			, 지사명		= b.지사명 '
	select @UPDATESQL1			= @UPDATESQL1			+ '			, 지점명		= b.지점명 '
	select @UPDATESQL1			= @UPDATESQL1			+ '			, 팀명			= b.팀명 '
	select @UPDATESQL1			= @UPDATESQL1			+ '			, 사원명		= b.사원명 '
	select @UPDATESQL1			= @UPDATESQL1			+ '			, 특별위촉재적	= (case when isnull(c.특별위촉여부, '''') = ''T'' then ''O'' else ''X'' end) '
	select @UPDATESQL1			= @UPDATESQL1			+ ' from	#계약_장기신계약업로드_자료 as a '
	select @UPDATESQL1			= @UPDATESQL1			+ '			inner join #사원마스터v as b '
	select @UPDATESQL1			= @UPDATESQL1			+ '			on a.사원코드 = b.사원코드 '
	select @UPDATESQL1			= @UPDATESQL1			+ '			left outer join 사원_상세1 as c '
	select @UPDATESQL1			= @UPDATESQL1			+ '			on b.사원코드 = c.사원코드 '

	-- 계약 업로드 자료에 FP현황 Update 쿼리 문장
	select @UPDATESQL2			= @UPDATESQL2			+ ' update	a '
	select @UPDATESQL2			= @UPDATESQL2			+ ' set		보증보험			= isnull(b.보증보험, 0) '
	select @UPDATESQL2			= @UPDATESQL2			+ '			, 보증보험_금액		= isnull(b.보증보험_금액, 0) '
	select @UPDATESQL2			= @UPDATESQL2			+ '			, 어음공증			= isnull(b.어음공증, 0) '
	select @UPDATESQL2			= @UPDATESQL2			+ '			, 어음공증_금액		= isnull(b.어음공증_금액, 0) '
	select @UPDATESQL2			= @UPDATESQL2			+ '			, 근저당설정		= isnull(b.근저당설정, 0) '
	select @UPDATESQL2			= @UPDATESQL2			+ '			, 근저당설정_금액	= isnull(b.근저당설정_금액, 0) '
	select @UPDATESQL2			= @UPDATESQL2			+ '			, 질권설정			= isnull(b.질권설정, 0) '
	select @UPDATESQL2			= @UPDATESQL2			+ '			, 질권설정_금액		= isnull(b.질권설정_금액, 0) '
	select @UPDATESQL2			= @UPDATESQL2			+ '			, 현금예치			= isnull(b.현금예치, 0) '
	select @UPDATESQL2			= @UPDATESQL2			+ '			, 현금예치_금액		= isnull(b.현금예치_금액, 0) '
	select @UPDATESQL2			= @UPDATESQL2			+ '			, 기타				= isnull(b.기타, 0) '
	select @UPDATESQL2			= @UPDATESQL2			+ '			, 기타_금액			= isnull(b.기타_금액, 0) '
	select @UPDATESQL2			= @UPDATESQL2			+ '			, FP입보현황계		= CASE WHEN isnull(b.보증보험, 0) + isnull(b.어음공증, 0) + isnull(b.근저당설정, 0) + isnull(b.질권설정, 0) + isnull(b.현금예치, 0) + isnull(b.기타, 0)  > 0 THEN 1 ELSE 0 END'
	select @UPDATESQL2			= @UPDATESQL2			+ '			, FP입보현황계_금액	= isnull(b.보증보험_금액, 0) + isnull(b.어음공증_금액, 0) + isnull(b.근저당설정_금액, 0) + isnull(b.질권설정_금액, 0) + isnull(b.현금예치_금액, 0) + isnull(b.기타_금액, 0) '
	select @UPDATESQL2			= @UPDATESQL2			+ '			, 미입보			= case when isnull(b.사원코드, '''') = '''' then 1 else 0 end '
	select @UPDATESQL2			= @UPDATESQL2			+ ' from	#계약_장기신계약업로드_자료 as a '
	select @UPDATESQL2			= @UPDATESQL2			+ '			left outer join #FP입보 as b '
	select @UPDATESQL2			= @UPDATESQL2			+ '			on a.사원코드 = b.사원코드 '

	-- 계약 업로드 자료에 전월 데이터 Update 쿼리 문장
	select @UPDATESQL3			= @UPDATESQL3			+ ' update	a '
	select @UPDATESQL3			= @UPDATESQL3			+ ' set		전월_건수 = isnull(b.건수, 0) '
	select @UPDATESQL3			= @UPDATESQL3			+ '			, 전월_월납P = isnull(b.월납P, 0) '
	select @UPDATESQL3			= @UPDATESQL3			+ '			, 전월_환산성적 = isnull(b.환산성적, 0) '
	select @UPDATESQL3			= @UPDATESQL3			+ ' from	#계약_장기신계약업로드_자료 as a '
	select @UPDATESQL3			= @UPDATESQL3			+ '			left outer join #계약_장기신계약업로드_전월 as b '
	select @UPDATESQL3			= @UPDATESQL3			+ '			on a.사원코드 = b.사원코드 '

	-- 계약 업로드 자료에 전전월 데이터 Update 쿼리 문장
	select @UPDATESQL4			= @UPDATESQL4			+ ' update	a '
	select @UPDATESQL4			= @UPDATESQL4			+ ' set		전전월_건수 = isnull(b.건수, 0) '
	select @UPDATESQL4			= @UPDATESQL4			+ '			, 전전월_월납P = isnull(b.월납P, 0) '
	select @UPDATESQL4			= @UPDATESQL4			+ '			, 전전월_환산성적 = isnull(b.환산성적, 0) '
	select @UPDATESQL4			= @UPDATESQL4			+ ' from	#계약_장기신계약업로드_자료 as a '
	select @UPDATESQL4			= @UPDATESQL4			+ '			left outer join #계약_장기신계약업로드_전전월 as b '
	select @UPDATESQL4			= @UPDATESQL4			+ '			on a.사원코드 = b.사원코드 '

	-- 계약 업로드 자료에 전전전월 데이터 Update 쿼리 문장
	select @UPDATESQL5			= @UPDATESQL5			+ ' update	a '
	select @UPDATESQL5			= @UPDATESQL5			+ ' set		전전전월_건수 = isnull(b.건수, 0) '
	select @UPDATESQL5			= @UPDATESQL5			+ '			, 전전전월_월납P = isnull(b.월납P, 0) '
	select @UPDATESQL5			= @UPDATESQL5			+ '			, 전전전월_환산성적 = isnull(b.환산성적, 0) '
	select @UPDATESQL5			= @UPDATESQL5			+ ' from	#계약_장기신계약업로드_자료 as a '
	select @UPDATESQL5			= @UPDATESQL5			+ '			left outer join #계약_장기신계약업로드_전전전월 as b '
	select @UPDATESQL5			= @UPDATESQL5			+ '			on a.사원코드 = b.사원코드 '

	-- 계약 업로드 자료에 전년 데이터 Update 쿼리 문장
	select @UPDATESQL6			= @UPDATESQL6			+ ' update	a '
	select @UPDATESQL6			= @UPDATESQL6			+ ' set		전년_건수 = isnull(b.건수, 0) '
	select @UPDATESQL6			= @UPDATESQL6			+ '			, 전년_월납P = isnull(b.월납P, 0) '
	select @UPDATESQL6			= @UPDATESQL6			+ '			, 전년_환산성적 = isnull(b.환산성적, 0) '
	select @UPDATESQL6			= @UPDATESQL6			+ ' from	#계약_장기신계약업로드_자료 as a '
	select @UPDATESQL6			= @UPDATESQL6			+ '			left outer join #계약_장기신계약업로드_전년 as b '
	select @UPDATESQL6			= @UPDATESQL6			+ '			on a.사원코드 = b.사원코드 '

	-- 계약 업로드 자료에 기타 데이터 Update 쿼리 문장
	select @UPDATESQL7			= @UPDATESQL7			+ ' update	a '
	select @UPDATESQL7			= @UPDATESQL7			+ ' set		직전3개월_평균_건수 = floor((전월_건수 + 전전월_건수 + 전전전월_건수) / 3) '
	select @UPDATESQL7			= @UPDATESQL7			+ '			, 직전3개월_평균_월납P = floor((전월_월납P + 전전월_월납P + 전전전월_월납P) / 3) '
	select @UPDATESQL7			= @UPDATESQL7			+ '			, 직전3개월_평균_환산성적 = floor((전월_월납P + 전전월_월납P + 전전전월_월납P) / 3) '

	select @UPDATESQL7			= @UPDATESQL7			+ '			, 전월_건수_대비 = (case when 전월_건수 = 0 then 0 else 당월_건수 / 전월_건수 * 100 end) '
	select @UPDATESQL7			= @UPDATESQL7			+ '			, 전년_건수_대비 = (case when 전년_건수 = 0 then 0 else 당월_건수 / 전년_건수 * 100 end) '
	select @UPDATESQL7			= @UPDATESQL7			+ '			, 전월_월납P_대비 = (case when 전월_월납P = 0 then 0 else 당월_월납P / 전월_월납P * 100 end) '
	select @UPDATESQL7			= @UPDATESQL7			+ '			, 전년_월납P_대비 = (case when 전년_월납P = 0 then 0 else 당월_월납P / 전년_월납P * 100 end) '
	select @UPDATESQL7			= @UPDATESQL7			+ '			, 전월_환산성적_대비 = (case when 전월_환산성적 = 0 then 0 else 당월_환산성적 / 전월_환산성적 * 100 end) '
	select @UPDATESQL7			= @UPDATESQL7			+ '			, 전년_환산성적_대비 = (case when 전년_환산성적 = 0 then 0 else 당월_환산성적 / 전년_환산성적 * 100 end) '
	select @UPDATESQL7			= @UPDATESQL7			+ ' from	#계약_장기신계약업로드_자료 as a '


	-- 회사계 집계 Select into 쿼리 문장(Part 1)
	select @ALLSELBEGINSQL1		= @ALLSELBEGINSQL1		+ ' select	'''' as 본부코드, '''' as 지사코드, '''' as 지점코드, '''' as 팀코드 '
	select @ALLSELBEGINSQL1		= @ALLSELBEGINSQL1		+ '			, ''회사계'' as 본부명, '''' as 지사명, '''' as 지점명, '''' as 팀명 '
	select @ALLSELBEGINSQL1		= @ALLSELBEGINSQL1		+ '			, '''' as 사원코드, '''' as 사원명 '
	select @ALLSELBEGINSQL1		= @ALLSELBEGINSQL1		+ '			, '''' as 영업유무 '
	select @ALLSELBEGINSQL1		= @ALLSELBEGINSQL1		+ '			, convert(varchar(10), isnull(sum(case when 특별위촉재적 = ''O'' then 1 else 0 end), ''0'')) as 특별위촉재적 '
	select @ALLSELBEGINSQL1		= @ALLSELBEGINSQL1		+ '			, isnull((select sum(재적수) from #조직별재적), 0) as 재적 '
	select @ALLSELBEGINSQL1		= @ALLSELBEGINSQL1		+ '			, isnull(sum(실적인원), 0) as 실적인원 '
	select @ALLSELBEGINSQL1		= @ALLSELBEGINSQL1		+ '			, convert(numeric(18, 0), 0) as 인당생산성 '

	-- 회사계 집계 Select into 쿼리 문장(Part 2)
	select @ALLSELBEGINSQL2		= @ALLSELBEGINSQL2		+ '			, isnull(sum(보증보험), 0) as 보증보험 '
	select @ALLSELBEGINSQL2		= @ALLSELBEGINSQL2		+ '			, convert(numeric(18, 0), isnull(sum(보증보험_금액), 0)) as 보증보험_금액 '
	select @ALLSELBEGINSQL2		= @ALLSELBEGINSQL2		+ '			, isnull(sum(어음공증), 0) as 어음공증 '
	select @ALLSELBEGINSQL2		= @ALLSELBEGINSQL2		+ '			, convert(numeric(18, 0), isnull(sum(어음공증_금액), 0)) as 어음공증_금액 '
	select @ALLSELBEGINSQL2		= @ALLSELBEGINSQL2		+ '			, isnull(sum(근저당설정), 0) as 근저당설정 '
	select @ALLSELBEGINSQL2		= @ALLSELBEGINSQL2		+ '			, convert(numeric(18, 0), isnull(sum(근저당설정_금액), 0)) as 근저당설정_금액 '
	select @ALLSELBEGINSQL2		= @ALLSELBEGINSQL2		+ '			, isnull(sum(질권설정), 0) as 질권설정 '
	select @ALLSELBEGINSQL2		= @ALLSELBEGINSQL2		+ '			, convert(numeric(18, 0), isnull(sum(질권설정_금액), 0)) as 질권설정_금액 '
	select @ALLSELBEGINSQL2		= @ALLSELBEGINSQL2		+ '			, isnull(sum(현금예치), 0) as 현금예치 '
	select @ALLSELBEGINSQL2		= @ALLSELBEGINSQL2		+ '			, convert(numeric(18, 0), isnull(sum(현금예치_금액), 0)) as 현금예치_금액 '
	select @ALLSELBEGINSQL2		= @ALLSELBEGINSQL2		+ '			, isnull(sum(기타), 0) as 기타 '
	select @ALLSELBEGINSQL2		= @ALLSELBEGINSQL2		+ '			, convert(numeric(18, 0), isnull(sum(기타_금액), 0)) as 기타_금액 '
	select @ALLSELBEGINSQL2		= @ALLSELBEGINSQL2		+ '			, isnull(sum(FP입보현황계), 0) as FP입보현황계 '
	select @ALLSELBEGINSQL2		= @ALLSELBEGINSQL2		+ '			, convert(numeric(18, 0), isnull(sum(FP입보현황계_금액), 0)) as FP입보현황계_금액 '
	select @ALLSELBEGINSQL2		= @ALLSELBEGINSQL2		+ '			, isnull(sum(미입보), 0) as 미입보 '
	select @ALLSELBEGINSQL2		= @ALLSELBEGINSQL2		+ '			, convert(numeric(18, 2), case when isnull(sum(실적인원), 0) = 0 then 0 else isnull(sum(FP입보현황계), 0) / isnull(sum(실적인원), 0) * 100 end) as 입보율 '

	-- 회사계 집계 Select into 쿼리 문장(Part 3)
	select @ALLSELBEGINSQL3		= @ALLSELBEGINSQL3		+ '			, convert(numeric(18, 0), isnull((select sum(총수수료) from #수수료), 0)) as 수수료 '

	-- 회사계 집계 Select into 쿼리 문장(Part 4)
	select @ALLSELBEGINSQL4		= @ALLSELBEGINSQL4		+ '			, '''' as 보험사명 '
	select @ALLSELBEGINSQL4		= @ALLSELBEGINSQL4		+ '			, '''' as 임차년월 '
	select @ALLSELBEGINSQL4		= @ALLSELBEGINSQL4		+ '			, convert(numeric(18, 0), isnull((select sum(임차면적) from #임차현황), 0)) as 임차면적 '
	select @ALLSELBEGINSQL4		= @ALLSELBEGINSQL4		+ '			, convert(numeric(18, 0), isnull((select sum(전용면적) from #임차현황), 0)) as 전용면적 '
	select @ALLSELBEGINSQL4		= @ALLSELBEGINSQL4		+ '			, convert(numeric(18, 0), isnull((select sum(보증금) from #임차현황), 0)) as 보증금 '
	select @ALLSELBEGINSQL4		= @ALLSELBEGINSQL4		+ '			, convert(numeric(18, 0), isnull((select sum(월임차료) from #임차현황), 0)) as 월임차료 '
	select @ALLSELBEGINSQL4		= @ALLSELBEGINSQL4		+ '			, convert(numeric(18, 0), isnull((select sum(월관리비) from #임차현황), 0)) as 월관리비 '
	select @ALLSELBEGINSQL4		= @ALLSELBEGINSQL4		+ '			, convert(numeric(18, 0), isnull((select sum(집기) from #임차현황), 0)) as 집기 '
	select @ALLSELBEGINSQL4		= @ALLSELBEGINSQL4		+ '			, convert(numeric(18, 0), isnull((select sum(인테리어) from #임차현황), 0)) as 인테리어 '
	select @ALLSELBEGINSQL4		= @ALLSELBEGINSQL4		+ '			, convert(numeric(18, 0), isnull((select sum(목표계) from #임차현황), 0)) as 목표계 '

	-- 회사계 집계 Select into 쿼리 문장(Part 5)
	select @ALLSELBEGINSQL5		= @ALLSELBEGINSQL5		+ '			, isnull(sum(전년_건수), 0) as 전년_건수 '
	select @ALLSELBEGINSQL5		= @ALLSELBEGINSQL5		+ '			, convert(numeric(18, 0), isnull(sum(전년_월납P), 0)) as 전년_월납P '
	select @ALLSELBEGINSQL5		= @ALLSELBEGINSQL5		+ '			, convert(numeric(18, 0), isnull(sum(전년_환산성적), 0)) as 전년_환산성적 '

	select @ALLSELBEGINSQL5		= @ALLSELBEGINSQL5		+ '			, isnull(sum(전월_건수), 0) as 전월_건수 '
	select @ALLSELBEGINSQL5		= @ALLSELBEGINSQL5		+ '			, convert(numeric(18, 0), isnull(sum(전월_월납P), 0)) as 전월_월납P '
	select @ALLSELBEGINSQL5		= @ALLSELBEGINSQL5		+ '			, convert(numeric(18, 0), isnull(sum(전월_환산성적), 0)) as 전월_환산성적 '

	select @ALLSELBEGINSQL5		= @ALLSELBEGINSQL5		+ '			, isnull(sum(전전월_건수), 0) as 전전월_건수 '
	select @ALLSELBEGINSQL5		= @ALLSELBEGINSQL5		+ '			, convert(numeric(18, 0), isnull(sum(전전월_월납P), 0)) as 전전월_월납P '
	select @ALLSELBEGINSQL5		= @ALLSELBEGINSQL5		+ '			, convert(numeric(18, 0), isnull(sum(전전월_환산성적), 0)) as 전전월_환산성적 '

	select @ALLSELBEGINSQL5		= @ALLSELBEGINSQL5		+ '			, isnull(sum(전전전월_건수), 0) as 전전전월_건수 '
	select @ALLSELBEGINSQL5		= @ALLSELBEGINSQL5		+ '			, convert(numeric(18, 0), isnull(sum(전전전월_월납P), 0)) as 전전전월_월납P '
	select @ALLSELBEGINSQL5		= @ALLSELBEGINSQL5		+ '			, convert(numeric(18, 0), isnull(sum(전전전월_환산성적), 0)) as 전전전월_환산성적 '

	select @ALLSELBEGINSQL5		= @ALLSELBEGINSQL5		+ '			, floor((isnull(sum(전월_건수), 0) + isnull(sum(전전월_건수), 0) + isnull(sum(전전전월_건수), 0)) / 3) as 직전3개월_평균_건수 '
	select @ALLSELBEGINSQL5		= @ALLSELBEGINSQL5		+ '			, convert(numeric(18, 0), floor((isnull(sum(전월_월납P), 0) + isnull(sum(전전월_월납P), 0) + isnull(sum(전전전월_월납P), 0)) / 3)) as 직전3개월_평균_월납P '
	select @ALLSELBEGINSQL5		= @ALLSELBEGINSQL5		+ '			, convert(numeric(18, 0), floor((isnull(sum(전월_환산성적), 0) + isnull(sum(전전월_환산성적), 0) + isnull(sum(전전전월_환산성적), 0)) / 3)) as 직전3개월_평균_환산성적 '

	select @ALLSELBEGINSQL5		= @ALLSELBEGINSQL5		+ '			, isnull(sum(당월_건수), 0) as 당월_건수 '
	select @ALLSELBEGINSQL5		= @ALLSELBEGINSQL5		+ '			, convert(numeric(18, 2), case when isnull(sum(전월_건수), 0) = 0 then 0 else isnull(sum(당월_건수), 0) / isnull(sum(전월_건수), 0) * 100 end) as 전월_건수_대비 '
	select @ALLSELBEGINSQL5		= @ALLSELBEGINSQL5		+ '			, convert(numeric(18, 2), case when isnull(sum(전년_건수), 0) = 0 then 0 else isnull(sum(당월_건수), 0) / isnull(sum(전년_건수), 0) * 100 end) as 전년_건수_대비 '
	select @ALLSELBEGINSQL5		= @ALLSELBEGINSQL5		+ '			, convert(numeric(18, 0), isnull(sum(당월_월납P), 0)) as 당월_월납P '
	select @ALLSELBEGINSQL5		= @ALLSELBEGINSQL5		+ '			, convert(numeric(18, 2), case when isnull(sum(전월_월납P), 0) = 0 then 0 else isnull(sum(당월_월납P), 0) / isnull(sum(전월_월납P), 0) * 100 end) as 전월_월납P_대비 '
	select @ALLSELBEGINSQL5		= @ALLSELBEGINSQL5		+ '			, convert(numeric(18, 2), case when isnull(sum(전년_월납P), 0) = 0 then 0 else isnull(sum(당월_월납P), 0) / isnull(sum(전년_월납P), 0) * 100 end) as 전년_월납P_대비 '
	select @ALLSELBEGINSQL5		= @ALLSELBEGINSQL5		+ '			, convert(numeric(18, 0), isnull(sum(당월_환산성적), 0)) as 당월_환산성적 '
	select @ALLSELBEGINSQL5		= @ALLSELBEGINSQL5		+ '			, convert(numeric(18, 2), case when isnull(sum(전월_환산성적), 0) = 0 then 0 else isnull(sum(당월_환산성적), 0) / isnull(sum(전월_환산성적), 0) * 100 end) as 전월_환산성적_대비 '
	select @ALLSELBEGINSQL5		= @ALLSELBEGINSQL5		+ '			, convert(numeric(18, 2), case when isnull(sum(전년_환산성적), 0) = 0 then 0 else isnull(sum(당월_환산성적), 0) / isnull(sum(전년_환산성적), 0) * 100 end) as 전년_환산성적_대비 '
	
	-- 회사계 집계 Select into 쿼리 문장(Part 6)
	select @ALLSELENDSQL		= @ALLSELENDSQL			+ '			, convert(numeric(18, 0), 0) as 순서3 '
	select @ALLSELENDSQL		= @ALLSELENDSQL			+ '			, 0 as 순서4 '
	select @ALLSELENDSQL		= @ALLSELENDSQL			+ ' into	#회사 '
	select @ALLSELENDSQL		= @ALLSELENDSQL			+ ' from	#계약_장기신계약업로드_자료 '

	-- 회사계 집계 Update 쿼리 문장
	select @ALLUPDATESQL		= @ALLUPDATESQL			+ ' update	a '
	select @ALLUPDATESQL		= @ALLUPDATESQL			+ ' set		인당생산성 = case when isnull(재적, 0) = 0 then 0 else floor(isnull(당월_월납P, 0) / isnull(재적, 0)) end '
	select @ALLUPDATESQL		= @ALLUPDATESQL			+ ' from	#회사 a '


	-- 본부별 집계 Select into 쿼리 문장(Part 1)
	select @BONBUSELBEGINSQL1	= @BONBUSELBEGINSQL1	+ ' select	본부코드, '''' as 지사코드, '''' as 지점코드, '''' as 팀코드 '
	select @BONBUSELBEGINSQL1	= @BONBUSELBEGINSQL1	+ '			, a.본부명, '''' as 지사명, '''' as 지점명, '''' as 팀명 '
	select @BONBUSELBEGINSQL1	= @BONBUSELBEGINSQL1	+ '			, '''' as 사원코드, '''' as 사원명 '
	select @BONBUSELBEGINSQL1	= @BONBUSELBEGINSQL1	+ '			, '''' as 영업유무 '
	select @BONBUSELBEGINSQL1	= @BONBUSELBEGINSQL1	+ '			, convert(varchar(10), ''0'') as 특별위촉재적 '
	select @BONBUSELBEGINSQL1	= @BONBUSELBEGINSQL1	+ '			, 0 as 재적 '
	select @BONBUSELBEGINSQL1	= @BONBUSELBEGINSQL1	+ '			, isnull(sum(실적인원), 0) as 실적인원 '
	select @BONBUSELBEGINSQL1	= @BONBUSELBEGINSQL1	+ '			, convert(numeric(18, 0), 0) as 인당생산성 '

	-- 본부별 집계 Select into 쿼리 문장(Part 2)
	select @BONBUSELBEGINSQL2	= @BONBUSELBEGINSQL2	+ '			, isnull(sum(보증보험), 0) as 보증보험 '
	select @BONBUSELBEGINSQL2	= @BONBUSELBEGINSQL2	+ '			, convert(numeric(18, 0), isnull(sum(보증보험_금액), 0)) as 보증보험_금액 '
	select @BONBUSELBEGINSQL2	= @BONBUSELBEGINSQL2	+ '			, isnull(sum(어음공증), 0) as 어음공증 '
	select @BONBUSELBEGINSQL2	= @BONBUSELBEGINSQL2	+ '			, convert(numeric(18, 0), isnull(sum(어음공증_금액), 0)) as 어음공증_금액 '
	select @BONBUSELBEGINSQL2	= @BONBUSELBEGINSQL2	+ '			, isnull(sum(근저당설정), 0) as 근저당설정 '
	select @BONBUSELBEGINSQL2	= @BONBUSELBEGINSQL2	+ '			, convert(numeric(18, 0), isnull(sum(근저당설정_금액), 0)) as 근저당설정_금액 '
	select @BONBUSELBEGINSQL2	= @BONBUSELBEGINSQL2	+ '			, isnull(sum(질권설정), 0) as 질권설정 '
	select @BONBUSELBEGINSQL2	= @BONBUSELBEGINSQL2	+ '			, convert(numeric(18, 0), isnull(sum(질권설정_금액), 0)) as 질권설정_금액 '
	select @BONBUSELBEGINSQL2	= @BONBUSELBEGINSQL2	+ '			, isnull(sum(현금예치), 0) as 현금예치 '
	select @BONBUSELBEGINSQL2	= @BONBUSELBEGINSQL2	+ '			, convert(numeric(18, 0), isnull(sum(현금예치_금액), 0)) as 현금예치_금액 '
	select @BONBUSELBEGINSQL2	= @BONBUSELBEGINSQL2	+ '			, isnull(sum(기타), 0) as 기타 '
	select @BONBUSELBEGINSQL2	= @BONBUSELBEGINSQL2	+ '			, convert(numeric(18, 0), isnull(sum(기타_금액), 0)) as 기타_금액 '
	select @BONBUSELBEGINSQL2	= @BONBUSELBEGINSQL2	+ '			, isnull(sum(FP입보현황계), 0) as FP입보현황계 '
	select @BONBUSELBEGINSQL2	= @BONBUSELBEGINSQL2	+ '			, convert(numeric(18, 0), isnull(sum(FP입보현황계_금액), 0)) as FP입보현황계_금액 '
	select @BONBUSELBEGINSQL2	= @BONBUSELBEGINSQL2	+ '			, isnull(sum(미입보), 0) as 미입보 '
	select @BONBUSELBEGINSQL2	= @BONBUSELBEGINSQL2	+ '			, convert(numeric(18, 2), case when isnull(sum(실적인원), 0) = 0 then 0 else isnull(sum(FP입보현황계), 0) / isnull(sum(실적인원), 0) * 100 end) as 입보율 '

	-- 본부별 집계 Select into 쿼리 문장(Part 3)
	select @BONBUSELBEGINSQL3	= @BONBUSELBEGINSQL3	+ '			, convert(numeric(18, 0), 0) as 수수료 '

	-- 본부별 집계 Select into 쿼리 문장(Part 4)
	select @BONBUSELBEGINSQL4	= @BONBUSELBEGINSQL4	+ '			, '''' as 보험사명 '
	select @BONBUSELBEGINSQL4	= @BONBUSELBEGINSQL4	+ '			, '''' as 임차년월 '
	select @BONBUSELBEGINSQL4	= @BONBUSELBEGINSQL4	+ '			, convert(numeric(18, 0), 0) as 임차면적 '
	select @BONBUSELBEGINSQL4	= @BONBUSELBEGINSQL4	+ '			, convert(numeric(18, 0), 0) as 전용면적 '
	select @BONBUSELBEGINSQL4	= @BONBUSELBEGINSQL4	+ '			, convert(numeric(18, 0), 0) as 보증금 '
	select @BONBUSELBEGINSQL4	= @BONBUSELBEGINSQL4	+ '			, convert(numeric(18, 0), 0) as 월임차료 '
	select @BONBUSELBEGINSQL4	= @BONBUSELBEGINSQL4	+ '			, convert(numeric(18, 0), 0) as 월관리비 '
	select @BONBUSELBEGINSQL4	= @BONBUSELBEGINSQL4	+ '			, convert(numeric(18, 0), 0) as 집기 '
	select @BONBUSELBEGINSQL4	= @BONBUSELBEGINSQL4	+ '			, convert(numeric(18, 0), 0) as 인테리어 '
	select @BONBUSELBEGINSQL4	= @BONBUSELBEGINSQL4	+ '			, convert(numeric(18, 0), 0) as 목표계 '

	-- 본부별 집계 Select into 쿼리 문장(Part 5)
	select @BONBUSELBEGINSQL5	= @BONBUSELBEGINSQL5	+ '			, isnull(sum(전년_건수), 0) as 전년_건수 '
	select @BONBUSELBEGINSQL5	= @BONBUSELBEGINSQL5	+ '			, convert(numeric(18, 0), isnull(sum(전년_월납P), 0)) as 전년_월납P '
	select @BONBUSELBEGINSQL5	= @BONBUSELBEGINSQL5	+ '			, convert(numeric(18, 0), isnull(sum(전년_환산성적), 0)) as 전년_환산성적 '

	select @BONBUSELBEGINSQL5	= @BONBUSELBEGINSQL5	+ '			, isnull(sum(전월_건수), 0) as 전월_건수 '
	select @BONBUSELBEGINSQL5	= @BONBUSELBEGINSQL5	+ '			, convert(numeric(18, 0), isnull(sum(전월_월납P), 0)) as 전월_월납P '
	select @BONBUSELBEGINSQL5	= @BONBUSELBEGINSQL5	+ '			, convert(numeric(18, 0), isnull(sum(전월_환산성적), 0)) as 전월_환산성적 '

	select @BONBUSELBEGINSQL5	= @BONBUSELBEGINSQL5	+ '			, isnull(sum(전전월_건수), 0) as 전전월_건수 '
	select @BONBUSELBEGINSQL5	= @BONBUSELBEGINSQL5	+ '			, convert(numeric(18, 0), isnull(sum(전전월_월납P), 0)) as 전전월_월납P '
	select @BONBUSELBEGINSQL5	= @BONBUSELBEGINSQL5	+ '			, convert(numeric(18, 0), isnull(sum(전전월_환산성적), 0)) as 전전월_환산성적 '

	select @BONBUSELBEGINSQL5	= @BONBUSELBEGINSQL5	+ '			, isnull(sum(전전전월_건수), 0) as 전전전월_건수 '
	select @BONBUSELBEGINSQL5	= @BONBUSELBEGINSQL5	+ '			, convert(numeric(18, 0), isnull(sum(전전전월_월납P), 0)) as 전전전월_월납P '
	select @BONBUSELBEGINSQL5	= @BONBUSELBEGINSQL5	+ '			, convert(numeric(18, 0), isnull(sum(전전전월_환산성적), 0)) as 전전전월_환산성적 '

	select @BONBUSELBEGINSQL5	= @BONBUSELBEGINSQL5	+ '			, floor((isnull(sum(전월_건수), 0) + isnull(sum(전전월_건수), 0) + isnull(sum(전전전월_건수), 0)) / 3) as 직전3개월_평균_건수 '
	select @BONBUSELBEGINSQL5	= @BONBUSELBEGINSQL5	+ '			, convert(numeric(18, 0), floor((isnull(sum(전월_월납P), 0) + isnull(sum(전전월_월납P), 0) + isnull(sum(전전전월_월납P), 0)) / 3)) as 직전3개월_평균_월납P '
	select @BONBUSELBEGINSQL5	= @BONBUSELBEGINSQL5	+ '			, convert(numeric(18, 0), floor((isnull(sum(전월_환산성적), 0) + isnull(sum(전전월_환산성적), 0) + isnull(sum(전전전월_환산성적), 0)) / 3)) as 직전3개월_평균_환산성적 '

	select @BONBUSELBEGINSQL5	= @BONBUSELBEGINSQL5	+ '			, isnull(sum(당월_건수), 0) as 당월_건수 '
	select @BONBUSELBEGINSQL5	= @BONBUSELBEGINSQL5	+ '			, convert(numeric(18, 2), case when isnull(sum(전월_건수), 0) = 0 then 0 else isnull(sum(당월_건수), 0) / isnull(sum(전월_건수), 0) * 100 end) as 전월_건수_대비 '
	select @BONBUSELBEGINSQL5	= @BONBUSELBEGINSQL5	+ '			, convert(numeric(18, 2), case when isnull(sum(전년_건수), 0) = 0 then 0 else isnull(sum(당월_건수), 0) / isnull(sum(전년_건수), 0) * 100 end) as 전년_건수_대비 '
	select @BONBUSELBEGINSQL5	= @BONBUSELBEGINSQL5	+ '			, convert(numeric(18, 0), isnull(sum(당월_월납P), 0)) as 당월_월납P '
	select @BONBUSELBEGINSQL5	= @BONBUSELBEGINSQL5	+ '			, convert(numeric(18, 2), case when isnull(sum(전월_월납P), 0) = 0 then 0 else isnull(sum(당월_월납P), 0) / isnull(sum(전월_월납P), 0) * 100 end) as 전월_월납P_대비 '
	select @BONBUSELBEGINSQL5	= @BONBUSELBEGINSQL5	+ '			, convert(numeric(18, 2), case when isnull(sum(전년_월납P), 0) = 0 then 0 else isnull(sum(당월_월납P), 0) / isnull(sum(전년_월납P), 0) * 100 end) as 전년_월납P_대비 '
	select @BONBUSELBEGINSQL5	= @BONBUSELBEGINSQL5	+ '			, convert(numeric(18, 0), isnull(sum(당월_환산성적), 0)) as 당월_환산성적 '
	select @BONBUSELBEGINSQL5	= @BONBUSELBEGINSQL5	+ '			, convert(numeric(18, 2), case when isnull(sum(전월_환산성적), 0) = 0 then 0 else isnull(sum(당월_환산성적), 0) / isnull(sum(전월_환산성적), 0) * 100 end) as 전월_환산성적_대비 '
	select @BONBUSELBEGINSQL5	= @BONBUSELBEGINSQL5	+ '			, convert(numeric(18, 2), case when isnull(sum(전년_환산성적), 0) = 0 then 0 else isnull(sum(당월_환산성적), 0) / isnull(sum(전년_환산성적), 0) * 100 end) as 전년_환산성적_대비 '
	
	-- 본부별 집계 Select into 쿼리 문장(Part 6)
	select @BONBUSELENDSQL		= @BONBUSELENDSQL		+ '			, convert(numeric(18, 0), 0) as 순서3 '
	select @BONBUSELENDSQL		= @BONBUSELENDSQL		+ '			, 1 as 순서4 '
	select @BONBUSELENDSQL		= @BONBUSELENDSQL		+ ' into	#본부 '
	select @BONBUSELENDSQL		= @BONBUSELENDSQL		+ ' from	#계약_장기신계약업로드_자료 a inner join #사원마스터 b on a.본부코드 = b.본부 and a.사원코드 = b.사원코드 '
	select @BONBUSELENDSQL		= @BONBUSELENDSQL		+ ' group by 본부코드, a.본부명 '

	-- 본부별 집계 index 생성 쿼리 문장
	select @BONBUINDEXSQL		= @BONBUINDEXSQL		+ ' CREATE NONCLUSTERED INDEX idx_본부 on #본부(본부코드); '

	-- 본부별 집계 Update 쿼리 문장
	select @BONBUUPDATESQL1		= @BONBUUPDATESQL1		+ ' update	a '
	select @BONBUUPDATESQL1		= @BONBUUPDATESQL1		+ ' set		특별위촉재적 = convert(varchar(10), isnull(b.특별위촉재적수, ''0'')) '
	select @BONBUUPDATESQL1		= @BONBUUPDATESQL1		+ '			, 재적 = isnull(b.재적수, 0) '
	select @BONBUUPDATESQL1		= @BONBUUPDATESQL1		+ ' from	#본부 as a '
	select @BONBUUPDATESQL1		= @BONBUUPDATESQL1		+ '			inner join ( '
	select @BONBUUPDATESQL1		= @BONBUUPDATESQL1		+ '				select	본부코드 '
	select @BONBUUPDATESQL1		= @BONBUUPDATESQL1		+ '						, sum(특별위촉재적수) as 특별위촉재적수 '
	select @BONBUUPDATESQL1		= @BONBUUPDATESQL1		+ '						, sum(재적수) as 재적수 '
	select @BONBUUPDATESQL1		= @BONBUUPDATESQL1		+ '				from	#조직별재적 '
	select @BONBUUPDATESQL1		= @BONBUUPDATESQL1		+ '				group by 본부코드 '
	select @BONBUUPDATESQL1		= @BONBUUPDATESQL1		+ '			) as b '
	select @BONBUUPDATESQL1		= @BONBUUPDATESQL1		+ '			on a.본부코드 = b.본부코드 '

	select @BONBUUPDATESQL2		= @BONBUUPDATESQL2		+ ' update	a '
	select @BONBUUPDATESQL2		= @BONBUUPDATESQL2		+ ' set		인당생산성 = case when isnull(재적, 0) = 0 then 0 else floor(isnull(당월_월납P, 0) / isnull(재적, 0)) end '
	select @BONBUUPDATESQL2		= @BONBUUPDATESQL2		+ ' from	#본부 as a '

	select @BONBUUPDATESQL3		= @BONBUUPDATESQL3		+ ' update	a '
	select @BONBUUPDATESQL3		= @BONBUUPDATESQL3		+ ' set		수수료 = b.총수수료 '
	select @BONBUUPDATESQL3		= @BONBUUPDATESQL3		+ ' from	#본부 as a '
	select @BONBUUPDATESQL3		= @BONBUUPDATESQL3		+ '			inner join #수수료 as b '
	select @BONBUUPDATESQL3		= @BONBUUPDATESQL3		+ '			on a.본부코드 = b.점포코드 '

	select @BONBUUPDATESQL4		= @BONBUUPDATESQL4		+ ' update	a '
	select @BONBUUPDATESQL4		= @BONBUUPDATESQL4		+ ' set		임차면적	= b.임차면적 '
	select @BONBUUPDATESQL4		= @BONBUUPDATESQL4		+ '			, 전용면적	= b.전용면적 '
	select @BONBUUPDATESQL4		= @BONBUUPDATESQL4		+ '			, 보증금	= b.보증금 '
	select @BONBUUPDATESQL4		= @BONBUUPDATESQL4		+ '			, 월임차료	= b.월임차료 '
	select @BONBUUPDATESQL4		= @BONBUUPDATESQL4		+ '			, 월관리비	= b.월관리비 '
	select @BONBUUPDATESQL4		= @BONBUUPDATESQL4		+ '			, 집기		= b.집기 '
	select @BONBUUPDATESQL4		= @BONBUUPDATESQL4		+ '			, 인테리어	= b.인테리어 '
	select @BONBUUPDATESQL4		= @BONBUUPDATESQL4		+ '			, 목표계	= b.목표계 '
	select @BONBUUPDATESQL4		= @BONBUUPDATESQL4		+ ' from	#본부 as a '
	select @BONBUUPDATESQL4		= @BONBUUPDATESQL4		+ '			inner join #임차현황 as b '
	select @BONBUUPDATESQL4		= @BONBUUPDATESQL4		+ '			on a.본부코드 = b.점포코드 '

	select @BONBUUPDATESQL5		= @BONBUUPDATESQL5		+ ' update	a '
	select @BONBUUPDATESQL5		= @BONBUUPDATESQL5		+ ' set		순서3 = b.순서3 '
	select @BONBUUPDATESQL5		= @BONBUUPDATESQL5		+ ' from	#본부 a '
	select @BONBUUPDATESQL5		= @BONBUUPDATESQL5		+ '			inner join #점포 as b (nolock) '
	select @BONBUUPDATESQL5		= @BONBUUPDATESQL5		+ '			on a.본부코드 = b.점포코드 '


	-- 지사별 집계 Select into 쿼리 문장(Part 1)
	select @JISASELBEGINSQL1	= @JISASELBEGINSQL1		+ ' select	본부코드, 지사코드, '''' as 지점코드, '''' as 팀코드 '
	select @JISASELBEGINSQL1	= @JISASELBEGINSQL1		+ '			, a.본부명, a.지사명, '''' as 지점명, '''' as 팀명 '
	select @JISASELBEGINSQL1	= @JISASELBEGINSQL1		+ '			, '''' as 사원코드, '''' as 사원명 '
	select @JISASELBEGINSQL1	= @JISASELBEGINSQL1		+ '			, '''' as 영업유무 '
	select @JISASELBEGINSQL1	= @JISASELBEGINSQL1		+ '			, convert(varchar(10), ''0'') as 특별위촉재적 '
	select @JISASELBEGINSQL1	= @JISASELBEGINSQL1		+ '			, 0 as 재적 '
	select @JISASELBEGINSQL1	= @JISASELBEGINSQL1		+ '			, isnull(sum(실적인원), 0) as 실적인원 '
	select @JISASELBEGINSQL1	= @JISASELBEGINSQL1		+ '			, convert(numeric(18, 0), 0) as 인당생산성 '

	-- 지사별 집계 Select into 쿼리 문장(Part 2)
	select @JISASELBEGINSQL2	= @JISASELBEGINSQL2		+ '			, isnull(sum(보증보험), 0) as 보증보험 '
	select @JISASELBEGINSQL2	= @JISASELBEGINSQL2		+ '			, convert(numeric(18, 0), isnull(sum(보증보험_금액), 0)) as 보증보험_금액 '
	select @JISASELBEGINSQL2	= @JISASELBEGINSQL2		+ '			, isnull(sum(어음공증), 0) as 어음공증 '
	select @JISASELBEGINSQL2	= @JISASELBEGINSQL2		+ '			, convert(numeric(18, 0), isnull(sum(어음공증_금액), 0)) as 어음공증_금액 '
	select @JISASELBEGINSQL2	= @JISASELBEGINSQL2		+ '			, isnull(sum(근저당설정), 0) as 근저당설정 '
	select @JISASELBEGINSQL2	= @JISASELBEGINSQL2		+ '			, convert(numeric(18, 0), isnull(sum(근저당설정_금액), 0)) as 근저당설정_금액 '
	select @JISASELBEGINSQL2	= @JISASELBEGINSQL2		+ '			, isnull(sum(질권설정), 0) as 질권설정 '
	select @JISASELBEGINSQL2	= @JISASELBEGINSQL2		+ '			, convert(numeric(18, 0), isnull(sum(질권설정_금액), 0)) as 질권설정_금액 '
	select @JISASELBEGINSQL2	= @JISASELBEGINSQL2		+ '			, isnull(sum(현금예치), 0) as 현금예치 '
	select @JISASELBEGINSQL2	= @JISASELBEGINSQL2		+ '			, convert(numeric(18, 0), isnull(sum(현금예치_금액), 0)) as 현금예치_금액 '
	select @JISASELBEGINSQL2	= @JISASELBEGINSQL2		+ '			, isnull(sum(기타), 0) as 기타 '
	select @JISASELBEGINSQL2	= @JISASELBEGINSQL2		+ '			, convert(numeric(18, 0), isnull(sum(기타_금액), 0)) as 기타_금액 '
	select @JISASELBEGINSQL2	= @JISASELBEGINSQL2		+ '			, isnull(sum(FP입보현황계), 0) as FP입보현황계 '
	select @JISASELBEGINSQL2	= @JISASELBEGINSQL2		+ '			, convert(numeric(18, 0), isnull(sum(FP입보현황계_금액), 0)) as FP입보현황계_금액 '
	select @JISASELBEGINSQL2	= @JISASELBEGINSQL2		+ '			, isnull(sum(미입보), 0) as 미입보 '
	select @JISASELBEGINSQL2	= @JISASELBEGINSQL2		+ '			, convert(numeric(18, 2), case when isnull(sum(실적인원), 0) = 0 then 0 else isnull(sum(FP입보현황계), 0) / isnull(sum(실적인원), 0) * 100 end) as 입보율 '

	-- 지사별 집계 Select into 쿼리 문장(Part 3)
	select @JISASELBEGINSQL3	= @JISASELBEGINSQL3		+ '			, convert(numeric(18, 0), 0) as 수수료 '

	-- 지사별 집계 Select into 쿼리 문장(Part 4)
	select @JISASELBEGINSQL4	= @JISASELBEGINSQL4		+ '			, '''' as 보험사명 '
	select @JISASELBEGINSQL4	= @JISASELBEGINSQL4		+ '			, '''' as 임차년월 '
	select @JISASELBEGINSQL4	= @JISASELBEGINSQL4		+ '			, convert(numeric(18, 0), 0) as 임차면적 '
	select @JISASELBEGINSQL4	= @JISASELBEGINSQL4		+ '			, convert(numeric(18, 0), 0) as 전용면적 '
	select @JISASELBEGINSQL4	= @JISASELBEGINSQL4		+ '			, convert(numeric(18, 0), 0) as 보증금 '
	select @JISASELBEGINSQL4	= @JISASELBEGINSQL4		+ '			, convert(numeric(18, 0), 0) as 월임차료 '
	select @JISASELBEGINSQL4	= @JISASELBEGINSQL4		+ '			, convert(numeric(18, 0), 0) as 월관리비 '
	select @JISASELBEGINSQL4	= @JISASELBEGINSQL4		+ '			, convert(numeric(18, 0), 0) as 집기 '
	select @JISASELBEGINSQL4	= @JISASELBEGINSQL4		+ '			, convert(numeric(18, 0), 0) as 인테리어 '
	select @JISASELBEGINSQL4	= @JISASELBEGINSQL4		+ '			, convert(numeric(18, 0), 0) as 목표계 '

	-- 지사별 집계 Select into 쿼리 문장(Part 5)
	select @JISASELBEGINSQL5	= @JISASELBEGINSQL5		+ '			, isnull(sum(전년_건수), 0) as 전년_건수 '
	select @JISASELBEGINSQL5	= @JISASELBEGINSQL5		+ '			, convert(numeric(18, 0), isnull(sum(전년_월납P), 0)) as 전년_월납P '
	select @JISASELBEGINSQL5	= @JISASELBEGINSQL5		+ '			, convert(numeric(18, 0), isnull(sum(전년_환산성적), 0)) as 전년_환산성적 '

	select @JISASELBEGINSQL5	= @JISASELBEGINSQL5		+ '			, isnull(sum(전월_건수), 0) as 전월_건수 '
	select @JISASELBEGINSQL5	= @JISASELBEGINSQL5		+ '			, convert(numeric(18, 0), isnull(sum(전월_월납P), 0)) as 전월_월납P '
	select @JISASELBEGINSQL5	= @JISASELBEGINSQL5		+ '			, convert(numeric(18, 0), isnull(sum(전월_환산성적), 0)) as 전월_환산성적 '

	select @JISASELBEGINSQL5	= @JISASELBEGINSQL5		+ '			, isnull(sum(전전월_건수), 0) as 전전월_건수 '
	select @JISASELBEGINSQL5	= @JISASELBEGINSQL5		+ '			, convert(numeric(18, 0), isnull(sum(전전월_월납P), 0)) as 전전월_월납P '
	select @JISASELBEGINSQL5	= @JISASELBEGINSQL5		+ '			, convert(numeric(18, 0), isnull(sum(전전월_환산성적), 0)) as 전전월_환산성적 '

	select @JISASELBEGINSQL5	= @JISASELBEGINSQL5		+ '			, isnull(sum(전전전월_건수), 0) as 전전전월_건수 '
	select @JISASELBEGINSQL5	= @JISASELBEGINSQL5		+ '			, convert(numeric(18, 0), isnull(sum(전전전월_월납P), 0)) as 전전전월_월납P '
	select @JISASELBEGINSQL5	= @JISASELBEGINSQL5		+ '			, convert(numeric(18, 0), isnull(sum(전전전월_환산성적), 0)) as 전전전월_환산성적 '

	select @JISASELBEGINSQL5	= @JISASELBEGINSQL5		+ '			, floor((isnull(sum(전월_건수), 0) + isnull(sum(전전월_건수), 0) + isnull(sum(전전전월_건수), 0)) / 3) as 직전3개월_평균_건수 '
	select @JISASELBEGINSQL5	= @JISASELBEGINSQL5		+ '			, convert(numeric(18, 0), floor((isnull(sum(전월_월납P), 0) + isnull(sum(전전월_월납P), 0) + isnull(sum(전전전월_월납P), 0)) / 3)) as 직전3개월_평균_월납P '
	select @JISASELBEGINSQL5	= @JISASELBEGINSQL5		+ '			, convert(numeric(18, 0), floor((isnull(sum(전월_환산성적), 0) + isnull(sum(전전월_환산성적), 0) + isnull(sum(전전전월_환산성적), 0)) / 3)) as 직전3개월_평균_환산성적 '

	select @JISASELBEGINSQL5	= @JISASELBEGINSQL5		+ '			, isnull(sum(당월_건수), 0) as 당월_건수 '
	select @JISASELBEGINSQL5	= @JISASELBEGINSQL5		+ '			, convert(numeric(18, 2), case when isnull(sum(전월_건수), 0) = 0 then 0 else isnull(sum(당월_건수), 0) / isnull(sum(전월_건수), 0) * 100 end) as 전월_건수_대비 '
	select @JISASELBEGINSQL5	= @JISASELBEGINSQL5		+ '			, convert(numeric(18, 2), case when isnull(sum(전년_건수), 0) = 0 then 0 else isnull(sum(당월_건수), 0) / isnull(sum(전년_건수), 0) * 100 end) as 전년_건수_대비 '
	select @JISASELBEGINSQL5	= @JISASELBEGINSQL5		+ '			, convert(numeric(18, 0), isnull(sum(당월_월납P), 0)) as 당월_월납P '
	select @JISASELBEGINSQL5	= @JISASELBEGINSQL5		+ '			, convert(numeric(18, 2), case when isnull(sum(전월_월납P), 0) = 0 then 0 else isnull(sum(당월_월납P), 0) / isnull(sum(전월_월납P), 0) * 100 end) as 전월_월납P_대비 '
	select @JISASELBEGINSQL5	= @JISASELBEGINSQL5		+ '			, convert(numeric(18, 2), case when isnull(sum(전년_월납P), 0) = 0 then 0 else isnull(sum(당월_월납P), 0) / isnull(sum(전년_월납P), 0) * 100 end) as 전년_월납P_대비 '
	select @JISASELBEGINSQL5	= @JISASELBEGINSQL5		+ '			, convert(numeric(18, 0), isnull(sum(당월_환산성적), 0)) as 당월_환산성적 '
	select @JISASELBEGINSQL5	= @JISASELBEGINSQL5		+ '			, convert(numeric(18, 2), case when isnull(sum(전월_환산성적), 0) = 0 then 0 else isnull(sum(당월_환산성적), 0) / isnull(sum(전월_환산성적), 0) * 100 end) as 전월_환산성적_대비 '
	select @JISASELBEGINSQL5	= @JISASELBEGINSQL5		+ '			, convert(numeric(18, 2), case when isnull(sum(전년_환산성적), 0) = 0 then 0 else isnull(sum(당월_환산성적), 0) / isnull(sum(전년_환산성적), 0) * 100 end) as 전년_환산성적_대비 '
	
	-- 지사별 집계 Select into 쿼리 문장(Part 6)
	select @JISASELENDSQL		= @JISASELENDSQL		+ '			, convert(numeric(18, 0), 0) as 순서3 '
	select @JISASELENDSQL		= @JISASELENDSQL		+ '			, 2 as 순서4 '
	select @JISASELENDSQL		= @JISASELENDSQL		+ ' into	#지사 '
	select @JISASELENDSQL		= @JISASELENDSQL		+ ' from	#계약_장기신계약업로드_자료 a inner join #사원마스터 b on a.본부코드 = b.본부 and a.지사코드 = b.지사 and a.사원코드 = b.사원코드 '
	select @JISASELENDSQL		= @JISASELENDSQL		+ ' group by 본부코드, 지사코드, a.본부명, a.지사명 '

	-- 지사별 집계 index 생성 쿼리 문장
	select @JISAINDEXSQL		= @JISAINDEXSQL			+ ' CREATE NONCLUSTERED INDEX idx_지사 on #지사(본부코드, 지사코드); '

	-- 지사별 집계 Update 쿼리 문장
	select @JISAUPDATESQL1		= @JISAUPDATESQL1		+ ' update	a '
	select @JISAUPDATESQL1		= @JISAUPDATESQL1		+ ' set		특별위촉재적 = convert(varchar(10), isnull(b.특별위촉재적수, ''0'')) '
	select @JISAUPDATESQL1		= @JISAUPDATESQL1		+ '			, 재적 = isnull(b.재적수, 0) '
	select @JISAUPDATESQL1		= @JISAUPDATESQL1		+ ' from	#지사 as a '
	select @JISAUPDATESQL1		= @JISAUPDATESQL1		+ '			inner join ( '
	select @JISAUPDATESQL1		= @JISAUPDATESQL1		+ '				select	본부코드, 지사코드 '
	select @JISAUPDATESQL1		= @JISAUPDATESQL1		+ '						, sum(특별위촉재적수) as 특별위촉재적수 '
	select @JISAUPDATESQL1		= @JISAUPDATESQL1		+ '						, sum(재적수) as 재적수 '
	select @JISAUPDATESQL1		= @JISAUPDATESQL1		+ '				from	#조직별재적 '
	select @JISAUPDATESQL1		= @JISAUPDATESQL1		+ '				group by 본부코드, 지사코드 '
	select @JISAUPDATESQL1		= @JISAUPDATESQL1		+ '			) as b '
	select @JISAUPDATESQL1		= @JISAUPDATESQL1		+ '			on a.본부코드 = b.본부코드 '
	select @JISAUPDATESQL1		= @JISAUPDATESQL1		+ '			and a.지사코드 = b.지사코드 '

	select @JISAUPDATESQL2		= @JISAUPDATESQL2		+ ' update	a '
	select @JISAUPDATESQL2		= @JISAUPDATESQL2		+ ' set		인당생산성 = case when isnull(재적, 0) = 0 then 0 else floor(isnull(당월_월납P, 0) / isnull(재적, 0)) end '
	select @JISAUPDATESQL2		= @JISAUPDATESQL2		+ ' from	#지사 as a '

	select @JISAUPDATESQL3		= @JISAUPDATESQL3		+ ' update	a '
	select @JISAUPDATESQL3		= @JISAUPDATESQL3		+ ' set		수수료 = b.총수수료 '
	select @JISAUPDATESQL3		= @JISAUPDATESQL3		+ ' from	#지사 as a '
	select @JISAUPDATESQL3		= @JISAUPDATESQL3		+ '			inner join #수수료 as b '
	select @JISAUPDATESQL3		= @JISAUPDATESQL3		+ '			on a.지사코드 = b.점포코드 '

	select @JISAUPDATESQL4		= @JISAUPDATESQL4		+ ' update	a '
	select @JISAUPDATESQL4		= @JISAUPDATESQL4		+ ' set		임차면적	= b.임차면적 '
	select @JISAUPDATESQL4		= @JISAUPDATESQL4		+ '			, 전용면적	= b.전용면적 '
	select @JISAUPDATESQL4		= @JISAUPDATESQL4		+ '			, 보증금	= b.보증금 '
	select @JISAUPDATESQL4		= @JISAUPDATESQL4		+ '			, 월임차료	= b.월임차료 '
	select @JISAUPDATESQL4		= @JISAUPDATESQL4		+ '			, 월관리비	= b.월관리비 '
	select @JISAUPDATESQL4		= @JISAUPDATESQL4		+ '			, 집기		= b.집기 '
	select @JISAUPDATESQL4		= @JISAUPDATESQL4		+ '			, 인테리어	= b.인테리어 '
	select @JISAUPDATESQL4		= @JISAUPDATESQL4		+ '			, 목표계	= b.목표계 '
	select @JISAUPDATESQL4		= @JISAUPDATESQL4		+ ' from	#지사 as a '
	select @JISAUPDATESQL4		= @JISAUPDATESQL4		+ '			inner join #임차현황 as b '
	select @JISAUPDATESQL4		= @JISAUPDATESQL4		+ '			on a.지사코드 = b.점포코드 '

	select @JISAUPDATESQL5		= @JISAUPDATESQL5		+ ' update	a '
	select @JISAUPDATESQL5		= @JISAUPDATESQL5		+ ' set		순서3 = b.순서3 '
	select @JISAUPDATESQL5		= @JISAUPDATESQL5		+ ' from	#지사 a '
	select @JISAUPDATESQL5		= @JISAUPDATESQL5		+ '			inner join #점포 as b (nolock) '
	select @JISAUPDATESQL5		= @JISAUPDATESQL5		+ '			on a.지사코드 = b.점포코드 '


	-- 지점별 집계 Select into 쿼리 문장(Part 1)
	select @JIJUMSELBEGINSQL1	= @JIJUMSELBEGINSQL1	+ ' select	본부코드, 지사코드, 지점코드, '''' as 팀코드 '
	select @JIJUMSELBEGINSQL1	= @JIJUMSELBEGINSQL1	+ '			, a.본부명, a.지사명, a.지점명, '''' as 팀명 '
	select @JIJUMSELBEGINSQL1	= @JIJUMSELBEGINSQL1	+ '			, '''' as 사원코드, '''' as 사원명 '
	select @JIJUMSELBEGINSQL1	= @JIJUMSELBEGINSQL1	+ '			, '''' as 영업유무 '
	select @JIJUMSELBEGINSQL1	= @JIJUMSELBEGINSQL1	+ '			, convert(varchar(10), ''0'') as 특별위촉재적 '
	select @JIJUMSELBEGINSQL1	= @JIJUMSELBEGINSQL1	+ '			, 0 as 재적 '
	select @JIJUMSELBEGINSQL1	= @JIJUMSELBEGINSQL1	+ '			, isnull(sum(실적인원), 0) as 실적인원 '
	select @JIJUMSELBEGINSQL1	= @JIJUMSELBEGINSQL1	+ '			, convert(numeric(18, 0), 0) as 인당생산성 '

	-- 지점별 집계 Select into 쿼리 문장(Part 2)
	select @JIJUMSELBEGINSQL2	= @JIJUMSELBEGINSQL2	+ '			, isnull(sum(보증보험), 0) as 보증보험 '
	select @JIJUMSELBEGINSQL2	= @JIJUMSELBEGINSQL2	+ '			, convert(numeric(18, 0), isnull(sum(보증보험_금액), 0)) as 보증보험_금액 '
	select @JIJUMSELBEGINSQL2	= @JIJUMSELBEGINSQL2	+ '			, isnull(sum(어음공증), 0) as 어음공증 '
	select @JIJUMSELBEGINSQL2	= @JIJUMSELBEGINSQL2	+ '			, convert(numeric(18, 0), isnull(sum(어음공증_금액), 0)) as 어음공증_금액 '
	select @JIJUMSELBEGINSQL2	= @JIJUMSELBEGINSQL2	+ '			, isnull(sum(근저당설정), 0) as 근저당설정 '
	select @JIJUMSELBEGINSQL2	= @JIJUMSELBEGINSQL2	+ '			, convert(numeric(18, 0), isnull(sum(근저당설정_금액), 0)) as 근저당설정_금액 '
	select @JIJUMSELBEGINSQL2	= @JIJUMSELBEGINSQL2	+ '			, isnull(sum(질권설정), 0) as 질권설정 '
	select @JIJUMSELBEGINSQL2	= @JIJUMSELBEGINSQL2	+ '			, convert(numeric(18, 0), isnull(sum(질권설정_금액), 0)) as 질권설정_금액 '
	select @JIJUMSELBEGINSQL2	= @JIJUMSELBEGINSQL2	+ '			, isnull(sum(현금예치), 0) as 현금예치 '
	select @JIJUMSELBEGINSQL2	= @JIJUMSELBEGINSQL2	+ '			, convert(numeric(18, 0), isnull(sum(현금예치_금액), 0)) as 현금예치_금액 '
	select @JIJUMSELBEGINSQL2	= @JIJUMSELBEGINSQL2	+ '			, isnull(sum(기타), 0) as 기타 '
	select @JIJUMSELBEGINSQL2	= @JIJUMSELBEGINSQL2	+ '			, convert(numeric(18, 0), isnull(sum(기타_금액), 0)) as 기타_금액 '
	select @JIJUMSELBEGINSQL2	= @JIJUMSELBEGINSQL2	+ '			, isnull(sum(FP입보현황계), 0) as FP입보현황계 '
	select @JIJUMSELBEGINSQL2	= @JIJUMSELBEGINSQL2	+ '			, convert(numeric(18, 0), isnull(sum(FP입보현황계_금액), 0)) as FP입보현황계_금액 '
	select @JIJUMSELBEGINSQL2	= @JIJUMSELBEGINSQL2	+ '			, isnull(sum(미입보), 0) as 미입보 '
	select @JIJUMSELBEGINSQL2	= @JIJUMSELBEGINSQL2	+ '			, convert(numeric(18, 2), case when isnull(sum(실적인원), 0) = 0 then 0 else isnull(sum(FP입보현황계), 0) / isnull(sum(실적인원), 0) * 100 end) as 입보율 '

	-- 지점별 집계 Select into 쿼리 문장(Part 3)
	select @JIJUMSELBEGINSQL3	= @JIJUMSELBEGINSQL3	+ '			, convert(numeric(18, 0), 0) as 수수료 '

	-- 지점별 집계 Select into 쿼리 문장(Part 4)
	select @JIJUMSELBEGINSQL4	= @JIJUMSELBEGINSQL4	+ '			, '''' as 보험사명 '
	select @JIJUMSELBEGINSQL4	= @JIJUMSELBEGINSQL4	+ '			, '''' as 임차년월 '
	select @JIJUMSELBEGINSQL4	= @JIJUMSELBEGINSQL4	+ '			, convert(numeric(18, 0), 0) as 임차면적 '
	select @JIJUMSELBEGINSQL4	= @JIJUMSELBEGINSQL4	+ '			, convert(numeric(18, 0), 0) as 전용면적 '
	select @JIJUMSELBEGINSQL4	= @JIJUMSELBEGINSQL4	+ '			, convert(numeric(18, 0), 0) as 보증금 '
	select @JIJUMSELBEGINSQL4	= @JIJUMSELBEGINSQL4	+ '			, convert(numeric(18, 0), 0) as 월임차료 '
	select @JIJUMSELBEGINSQL4	= @JIJUMSELBEGINSQL4	+ '			, convert(numeric(18, 0), 0) as 월관리비 '
	select @JIJUMSELBEGINSQL4	= @JIJUMSELBEGINSQL4	+ '			, convert(numeric(18, 0), 0) as 집기 '
	select @JIJUMSELBEGINSQL4	= @JIJUMSELBEGINSQL4	+ '			, convert(numeric(18, 0), 0) as 인테리어 '
	select @JIJUMSELBEGINSQL4	= @JIJUMSELBEGINSQL4	+ '			, convert(numeric(18, 0), 0) as 목표계 '

	-- 지점별 집계 Select into 쿼리 문장(Part 5)
	select @JIJUMSELBEGINSQL5	= @JIJUMSELBEGINSQL5	+ '			, isnull(sum(전년_건수), 0) as 전년_건수 '
	select @JIJUMSELBEGINSQL5	= @JIJUMSELBEGINSQL5	+ '			, convert(numeric(18, 0), isnull(sum(전년_월납P), 0)) as 전년_월납P '
	select @JIJUMSELBEGINSQL5	= @JIJUMSELBEGINSQL5	+ '			, convert(numeric(18, 0), isnull(sum(전년_환산성적), 0)) as 전년_환산성적 '

	select @JIJUMSELBEGINSQL5	= @JIJUMSELBEGINSQL5	+ '			, isnull(sum(전월_건수), 0) as 전월_건수 '
	select @JIJUMSELBEGINSQL5	= @JIJUMSELBEGINSQL5	+ '			, convert(numeric(18, 0), isnull(sum(전월_월납P), 0)) as 전월_월납P '
	select @JIJUMSELBEGINSQL5	= @JIJUMSELBEGINSQL5	+ '			, convert(numeric(18, 0), isnull(sum(전월_환산성적), 0)) as 전월_환산성적 '

	select @JIJUMSELBEGINSQL5	= @JIJUMSELBEGINSQL5	+ '			, isnull(sum(전전월_건수), 0) as 전전월_건수 '
	select @JIJUMSELBEGINSQL5	= @JIJUMSELBEGINSQL5	+ '			, convert(numeric(18, 0), isnull(sum(전전월_월납P), 0)) as 전전월_월납P '
	select @JIJUMSELBEGINSQL5	= @JIJUMSELBEGINSQL5	+ '			, convert(numeric(18, 0), isnull(sum(전전월_환산성적), 0)) as 전전월_환산성적 '

	select @JIJUMSELBEGINSQL5	= @JIJUMSELBEGINSQL5	+ '			, isnull(sum(전전전월_건수), 0) as 전전전월_건수 '
	select @JIJUMSELBEGINSQL5	= @JIJUMSELBEGINSQL5	+ '			, convert(numeric(18, 0), isnull(sum(전전전월_월납P), 0)) as 전전전월_월납P '
	select @JIJUMSELBEGINSQL5	= @JIJUMSELBEGINSQL5	+ '			, convert(numeric(18, 0), isnull(sum(전전전월_환산성적), 0)) as 전전전월_환산성적 '

	select @JIJUMSELBEGINSQL5	= @JIJUMSELBEGINSQL5	+ '			, floor((isnull(sum(전월_건수), 0) + isnull(sum(전전월_건수), 0) + isnull(sum(전전전월_건수), 0)) / 3) as 직전3개월_평균_건수 '
	select @JIJUMSELBEGINSQL5	= @JIJUMSELBEGINSQL5	+ '			, convert(numeric(18, 0), floor((isnull(sum(전월_월납P), 0) + isnull(sum(전전월_월납P), 0) + isnull(sum(전전전월_월납P), 0)) / 3)) as 직전3개월_평균_월납P '
	select @JIJUMSELBEGINSQL5	= @JIJUMSELBEGINSQL5	+ '			, convert(numeric(18, 0), floor((isnull(sum(전월_환산성적), 0) + isnull(sum(전전월_환산성적), 0) + isnull(sum(전전전월_환산성적), 0)) / 3)) as 직전3개월_평균_환산성적 '

	select @JIJUMSELBEGINSQL5	= @JIJUMSELBEGINSQL5	+ '			, isnull(sum(당월_건수), 0) as 당월_건수 '
	select @JIJUMSELBEGINSQL5	= @JIJUMSELBEGINSQL5	+ '			, convert(numeric(18, 2), case when isnull(sum(전월_건수), 0) = 0 then 0 else isnull(sum(당월_건수), 0) / isnull(sum(전월_건수), 0) * 100 end) as 전월_건수_대비 '
	select @JIJUMSELBEGINSQL5	= @JIJUMSELBEGINSQL5	+ '			, convert(numeric(18, 2), case when isnull(sum(전년_건수), 0) = 0 then 0 else isnull(sum(당월_건수), 0) / isnull(sum(전년_건수), 0) * 100 end) as 전년_건수_대비 '
	select @JIJUMSELBEGINSQL5	= @JIJUMSELBEGINSQL5	+ '			, convert(numeric(18, 0), isnull(sum(당월_월납P), 0)) as 당월_월납P '
	select @JIJUMSELBEGINSQL5	= @JIJUMSELBEGINSQL5	+ '			, convert(numeric(18, 2), case when isnull(sum(전월_월납P), 0) = 0 then 0 else isnull(sum(당월_월납P), 0) / isnull(sum(전월_월납P), 0) * 100 end) as 전월_월납P_대비 '
	select @JIJUMSELBEGINSQL5	= @JIJUMSELBEGINSQL5	+ '			, convert(numeric(18, 2), case when isnull(sum(전년_월납P), 0) = 0 then 0 else isnull(sum(당월_월납P), 0) / isnull(sum(전년_월납P), 0) * 100 end) as 전년_월납P_대비 '
	select @JIJUMSELBEGINSQL5	= @JIJUMSELBEGINSQL5	+ '			, convert(numeric(18, 0), isnull(sum(당월_환산성적), 0)) as 당월_환산성적 '
	select @JIJUMSELBEGINSQL5	= @JIJUMSELBEGINSQL5	+ '			, convert(numeric(18, 2), case when isnull(sum(전월_환산성적), 0) = 0 then 0 else isnull(sum(당월_환산성적), 0) / isnull(sum(전월_환산성적), 0) * 100 end) as 전월_환산성적_대비 '
	select @JIJUMSELBEGINSQL5	= @JIJUMSELBEGINSQL5	+ '			, convert(numeric(18, 2), case when isnull(sum(전년_환산성적), 0) = 0 then 0 else isnull(sum(당월_환산성적), 0) / isnull(sum(전년_환산성적), 0) * 100 end) as 전년_환산성적_대비 '
	
	-- 지점별 집계 Select into 쿼리 문장(Part 6)
	select @JIJUMSELENDSQL		= @JIJUMSELENDSQL		+ '			, convert(numeric(18, 0), 0) as 순서3 '
	select @JIJUMSELENDSQL		= @JIJUMSELENDSQL		+ '			, 3 as 순서4 '
	select @JIJUMSELENDSQL		= @JIJUMSELENDSQL		+ ' into	#지점 '
	select @JIJUMSELENDSQL		= @JIJUMSELENDSQL		+ ' from	#계약_장기신계약업로드_자료 a inner join #사원마스터 b on a.본부코드 = b.본부 and a.지사코드 = b.지사 and a.지점코드 = b.지점 and a.사원코드 = b.사원코드 '
	select @JIJUMSELENDSQL		= @JIJUMSELENDSQL		+ ' group by 본부코드, 지사코드, 지점코드, a.본부명, a.지사명, a.지점명 '

	-- 지점별 집계 index 생성 쿼리 문장
	select @JIJUMINDEXSQL		= @JIJUMINDEXSQL		+ ' CREATE NONCLUSTERED INDEX idx_지점 on #지점(본부코드, 지사코드, 지점코드); '

	-- 지점별 집계 Update 쿼리 문장
	select @JIJUMUPDATESQL1		= @JIJUMUPDATESQL1		+ ' update	a '
	select @JIJUMUPDATESQL1		= @JIJUMUPDATESQL1		+ ' set		특별위촉재적 = convert(varchar(10), isnull(b.특별위촉재적수, ''0'')) '
	select @JIJUMUPDATESQL1		= @JIJUMUPDATESQL1		+ '			, 재적 = isnull(b.재적수, 0) '
	select @JIJUMUPDATESQL1		= @JIJUMUPDATESQL1		+ ' from	#지점 as a '
	select @JIJUMUPDATESQL1		= @JIJUMUPDATESQL1		+ '			inner join ( '
	select @JIJUMUPDATESQL1		= @JIJUMUPDATESQL1		+ '				select	본부코드, 지사코드, 지점코드 '
	select @JIJUMUPDATESQL1		= @JIJUMUPDATESQL1		+ '						, sum(특별위촉재적수) as 특별위촉재적수 '
	select @JIJUMUPDATESQL1		= @JIJUMUPDATESQL1		+ '						, sum(재적수) as 재적수 '
	select @JIJUMUPDATESQL1		= @JIJUMUPDATESQL1		+ '				from	#조직별재적 '
	select @JIJUMUPDATESQL1		= @JIJUMUPDATESQL1		+ '				group by 본부코드, 지사코드, 지점코드 '
	select @JIJUMUPDATESQL1		= @JIJUMUPDATESQL1		+ '			) as b '
	select @JIJUMUPDATESQL1		= @JIJUMUPDATESQL1		+ '			on a.본부코드 = b.본부코드 '
	select @JIJUMUPDATESQL1		= @JIJUMUPDATESQL1		+ '			and a.지사코드 = b.지사코드 '
	select @JIJUMUPDATESQL1		= @JIJUMUPDATESQL1		+ '			and a.지점코드 = b.지점코드 '

	select @JIJUMUPDATESQL2		= @JIJUMUPDATESQL2		+ ' update	a '
	select @JIJUMUPDATESQL2		= @JIJUMUPDATESQL2		+ ' set		인당생산성 = case when isnull(재적, 0) = 0 then 0 else floor(isnull(당월_월납P, 0) / isnull(재적, 0)) end '
	select @JIJUMUPDATESQL2		= @JIJUMUPDATESQL2		+ ' from	#지점 as a '

	select @JIJUMUPDATESQL3		= @JIJUMUPDATESQL3		+ ' update	a '
	select @JIJUMUPDATESQL3		= @JIJUMUPDATESQL3		+ ' set		수수료 = b.총수수료 '
	select @JIJUMUPDATESQL3		= @JIJUMUPDATESQL3		+ ' from	#지점 as a '
	select @JIJUMUPDATESQL3		= @JIJUMUPDATESQL3		+ '			inner join #수수료 as b '
	select @JIJUMUPDATESQL3		= @JIJUMUPDATESQL3		+ '			on a.지점코드 = b.점포코드 '

	select @JIJUMUPDATESQL4		= @JIJUMUPDATESQL4		+ ' update	a '
	select @JIJUMUPDATESQL4		= @JIJUMUPDATESQL4		+ ' set		임차면적	= b.임차면적 '
	select @JIJUMUPDATESQL4		= @JIJUMUPDATESQL4		+ '			, 전용면적	= b.전용면적 '
	select @JIJUMUPDATESQL4		= @JIJUMUPDATESQL4		+ '			, 보증금	= b.보증금 '
	select @JIJUMUPDATESQL4		= @JIJUMUPDATESQL4		+ '			, 월임차료	= b.월임차료 '
	select @JIJUMUPDATESQL4		= @JIJUMUPDATESQL4		+ '			, 월관리비	= b.월관리비 '
	select @JIJUMUPDATESQL4		= @JIJUMUPDATESQL4		+ '			, 집기		= b.집기 '
	select @JIJUMUPDATESQL4		= @JIJUMUPDATESQL4		+ '			, 인테리어	= b.인테리어 '
	select @JIJUMUPDATESQL4		= @JIJUMUPDATESQL4		+ '			, 목표계	= b.목표계 '
	select @JIJUMUPDATESQL4		= @JIJUMUPDATESQL4		+ ' from	#지점 as a '
	select @JIJUMUPDATESQL4		= @JIJUMUPDATESQL4		+ '			inner join #임차현황 as b '
	select @JIJUMUPDATESQL4		= @JIJUMUPDATESQL4		+ '			on a.지점코드 = b.점포코드 '

	select @JIJUMUPDATESQL5		= @JIJUMUPDATESQL5		+ ' update	a '
	select @JIJUMUPDATESQL5		= @JIJUMUPDATESQL5		+ ' set		순서3 = b.순서3 '
	select @JIJUMUPDATESQL5		= @JIJUMUPDATESQL5		+ '			, 영업유무 = case when b.점포영업유무 = ''T'' then ''O'' else '''' end '
	select @JIJUMUPDATESQL5		= @JIJUMUPDATESQL5		+ ' from	#지점 a '
	select @JIJUMUPDATESQL5		= @JIJUMUPDATESQL5		+ '			inner join #점포 as b (nolock) '
	select @JIJUMUPDATESQL5		= @JIJUMUPDATESQL5		+ '			on a.지점코드 = b.점포코드 '


	-- 팀별 집계 Select into 쿼리 문장(Part 1)
	select @TEAMSELBEGINSQL1	= @TEAMSELBEGINSQL1		+ ' select	본부코드, 지사코드, 지점코드, 팀코드 '
	select @TEAMSELBEGINSQL1	= @TEAMSELBEGINSQL1		+ '			, a.본부명, a.지사명, a.지점명, a.팀명 '
	select @TEAMSELBEGINSQL1	= @TEAMSELBEGINSQL1		+ '			, '''' as 사원코드, '''' as 사원명 '
	select @TEAMSELBEGINSQL1	= @TEAMSELBEGINSQL1		+ '			, '''' as 영업유무 '
	select @TEAMSELBEGINSQL1	= @TEAMSELBEGINSQL1		+ '			, convert(varchar(10), ''0'') as 특별위촉재적 '
	select @TEAMSELBEGINSQL1	= @TEAMSELBEGINSQL1		+ '			, 0 as 재적 '
	select @TEAMSELBEGINSQL1	= @TEAMSELBEGINSQL1		+ '			, isnull(sum(실적인원), 0) as 실적인원 '
	select @TEAMSELBEGINSQL1	= @TEAMSELBEGINSQL1		+ '			, convert(numeric(18, 0), 0) as 인당생산성 '

	-- 팀별 집계 Select into 쿼리 문장(Part 2)
	select @TEAMSELBEGINSQL2	= @TEAMSELBEGINSQL2		+ '			, isnull(sum(보증보험), 0) as 보증보험 '
	select @TEAMSELBEGINSQL2	= @TEAMSELBEGINSQL2		+ '			, convert(numeric(18, 0), isnull(sum(보증보험_금액), 0)) as 보증보험_금액 '
	select @TEAMSELBEGINSQL2	= @TEAMSELBEGINSQL2		+ '			, isnull(sum(어음공증), 0) as 어음공증 '
	select @TEAMSELBEGINSQL2	= @TEAMSELBEGINSQL2		+ '			, convert(numeric(18, 0), isnull(sum(어음공증_금액), 0)) as 어음공증_금액 '
	select @TEAMSELBEGINSQL2	= @TEAMSELBEGINSQL2		+ '			, isnull(sum(근저당설정), 0) as 근저당설정 '
	select @TEAMSELBEGINSQL2	= @TEAMSELBEGINSQL2		+ '			, convert(numeric(18, 0), isnull(sum(근저당설정_금액), 0)) as 근저당설정_금액 '
	select @TEAMSELBEGINSQL2	= @TEAMSELBEGINSQL2		+ '			, isnull(sum(질권설정), 0) as 질권설정 '
	select @TEAMSELBEGINSQL2	= @TEAMSELBEGINSQL2		+ '			, convert(numeric(18, 0), isnull(sum(질권설정_금액), 0)) as 질권설정_금액 '
	select @TEAMSELBEGINSQL2	= @TEAMSELBEGINSQL2		+ '			, isnull(sum(현금예치), 0) as 현금예치 '
	select @TEAMSELBEGINSQL2	= @TEAMSELBEGINSQL2		+ '			, convert(numeric(18, 0), isnull(sum(현금예치_금액), 0)) as 현금예치_금액 '
	select @TEAMSELBEGINSQL2	= @TEAMSELBEGINSQL2		+ '			, isnull(sum(기타), 0) as 기타 '
	select @TEAMSELBEGINSQL2	= @TEAMSELBEGINSQL2		+ '			, convert(numeric(18, 0), isnull(sum(기타_금액), 0)) as 기타_금액 '
	select @TEAMSELBEGINSQL2	= @TEAMSELBEGINSQL2		+ '			, isnull(sum(FP입보현황계), 0) as FP입보현황계 '
	select @TEAMSELBEGINSQL2	= @TEAMSELBEGINSQL2		+ '			, convert(numeric(18, 0), isnull(sum(FP입보현황계_금액), 0)) as FP입보현황계_금액 '
	select @TEAMSELBEGINSQL2	= @TEAMSELBEGINSQL2		+ '			, isnull(sum(미입보), 0) as 미입보 '
	select @TEAMSELBEGINSQL2	= @TEAMSELBEGINSQL2		+ '			, convert(numeric(18, 2), case when isnull(sum(실적인원), 0) = 0 then 0 else isnull(sum(FP입보현황계), 0) / isnull(sum(실적인원), 0) * 100 end) as 입보율 '

	-- 팀별 집계 Select into 쿼리 문장(Part 3)
	select @TEAMSELBEGINSQL3	= @TEAMSELBEGINSQL3		+ '			, convert(numeric(18, 0), 0) as 수수료 '

	-- 팀별 집계 Select into 쿼리 문장(Part 4)
	select @TEAMSELBEGINSQL4	= @TEAMSELBEGINSQL4		+ '			, '''' as 보험사명 '
	select @TEAMSELBEGINSQL4	= @TEAMSELBEGINSQL4		+ '			, '''' as 임차년월 '
	select @TEAMSELBEGINSQL4	= @TEAMSELBEGINSQL4		+ '			, convert(numeric(18, 0), 0) as 임차면적 '
	select @TEAMSELBEGINSQL4	= @TEAMSELBEGINSQL4		+ '			, convert(numeric(18, 0), 0) as 전용면적 '
	select @TEAMSELBEGINSQL4	= @TEAMSELBEGINSQL4		+ '			, convert(numeric(18, 0), 0) as 보증금 '
	select @TEAMSELBEGINSQL4	= @TEAMSELBEGINSQL4		+ '			, convert(numeric(18, 0), 0) as 월임차료 '
	select @TEAMSELBEGINSQL4	= @TEAMSELBEGINSQL4		+ '			, convert(numeric(18, 0), 0) as 월관리비 '
	select @TEAMSELBEGINSQL4	= @TEAMSELBEGINSQL4		+ '			, convert(numeric(18, 0), 0) as 집기 '
	select @TEAMSELBEGINSQL4	= @TEAMSELBEGINSQL4		+ '			, convert(numeric(18, 0), 0) as 인테리어 '
	select @TEAMSELBEGINSQL4	= @TEAMSELBEGINSQL4		+ '			, convert(numeric(18, 0), 0) as 목표계 '

	-- 팀별 집계 Select into 쿼리 문장(Part 5)
	select @TEAMSELBEGINSQL5	= @TEAMSELBEGINSQL5		+ '			, isnull(sum(전년_건수), 0) as 전년_건수 '
	select @TEAMSELBEGINSQL5	= @TEAMSELBEGINSQL5		+ '			, convert(numeric(18, 0), isnull(sum(전년_월납P), 0)) as 전년_월납P '
	select @TEAMSELBEGINSQL5	= @TEAMSELBEGINSQL5		+ '			, convert(numeric(18, 0), isnull(sum(전년_환산성적), 0)) as 전년_환산성적 '

	select @TEAMSELBEGINSQL5	= @TEAMSELBEGINSQL5		+ '			, isnull(sum(전월_건수), 0) as 전월_건수 '
	select @TEAMSELBEGINSQL5	= @TEAMSELBEGINSQL5		+ '			, convert(numeric(18, 0), isnull(sum(전월_월납P), 0)) as 전월_월납P '
	select @TEAMSELBEGINSQL5	= @TEAMSELBEGINSQL5		+ '			, convert(numeric(18, 0), isnull(sum(전월_환산성적), 0)) as 전월_환산성적 '

	select @TEAMSELBEGINSQL5	= @TEAMSELBEGINSQL5		+ '			, isnull(sum(전전월_건수), 0) as 전전월_건수 '
	select @TEAMSELBEGINSQL5	= @TEAMSELBEGINSQL5		+ '			, convert(numeric(18, 0), isnull(sum(전전월_월납P), 0)) as 전전월_월납P '
	select @TEAMSELBEGINSQL5	= @TEAMSELBEGINSQL5		+ '			, convert(numeric(18, 0), isnull(sum(전전월_환산성적), 0)) as 전전월_환산성적 '

	select @TEAMSELBEGINSQL5	= @TEAMSELBEGINSQL5		+ '			, isnull(sum(전전전월_건수), 0) as 전전전월_건수 '
	select @TEAMSELBEGINSQL5	= @TEAMSELBEGINSQL5		+ '			, convert(numeric(18, 0), isnull(sum(전전전월_월납P), 0)) as 전전전월_월납P '
	select @TEAMSELBEGINSQL5	= @TEAMSELBEGINSQL5		+ '			, convert(numeric(18, 0), isnull(sum(전전전월_환산성적), 0)) as 전전전월_환산성적 '

	select @TEAMSELBEGINSQL5	= @TEAMSELBEGINSQL5		+ '			, floor((isnull(sum(전월_건수), 0) + isnull(sum(전전월_건수), 0) + isnull(sum(전전전월_건수), 0)) / 3) as 직전3개월_평균_건수 '
	select @TEAMSELBEGINSQL5	= @TEAMSELBEGINSQL5		+ '			, convert(numeric(18, 0), floor((isnull(sum(전월_월납P), 0) + isnull(sum(전전월_월납P), 0) + isnull(sum(전전전월_월납P), 0)) / 3)) as 직전3개월_평균_월납P '
	select @TEAMSELBEGINSQL5	= @TEAMSELBEGINSQL5		+ '			, convert(numeric(18, 0), floor((isnull(sum(전월_환산성적), 0) + isnull(sum(전전월_환산성적), 0) + isnull(sum(전전전월_환산성적), 0)) / 3)) as 직전3개월_평균_환산성적 '

	select @TEAMSELBEGINSQL5	= @TEAMSELBEGINSQL5		+ '			, isnull(sum(당월_건수), 0) as 당월_건수 '
	select @TEAMSELBEGINSQL5	= @TEAMSELBEGINSQL5		+ '			, convert(numeric(18, 2), case when isnull(sum(전월_건수), 0) = 0 then 0 else isnull(sum(당월_건수), 0) / isnull(sum(전월_건수), 0) * 100 end) as 전월_건수_대비 '
	select @TEAMSELBEGINSQL5	= @TEAMSELBEGINSQL5		+ '			, convert(numeric(18, 2), case when isnull(sum(전년_건수), 0) = 0 then 0 else isnull(sum(당월_건수), 0) / isnull(sum(전년_건수), 0) * 100 end) as 전년_건수_대비 '
	select @TEAMSELBEGINSQL5	= @TEAMSELBEGINSQL5		+ '			, convert(numeric(18, 0), isnull(sum(당월_월납P), 0)) as 당월_월납P '
	select @TEAMSELBEGINSQL5	= @TEAMSELBEGINSQL5		+ '			, convert(numeric(18, 2), case when isnull(sum(전월_월납P), 0) = 0 then 0 else isnull(sum(당월_월납P), 0) / isnull(sum(전월_월납P), 0) * 100 end) as 전월_월납P_대비 '
	select @TEAMSELBEGINSQL5	= @TEAMSELBEGINSQL5		+ '			, convert(numeric(18, 2), case when isnull(sum(전년_월납P), 0) = 0 then 0 else isnull(sum(당월_월납P), 0) / isnull(sum(전년_월납P), 0) * 100 end) as 전년_월납P_대비 '
	select @TEAMSELBEGINSQL5	= @TEAMSELBEGINSQL5		+ '			, convert(numeric(18, 0), isnull(sum(당월_환산성적), 0)) as 당월_환산성적 '
	select @TEAMSELBEGINSQL5	= @TEAMSELBEGINSQL5		+ '			, convert(numeric(18, 2), case when isnull(sum(전월_환산성적), 0) = 0 then 0 else isnull(sum(당월_환산성적), 0) / isnull(sum(전월_환산성적), 0) * 100 end) as 전월_환산성적_대비 '
	select @TEAMSELBEGINSQL5	= @TEAMSELBEGINSQL5		+ '			, convert(numeric(18, 2), case when isnull(sum(전년_환산성적), 0) = 0 then 0 else isnull(sum(당월_환산성적), 0) / isnull(sum(전년_환산성적), 0) * 100 end) as 전년_환산성적_대비 '
	
	-- 팀별 집계 Select into 쿼리 문장(Part 6)
	select @TEAMSELENDSQL		= @TEAMSELENDSQL		+ '			, convert(numeric(18, 0), 0) as 순서3 '
	select @TEAMSELENDSQL		= @TEAMSELENDSQL		+ '			, 4 as 순서4 '
	select @TEAMSELENDSQL		= @TEAMSELENDSQL		+ ' into	#팀 '
	select @TEAMSELENDSQL		= @TEAMSELENDSQL		+ ' from	#계약_장기신계약업로드_자료 a inner join #사원마스터 b on a.본부코드 = b.본부 and a.지사코드 = b.지사 and a.지점코드 = b.지점 and a.팀코드 = b.팀 and a.사원코드 = b.사원코드 '
	select @TEAMSELENDSQL		= @TEAMSELENDSQL		+ ' group by 본부코드, 지사코드, 지점코드, 팀코드, a.본부명, a.지사명, a.지점명, a.팀명 '

	-- 팀별 집계 index 생성 쿼리 문장
	select @TEAMINDEXSQL		= @TEAMINDEXSQL			+ ' CREATE NONCLUSTERED INDEX idx_팀 on #팀(본부코드, 지사코드, 지점코드, 팀코드); '

	-- 팀별 집계 Update 쿼리 문장
	select @TEAMUPDATESQL1		= @TEAMUPDATESQL1		+ ' update	a '
	select @TEAMUPDATESQL1		= @TEAMUPDATESQL1		+ ' set		특별위촉재적 = convert(varchar(10), isnull(b.특별위촉재적수, ''0'')) '
	select @TEAMUPDATESQL1		= @TEAMUPDATESQL1		+ '			, 재적 = isnull(b.재적수, 0) '
	select @TEAMUPDATESQL1		= @TEAMUPDATESQL1		+ ' from	#팀 as a '
	select @TEAMUPDATESQL1		= @TEAMUPDATESQL1		+ '			inner join ( '
	select @TEAMUPDATESQL1		= @TEAMUPDATESQL1		+ '				select	본부코드, 지사코드, 지점코드, 팀코드 '
	select @TEAMUPDATESQL1		= @TEAMUPDATESQL1		+ '						, sum(특별위촉재적수) as 특별위촉재적수 '
	select @TEAMUPDATESQL1		= @TEAMUPDATESQL1		+ '						, sum(재적수) as 재적수 '
	select @TEAMUPDATESQL1		= @TEAMUPDATESQL1		+ '				from	#조직별재적 '
	select @TEAMUPDATESQL1		= @TEAMUPDATESQL1		+ '				group by 본부코드, 지사코드, 지점코드, 팀코드 '
	select @TEAMUPDATESQL1		= @TEAMUPDATESQL1		+ '			) as b '
	select @TEAMUPDATESQL1		= @TEAMUPDATESQL1		+ '			on a.본부코드 = b.본부코드 '
	select @TEAMUPDATESQL1		= @TEAMUPDATESQL1		+ '			and a.지사코드 = b.지사코드 '
	select @TEAMUPDATESQL1		= @TEAMUPDATESQL1		+ '			and a.지점코드 = b.지점코드 '
	select @TEAMUPDATESQL1		= @TEAMUPDATESQL1		+ '			and a.팀코드 = b.팀코드 '

	select @TEAMUPDATESQL2		= @TEAMUPDATESQL2		+ ' update	a '
	select @TEAMUPDATESQL2		= @TEAMUPDATESQL2		+ ' set		인당생산성 = case when isnull(재적, 0) = 0 then 0 else floor(isnull(당월_월납P, 0) / isnull(재적, 0)) end '
	select @TEAMUPDATESQL2		= @TEAMUPDATESQL2		+ ' from	#팀 as a '

	select @TEAMUPDATESQL3		= @TEAMUPDATESQL3		+ ' update	a '
	select @TEAMUPDATESQL3		= @TEAMUPDATESQL3		+ ' set		수수료 = b.총수수료 '
	select @TEAMUPDATESQL3		= @TEAMUPDATESQL3		+ ' from	#팀 as a '
	select @TEAMUPDATESQL3		= @TEAMUPDATESQL3		+ '			inner join #수수료 as b '
	select @TEAMUPDATESQL3		= @TEAMUPDATESQL3		+ '			on a.팀코드 = b.점포코드 '

	select @TEAMUPDATESQL4		= @TEAMUPDATESQL4		+ ' update	a '
	select @TEAMUPDATESQL4		= @TEAMUPDATESQL4		+ ' set		임차면적	= b.임차면적 '
	select @TEAMUPDATESQL4		= @TEAMUPDATESQL4		+ '			, 전용면적	= b.전용면적 '
	select @TEAMUPDATESQL4		= @TEAMUPDATESQL4		+ '			, 보증금	= b.보증금 '
	select @TEAMUPDATESQL4		= @TEAMUPDATESQL4		+ '			, 월임차료	= b.월임차료 '
	select @TEAMUPDATESQL4		= @TEAMUPDATESQL4		+ '			, 월관리비	= b.월관리비 '
	select @TEAMUPDATESQL4		= @TEAMUPDATESQL4		+ '			, 집기		= b.집기 '
	select @TEAMUPDATESQL4		= @TEAMUPDATESQL4		+ '			, 인테리어	= b.인테리어 '
	select @TEAMUPDATESQL4		= @TEAMUPDATESQL4		+ '			, 목표계	= b.목표계 '
	select @TEAMUPDATESQL4		= @TEAMUPDATESQL4		+ ' from	#팀 as a '
	select @TEAMUPDATESQL4		= @TEAMUPDATESQL4		+ '			inner join #임차현황 as b '
	select @TEAMUPDATESQL4		= @TEAMUPDATESQL4		+ '			on a.팀코드 = b.점포코드 '

	select @TEAMUPDATESQL5		= @TEAMUPDATESQL5		+ ' update	a '
	select @TEAMUPDATESQL5		= @TEAMUPDATESQL5		+ ' set		순서3 = b.순서3 '
	select @TEAMUPDATESQL5		= @TEAMUPDATESQL5		+ ' from	#팀 a '
	select @TEAMUPDATESQL5		= @TEAMUPDATESQL5		+ '			inner join #점포 as b (nolock) '
	select @TEAMUPDATESQL5		= @TEAMUPDATESQL5		+ '			on a.팀코드 = b.점포코드 '


	-- 변수에 담은 전체 쿼리 한 번에 실행
	exec(
		@CREATEBEGINSQL1 + @CREATEBEGINSQL2 + @CREATEBEGINSQL3 + @CREATEBEGINSQL4 + @CREATEBEGINSQL5
		+ @SUBCREATESQL1
		+ @CREATEENDSQL																													-- 계약업로드 자료 집계용 Table 생성 쿼리 문장
		+ ' ' + @INDEXSQL																												-- 계약업로드 자료 집계용 Table Index 생성 쿼리 문장

		+ ' ' + @INSERTBEGINSQL1 + @SUBINSERTSQL1 + @INSERTENDSQL
		+ @SELECTBEGINSQL1
		+ @SUBSELECTSQL1 + @SUBSELECTSQL2 + @SUBSELECTSQL3
		+ @SELECTENDSQL																													-- 계약 업로드 자료 집계 Insert -> Select 쿼리 문장
		+ ' ' + @UPDATESQL1 + ' ' + @UPDATESQL2 + ' ' + @UPDATESQL3 + ' ' + @UPDATESQL4 + ' ' + @UPDATESQL5
		+ ' ' + @UPDATESQL6 + ' ' + @UPDATESQL7																							-- 계약 업로드 자료에 조직코드 및 조직명 Update 쿼리 문장
		
		+ ' ' + @ALLSELBEGINSQL1 + @ALLSELBEGINSQL2 + @ALLSELBEGINSQL3 + @ALLSELBEGINSQL4 + @ALLSELBEGINSQL5
		+ @SUBSELSQL1 + @SUBSELSQL2 + @SUBSELSQL3
		+ @ALLSELENDSQL																													-- 회사계 집계 Select into 쿼리 문장
		+ ' ' + @ALLUPDATESQL																											-- 회사계 집계 Update 쿼리 문장

		+ ' ' + @BONBUSELBEGINSQL1 + @BONBUSELBEGINSQL2 + @BONBUSELBEGINSQL3 + @BONBUSELBEGINSQL4 + @BONBUSELBEGINSQL5
		+ @SUBSELSQL1 + @SUBSELSQL2 + @SUBSELSQL3
		+ @BONBUSELENDSQL																												-- 본부별 집계 Select into 쿼리 문장
		+ ' ' + @BONBUINDEXSQL																											-- 본부별 집계 Index 생성 쿼리 문장
		+ ' ' + @BONBUUPDATESQL1 + ' ' + @BONBUUPDATESQL2 + ' ' + @BONBUUPDATESQL3 + ' ' + @BONBUUPDATESQL4 + ' ' + @BONBUUPDATESQL5	-- 본부별 집계 Update 쿼리 문장

		+ ' ' + @JISASELBEGINSQL1 + @JISASELBEGINSQL2 + @JISASELBEGINSQL3 + @JISASELBEGINSQL4 + @JISASELBEGINSQL5
		+ @SUBSELSQL1 + @SUBSELSQL2 + @SUBSELSQL3
		+ @JISASELENDSQL																												-- 지사별 집계 Select into 쿼리 문장
		+ ' ' + @JISAINDEXSQL																											-- 지사별 집계 Index 생성 쿼리 문장
		+ ' ' + @JISAUPDATESQL1 + ' ' + @JISAUPDATESQL2 + ' ' + @JISAUPDATESQL3 + ' ' + @JISAUPDATESQL4 + ' ' + @JISAUPDATESQL5			-- 지사별 집계 Update 쿼리 문장

		+ ' ' + @JIJUMSELBEGINSQL1 + @JIJUMSELBEGINSQL2 + @JIJUMSELBEGINSQL3 + @JIJUMSELBEGINSQL4 + @JIJUMSELBEGINSQL5
		+ @SUBSELSQL1 + @SUBSELSQL2 + @SUBSELSQL3
		+ @JIJUMSELENDSQL																												-- 지점별 집계 Select into 쿼리 문장
		+ ' ' + @JIJUMINDEXSQL																											-- 지점별 집계 Index 생성 쿼리 문장
		+ ' ' + @JIJUMUPDATESQL1 + ' ' + @JIJUMUPDATESQL2 + ' ' + @JIJUMUPDATESQL3 + ' ' + @JIJUMUPDATESQL4 + ' ' + @JIJUMUPDATESQL5	-- 지점별 집계 Update 쿼리 문장

		+ ' ' + @TEAMSELBEGINSQL1 + @TEAMSELBEGINSQL2 + @TEAMSELBEGINSQL3 + @TEAMSELBEGINSQL4 + @TEAMSELBEGINSQL5
		+ @SUBSELSQL1 + @SUBSELSQL2 + @SUBSELSQL3
		+ @TEAMSELENDSQL																												-- 팀별 집계 Select into 쿼리 문장
		+ ' ' + @TEAMINDEXSQL																											-- 팀별 집계 Index 생성 쿼리 문장
		+ ' ' + @TEAMUPDATESQL1 + ' ' + @TEAMUPDATESQL2 + ' ' + @TEAMUPDATESQL3 + ' ' + @TEAMUPDATESQL4 + ' ' + @TEAMUPDATESQL5			-- 팀별 집계 Update 쿼리 문장
		
		+ ' ' + 'select * from ('
		+ ' ' + '	select * from #본부 '
		+ ' ' + '	union all '
		+ ' ' + '	select * from #지사 '
		+ ' ' + '	union all '
		+ ' ' + '	select * from #지점 '
		+ ' ' + '	union all '
		+ ' ' + '	select * from #팀 '
		+ ' ' + '	union all '
		+ ' ' + '	select * from #회사 '
		+ ' ' + '   union all '
		+ ' ' + '	select a.* from #계약_장기신계약업로드_자료 a inner join #사원마스터 b on a.사원코드 = b.사원코드  '
		+ ' ' + ') AA '
		+ ' ' + 'where 본부코드 is not null '
		+ ' ' + 'order by 순서3, 순서4'																									-- 전체 결과 쿼리 문장
		
	)
	 
END

