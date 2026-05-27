-- =============================================
-- Author:		오종민
-- Create date: 2016.04.14
-- Description:	사원_위촉계약서접수이력 조회

-- select * from 사원_위촉계약서접수이력
-- exec P_SawonFPUpload_위촉계약서_조회 '0000000001', '', ''
-- =============================================
CREATE PROCEDURE [dbo].[P_SawonFPUpload_위촉계약서_조회](
	@점포코드		varchar(10)	= ''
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
			, a.접수일자
	from	사원_위촉계약서접수이력 as a (nolock)
			left outer join 사원마스터v as b
			on b.사원코드 = a.사원코드

			left outer join F_ORG_TopDown(@점포코드) as c
			on c.점포코드 = b.팀
	where	a.사원코드	like @n사원코드 + '%'
	and		b.사원명	like @n사원명 + '%'
	and		convert(varchar(8), a.등록일자, 112) between @n등록시작일자 and @n등록종료일자
	--and		a.등록사원코드 = @등록사원코드
	order by a.접수일자 desc
END
