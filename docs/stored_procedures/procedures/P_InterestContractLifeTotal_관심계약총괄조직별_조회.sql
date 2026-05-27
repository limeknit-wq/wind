-- =============================================
-- Author:		오종민
-- Create date: 2016.07.05
-- Description:	관심계약총괄(생보) 조직별 조회

-- exec P_InterestContractLifeTotal_관심계약총괄조직별_조회 '0000000001', '201609', '', 'F', 0, 0
-- =============================================
CREATE PROCEDURE [dbo].[P_InterestContractLifeTotal_관심계약총괄조직별_조회](
	@점포코드		varchar(10)	= ''
	, @계약년월		varchar(6)	= ''
	, @점포유형		varchar(10)	= ''
	, @월납조회여부	varchar(2)	= ''
	, @월납시작금액	bigint		= 0
	, @월납종료금액	bigint		= 0
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n계약시작일		varchar(8)
		, @n계약종료일		varchar(8)
		, @n수수료당월		varchar(6)

		, @n전계약시작일	varchar(8)
		, @n전계약종료일	varchar(8)
		, @n수수료전월		varchar(6)

		, @n본부코드		varchar(10) = ''
		, @n지사코드		varchar(10) = ''
		, @n지점코드		varchar(10) = ''
		, @n팀코드			varchar(10) = ''

	select	@점포유형		= isnull(@점포유형, '')

	select	@월납시작금액	= case when @월납조회여부 = 'T' then 0 else isnull(@월납시작금액, 0) * 10000 end
	select	@월납종료금액	= case when @월납조회여부 = 'T' then 0 else isnull(@월납종료금액, 0) * 10000 end

	select	@n계약시작일	= @계약년월 + '01'
	select	@n계약종료일	= convert(varchar(8), dateadd(dd, -1, cast(substring(convert(varchar, dateadd(MM, 1, convert(datetime, @계약년월 + '01')), 112), 1, 6) + '01' as datetime)), 112)
	select	@n수수료당월	= substring(convert(varchar, dateadd(MM, -1, convert(datetime, @계약년월 + '01')), 112), 1, 6)

	select	@n전계약시작일	= @n수수료당월 + '01'
	select	@n전계약종료일	= convert(varchar(8), dateadd(dd, -1, cast(@계약년월 + '01' as datetime)), 112)
	select	@n수수료전월	= substring(convert(varchar, dateadd(MM, -2, convert(datetime, @계약년월 + '01')), 112), 1, 6)

	-- 해당 검색한 점포의 본부, 지사, 지점, 팀 각 코드 구하기
	select	@n본부코드		= isnull(본부, '')
			, @n지사코드	= isnull(지사, '')
			, @n지점코드	= isnull(지점, '')
			, @n팀코드		= isnull(팀, '')
	from	점포마스터v
	where	점포코드 = @점포코드


	create table #계약_장기신계약업로드(
		본부코드		varchar(10)
		, 지사코드		varchar(10)
		, 지점코드		varchar(10)
		, 팀코드		varchar(10)

		, 본부명		varchar(50)
		, 지사명		varchar(50)
		, 지점명		varchar(50)
		, 팀명			varchar(50)

		, 보험사코드	varchar(10)
		, 월납P			numeric(18, 0)
		, 모집사원코드	varchar(10)

		, 순서3			numeric(18, 0)
		, 순서4			int
	)

	create table #계약_장기신계약업로드_전월(
		본부코드		varchar(10)
		, 지사코드		varchar(10)
		, 지점코드		varchar(10)
		, 팀코드		varchar(10)

		, 본부명		varchar(50)
		, 지사명		varchar(50)
		, 지점명		varchar(50)
		, 팀명			varchar(50)

		, 보험사코드	varchar(10)
		, 월납P			numeric(18, 0)
		, 모집사원코드	varchar(10)

		, 순서3			numeric(18, 0)
		, 순서4			int
	)

	create table #계약_관심계약(
		본부코드		varchar(10)
		, 지사코드		varchar(10)
		, 지점코드		varchar(10)
		, 팀코드		varchar(10)

		, 본부명		varchar(50)
		, 지사명		varchar(50)
		, 지점명		varchar(50)
		, 팀명			varchar(50)
		
		, 월납P			numeric(18, 0)
		, 모집사원코드	varchar(10)

		, 보험사코드	varchar(10)
		, 납입방법		varchar(10)
		, 보종코드		varchar(10)

		, 순서3			numeric(18, 0)
		, 순서4			int
	)


	-- 점포 부분 집계
	select	점포코드, 본부, 지사, 지점, 팀, 순서3
	into	#점포마스터
	from	F_ORG_TopDown_현시점('0000000001')
	where	isnull(점포유형, '') like @점포유형 + '%'
	order by 순서3

	-- 사원마스터v 집계
	select	a.본부, a.지사, a.지점, a.팀, a.단축본부명 as 본부명, a.지사명, a.지점명, a.팀명, a.사원코드, a.사원명, a.직책, a.퇴직여부, b.순서3
	into	#사원마스터v
	from	사원마스터V as a (nolock)
			inner join #점포마스터 as b
			on a.팀 = b.점포코드

	-- 조직별 재적 집계
	select	본부, 지사, 지점, 팀, 본부명, 지사명, 지점명, 팀명, count(사원코드) as 재적수
	into	#조직별재적
	from	#사원마스터v
	where	퇴직여부 <> 'T'
	group by 본부, 지사, 지점, 팀, 본부명, 지사명, 지점명, 팀명
	

	-- 계약업로드 당월 기본 자료 집계
	insert into #계약_장기신계약업로드(본부코드, 지사코드, 지점코드, 팀코드, 본부명, 지사명, 지점명, 팀명
				, 보험사코드, 월납P, 모집사원코드
				, 순서3, 순서4)
	select	b.본부 as 본부코드, b.지사 as 지사코드, b.지점 as 지점코드, b.팀 as 팀코드, b.본부명, b.지사명, b.지점명, b.팀명
			, a.보험사코드 --, isnull(월납P, 0) as 월납P
			, (CASE WHEN a.납입방법 = '월납' THEN  a.월납P else 0 END) as 월납P
			--,		CASE WHEN OC.PAIDMETHOD = '월납' THEN NR.CONTACTNO ELSE NULL END	AS CONTACTNO
			--,		CASE WHEN OC.PAIDMETHOD = '월납' THEN OC.MONNAPAMT ELSE 0 END	AS MONNAPAMT

			, 모집인사원코드
			, b.순서3, 10 as 순서4
	from	계약_장기신계약업로드 as a (nolock)
	       
			inner join #사원마스터v as b
			on a.모집인사원코드 = b.사원코드
			--inner JOIN 계약마스터    OC  ON  a.보험사코드 = OC.보험사코드 AND a.증권번호 = OC.증권번호

	where	a.계약일자 between @n계약시작일 and @n계약종료일
	AND     CASE WHEN LEFT(a.보험사코드, 4) = 'ISR2' AND a.보종코드 = '일반' THEN '0' ELSE '1' END
			=   CASE WHEN LEFT(a.보험사코드, 4) = 'ISR2' AND a.보종코드 = '일반' THEN '1' ELSE '1' END

	order by 순서3

	-- 계약업로드 전월 기본 자료 집계
	insert into #계약_장기신계약업로드_전월(본부코드, 지사코드, 지점코드, 팀코드, 본부명, 지사명, 지점명, 팀명
				, 보험사코드, 월납P, 모집사원코드
				, 순서3, 순서4)
	select	b.본부 as 본부코드, b.지사 as 지사코드, b.지점 as 지점코드, b.팀 as 팀코드, b.본부명, b.지사명, b.지점명, b.팀명
			, a.보험사코드
			, (CASE WHEN a.납입방법 = '월납' THEN  a.월납P else 0 END) as 월납P
			, 모집인사원코드
			, b.순서3, 10 as 순서4
	from	계약_장기신계약업로드 as a (nolock)

			inner join #사원마스터v as b
			on a.모집인사원코드 = b.사원코드
	where	계약일자 between @n전계약시작일 and @n전계약종료일
	AND     CASE WHEN LEFT(a.보험사코드, 4) = 'ISR2' AND a.보종코드 = '일반' THEN '0' ELSE '1' END
			=   CASE WHEN LEFT(a.보험사코드, 4) = 'ISR2' AND a.보종코드 = '일반' THEN '1' ELSE '1' END
	order by 순서3

	-- 관심계약 기본 자료 집계
	insert into #계약_관심계약(본부코드, 지사코드, 지점코드, 팀코드, 본부명, 지사명, 지점명, 팀명
				, 월납P, 모집사원코드, 보험사코드, 납입방법, 보종코드)
	select	b.본부 as 본부코드, b.지사 as 지사코드, b.지점 as 지점코드, b.팀 as 팀코드, b.본부명, b.지사명, b.지점명, b.팀명
			, a.월납P, a.모집인사원코드, a.보험사코드, G.납입주기, G.보종코드
	from	계약_장기신계약업로드 as a (nolock)

			left outer join 계약마스터 as G (nolock)
			on a.보험사코드 = G.보험사코드
			and a.증권번호 = G.증권번호

			inner join #사원마스터v as b
			on a.모집인사원코드 = b.사원코드
	where	a.계약일자 between @n계약시작일 and @n계약종료일
	order by 순서3


	-- 계약업로드 당월 사원별 자료 집계
	select	convert(varchar(10), '') as 본부코드, convert(varchar(10), '') as 지사코드, convert(varchar(10), '') as 지점코드, convert(varchar(10), '') as 팀코드
			, convert(varchar(50), '') as 본부명, convert(varchar(50), '') as 지사명, convert(varchar(50), '') as 지점명, convert(varchar(50), '') as 팀명
			, convert(varchar(100), '') as 직책, 모집사원코드 as 사원코드, convert(varchar(100), '') as 사원명
			, isnull(convert(numeric(18, 0), sum(case when 보험사코드 <> '' then 1 else 0 end)), 0) as 전체_건수
			, isnull(convert(numeric(18, 0), sum(월납P)), 0) as 전체_월납P, 순서3
	into	#계약_장기신계약업로드_자료
	from	#계약_장기신계약업로드
	group by 모집사원코드, 순서3

	-- 계약업로드 당월 사원별 자료에 조직코드 Update
	update	a
	set		본부코드	= b.본부
			, 지사코드	= b.지사
			, 지점코드	= b.지점
			, 팀코드	= b.팀
			, 본부명	= b.본부명
			, 지사명	= b.지사명
			, 지점명	= b.지점명
			, 팀명		= b.팀명
			, 직책		= b.직책
			, 사원명	= b.사원명
	from	#계약_장기신계약업로드_자료 as a
			inner join #사원마스터v as b
			on a.사원코드 = b.사원코드

	-- 계약업로드 전월 사원별 자료 집계
	select	모집사원코드 as 사원코드
			, isnull(sum(case when 보험사코드 <> '' then 1 else 0 end), 0) as 전체_건수
			, isnull(convert(numeric(18, 0), sum(월납P)), 0) as 전체_월납P
	into	#계약_장기신계약업로드_전월_자료
	from	#계약_장기신계약업로드_전월
	group by 모집사원코드

	-- 관심계약 사원별 자료 집계
	select	모집사원코드 as 사원코드
			, isnull(sum(case when left(보험사코드, 4) = 'ISR1' and 납입방법 = '월납' then 1 else 0 end), 0) as 생보_건수
			, isnull(sum(case when left(보험사코드, 4) = 'ISR1' and 납입방법 = '월납' then 월납P else 0 end), 0) as 생보_월납P

			, isnull(sum(case when left(보험사코드, 4) = 'ISR1' and 납입방법 = '월납' and 보종코드 = '생종' then 1 else 0 end), 0) as 생종_건수
			, isnull(sum(case when left(보험사코드, 4) = 'ISR1' and 납입방법 = '월납' and 보종코드 = '생종' then 월납P else 0 end), 0) as 생종_월납P

			, isnull(sum(case when left(보험사코드, 4) = 'ISR1' and 납입방법 = '월납' and 보종코드 = '생종' and 월납P >= @월납시작금액 then 1 else 0 end), 0) as 생종40만_건수
			, isnull(sum(case when left(보험사코드, 4) = 'ISR1' and 납입방법 = '월납' and 보종코드 = '생종' and 월납P >= @월납시작금액 then 월납P else 0 end), 0) as 생종40만_월납P

			, isnull(sum(case when left(보험사코드, 4) = 'ISR1' and 납입방법 = '월납' and 보종코드 = '생연' and 월납P >= @월납종료금액 then 1 else 0 end), 0) as 생연100만_건수
			, isnull(sum(case when left(보험사코드, 4) = 'ISR1' and 납입방법 = '월납' and 보종코드 = '생연' and 월납P >= @월납종료금액 then 월납P else 0 end), 0) as 생연100만_월납P
	into	#계약_관심계약_자료
	from	#계약_관심계약
	group by 모집사원코드

	-- 수수료 집계
	select	본부코드, 지사코드, 지점코드
			, sum(전월_수수료금액) as 전월_수수료금액, sum(당월_수수료금액) as 당월_수수료금액
	into	#수수료_금액
	from	(
				-- 수수료 전월
				select	b.본부 as 본부코드, b.지사 as 지사코드, b.지점 as 지점코드
						, sum(a.PAYTOTAL) as 전월_수수료금액, 0 as 당월_수수료금액
				from	IS_INCOMETOTAL as a (nolock)
						left outer join #점포마스터 as b
						on a.CD_COMPANY = b.점포코드
						left outer join (
							select	CD_COMPANY
							from	IS_INCOMETOTAL (nolock)
							where	ACCYYMM = @n수수료전월
							group by CD_COMPANY
							having sum(PAYTOTAL) <> 0
						) as c
						on a.CD_COMPANY = c.CD_COMPANY
				where	a.ACCYYMM = @n수수료전월
				and		left(a.ISRCORPCD, 3) = 'ISR'
				and		c.CD_COMPANY is not null
				and		isnull(b.본부, '') <> ''
				group by b.본부, b.지사, b.지점

				union all

				-- 수수료 당월
				select	b.본부 as 본부코드, b.지사 as 지사코드, b.지점 as 지점코드
						, 0 as 전월_수수료금액, sum(a.PAYTOTAL) as 당월_수수료금액
				from	IS_INCOMETOTAL as a (nolock)
						left outer join #점포마스터 as b
						on a.CD_COMPANY = b.점포코드
						left outer join (
							select	CD_COMPANY
							from	IS_INCOMETOTAL (nolock)
							where	ACCYYMM = @n수수료당월
							group by CD_COMPANY
							having sum(PAYTOTAL) <> 0
						) as c
						on a.CD_COMPANY = c.CD_COMPANY
				where	a.ACCYYMM = @n수수료당월
				and		left(a.ISRCORPCD, 3) = 'ISR'
				and		c.CD_COMPANY is not null
				and		isnull(b.본부, '') <> ''
				group by b.본부, b.지사, b.지점
	) as PAY
	group by 본부코드, 지사코드, 지점코드


	/* 사원별 집계 시작 */
	select	a.본부코드, a.지사코드, a.지점코드, a.팀코드
			, a.본부명, a.지사명, a.지점명, a.팀명, a.직책, a.사원코드, a.사원명
			, '' as 재적

			, case when isnull(b.사원코드, '') <> '' then 1 else 0 end as 전월_실적수
			, isnull(b.전체_건수, 0) as 전월_전체_건수
			, isnull(b.전체_월납P, 0) as 전월_전체_월납P

			, case when isnull(a.사원코드, '') <> '' then 1 else 0 end as 당월_실적수
			, isnull(a.전체_건수, 0) as 당월_전체_건수
			, isnull(a.전체_월납P, 0) as 당월_전체_월납P

			, isnull(c.생보_건수, 0) as 생보_건수
			, isnull(c.생보_월납P, 0) as 생보_월납P

			, isnull(c.생종_건수, 0) as 생종_건수
			, convert(numeric(18, 1), 0) as 생종_건수_점유율
			, isnull(c.생종_월납P, 0) as 생종_월납P
			, convert(numeric(18, 1), 0) as 생종_월납P_점유율

			, isnull(c.생종40만_건수, 0) as 생종40만_건수
			, convert(numeric(18, 1), 0) as 생종40만_건수_점유율
			, isnull(c.생종40만_월납P, 0) as 생종40만_월납P
			, convert(numeric(18, 1), 0) as 생종40만_월납P_점유율

			, isnull(c.생연100만_건수, 0) as 생연100만_건수
			, convert(numeric(18, 1), 0) as 생연100만_건수_점유율
			, isnull(c.생연100만_월납P, 0) as 생연100만_월납P
			, convert(numeric(18, 1), 0) as 생연100만_월납P_점유율

			, isnull(c.생종40만_건수, 0) + isnull(c.생연100만_건수, 0) as 생종생연_건수
			, convert(numeric(18, 1), 0) as 생종생연_건수_점유율
			, isnull(c.생종40만_월납P, 0) + isnull(c.생연100만_월납P, 0) as 생종생연_월납P
			, convert(numeric(18, 1), 0) as 생종생연_월납P_점유율

			, convert(numeric(18, 0), 0) as 전월수수료
			, convert(numeric(18, 0), 0) as 당월수수료
			, convert(numeric(18, 0), 0) as 수수료차이

			, a.순서3, 10 as 순서4
	into	#사원
	from	#계약_장기신계약업로드_자료 as a
			left outer join #계약_장기신계약업로드_전월_자료 as b
			on a.사원코드 = b.사원코드
			left outer join #계약_관심계약_자료 as c
			on a.사원코드 = c.사원코드
	where	a.본부코드 like @n본부코드 + '%'
	and		a.지사코드 like @n지사코드 + '%'
	and		a.지점코드 like @n지점코드 + '%'
	and		a.팀코드 like @n팀코드 + '%'
	order by 순서3

	-- 사원 점유율 Update
	update	a
	set		생종_건수_점유율 = convert(numeric(18, 1), (case when 생종_건수 > 0 and 생보_건수 > 0 then round((생종_건수 * 1.0 / 생보_건수) * 100, 1) else 0.0 end))
			, 생종_월납P_점유율 = convert(numeric(18, 1), (case when 생종_월납P > 0 and 생보_월납P > 0 then round((생종_월납P * 1.0 / 생보_월납P) * 100, 1) else 0.0 end))

			, 생종40만_건수_점유율 = convert(numeric(18, 1), (case when 생종40만_건수 > 0 and 생보_건수 > 0 then round((생종40만_건수 * 1.0 / 생보_건수) * 100, 1) else 0.0 end))
			, 생종40만_월납P_점유율 = convert(numeric(18, 1), (case when 생종40만_월납P > 0 and 생보_월납P > 0 then round((생종40만_월납P * 1.0 / 생보_월납P) * 100, 1) else 0.0 end))

			, 생연100만_건수_점유율 = convert(numeric(18, 1), (case when 생연100만_건수 > 0 and 생보_건수 > 0 then round((생연100만_건수 * 1.0 / 생보_건수) * 100, 1) else 0.0 end))
			, 생연100만_월납P_점유율 = convert(numeric(18, 1), (case when 생연100만_월납P > 0 and 생보_월납P > 0 then round((생연100만_월납P * 1.0 / 생보_월납P) * 100, 1) else 0.0 end))

			, 생종생연_건수_점유율 = convert(numeric(18, 1), (case when 생종생연_건수 > 0 and 생보_건수 > 0 then round((생종생연_건수 * 1.0 / 생보_건수) * 100, 1) else 0.0 end))
			, 생종생연_월납P_점유율 = convert(numeric(18, 1), (case when 생종생연_월납P > 0 and 생보_월납P > 0 then round((생종생연_월납P * 1.0 / 생보_월납P) * 100, 1) else 0.0 end))
	from	#사원 a
	/* 사원별 집계 끝 */

	/* 조직별 집계 시작 */
	-- 회사계 집계
	select	'' as 본부코드, '' as 지사코드, '' as 지점코드, '' as 팀코드
			, '회사계' as 본부명, '' as 지사명, '' as 지점명, '' as 팀명, '' as 직책, '' as 사원코드, '' as 사원명
			, (select sum(재적수) from #조직별재적 where isnull(팀, '') <> '') as 재적

			, count(b.사원코드) as 전월_실적수
			, isnull(sum(b.전체_건수), 0) as 전월_전체_건수
			, convert(numeric(18, 0), isnull(sum(b.전체_월납P), 0)) as 전월_전체_월납P

			, count(a.사원코드) as 당월_실적수
			, isnull(sum(a.전체_건수), 0) as 당월_전체_건수
			, convert(numeric(18, 0), isnull(sum(a.전체_월납P), 0)) as 당월_전체_월납P

			, isnull(sum(c.생보_건수), 0) as 생보_건수
			, isnull(sum(c.생보_월납P), 0) as 생보_월납P

			, isnull(sum(c.생종_건수), 0) as 생종_건수
			, convert(numeric(18, 1), 0) as 생종_건수_점유율
			, isnull(sum(c.생종_월납P), 0) as 생종_월납P
			, convert(numeric(18, 1), 0) as 생종_월납P_점유율

			, isnull(sum(c.생종40만_건수), 0) as 생종40만_건수
			, convert(numeric(18, 1), 0) as 생종40만_건수_점유율
			, isnull(sum(c.생종40만_월납P), 0) as 생종40만_월납P
			, convert(numeric(18, 1), 0) as 생종40만_월납P_점유율

			, isnull(sum(c.생연100만_건수), 0) as 생연100만_건수
			, convert(numeric(18, 1), 0) as 생연100만_건수_점유율
			, isnull(sum(c.생연100만_월납P), 0) as 생연100만_월납P
			, convert(numeric(18, 1), 0) as 생연100만_월납P_점유율

			, isnull(sum(c.생종40만_건수), 0) + isnull(sum(c.생연100만_건수), 0) as 생종생연_건수
			, convert(numeric(18, 1), 0) as 생종생연_건수_점유율
			, isnull(sum(c.생종40만_월납P), 0) + isnull(sum(c.생연100만_월납P), 0) as 생종생연_월납P
			, convert(numeric(18, 1), 0) as 생종생연_월납P_점유율

			, convert(numeric(18, 0), isnull((select sum(전월_수수료금액) from #수수료_금액), 0)) as 전월수수료
			, convert(numeric(18, 0), isnull((select sum(당월_수수료금액) from #수수료_금액), 0)) as 당월수수료
			, convert(numeric(18, 0), 0) as 수수료차이

			, convert(numeric(18, 0), 0) as 순서3, 0 as 순서4 
	into	#회사
	from	#계약_장기신계약업로드_자료 as a
			left outer join #계약_장기신계약업로드_전월_자료 as b
			on a.사원코드 = b.사원코드
			left outer join #계약_관심계약_자료 as c
			on a.사원코드 = c.사원코드

	-- 회사계 점유율 Update
	update	a
	set		생종_건수_점유율 = convert(numeric(18, 1), (case when 생종_건수 > 0 and 생보_건수 > 0 then round((생종_건수 * 1.0 / 생보_건수) * 100, 1) else 0.0 end))
			, 생종_월납P_점유율 = convert(numeric(18, 1), (case when 생종_월납P > 0 and 생보_월납P > 0 then round((생종_월납P * 1.0 / 생보_월납P) * 100, 1) else 0.0 end))

			, 생종40만_건수_점유율 = convert(numeric(18, 1), (case when 생종40만_건수 > 0 and 생보_건수 > 0 then round((생종40만_건수 * 1.0 / 생보_건수) * 100, 1) else 0.0 end))
			, 생종40만_월납P_점유율 = convert(numeric(18, 1), (case when 생종40만_월납P > 0 and 생보_월납P > 0 then round((생종40만_월납P * 1.0 / 생보_월납P) * 100, 1) else 0.0 end))

			, 생연100만_건수_점유율 = convert(numeric(18, 1), (case when 생연100만_건수 > 0 and 생보_건수 > 0 then round((생연100만_건수 * 1.0 / 생보_건수) * 100, 1) else 0.0 end))
			, 생연100만_월납P_점유율 = convert(numeric(18, 1), (case when 생연100만_월납P > 0 and 생보_월납P > 0 then round((생연100만_월납P * 1.0 / 생보_월납P) * 100, 1) else 0.0 end))

			, 생종생연_건수_점유율 = convert(numeric(18, 1), (case when 생종생연_건수 > 0 and 생보_건수 > 0 then round((생종생연_건수 * 1.0 / 생보_건수) * 100, 1) else 0.0 end))
			, 생종생연_월납P_점유율 = convert(numeric(18, 1), (case when 생종생연_월납P > 0 and 생보_월납P > 0 then round((생종생연_월납P * 1.0 / 생보_월납P) * 100, 1) else 0.0 end))
	from	#회사 a

	-- 회사계 수수료 차이 Update
	update	a
	set		수수료차이 = 당월수수료 - 전월수수료
	from	#회사 a


	-- 본부별 집계
	select	a.본부코드, '' as 지사코드, '' as 지점코드, '' as 팀코드
			, a.본부명, '' as 지사명, '' as 지점명, '' as 팀명, '' as 직책, '' as 사원코드, '' as 사원명
			, (select sum(재적수) from #조직별재적 where 본부 = a.본부코드) as 재적

			, count(b.사원코드) as 전월_실적수
			, isnull(sum(b.전체_건수), 0) as 전월_전체_건수
			, convert(numeric(18, 0), isnull(sum(b.전체_월납P), 0)) as 전월_전체_월납P

			, count(a.사원코드) as 당월_실적수
			, isnull(sum(a.전체_건수), 0) as 당월_전체_건수
			, convert(numeric(18, 0), isnull(sum(a.전체_월납P), 0)) as 당월_전체_월납P

			, isnull(sum(c.생보_건수), 0) as 생보_건수
			, isnull(sum(c.생보_월납P), 0) as 생보_월납P

			, isnull(sum(c.생종_건수), 0) as 생종_건수
			, convert(numeric(18, 1), 0) as 생종_건수_점유율
			, isnull(sum(c.생종_월납P), 0) as 생종_월납P
			, convert(numeric(18, 1), 0) as 생종_월납P_점유율

			, isnull(sum(c.생종40만_건수), 0) as 생종40만_건수
			, convert(numeric(18, 1), 0) as 생종40만_건수_점유율
			, isnull(sum(c.생종40만_월납P), 0) as 생종40만_월납P
			, convert(numeric(18, 1), 0) as 생종40만_월납P_점유율

			, isnull(sum(c.생연100만_건수), 0) as 생연100만_건수
			, convert(numeric(18, 1), 0) as 생연100만_건수_점유율
			, isnull(sum(c.생연100만_월납P), 0) as 생연100만_월납P
			, convert(numeric(18, 1), 0) as 생연100만_월납P_점유율

			, isnull(sum(c.생종40만_건수), 0) + isnull(sum(c.생연100만_건수), 0) as 생종생연_건수
			, convert(numeric(18, 1), 0) as 생종생연_건수_점유율
			, isnull(sum(c.생종40만_월납P), 0) + isnull(sum(c.생연100만_월납P), 0) as 생종생연_월납P
			, convert(numeric(18, 1), 0) as 생종생연_월납P_점유율

			, convert(numeric(18, 0), isnull((select sum(전월_수수료금액) from #수수료_금액 where 본부코드 = a.본부코드), 0)) as 전월수수료
			, convert(numeric(18, 0), isnull((select sum(당월_수수료금액) from #수수료_금액 where 본부코드 = a.본부코드), 0)) as 당월수수료
			, convert(numeric(18, 0), 0) as 수수료차이

			, convert(numeric(18, 0), 0) as 순서3, 1 as 순서4 
	into	#본부
	from	#계약_장기신계약업로드_자료 as a
			left outer join #계약_장기신계약업로드_전월_자료 as b
			on a.사원코드 = b.사원코드
			left outer join #계약_관심계약_자료 as c
			on a.사원코드 = c.사원코드
	where	a.본부코드 like @n본부코드 + '%'
	group by 본부코드, 본부명

	-- 본부별 점유율 및 수수료 차이 Update
	update	a
	set		생종_건수_점유율 = convert(numeric(18, 1), (case when 생종_건수 > 0 and 생보_건수 > 0 then round((생종_건수 * 1.0 / 생보_건수) * 100, 1) else 0.0 end))
			, 생종_월납P_점유율 = convert(numeric(18, 1), (case when 생종_월납P > 0 and 생보_월납P > 0 then round((생종_월납P * 1.0 / 생보_월납P) * 100, 1) else 0.0 end))

			, 생종40만_건수_점유율 = convert(numeric(18, 1), (case when 생종40만_건수 > 0 and 생보_건수 > 0 then round((생종40만_건수 * 1.0 / 생보_건수) * 100, 1) else 0.0 end))
			, 생종40만_월납P_점유율 = convert(numeric(18, 1), (case when 생종40만_월납P > 0 and 생보_월납P > 0 then round((생종40만_월납P * 1.0 / 생보_월납P) * 100, 1) else 0.0 end))

			, 생연100만_건수_점유율 = convert(numeric(18, 1), (case when 생연100만_건수 > 0 and 생보_건수 > 0 then round((생연100만_건수 * 1.0 / 생보_건수) * 100, 1) else 0.0 end))
			, 생연100만_월납P_점유율 = convert(numeric(18, 1), (case when 생연100만_월납P > 0 and 생보_월납P > 0 then round((생연100만_월납P * 1.0 / 생보_월납P) * 100, 1) else 0.0 end))

			, 생종생연_건수_점유율 = convert(numeric(18, 1), (case when 생종생연_건수 > 0 and 생보_건수 > 0 then round((생종생연_건수 * 1.0 / 생보_건수) * 100, 1) else 0.0 end))
			, 생종생연_월납P_점유율 = convert(numeric(18, 1), (case when 생종생연_월납P > 0 and 생보_월납P > 0 then round((생종생연_월납P * 1.0 / 생보_월납P) * 100, 1) else 0.0 end))

			, 수수료차이 = 당월수수료 - 전월수수료
	from	#본부 a

	-- 본부 정렬 순서 Update
	update	a
	set		순서3 = b.순서3
	from	#본부 a
			inner join #점포마스터 as b (nolock)
			on a.본부코드 = b.점포코드


	-- 지사별 집계
	select	a.본부코드, a.지사코드, '' as 지점코드, '' as 팀코드
			, a.본부명, a.지사명, '' as 지점명, '' as 팀명, '' as 직책, '' as 사원코드, '' as 사원명
			, (select sum(재적수) from #조직별재적 where 본부 = a.본부코드 and 지사 = a.지사코드) as 재적

			, count(b.사원코드) as 전월_실적수
			, isnull(sum(b.전체_건수), 0) as 전월_전체_건수
			, convert(numeric(18, 0), isnull(sum(b.전체_월납P), 0)) as 전월_전체_월납P

			, count(a.사원코드) as 당월_실적수
			, isnull(sum(a.전체_건수), 0) as 당월_전체_건수
			, convert(numeric(18, 0), isnull(sum(a.전체_월납P), 0)) as 당월_전체_월납P

			, isnull(sum(c.생보_건수), 0) as 생보_건수
			, isnull(sum(c.생보_월납P), 0) as 생보_월납P

			, isnull(sum(c.생종_건수), 0) as 생종_건수
			, convert(numeric(18, 1), 0) as 생종_건수_점유율
			, isnull(sum(c.생종_월납P), 0) as 생종_월납P
			, convert(numeric(18, 1), 0) as 생종_월납P_점유율

			, isnull(sum(c.생종40만_건수), 0) as 생종40만_건수
			, convert(numeric(18, 1), 0) as 생종40만_건수_점유율
			, isnull(sum(c.생종40만_월납P), 0) as 생종40만_월납P
			, convert(numeric(18, 1), 0) as 생종40만_월납P_점유율

			, isnull(sum(c.생연100만_건수), 0) as 생연100만_건수
			, convert(numeric(18, 1), 0) as 생연100만_건수_점유율
			, isnull(sum(c.생연100만_월납P), 0) as 생연100만_월납P
			, convert(numeric(18, 1), 0) as 생연100만_월납P_점유율

			, isnull(sum(c.생종40만_건수), 0) + isnull(sum(c.생연100만_건수), 0) as 생종생연_건수
			, convert(numeric(18, 1), 0) as 생종생연_건수_점유율
			, isnull(sum(c.생종40만_월납P), 0) + isnull(sum(c.생연100만_월납P), 0) as 생종생연_월납P
			, convert(numeric(18, 1), 0) as 생종생연_월납P_점유율

			, convert(numeric(18, 0), isnull((select sum(전월_수수료금액) from #수수료_금액 where 본부코드 = a.본부코드 and 지사코드 = a.지사코드), 0)) as 전월수수료
			, convert(numeric(18, 0), isnull((select sum(당월_수수료금액) from #수수료_금액 where 본부코드 = a.본부코드 and 지사코드 = a.지사코드), 0)) as 당월수수료
			, convert(numeric(18, 0), 0) as 수수료차이

			, convert(numeric(18, 0), 0) as 순서3, 2 as 순서4 
	into	#지사
	from	#계약_장기신계약업로드_자료 as a
			left outer join #계약_장기신계약업로드_전월_자료 as b
			on a.사원코드 = b.사원코드
			left outer join #계약_관심계약_자료 as c
			on a.사원코드 = c.사원코드
	where	a.본부코드 like @n본부코드 + '%'
	and		a.지사코드 like @n지사코드 + '%'
	group by 본부코드, 본부명, 지사코드, 지사명

	-- 지사별 점유율 및 수수료 차이 Update
	update	a
	set		생종_건수_점유율 = convert(numeric(18, 1), (case when 생종_건수 > 0 and 생보_건수 > 0 then round((생종_건수 * 1.0 / 생보_건수) * 100, 1) else 0.0 end))
			, 생종_월납P_점유율 = convert(numeric(18, 1), (case when 생종_월납P > 0 and 생보_월납P > 0 then round((생종_월납P * 1.0 / 생보_월납P) * 100, 1) else 0.0 end))

			, 생종40만_건수_점유율 = convert(numeric(18, 1), (case when 생종40만_건수 > 0 and 생보_건수 > 0 then round((생종40만_건수 * 1.0 / 생보_건수) * 100, 1) else 0.0 end))
			, 생종40만_월납P_점유율 = convert(numeric(18, 1), (case when 생종40만_월납P > 0 and 생보_월납P > 0 then round((생종40만_월납P * 1.0 / 생보_월납P) * 100, 1) else 0.0 end))

			, 생연100만_건수_점유율 = convert(numeric(18, 1), (case when 생연100만_건수 > 0 and 생보_건수 > 0 then round((생연100만_건수 * 1.0 / 생보_건수) * 100, 1) else 0.0 end))
			, 생연100만_월납P_점유율 = convert(numeric(18, 1), (case when 생연100만_월납P > 0 and 생보_월납P > 0 then round((생연100만_월납P * 1.0 / 생보_월납P) * 100, 1) else 0.0 end))

			, 생종생연_건수_점유율 = convert(numeric(18, 1), (case when 생종생연_건수 > 0 and 생보_건수 > 0 then round((생종생연_건수 * 1.0 / 생보_건수) * 100, 1) else 0.0 end))
			, 생종생연_월납P_점유율 = convert(numeric(18, 1), (case when 생종생연_월납P > 0 and 생보_월납P > 0 then round((생종생연_월납P * 1.0 / 생보_월납P) * 100, 1) else 0.0 end))

			, 수수료차이 = 당월수수료 - 전월수수료
	from	#지사 a

	-- 지사 정렬 순서 Update
	update	a
	set		순서3 = b.순서3
	from	#지사 a
			inner join #점포마스터 as b (nolock)
			on a.지사코드 = b.점포코드


	-- 지점별 집계
	select	a.본부코드, a.지사코드, a.지점코드, '' as 팀코드
			, a.본부명, a.지사명, a.지점명, '' as 팀명, '' as 직책, '' as 사원코드, '' as 사원명
			, (select sum(재적수) from #조직별재적 where 본부 = a.본부코드 and 지사 = a.지사코드 and 지점 = a.지점코드) as 재적

			, count(b.사원코드) as 전월_실적수
			, isnull(sum(b.전체_건수), 0) as 전월_전체_건수
			, convert(numeric(18, 0), isnull(sum(b.전체_월납P), 0)) as 전월_전체_월납P

			, count(a.사원코드) as 당월_실적수
			, isnull(sum(a.전체_건수), 0) as 당월_전체_건수
			, convert(numeric(18, 0), isnull(sum(a.전체_월납P), 0)) as 당월_전체_월납P

			, isnull(sum(c.생보_건수), 0) as 생보_건수
			, isnull(sum(c.생보_월납P), 0) as 생보_월납P

			, isnull(sum(c.생종_건수), 0) as 생종_건수
			, convert(numeric(18, 1), 0) as 생종_건수_점유율
			, isnull(sum(c.생종_월납P), 0) as 생종_월납P
			, convert(numeric(18, 1), 0) as 생종_월납P_점유율

			, isnull(sum(c.생종40만_건수), 0) as 생종40만_건수
			, convert(numeric(18, 1), 0) as 생종40만_건수_점유율
			, isnull(sum(c.생종40만_월납P), 0) as 생종40만_월납P
			, convert(numeric(18, 1), 0) as 생종40만_월납P_점유율

			, isnull(sum(c.생연100만_건수), 0) as 생연100만_건수
			, convert(numeric(18, 1), 0) as 생연100만_건수_점유율
			, isnull(sum(c.생연100만_월납P), 0) as 생연100만_월납P
			, convert(numeric(18, 1), 0) as 생연100만_월납P_점유율

			, isnull(sum(c.생종40만_건수), 0) + isnull(sum(c.생연100만_건수), 0) as 생종생연_건수
			, convert(numeric(18, 1), 0) as 생종생연_건수_점유율
			, isnull(sum(c.생종40만_월납P), 0) + isnull(sum(c.생연100만_월납P), 0) as 생종생연_월납P
			, convert(numeric(18, 1), 0) as 생종생연_월납P_점유율

			, convert(numeric(18, 0), isnull((select sum(전월_수수료금액) from #수수료_금액 where 본부코드 = a.본부코드 and 지점코드 = a.지점코드), 0)) as 전월수수료
			, convert(numeric(18, 0), isnull((select sum(당월_수수료금액) from #수수료_금액 where 본부코드 = a.본부코드 and 지점코드 = a.지점코드), 0)) as 당월수수료
			, convert(numeric(18, 0), 0) as 수수료차이

			, convert(numeric(18, 0), 0) as 순서3, 3 as 순서4 
	into	#지점
	from	#계약_장기신계약업로드_자료 as a
			left outer join #계약_장기신계약업로드_전월_자료 as b
			on a.사원코드 = b.사원코드
			left outer join #계약_관심계약_자료 as c
			on a.사원코드 = c.사원코드
	where	a.본부코드 like @n본부코드 + '%'
	and		a.지사코드 like @n지사코드 + '%'
	and		a.지점코드 like @n지점코드 + '%'
	group by 본부코드, 본부명, 지사코드, 지사명, 지점코드, 지점명

	-- 지점별 점유율 및 수수료 차이 Update
	update	a
	set		생종_건수_점유율 = convert(numeric(18, 1), (case when 생종_건수 > 0 and 생보_건수 > 0 then round((생종_건수 * 1.0 / 생보_건수) * 100, 1) else 0.0 end))
			, 생종_월납P_점유율 = convert(numeric(18, 1), (case when 생종_월납P > 0 and 생보_월납P > 0 then round((생종_월납P * 1.0 / 생보_월납P) * 100, 1) else 0.0 end))

			, 생종40만_건수_점유율 = convert(numeric(18, 1), (case when 생종40만_건수 > 0 and 생보_건수 > 0 then round((생종40만_건수 * 1.0 / 생보_건수) * 100, 1) else 0.0 end))
			, 생종40만_월납P_점유율 = convert(numeric(18, 1), (case when 생종40만_월납P > 0 and 생보_월납P > 0 then round((생종40만_월납P * 1.0 / 생보_월납P) * 100, 1) else 0.0 end))

			, 생연100만_건수_점유율 = convert(numeric(18, 1), (case when 생연100만_건수 > 0 and 생보_건수 > 0 then round((생연100만_건수 * 1.0 / 생보_건수) * 100, 1) else 0.0 end))
			, 생연100만_월납P_점유율 = convert(numeric(18, 1), (case when 생연100만_월납P > 0 and 생보_월납P > 0 then round((생연100만_월납P * 1.0 / 생보_월납P) * 100, 1) else 0.0 end))

			, 생종생연_건수_점유율 = convert(numeric(18, 1), (case when 생종생연_건수 > 0 and 생보_건수 > 0 then round((생종생연_건수 * 1.0 / 생보_건수) * 100, 1) else 0.0 end))
			, 생종생연_월납P_점유율 = convert(numeric(18, 1), (case when 생종생연_월납P > 0 and 생보_월납P > 0 then round((생종생연_월납P * 1.0 / 생보_월납P) * 100, 1) else 0.0 end))

			, 수수료차이 = 당월수수료 - 전월수수료
	from	#지점 a

	-- 지점 정렬 순서 Update
	update	a
	set		순서3 = b.순서3
	from	#지점 a
			inner join #점포마스터 as b (nolock)
			on a.지점코드 = b.점포코드


	-- 팀별 집계
	select	a.본부코드, a.지사코드, a.지점코드, a.팀코드
			, a.본부명, a.지사명, a.지점명, a.팀명, '' as 직책, '' as 사원코드, '' as 사원명
			, (select sum(재적수) from #조직별재적 where 본부 = a.본부코드 and 지사 = a.지사코드 and 지점 = a.지점코드 and 팀 = a.팀코드) as 재적

			, count(b.사원코드) as 전월_실적수
			, isnull(sum(b.전체_건수), 0) as 전월_전체_건수
			, convert(numeric(18, 0), isnull(sum(b.전체_월납P), 0)) as 전월_전체_월납P

			, count(a.사원코드) as 당월_실적수
			, isnull(sum(a.전체_건수), 0) as 당월_전체_건수
			, convert(numeric(18, 0), isnull(sum(a.전체_월납P), 0)) as 당월_전체_월납P

			, isnull(sum(c.생보_건수), 0) as 생보_건수
			, isnull(sum(c.생보_월납P), 0) as 생보_월납P

			, isnull(sum(c.생종_건수), 0) as 생종_건수
			, convert(numeric(18, 1), 0) as 생종_건수_점유율
			, isnull(sum(c.생종_월납P), 0) as 생종_월납P
			, convert(numeric(18, 1), 0) as 생종_월납P_점유율

			, isnull(sum(c.생종40만_건수), 0) as 생종40만_건수
			, convert(numeric(18, 1), 0) as 생종40만_건수_점유율
			, isnull(sum(c.생종40만_월납P), 0) as 생종40만_월납P
			, convert(numeric(18, 1), 0) as 생종40만_월납P_점유율

			, isnull(sum(c.생연100만_건수), 0) as 생연100만_건수
			, convert(numeric(18, 1), 0) as 생연100만_건수_점유율
			, isnull(sum(c.생연100만_월납P), 0) as 생연100만_월납P
			, convert(numeric(18, 1), 0) as 생연100만_월납P_점유율

			, isnull(sum(c.생종40만_건수), 0) + isnull(sum(c.생연100만_건수), 0) as 생종생연_건수
			, convert(numeric(18, 1), 0) as 생종생연_건수_점유율
			, isnull(sum(c.생종40만_월납P), 0) + isnull(sum(c.생연100만_월납P), 0) as 생종생연_월납P
			, convert(numeric(18, 1), 0) as 생종생연_월납P_점유율

			, convert(numeric(18, 0), 0) as 전월수수료
			, convert(numeric(18, 0), 0) as 당월수수료
			, convert(numeric(18, 0), 0) as 수수료차이

			, convert(numeric(18, 0), 0) as 순서3, 4 as 순서4 
	into	#팀
	from	#계약_장기신계약업로드_자료 as a
			left outer join #계약_장기신계약업로드_전월_자료 as b
			on a.사원코드 = b.사원코드
			left outer join #계약_관심계약_자료 as c
			on a.사원코드 = c.사원코드
	where	a.본부코드 like @n본부코드 + '%'
	and		a.지사코드 like @n지사코드 + '%'
	and		a.지점코드 like @n지점코드 + '%'
	and		a.팀코드 like @n팀코드 + '%'
	group by 본부코드, 본부명, 지사코드, 지사명, 지점코드, 지점명, 팀코드, 팀명

	-- 팀별 점유율 Update
	update	a
	set		생종_건수_점유율 = convert(numeric(18, 1), (case when 생종_건수 > 0 and 생보_건수 > 0 then round((생종_건수 * 1.0 / 생보_건수) * 100, 1) else 0.0 end))
			, 생종_월납P_점유율 = convert(numeric(18, 1), (case when 생종_월납P > 0 and 생보_월납P > 0 then round((생종_월납P * 1.0 / 생보_월납P) * 100, 1) else 0.0 end))

			, 생종40만_건수_점유율 = convert(numeric(18, 1), (case when 생종40만_건수 > 0 and 생보_건수 > 0 then round((생종40만_건수 * 1.0 / 생보_건수) * 100, 1) else 0.0 end))
			, 생종40만_월납P_점유율 = convert(numeric(18, 1), (case when 생종40만_월납P > 0 and 생보_월납P > 0 then round((생종40만_월납P * 1.0 / 생보_월납P) * 100, 1) else 0.0 end))

			, 생연100만_건수_점유율 = convert(numeric(18, 1), (case when 생연100만_건수 > 0 and 생보_건수 > 0 then round((생연100만_건수 * 1.0 / 생보_건수) * 100, 1) else 0.0 end))
			, 생연100만_월납P_점유율 = convert(numeric(18, 1), (case when 생연100만_월납P > 0 and 생보_월납P > 0 then round((생연100만_월납P * 1.0 / 생보_월납P) * 100, 1) else 0.0 end))

			, 생종생연_건수_점유율 = convert(numeric(18, 1), (case when 생종생연_건수 > 0 and 생보_건수 > 0 then round((생종생연_건수 * 1.0 / 생보_건수) * 100, 1) else 0.0 end))
			, 생종생연_월납P_점유율 = convert(numeric(18, 1), (case when 생종생연_월납P > 0 and 생보_월납P > 0 then round((생종생연_월납P * 1.0 / 생보_월납P) * 100, 1) else 0.0 end))
	from	#팀 a

	-- 팀 정렬 순서 Update
	update	a
	set		순서3 = b.순서3
	from	#팀 a
			inner join #점포마스터 as b (nolock)
			on a.팀코드 = b.점포코드
	/* 조직별 집계 끝 */



	select * from (
		select * from #회사
		union
		select * from #본부
		union
		select * from #지사
		union
		select * from #지점
		union
		select * from #팀
		union
		select * from #사원
	) AA
	order by 순서3, 순서4
END
