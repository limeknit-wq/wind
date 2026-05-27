-- =============================================
-- Author:		오종민
-- Create date: 2016.04.12
-- Description:	사원_생손보협회등록말소이력 업로드 조회

-- exec P_SawonFPUpload_생손보협회등록말소_조회 '0000000001', '', '', '20160616', '20160616', '120008'
-- exec P_SawonFPUpload_생손보협회등록말소_조회 '0000000001', '', '', '20160616', '20160616', '120006'
/*
select *
from 사원_생손보협회등록말소이력
where 협회구분 in ('H01', 'H02')
and 작업일자 between '20160616' and '20160616'
and (등록사원코드 = '120006' or 수정사원코드 = '120006')

select * from 사원마스터v where 사원코드 = '218246'
*/
-- =============================================
CREATE PROCEDURE [dbo].[P_SawonFPUpload_생손보협회등록말소_조회](
	@점포코드		varchar(10) = ''
	, @사원코드		varchar(10) = ''
	, @사원명		varchar(50) = ''
	, @등록시작일자	varchar(8)	= ''
	, @등록종료일자	varchar(8)	= ''
	, @등록사원코드	varchar(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n사원코드			varchar(10)
		, @n사원명			varchar(50)
		, @n등록시작일자	varchar(8)
		, @n등록종료일자	varchar(8)

	select @n사원코드		= isnull(@사원코드, '')
	select @n사원명			= isnull(@사원명, '')
	select @n등록시작일자	= case when isnull(@등록시작일자, '') = '' then '00000000' else @등록시작일자 end
	select @n등록종료일자	= case when isnull(@등록종료일자, '') = '' then '99991231' else @등록종료일자 end

	create table #사원_생보협회등록말소(
		사원코드		varchar(10)
		, 등록일자	varchar(8)
		, 말소일자	varchar(8)
	)

	create table #사원_손보협회등록말소(
		사원코드		varchar(10)
		, 등록일자	varchar(8)
		, 말소일자	varchar(8)
	)

	create table #사원_생손보협회등록말소(
		사원코드		varchar(10)
		, 생보등록일자	varchar(8)
		, 생보말소일자	varchar(8)
		, 손보등록일자	varchar(8)
		, 손보말소일자	varchar(8)
	)

	-- 생보
	insert into #사원_생보협회등록말소(사원코드, 등록일자, 말소일자)
	select	사원코드, isnull(협회등록일자, ''), isnull(협회말소일자, '')
	from	사원_생손보협회등록말소이력
	where	협회구분 = 'H01'
	--and		작업사원코드 = @등록사원코드
	and		작업일자 between @n등록시작일자 and @n등록종료일자

	-- 손보
	insert into #사원_손보협회등록말소(사원코드, 등록일자, 말소일자)
	select	사원코드, isnull(협회등록일자, ''), isnull(협회말소일자, '')
	from	사원_생손보협회등록말소이력
	where	협회구분 = 'H02'
	--and		작업사원코드 = @등록사원코드
	and		작업일자 between @n등록시작일자 and @n등록종료일자

	-- 합산
	insert into #사원_생손보협회등록말소(사원코드, 생보등록일자, 생보말소일자)
	select	사원코드, 등록일자, 말소일자
	from	#사원_생보협회등록말소

	update	a
	set		손보등록일자	= isnull(등록일자, '')
			, 손보말소일자	= isnull(말소일자, '')
	from	#사원_생손보협회등록말소 as a
			left outer join #사원_손보협회등록말소 as b
			on a.사원코드 = b.사원코드

	insert into #사원_생손보협회등록말소(사원코드, 손보등록일자, 손보말소일자)
	select	사원코드, 등록일자, 말소일자
	from	#사원_손보협회등록말소
	where	사원코드 not in (select 사원코드 from #사원_생손보협회등록말소)


	-- 최종 결과
	select	b.본부명, b.지사명, b.지점명, b.팀명, a.사원코드, b.사원명
			, a.생보등록일자, a.생보말소일자, a.손보등록일자, a.손보말소일자
	from	#사원_생손보협회등록말소 as a
			left outer join 사원마스터v as b
			on b.사원코드 = a.사원코드

			left outer join F_ORG_TopDown(@점포코드) as c
			on c.점포코드 = b.팀
	where	a.사원코드	like @n사원코드 + '%'
	and		b.사원명	like @n사원명 + '%'
	order by b.사원명
END
