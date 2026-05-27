-- =============================================
-- Author:		오종민
-- Create date: 2016.08.03
-- Description:	신계약 실적(월별) - 장기 보험

-- exec P_ReceiveContractPeriodResultPerInsurer_장기신계약실적월별_조회 '0000000001', '2016', '', '접수'
-- =============================================
CREATE PROCEDURE [dbo].[P_ReceiveContractPeriodResultPerInsurer_장기신계약실적월별_조회](
	@점포코드		varchar(10)	= ''
	, @업적년도		varchar(4)	= ''
	, @보험사코드	varchar(10)	= ''
	, @접수상태		varchar(10)	= ''
)
AS
BEGIN	
	SET NOCOUNT ON;

	declare
		@n보험사코드		varchar(15)

		, @n업적시작일자	varchar(8)
		, @n업적종료일자	varchar(8)

	select @n보험사코드		= case when isnull(@보험사코드, '') <> '' then '%' + @보험사코드 + '%%' else '%%' end

	select @n업적시작일자	= @업적년도 + '0101'
	select @n업적종료일자	= @업적년도 + '1231'


	create table #계약_장기신계약업로드(
		사원코드		varchar(10)

		, 보험료		numeric(18, 0)
		, 월납P			numeric(18, 0)
		, 월납환산P		numeric(18, 0)
		, 환산성적		numeric(18, 0)

		, 계약일자		varchar(8)

		, 순서3			numeric(18, 0)
		, 순서4			int
	)

	create table #계약_장기신계약업로드_자료(
		본부코드			varchar(10)
		, 지사코드			varchar(10)
		, 지점코드			varchar(10)
		, 팀코드			varchar(10)

		, 본부명			varchar(50)
		, 지사명			varchar(50)
		, 지점명			varchar(50)
		, 팀명				varchar(50)

		, 사원코드			varchar(10)

		, 전체_실적			int
		, 전체_건수			int
		, 전체_보험료		numeric(18, 0)
		, 전체_월납P		numeric(18, 0)
		, 전체_월납환산P	numeric(18, 0)
		, 전체_환산성적		numeric(18, 0)

		, 월1_실적			int
		, 월1_건수			int
		, 월1_보험료		numeric(18, 0)
		, 월1_월납P			numeric(18, 0)
		, 월1_월납환산P		numeric(18, 0)
		, 월1_환산성적		numeric(18, 0)

		, 월2_실적			int
		, 월2_건수			int
		, 월2_보험료		numeric(18, 0)
		, 월2_월납P			numeric(18, 0)
		, 월2_월납환산P		numeric(18, 0)
		, 월2_환산성적		numeric(18, 0)

		, 월3_실적			int
		, 월3_건수			int
		, 월3_보험료		numeric(18, 0)
		, 월3_월납P			numeric(18, 0)
		, 월3_월납환산P		numeric(18, 0)
		, 월3_환산성적		numeric(18, 0)

		, 월4_실적			int
		, 월4_건수			int
		, 월4_보험료		numeric(18, 0)
		, 월4_월납P			numeric(18, 0)
		, 월4_월납환산P		numeric(18, 0)
		, 월4_환산성적		numeric(18, 0)

		, 월5_실적			int
		, 월5_건수			int
		, 월5_보험료		numeric(18, 0)
		, 월5_월납P			numeric(18, 0)
		, 월5_월납환산P		numeric(18, 0)
		, 월5_환산성적		numeric(18, 0)

		, 월6_실적			int
		, 월6_건수			int
		, 월6_보험료		numeric(18, 0)
		, 월6_월납P			numeric(18, 0)
		, 월6_월납환산P		numeric(18, 0)
		, 월6_환산성적		numeric(18, 0)

		, 월7_실적			int
		, 월7_건수			int
		, 월7_보험료		numeric(18, 0)
		, 월7_월납P			numeric(18, 0)
		, 월7_월납환산P		numeric(18, 0)
		, 월7_환산성적		numeric(18, 0)

		, 월8_실적			int
		, 월8_건수			int
		, 월8_보험료		numeric(18, 0)
		, 월8_월납P			numeric(18, 0)
		, 월8_월납환산P		numeric(18, 0)
		, 월8_환산성적		numeric(18, 0)

		, 월9_실적			int
		, 월9_건수			int
		, 월9_보험료		numeric(18, 0)
		, 월9_월납P			numeric(18, 0)
		, 월9_월납환산P		numeric(18, 0)
		, 월9_환산성적		numeric(18, 0)

		, 월10_실적			int
		, 월10_건수			int
		, 월10_보험료		numeric(18, 0)
		, 월10_월납P		numeric(18, 0)
		, 월10_월납환산P	numeric(18, 0)
		, 월10_환산성적		numeric(18, 0)

		, 월11_실적			int
		, 월11_건수			int
		, 월11_보험료		numeric(18, 0)
		, 월11_월납P		numeric(18, 0)
		, 월11_월납환산P	numeric(18, 0)
		, 월11_환산성적		numeric(18, 0)

		, 월12_실적			int
		, 월12_건수			int
		, 월12_보험료		numeric(18, 0)
		, 월12_월납P		numeric(18, 0)
		, 월12_월납환산P	numeric(18, 0)
		, 월12_환산성적		numeric(18, 0)

		, 순서3				numeric(18, 0)
		, 순서4				int
	)


	-- 점포 부분 집계
	select	점포코드, 점포영업유무, 순서3
	into	#점포
	from	F_ORG_TopDown(@점포코드)

	-- 사원마스터v 집계
	select	a.본부, a.지사, a.지점, a.팀, a.단축본부명 as 본부명, a.지사명, a.지점명, a.팀명, a.사원코드, a.사원명, a.직책, a.퇴직여부, b.순서3
	into	#사원마스터v
	from	사원마스터v as a (nolock)
			inner join #점포 as b
			on a.직상점포코드 = b.점포코드

	-- 계약업로드 기본 자료 집계
	insert into #계약_장기신계약업로드(사원코드, 계약일자
				, 보험료, 월납P, 월납환산P, 환산성적
				, 순서3, 순서4)
	select	모집인사원코드, 계약일자
			, isnull(원보험료, 0), isnull(월납P, 0), isnull(월납환산P, 0), isnull(환산보험료, 0)
			, 순서3, 10 as 순서4
	from	계약_장기신계약업로드 as a
			inner join #사원마스터v as b
			on a.모집인사원코드 = b.사원코드
	where	계약일자 between @n업적시작일자 and @n업적종료일자
	and		보험사코드 like @n보험사코드
	and		접수상태 = @접수상태
	order by 순서3

	-- 조직별 재적 집계
	select	본부, 지사, 지점, 팀, 본부명, 지사명, 지점명, 팀명, count(사원코드) as 재적수
	into	#조직별재적
	from	#사원마스터v
	where	퇴직여부 <> 'T'
	group by 본부, 지사, 지점, 팀, 본부명, 지사명, 지점명, 팀명

	
	insert into #계약_장기신계약업로드_자료(사원코드
			, 전체_실적, 전체_건수, 전체_보험료, 전체_월납P, 전체_월납환산P, 전체_환산성적
			, 월1_실적, 월1_건수, 월1_보험료, 월1_월납P, 월1_월납환산P, 월1_환산성적
			, 월2_실적, 월2_건수, 월2_보험료, 월2_월납P, 월2_월납환산P, 월2_환산성적
			, 월3_실적, 월3_건수, 월3_보험료, 월3_월납P, 월3_월납환산P, 월3_환산성적
			, 월4_실적, 월4_건수, 월4_보험료, 월4_월납P, 월4_월납환산P, 월4_환산성적
			, 월5_실적, 월5_건수, 월5_보험료, 월5_월납P, 월5_월납환산P, 월5_환산성적
			, 월6_실적, 월6_건수, 월6_보험료, 월6_월납P, 월6_월납환산P, 월6_환산성적
			, 월7_실적, 월7_건수, 월7_보험료, 월7_월납P, 월7_월납환산P, 월7_환산성적
			, 월8_실적, 월8_건수, 월8_보험료, 월8_월납P, 월8_월납환산P, 월8_환산성적
			, 월9_실적, 월9_건수, 월9_보험료, 월9_월납P, 월9_월납환산P, 월9_환산성적
			, 월10_실적, 월10_건수, 월10_보험료, 월10_월납P, 월10_월납환산P, 월10_환산성적
			, 월11_실적, 월11_건수, 월11_보험료, 월11_월납P, 월11_월납환산P, 월11_환산성적
			, 월12_실적, 월12_건수, 월12_보험료, 월12_월납P, 월12_월납환산P, 월12_환산성적
			, 순서3, 순서4
			)
	select	사원코드

			, isnull(count(distinct 사원코드), 0)
			, count(사원코드)
			, isnull(sum(보험료), 0)
			, isnull(sum(월납P), 0)
			, isnull(sum(월납환산P), 0)
			, isnull(sum(환산성적), 0)

			, isnull(count(distinct case when left(계약일자, 6) = @업적년도 + '01' then 사원코드 else null end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '01' then 1 else 0 end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '01' then 보험료 else 0 end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '01' then 월납P else 0 end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '01' then 월납환산P else 0 end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '01' then 환산성적 else 0 end), 0)

			, isnull(count(distinct case when left(계약일자, 6) = @업적년도 + '02' then 사원코드 else null end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '02' then 1 else 0 end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '02' then 보험료 else 0 end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '02' then 월납P else 0 end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '02' then 월납환산P else 0 end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '02' then 환산성적 else 0 end), 0)

			, isnull(count(distinct case when left(계약일자, 6) = @업적년도 + '03' then 사원코드 else null end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '03' then 1 else 0 end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '03' then 보험료 else 0 end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '03' then 월납P else 0 end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '03' then 월납환산P else 0 end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '03' then 환산성적 else 0 end), 0)

			, isnull(count(distinct case when left(계약일자, 6) = @업적년도 + '04' then 사원코드 else null end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '04' then 1 else 0 end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '04' then 보험료 else 0 end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '04' then 월납P else 0 end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '04' then 월납환산P else 0 end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '04' then 환산성적 else 0 end), 0)

			, isnull(count(distinct case when left(계약일자, 6) = @업적년도 + '05' then 사원코드 else null end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '05' then 1 else 0 end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '05' then 보험료 else 0 end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '05' then 월납P else 0 end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '05' then 월납환산P else 0 end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '05' then 환산성적 else 0 end), 0)

			, isnull(count(distinct case when left(계약일자, 6) = @업적년도 + '06' then 사원코드 else null end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '06' then 1 else 0 end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '06' then 보험료 else 0 end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '06' then 월납P else 0 end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '06' then 월납환산P else 0 end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '06' then 환산성적 else 0 end), 0)

			, isnull(count(distinct case when left(계약일자, 6) = @업적년도 + '07' then 사원코드 else null end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '07' then 1 else 0 end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '07' then 보험료 else 0 end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '07' then 월납P else 0 end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '07' then 월납환산P else 0 end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '07' then 환산성적 else 0 end), 0)

			, isnull(count(distinct case when left(계약일자, 6) = @업적년도 + '08' then 사원코드 else null end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '08' then 1 else 0 end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '08' then 보험료 else 0 end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '08' then 월납P else 0 end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '08' then 월납환산P else 0 end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '08' then 환산성적 else 0 end), 0)

			, isnull(count(distinct case when left(계약일자, 6) = @업적년도 + '09' then 사원코드 else null end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '09' then 1 else 0 end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '09' then 보험료 else 0 end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '09' then 월납P else 0 end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '09' then 월납환산P else 0 end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '09' then 환산성적 else 0 end), 0)

			, isnull(count(distinct case when left(계약일자, 6) = @업적년도 + '10' then 사원코드 else null end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '10' then 1 else 0 end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '10' then 보험료 else 0 end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '10' then 월납P else 0 end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '10' then 월납환산P else 0 end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '10' then 환산성적 else 0 end), 0)

			, isnull(count(distinct case when left(계약일자, 6) = @업적년도 + '11' then 사원코드 else null end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '11' then 1 else 0 end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '11' then 보험료 else 0 end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '11' then 월납P else 0 end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '11' then 월납환산P else 0 end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '11' then 환산성적 else 0 end), 0)

			, isnull(count(distinct case when left(계약일자, 6) = @업적년도 + '12' then 사원코드 else null end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '12' then 1 else 0 end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '12' then 보험료 else 0 end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '12' then 월납P else 0 end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '12' then 월납환산P else 0 end), 0)
			, isnull(sum(case when left(계약일자, 6) = @업적년도 + '12' then 환산성적 else 0 end), 0)

			, 순서3, 순서4
	from	#계약_장기신계약업로드
	group by 사원코드, 순서3, 순서4

	-- 조직코드 및 조직명 Update
	update	a
	set		본부코드	= b.본부
			, 지사코드	= b.지사
			, 지점코드	= b.지점
			, 팀코드	= b.팀
			, 본부명	= b.본부명
			, 지사명	= b.지사명
			, 지점명	= b.지점명
			, 팀명		= b.팀명
	from	#계약_장기신계약업로드_자료 as a
			inner join #사원마스터v as b
			on a.사원코드 = b.사원코드


	-- 회사계 집계
	select	'' as 본부코드, '' as 지사코드, '' as 지점코드
			, '회사계' as 본부명, '' as 지사명, '' as 지점명

			, (select sum(재적수) from #조직별재적) as 재적
			, convert(numeric(18, 0), isnull(sum(전체_실적), 0)) as 실적
			, convert(numeric(18, 0), 0) as 인당생산성

			, convert(numeric(18, 0), isnull(sum(전체_실적), 0)) as 전체_실적
			, convert(numeric(18, 0), isnull(sum(전체_건수), 0)) as 전체_건수
			, convert(numeric(18, 0), isnull(sum(전체_보험료), 0)) as 전체_보험료
			, convert(numeric(18, 0), isnull(sum(전체_월납P), 0)) as 전체_월납P
			, convert(numeric(18, 0), isnull(sum(전체_월납환산P), 0)) as 전체_월납환산P
			, convert(numeric(18, 0), isnull(sum(전체_환산성적), 0)) as 전체_환산성적

			, convert(numeric(18, 0), isnull(sum(월1_실적), 0)) as 월1_실적
			, convert(numeric(18, 0), isnull(sum(월1_건수), 0)) as 월1_건수
			, convert(numeric(18, 0), isnull(sum(월1_보험료), 0)) as 월1_보험료
			, convert(numeric(18, 0), isnull(sum(월1_월납P), 0)) as 월1_월납P
			, convert(numeric(18, 0), isnull(sum(월1_월납환산P), 0)) as 월1_월납환산P
			, convert(numeric(18, 0), isnull(sum(월1_환산성적), 0)) as 월1_환산성적

			, convert(numeric(18, 0), isnull(sum(월2_실적), 0)) as 월2_실적
			, convert(numeric(18, 0), isnull(sum(월2_건수), 0)) as 월2_건수
			, convert(numeric(18, 0), isnull(sum(월2_보험료), 0)) as 월2_보험료
			, convert(numeric(18, 0), isnull(sum(월2_월납P), 0)) as 월2_월납P
			, convert(numeric(18, 0), isnull(sum(월2_월납환산P), 0)) as 월2_월납환산P
			, convert(numeric(18, 0), isnull(sum(월2_환산성적), 0)) as 월2_환산성적

			, convert(numeric(18, 0), isnull(sum(월3_실적), 0)) as 월3_실적
			, convert(numeric(18, 0), isnull(sum(월3_건수), 0)) as 월3_건수
			, convert(numeric(18, 0), isnull(sum(월3_보험료), 0)) as 월3_보험료
			, convert(numeric(18, 0), isnull(sum(월3_월납P), 0)) as 월3_월납P
			, convert(numeric(18, 0), isnull(sum(월3_월납환산P), 0)) as 월3_월납환산P
			, convert(numeric(18, 0), isnull(sum(월3_환산성적), 0)) as 월3_환산성적

			, convert(numeric(18, 0), isnull(sum(월4_실적), 0)) as 월4_실적
			, convert(numeric(18, 0), isnull(sum(월4_건수), 0)) as 월4_건수
			, convert(numeric(18, 0), isnull(sum(월4_보험료), 0)) as 월4_보험료
			, convert(numeric(18, 0), isnull(sum(월4_월납P), 0)) as 월4_월납P
			, convert(numeric(18, 0), isnull(sum(월4_월납환산P), 0)) as 월4_월납환산P
			, convert(numeric(18, 0), isnull(sum(월4_환산성적), 0)) as 월4_환산성적

			, convert(numeric(18, 0), isnull(sum(월5_실적), 0)) as 월5_실적
			, convert(numeric(18, 0), isnull(sum(월5_건수), 0)) as 월5_건수
			, convert(numeric(18, 0), isnull(sum(월5_보험료), 0)) as 월5_보험료
			, convert(numeric(18, 0), isnull(sum(월5_월납P), 0)) as 월5_월납P
			, convert(numeric(18, 0), isnull(sum(월5_월납환산P), 0)) as 월5_월납환산P
			, convert(numeric(18, 0), isnull(sum(월5_환산성적), 0)) as 월5_환산성적

			, convert(numeric(18, 0), isnull(sum(월6_실적), 0)) as 월6_실적
			, convert(numeric(18, 0), isnull(sum(월6_건수), 0)) as 월6_건수
			, convert(numeric(18, 0), isnull(sum(월6_보험료), 0)) as 월6_보험료
			, convert(numeric(18, 0), isnull(sum(월6_월납P), 0)) as 월6_월납P
			, convert(numeric(18, 0), isnull(sum(월6_월납환산P), 0)) as 월6_월납환산P
			, convert(numeric(18, 0), isnull(sum(월6_환산성적), 0)) as 월6_환산성적

			, convert(numeric(18, 0), isnull(sum(월7_실적), 0)) as 월7_실적
			, convert(numeric(18, 0), isnull(sum(월7_건수), 0)) as 월7_건수
			, convert(numeric(18, 0), isnull(sum(월7_보험료), 0)) as 월7_보험료
			, convert(numeric(18, 0), isnull(sum(월7_월납P), 0)) as 월7_월납P
			, convert(numeric(18, 0), isnull(sum(월7_월납환산P), 0)) as 월7_월납환산P
			, convert(numeric(18, 0), isnull(sum(월7_환산성적), 0)) as 월7_환산성적

			, convert(numeric(18, 0), isnull(sum(월8_실적), 0)) as 월8_실적
			, convert(numeric(18, 0), isnull(sum(월8_건수), 0)) as 월8_건수
			, convert(numeric(18, 0), isnull(sum(월8_보험료), 0)) as 월8_보험료
			, convert(numeric(18, 0), isnull(sum(월8_월납P), 0)) as 월8_월납P
			, convert(numeric(18, 0), isnull(sum(월8_월납환산P), 0)) as 월8_월납환산P
			, convert(numeric(18, 0), isnull(sum(월8_환산성적), 0)) as 월8_환산성적

			, convert(numeric(18, 0), isnull(sum(월9_실적), 0)) as 월9_실적
			, convert(numeric(18, 0), isnull(sum(월9_건수), 0)) as 월9_건수
			, convert(numeric(18, 0), isnull(sum(월9_보험료), 0)) as 월9_보험료
			, convert(numeric(18, 0), isnull(sum(월9_월납P), 0)) as 월9_월납P
			, convert(numeric(18, 0), isnull(sum(월9_월납환산P), 0)) as 월9_월납환산P
			, convert(numeric(18, 0), isnull(sum(월9_환산성적), 0)) as 월9_환산성적

			, convert(numeric(18, 0), isnull(sum(월10_실적), 0)) as 월10_실적
			, convert(numeric(18, 0), isnull(sum(월10_건수), 0)) as 월10_건수
			, convert(numeric(18, 0), isnull(sum(월10_보험료), 0)) as 월10_보험료
			, convert(numeric(18, 0), isnull(sum(월10_월납P), 0)) as 월10_월납P
			, convert(numeric(18, 0), isnull(sum(월10_월납환산P), 0)) as 월10_월납환산P
			, convert(numeric(18, 0), isnull(sum(월10_환산성적), 0)) as 월10_환산성적

			, convert(numeric(18, 0), isnull(sum(월11_실적), 0)) as 월11_실적
			, convert(numeric(18, 0), isnull(sum(월11_건수), 0)) as 월11_건수
			, convert(numeric(18, 0), isnull(sum(월11_보험료), 0)) as 월11_보험료
			, convert(numeric(18, 0), isnull(sum(월11_월납P), 0)) as 월11_월납P
			, convert(numeric(18, 0), isnull(sum(월11_월납환산P), 0)) as 월11_월납환산P
			, convert(numeric(18, 0), isnull(sum(월11_환산성적), 0)) as 월11_환산성적

			, convert(numeric(18, 0), isnull(sum(월12_실적), 0)) as 월12_실적
			, convert(numeric(18, 0), isnull(sum(월12_건수), 0)) as 월12_건수
			, convert(numeric(18, 0), isnull(sum(월12_보험료), 0)) as 월12_보험료
			, convert(numeric(18, 0), isnull(sum(월12_월납P), 0)) as 월12_월납P
			, convert(numeric(18, 0), isnull(sum(월12_월납환산P), 0)) as 월12_월납환산P
			, convert(numeric(18, 0), isnull(sum(월12_환산성적), 0)) as 월12_환산성적

			, convert(numeric(18, 0), 0) as 순서3, 0 as 순서4
	into	#회사
	from	#계약_장기신계약업로드_자료

	-- 회사계 인당생산성 Update
	update	a
	set		인당생산성 = case when isnull(전체_월납P, 0) = 0 or isnull(재적, 0) = 0 then 0 else floor(isnull(전체_월납P, 0) / isnull(재적, 0)) end
	from	#회사 a


	-- 본부 집계
	select	a.본부 as 본부코드, '' as 지사코드, '' as 지점코드
			, a.본부명, '' as 지사명, '' as 지점명

			, 0 as 재적
			, convert(numeric(18, 0), isnull(sum(전체_실적), 0)) as 실적
			, convert(numeric(18, 0), 0) as 인당생산성

			, convert(numeric(18, 0), isnull(sum(전체_실적), 0)) as 전체_실적
			, convert(numeric(18, 0), isnull(sum(전체_건수), 0)) as 전체_건수
			, convert(numeric(18, 0), isnull(sum(전체_보험료), 0)) as 전체_보험료
			, convert(numeric(18, 0), isnull(sum(전체_월납P), 0)) as 전체_월납P
			, convert(numeric(18, 0), isnull(sum(전체_월납환산P), 0)) as 전체_월납환산P
			, convert(numeric(18, 0), isnull(sum(전체_환산성적), 0)) as 전체_환산성적

			, convert(numeric(18, 0), isnull(sum(월1_실적), 0)) as 월1_실적
			, convert(numeric(18, 0), isnull(sum(월1_건수), 0)) as 월1_건수
			, convert(numeric(18, 0), isnull(sum(월1_보험료), 0)) as 월1_보험료
			, convert(numeric(18, 0), isnull(sum(월1_월납P), 0)) as 월1_월납P
			, convert(numeric(18, 0), isnull(sum(월1_월납환산P), 0)) as 월1_월납환산P
			, convert(numeric(18, 0), isnull(sum(월1_환산성적), 0)) as 월1_환산성적

			, convert(numeric(18, 0), isnull(sum(월2_실적), 0)) as 월2_실적
			, convert(numeric(18, 0), isnull(sum(월2_건수), 0)) as 월2_건수
			, convert(numeric(18, 0), isnull(sum(월2_보험료), 0)) as 월2_보험료
			, convert(numeric(18, 0), isnull(sum(월2_월납P), 0)) as 월2_월납P
			, convert(numeric(18, 0), isnull(sum(월2_월납환산P), 0)) as 월2_월납환산P
			, convert(numeric(18, 0), isnull(sum(월2_환산성적), 0)) as 월2_환산성적

			, convert(numeric(18, 0), isnull(sum(월3_실적), 0)) as 월3_실적
			, convert(numeric(18, 0), isnull(sum(월3_건수), 0)) as 월3_건수
			, convert(numeric(18, 0), isnull(sum(월3_보험료), 0)) as 월3_보험료
			, convert(numeric(18, 0), isnull(sum(월3_월납P), 0)) as 월3_월납P
			, convert(numeric(18, 0), isnull(sum(월3_월납환산P), 0)) as 월3_월납환산P
			, convert(numeric(18, 0), isnull(sum(월3_환산성적), 0)) as 월3_환산성적

			, convert(numeric(18, 0), isnull(sum(월4_실적), 0)) as 월4_실적
			, convert(numeric(18, 0), isnull(sum(월4_건수), 0)) as 월4_건수
			, convert(numeric(18, 0), isnull(sum(월4_보험료), 0)) as 월4_보험료
			, convert(numeric(18, 0), isnull(sum(월4_월납P), 0)) as 월4_월납P
			, convert(numeric(18, 0), isnull(sum(월4_월납환산P), 0)) as 월4_월납환산P
			, convert(numeric(18, 0), isnull(sum(월4_환산성적), 0)) as 월4_환산성적

			, convert(numeric(18, 0), isnull(sum(월5_실적), 0)) as 월5_실적
			, convert(numeric(18, 0), isnull(sum(월5_건수), 0)) as 월5_건수
			, convert(numeric(18, 0), isnull(sum(월5_보험료), 0)) as 월5_보험료
			, convert(numeric(18, 0), isnull(sum(월5_월납P), 0)) as 월5_월납P
			, convert(numeric(18, 0), isnull(sum(월5_월납환산P), 0)) as 월5_월납환산P
			, convert(numeric(18, 0), isnull(sum(월5_환산성적), 0)) as 월5_환산성적

			, convert(numeric(18, 0), isnull(sum(월6_실적), 0)) as 월6_실적
			, convert(numeric(18, 0), isnull(sum(월6_건수), 0)) as 월6_건수
			, convert(numeric(18, 0), isnull(sum(월6_보험료), 0)) as 월6_보험료
			, convert(numeric(18, 0), isnull(sum(월6_월납P), 0)) as 월6_월납P
			, convert(numeric(18, 0), isnull(sum(월6_월납환산P), 0)) as 월6_월납환산P
			, convert(numeric(18, 0), isnull(sum(월6_환산성적), 0)) as 월6_환산성적

			, convert(numeric(18, 0), isnull(sum(월7_실적), 0)) as 월7_실적
			, convert(numeric(18, 0), isnull(sum(월7_건수), 0)) as 월7_건수
			, convert(numeric(18, 0), isnull(sum(월7_보험료), 0)) as 월7_보험료
			, convert(numeric(18, 0), isnull(sum(월7_월납P), 0)) as 월7_월납P
			, convert(numeric(18, 0), isnull(sum(월7_월납환산P), 0)) as 월7_월납환산P
			, convert(numeric(18, 0), isnull(sum(월7_환산성적), 0)) as 월7_환산성적

			, convert(numeric(18, 0), isnull(sum(월8_실적), 0)) as 월8_실적
			, convert(numeric(18, 0), isnull(sum(월8_건수), 0)) as 월8_건수
			, convert(numeric(18, 0), isnull(sum(월8_보험료), 0)) as 월8_보험료
			, convert(numeric(18, 0), isnull(sum(월8_월납P), 0)) as 월8_월납P
			, convert(numeric(18, 0), isnull(sum(월8_월납환산P), 0)) as 월8_월납환산P
			, convert(numeric(18, 0), isnull(sum(월8_환산성적), 0)) as 월8_환산성적

			, convert(numeric(18, 0), isnull(sum(월9_실적), 0)) as 월9_실적
			, convert(numeric(18, 0), isnull(sum(월9_건수), 0)) as 월9_건수
			, convert(numeric(18, 0), isnull(sum(월9_보험료), 0)) as 월9_보험료
			, convert(numeric(18, 0), isnull(sum(월9_월납P), 0)) as 월9_월납P
			, convert(numeric(18, 0), isnull(sum(월9_월납환산P), 0)) as 월9_월납환산P
			, convert(numeric(18, 0), isnull(sum(월9_환산성적), 0)) as 월9_환산성적

			, convert(numeric(18, 0), isnull(sum(월10_실적), 0)) as 월10_실적
			, convert(numeric(18, 0), isnull(sum(월10_건수), 0)) as 월10_건수
			, convert(numeric(18, 0), isnull(sum(월10_보험료), 0)) as 월10_보험료
			, convert(numeric(18, 0), isnull(sum(월10_월납P), 0)) as 월10_월납P
			, convert(numeric(18, 0), isnull(sum(월10_월납환산P), 0)) as 월10_월납환산P
			, convert(numeric(18, 0), isnull(sum(월10_환산성적), 0)) as 월10_환산성적

			, convert(numeric(18, 0), isnull(sum(월11_실적), 0)) as 월11_실적
			, convert(numeric(18, 0), isnull(sum(월11_건수), 0)) as 월11_건수
			, convert(numeric(18, 0), isnull(sum(월11_보험료), 0)) as 월11_보험료
			, convert(numeric(18, 0), isnull(sum(월11_월납P), 0)) as 월11_월납P
			, convert(numeric(18, 0), isnull(sum(월11_월납환산P), 0)) as 월11_월납환산P
			, convert(numeric(18, 0), isnull(sum(월11_환산성적), 0)) as 월11_환산성적

			, convert(numeric(18, 0), isnull(sum(월12_실적), 0)) as 월12_실적
			, convert(numeric(18, 0), isnull(sum(월12_건수), 0)) as 월12_건수
			, convert(numeric(18, 0), isnull(sum(월12_보험료), 0)) as 월12_보험료
			, convert(numeric(18, 0), isnull(sum(월12_월납P), 0)) as 월12_월납P
			, convert(numeric(18, 0), isnull(sum(월12_월납환산P), 0)) as 월12_월납환산P
			, convert(numeric(18, 0), isnull(sum(월12_환산성적), 0)) as 월12_환산성적

			, convert(numeric(18, 0), 0) as 순서3, 1 as 순서4
	into	#본부
	from	(select	본부, 본부명 from #조직별재적 group by 본부, 본부명) as a
			left outer join #계약_장기신계약업로드_자료 as b
			on a.본부 = b.본부코드
	group by a.본부, a.본부명

	-- 본부 재적, 인당생산성 Update
	update	a
	set		재적 = (select sum(재적수) from #조직별재적 where 본부 = a.본부코드)
			, 인당생산성 = case when isnull(전체_월납P, 0) = 0 or isnull(재적, 0) = 0 then 0 else floor(isnull(전체_월납P, 0) / isnull(재적, 0)) end
	from	#본부 a

	-- 본부 순서 Update
	update	a
	set		순서3 = b.순서3
	from	#본부 a
			inner join #점포 as b
			on a.본부코드 = b.점포코드

	
	-- 지사 집계
	select	a.본부 as 본부코드, a.지사 as 지사코드, '' as 지점코드
			, a.본부명, a.지사명, '' as 지점명

			, 0 as 재적
			, convert(numeric(18, 0), isnull(sum(전체_실적), 0)) as 실적
			, convert(numeric(18, 0), 0) as 인당생산성

			, convert(numeric(18, 0), isnull(sum(전체_실적), 0)) as 전체_실적
			, convert(numeric(18, 0), isnull(sum(전체_건수), 0)) as 전체_건수
			, convert(numeric(18, 0), isnull(sum(전체_보험료), 0)) as 전체_보험료
			, convert(numeric(18, 0), isnull(sum(전체_월납P), 0)) as 전체_월납P
			, convert(numeric(18, 0), isnull(sum(전체_월납환산P), 0)) as 전체_월납환산P
			, convert(numeric(18, 0), isnull(sum(전체_환산성적), 0)) as 전체_환산성적

			, convert(numeric(18, 0), isnull(sum(월1_실적), 0)) as 월1_실적
			, convert(numeric(18, 0), isnull(sum(월1_건수), 0)) as 월1_건수
			, convert(numeric(18, 0), isnull(sum(월1_보험료), 0)) as 월1_보험료
			, convert(numeric(18, 0), isnull(sum(월1_월납P), 0)) as 월1_월납P
			, convert(numeric(18, 0), isnull(sum(월1_월납환산P), 0)) as 월1_월납환산P
			, convert(numeric(18, 0), isnull(sum(월1_환산성적), 0)) as 월1_환산성적

			, convert(numeric(18, 0), isnull(sum(월2_실적), 0)) as 월2_실적
			, convert(numeric(18, 0), isnull(sum(월2_건수), 0)) as 월2_건수
			, convert(numeric(18, 0), isnull(sum(월2_보험료), 0)) as 월2_보험료
			, convert(numeric(18, 0), isnull(sum(월2_월납P), 0)) as 월2_월납P
			, convert(numeric(18, 0), isnull(sum(월2_월납환산P), 0)) as 월2_월납환산P
			, convert(numeric(18, 0), isnull(sum(월2_환산성적), 0)) as 월2_환산성적

			, convert(numeric(18, 0), isnull(sum(월3_실적), 0)) as 월3_실적
			, convert(numeric(18, 0), isnull(sum(월3_건수), 0)) as 월3_건수
			, convert(numeric(18, 0), isnull(sum(월3_보험료), 0)) as 월3_보험료
			, convert(numeric(18, 0), isnull(sum(월3_월납P), 0)) as 월3_월납P
			, convert(numeric(18, 0), isnull(sum(월3_월납환산P), 0)) as 월3_월납환산P
			, convert(numeric(18, 0), isnull(sum(월3_환산성적), 0)) as 월3_환산성적

			, convert(numeric(18, 0), isnull(sum(월4_실적), 0)) as 월4_실적
			, convert(numeric(18, 0), isnull(sum(월4_건수), 0)) as 월4_건수
			, convert(numeric(18, 0), isnull(sum(월4_보험료), 0)) as 월4_보험료
			, convert(numeric(18, 0), isnull(sum(월4_월납P), 0)) as 월4_월납P
			, convert(numeric(18, 0), isnull(sum(월4_월납환산P), 0)) as 월4_월납환산P
			, convert(numeric(18, 0), isnull(sum(월4_환산성적), 0)) as 월4_환산성적

			, convert(numeric(18, 0), isnull(sum(월5_실적), 0)) as 월5_실적
			, convert(numeric(18, 0), isnull(sum(월5_건수), 0)) as 월5_건수
			, convert(numeric(18, 0), isnull(sum(월5_보험료), 0)) as 월5_보험료
			, convert(numeric(18, 0), isnull(sum(월5_월납P), 0)) as 월5_월납P
			, convert(numeric(18, 0), isnull(sum(월5_월납환산P), 0)) as 월5_월납환산P
			, convert(numeric(18, 0), isnull(sum(월5_환산성적), 0)) as 월5_환산성적

			, convert(numeric(18, 0), isnull(sum(월6_실적), 0)) as 월6_실적
			, convert(numeric(18, 0), isnull(sum(월6_건수), 0)) as 월6_건수
			, convert(numeric(18, 0), isnull(sum(월6_보험료), 0)) as 월6_보험료
			, convert(numeric(18, 0), isnull(sum(월6_월납P), 0)) as 월6_월납P
			, convert(numeric(18, 0), isnull(sum(월6_월납환산P), 0)) as 월6_월납환산P
			, convert(numeric(18, 0), isnull(sum(월6_환산성적), 0)) as 월6_환산성적

			, convert(numeric(18, 0), isnull(sum(월7_실적), 0)) as 월7_실적
			, convert(numeric(18, 0), isnull(sum(월7_건수), 0)) as 월7_건수
			, convert(numeric(18, 0), isnull(sum(월7_보험료), 0)) as 월7_보험료
			, convert(numeric(18, 0), isnull(sum(월7_월납P), 0)) as 월7_월납P
			, convert(numeric(18, 0), isnull(sum(월7_월납환산P), 0)) as 월7_월납환산P
			, convert(numeric(18, 0), isnull(sum(월7_환산성적), 0)) as 월7_환산성적

			, convert(numeric(18, 0), isnull(sum(월8_실적), 0)) as 월8_실적
			, convert(numeric(18, 0), isnull(sum(월8_건수), 0)) as 월8_건수
			, convert(numeric(18, 0), isnull(sum(월8_보험료), 0)) as 월8_보험료
			, convert(numeric(18, 0), isnull(sum(월8_월납P), 0)) as 월8_월납P
			, convert(numeric(18, 0), isnull(sum(월8_월납환산P), 0)) as 월8_월납환산P
			, convert(numeric(18, 0), isnull(sum(월8_환산성적), 0)) as 월8_환산성적

			, convert(numeric(18, 0), isnull(sum(월9_실적), 0)) as 월9_실적
			, convert(numeric(18, 0), isnull(sum(월9_건수), 0)) as 월9_건수
			, convert(numeric(18, 0), isnull(sum(월9_보험료), 0)) as 월9_보험료
			, convert(numeric(18, 0), isnull(sum(월9_월납P), 0)) as 월9_월납P
			, convert(numeric(18, 0), isnull(sum(월9_월납환산P), 0)) as 월9_월납환산P
			, convert(numeric(18, 0), isnull(sum(월9_환산성적), 0)) as 월9_환산성적

			, convert(numeric(18, 0), isnull(sum(월10_실적), 0)) as 월10_실적
			, convert(numeric(18, 0), isnull(sum(월10_건수), 0)) as 월10_건수
			, convert(numeric(18, 0), isnull(sum(월10_보험료), 0)) as 월10_보험료
			, convert(numeric(18, 0), isnull(sum(월10_월납P), 0)) as 월10_월납P
			, convert(numeric(18, 0), isnull(sum(월10_월납환산P), 0)) as 월10_월납환산P
			, convert(numeric(18, 0), isnull(sum(월10_환산성적), 0)) as 월10_환산성적

			, convert(numeric(18, 0), isnull(sum(월11_실적), 0)) as 월11_실적
			, convert(numeric(18, 0), isnull(sum(월11_건수), 0)) as 월11_건수
			, convert(numeric(18, 0), isnull(sum(월11_보험료), 0)) as 월11_보험료
			, convert(numeric(18, 0), isnull(sum(월11_월납P), 0)) as 월11_월납P
			, convert(numeric(18, 0), isnull(sum(월11_월납환산P), 0)) as 월11_월납환산P
			, convert(numeric(18, 0), isnull(sum(월11_환산성적), 0)) as 월11_환산성적

			, convert(numeric(18, 0), isnull(sum(월12_실적), 0)) as 월12_실적
			, convert(numeric(18, 0), isnull(sum(월12_건수), 0)) as 월12_건수
			, convert(numeric(18, 0), isnull(sum(월12_보험료), 0)) as 월12_보험료
			, convert(numeric(18, 0), isnull(sum(월12_월납P), 0)) as 월12_월납P
			, convert(numeric(18, 0), isnull(sum(월12_월납환산P), 0)) as 월12_월납환산P
			, convert(numeric(18, 0), isnull(sum(월12_환산성적), 0)) as 월12_환산성적

			, convert(numeric(18, 0), 0) as 순서3, 2 as 순서4
	into	#지사
	from	(select	본부, 본부명, 지사, 지사명 from #조직별재적 group by 본부, 본부명, 지사, 지사명) as a
			left outer join #계약_장기신계약업로드_자료 as b
			on a.본부 = b.본부코드
			and a.지사 = b.지사코드
	group by a.본부, a.본부명, a.지사, a.지사명

	-- 지사 재적, 인당생산성 Update
	update	a
	set		재적 = isnull((select sum(재적수) from #조직별재적 where 본부 = a.본부코드 and 지사 = a.지사코드),0)
			, 인당생산성 = case when isnull(전체_월납P, 0) = 0 or isnull(재적, 0) = 0 then 0 else floor(isnull(전체_월납P, 0) / isnull(재적, 0)) end
	from	#지사 a

	-- 지사 순서 Update
	update	a
	set		순서3 = b.순서3
	from	#지사 a
			inner join #점포 as b
			on a.지사코드 = b.점포코드


	-- 지점 집계
	select	a.본부 as 본부코드, a.지사 as 지사코드, a.지점 as 지점코드
			, a.본부명, a.지사명, a.지점명

			, 0 as 재적
			, convert(numeric(18, 0), isnull(sum(전체_실적), 0)) as 실적
			, convert(numeric(18, 0), 0) as 인당생산성

			, convert(numeric(18, 0), isnull(sum(전체_실적), 0)) as 전체_실적
			, convert(numeric(18, 0), isnull(sum(전체_건수), 0)) as 전체_건수
			, convert(numeric(18, 0), isnull(sum(전체_보험료), 0)) as 전체_보험료
			, convert(numeric(18, 0), isnull(sum(전체_월납P), 0)) as 전체_월납P
			, convert(numeric(18, 0), isnull(sum(전체_월납환산P), 0)) as 전체_월납환산P
			, convert(numeric(18, 0), isnull(sum(전체_환산성적), 0)) as 전체_환산성적

			, convert(numeric(18, 0), isnull(sum(월1_실적), 0)) as 월1_실적
			, convert(numeric(18, 0), isnull(sum(월1_건수), 0)) as 월1_건수
			, convert(numeric(18, 0), isnull(sum(월1_보험료), 0)) as 월1_보험료
			, convert(numeric(18, 0), isnull(sum(월1_월납P), 0)) as 월1_월납P
			, convert(numeric(18, 0), isnull(sum(월1_월납환산P), 0)) as 월1_월납환산P
			, convert(numeric(18, 0), isnull(sum(월1_환산성적), 0)) as 월1_환산성적

			, convert(numeric(18, 0), isnull(sum(월2_실적), 0)) as 월2_실적
			, convert(numeric(18, 0), isnull(sum(월2_건수), 0)) as 월2_건수
			, convert(numeric(18, 0), isnull(sum(월2_보험료), 0)) as 월2_보험료
			, convert(numeric(18, 0), isnull(sum(월2_월납P), 0)) as 월2_월납P
			, convert(numeric(18, 0), isnull(sum(월2_월납환산P), 0)) as 월2_월납환산P
			, convert(numeric(18, 0), isnull(sum(월2_환산성적), 0)) as 월2_환산성적

			, convert(numeric(18, 0), isnull(sum(월3_실적), 0)) as 월3_실적
			, convert(numeric(18, 0), isnull(sum(월3_건수), 0)) as 월3_건수
			, convert(numeric(18, 0), isnull(sum(월3_보험료), 0)) as 월3_보험료
			, convert(numeric(18, 0), isnull(sum(월3_월납P), 0)) as 월3_월납P
			, convert(numeric(18, 0), isnull(sum(월3_월납환산P), 0)) as 월3_월납환산P
			, convert(numeric(18, 0), isnull(sum(월3_환산성적), 0)) as 월3_환산성적

			, convert(numeric(18, 0), isnull(sum(월4_실적), 0)) as 월4_실적
			, convert(numeric(18, 0), isnull(sum(월4_건수), 0)) as 월4_건수
			, convert(numeric(18, 0), isnull(sum(월4_보험료), 0)) as 월4_보험료
			, convert(numeric(18, 0), isnull(sum(월4_월납P), 0)) as 월4_월납P
			, convert(numeric(18, 0), isnull(sum(월4_월납환산P), 0)) as 월4_월납환산P
			, convert(numeric(18, 0), isnull(sum(월4_환산성적), 0)) as 월4_환산성적

			, convert(numeric(18, 0), isnull(sum(월5_실적), 0)) as 월5_실적
			, convert(numeric(18, 0), isnull(sum(월5_건수), 0)) as 월5_건수
			, convert(numeric(18, 0), isnull(sum(월5_보험료), 0)) as 월5_보험료
			, convert(numeric(18, 0), isnull(sum(월5_월납P), 0)) as 월5_월납P
			, convert(numeric(18, 0), isnull(sum(월5_월납환산P), 0)) as 월5_월납환산P
			, convert(numeric(18, 0), isnull(sum(월5_환산성적), 0)) as 월5_환산성적

			, convert(numeric(18, 0), isnull(sum(월6_실적), 0)) as 월6_실적
			, convert(numeric(18, 0), isnull(sum(월6_건수), 0)) as 월6_건수
			, convert(numeric(18, 0), isnull(sum(월6_보험료), 0)) as 월6_보험료
			, convert(numeric(18, 0), isnull(sum(월6_월납P), 0)) as 월6_월납P
			, convert(numeric(18, 0), isnull(sum(월6_월납환산P), 0)) as 월6_월납환산P
			, convert(numeric(18, 0), isnull(sum(월6_환산성적), 0)) as 월6_환산성적

			, convert(numeric(18, 0), isnull(sum(월7_실적), 0)) as 월7_실적
			, convert(numeric(18, 0), isnull(sum(월7_건수), 0)) as 월7_건수
			, convert(numeric(18, 0), isnull(sum(월7_보험료), 0)) as 월7_보험료
			, convert(numeric(18, 0), isnull(sum(월7_월납P), 0)) as 월7_월납P
			, convert(numeric(18, 0), isnull(sum(월7_월납환산P), 0)) as 월7_월납환산P
			, convert(numeric(18, 0), isnull(sum(월7_환산성적), 0)) as 월7_환산성적

			, convert(numeric(18, 0), isnull(sum(월8_실적), 0)) as 월8_실적
			, convert(numeric(18, 0), isnull(sum(월8_건수), 0)) as 월8_건수
			, convert(numeric(18, 0), isnull(sum(월8_보험료), 0)) as 월8_보험료
			, convert(numeric(18, 0), isnull(sum(월8_월납P), 0)) as 월8_월납P
			, convert(numeric(18, 0), isnull(sum(월8_월납환산P), 0)) as 월8_월납환산P
			, convert(numeric(18, 0), isnull(sum(월8_환산성적), 0)) as 월8_환산성적

			, convert(numeric(18, 0), isnull(sum(월9_실적), 0)) as 월9_실적
			, convert(numeric(18, 0), isnull(sum(월9_건수), 0)) as 월9_건수
			, convert(numeric(18, 0), isnull(sum(월9_보험료), 0)) as 월9_보험료
			, convert(numeric(18, 0), isnull(sum(월9_월납P), 0)) as 월9_월납P
			, convert(numeric(18, 0), isnull(sum(월9_월납환산P), 0)) as 월9_월납환산P
			, convert(numeric(18, 0), isnull(sum(월9_환산성적), 0)) as 월9_환산성적

			, convert(numeric(18, 0), isnull(sum(월10_실적), 0)) as 월10_실적
			, convert(numeric(18, 0), isnull(sum(월10_건수), 0)) as 월10_건수
			, convert(numeric(18, 0), isnull(sum(월10_보험료), 0)) as 월10_보험료
			, convert(numeric(18, 0), isnull(sum(월10_월납P), 0)) as 월10_월납P
			, convert(numeric(18, 0), isnull(sum(월10_월납환산P), 0)) as 월10_월납환산P
			, convert(numeric(18, 0), isnull(sum(월10_환산성적), 0)) as 월10_환산성적

			, convert(numeric(18, 0), isnull(sum(월11_실적), 0)) as 월11_실적
			, convert(numeric(18, 0), isnull(sum(월11_건수), 0)) as 월11_건수
			, convert(numeric(18, 0), isnull(sum(월11_보험료), 0)) as 월11_보험료
			, convert(numeric(18, 0), isnull(sum(월11_월납P), 0)) as 월11_월납P
			, convert(numeric(18, 0), isnull(sum(월11_월납환산P), 0)) as 월11_월납환산P
			, convert(numeric(18, 0), isnull(sum(월11_환산성적), 0)) as 월11_환산성적

			, convert(numeric(18, 0), isnull(sum(월12_실적), 0)) as 월12_실적
			, convert(numeric(18, 0), isnull(sum(월12_건수), 0)) as 월12_건수
			, convert(numeric(18, 0), isnull(sum(월12_보험료), 0)) as 월12_보험료
			, convert(numeric(18, 0), isnull(sum(월12_월납P), 0)) as 월12_월납P
			, convert(numeric(18, 0), isnull(sum(월12_월납환산P), 0)) as 월12_월납환산P
			, convert(numeric(18, 0), isnull(sum(월12_환산성적), 0)) as 월12_환산성적

			, convert(numeric(18, 0), 0) as 순서3, 3 as 순서4
	into	#지점
	from	(select	본부, 본부명, 지사, 지사명, 지점, 지점명 from #조직별재적 group by 본부, 본부명, 지사, 지사명, 지점, 지점명) as a
			left outer join #계약_장기신계약업로드_자료 as b
			on a.본부 = b.본부코드
			and a.지사 = b.지사코드
			and a.지점 = b.지점코드
	group by a.본부, a.본부명, a.지사, a.지사명, a.지점, a.지점명

	-- 지점 재적, 인당생산성 Update
	update	a
	set		재적 = isnull((select sum(재적수) from #조직별재적 where 본부 = a.본부코드 and 지사 = a.지사코드 and 지점 = a.지점코드),0)
			, 인당생산성 = case when isnull(전체_월납P, 0) = 0 or isnull(재적, 0) = 0 then 0 else floor(isnull(전체_월납P, 0) / isnull(재적, 0)) end
	from	#지점 a

	-- 지점 순서 Update
	update	a
	set		순서3 = b.순서3
	from	#지점 a
			inner join #점포 as b
			on a.지점코드 = b.점포코드


	-- 최종 결과
	select * from(
		select * from #본부
		union
		select * from #지사
		union
		select * from #지점
		union
		select * from #회사
	) AA
	order by 순서3, 순서4
END

