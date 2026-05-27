-- =============================================
-- Author:		오종민
-- Create date: 2016.04.14
-- Description:	사원_자격면허취득이력 업로드 조회

-- exec P_SawonFPUpload_자격면허취득_조회 '0000000001', '', '', '20161101', '20161130'
-- =============================================
CREATE PROCEDURE [dbo].[P_SawonFPUpload_자격면허취득_조회](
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

	select	b.본부명, b.지사명, b.지점명, b.팀명, a.사원코드, b.사원명
			, a.자격구분, isnull(s1.NM_CODE, '') as 자격구분명
			, a.취득일자, a.유효일자, a.자격증번호, a.발행처명
	from	사원_자격면허취득이력 as a (nolock)

			left outer join 사원마스터V as b
			on a.사원코드 = b.사원코드

			left outer join F_ORG_TopDown(@점포코드) as c
			on b.팀 = c.점포코드

			left outer join SY_HRCODE as s1 (nolock)
			on s1.CL_CODE = 'HU52'
			and s1.CD_CODE = a.자격구분
	where	a.사원코드	like @n사원코드 + '%'
	and		b.사원명	like @n사원명 + '%'
	and		convert(varchar(8), a.등록일자, 112) between @n등록시작일자 and @n등록종료일자
	--and		a.등록사원코드 = @등록사원코드
	order by a.사원코드
END

