-- =============================================
-- Author:		오종민
-- Create date: 2016.04.14
-- Description:	사원_특별위촉대상자 조회

-- select *, convert(varchar(8), 등록일자, 112) from 사원_특별위촉대상자
-- exec P_SawonFPUpload_특별위촉대상_조회 '201510', '0000000001', '', ''
-- =============================================
CREATE PROCEDURE [dbo].[P_SawonFPUpload_특별위촉대상_조회](
	@업적년월		varchar(6)	= ''
	, @점포코드		varchar(10) = ''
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

	select	b.본부명, b.지사명, b.지점명, b.팀명, b.재직여부, a.사원코드, isnull(b.사원명, '') as 사원명
			, a.입사일자, a.채무액, a.기타, isnull(p.PAY_TOTAL, 0) as 수수료현황
			, case when e.특별위촉여부 = 'T' then 'Y' else 'N' end as 특별위촉대상유무
	from	사원_특별위촉대상자 as a (nolock)

			left outer join 사원마스터v as b
			on b.사원코드 = a.사원코드

			left outer join F_ORG_TopDown(@점포코드) as c
			on c.점포코드 = b.팀

			left outer join FAV5_PREMIUM_PERSON_TOTAL as p (nolock)
			on p.ACCYYMM = @업적년월
			and p.NO_EMP = a.사원코드

			left outer join 사원_상세1 as e (nolock)
			on e.사원코드 = a.사원코드
	where	a.사원코드	like @n사원코드 + '%'
	and		b.사원명	like @n사원명 + '%'
	and		convert(varchar(8), a.등록일자, 112) between @n등록시작일자 and @n등록종료일자
	--and		a.등록사원코드 = @등록사원코드
	order by a.입사일자 desc
END
