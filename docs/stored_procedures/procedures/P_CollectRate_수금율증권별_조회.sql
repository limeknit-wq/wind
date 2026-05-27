-- =============================================
-- Author:		오종민
-- Create date: 2016.07.11
-- Description:	수금율 증권별 조회

-- exec P_CollectRate_수금율증권별_조회 '201605', '0000000001', '', 'ISR103'
-- =============================================
CREATE PROCEDURE [dbo].[P_CollectRate_수금율증권별_조회](
	@업적년월		varchar(6)	= ''
	, @점포코드		varchar(10)	= ''
	, @사원코드		varchar(10)	= ''
	, @보험사코드	varchar(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n사원코드		varchar(20)
		, @n보험사코드	varchar(20)

	select @n사원코드	= case when isnull(@사원코드, '') <> '' then '%' + @사원코드 + '%' else '%%' end
	select @n보험사코드	= case when isnull(@보험사코드, '') <> '' then '%' + @보험사코드 + '%' else '%%' end


	select	a.사원코드, isnull(c.사원명, '') as 사원명, a.업적년월, a.점포코드, a.최종등록일자, a.보험사코드, s1.NM_CODE as 보험사명, a.증권번호
			, a.계약일자, a.납입회차, a.납입방법, a.최종월도, a.납입구분, isnull(s2.NM_CODE, '') as 납입구분명
			, a.책임건, a.보험료, a.책임보험료, a.전월입금일자, a.전월입금보험료, a.당월입금일자, a.당월입금보험료, a.당월누적입금액
			, a.수금상태, a.수금방법, a.이체일자, a.계약자명, a.계약자연락처
	from	계약_수금마스터_일자별내역 (nolock) as a
	        inner join 사원마스터v  (nolock) as c
			on a.사원코드 = c.사원코드
			inner join F_ORG_TopDown(@점포코드) as b
			on b.점포코드 = c.직상점포코드

			

			left outer join SY_HRCODE as s1 (nolock)
			on s1.CL_CODE = 'IS01'
			and a.보험사코드 = s1.CD_CODE

			left outer join SY_HRCODE as s2 (nolock)
			on s2.CL_CODE = 'IS127'
			and a.납입구분 = s2.CD_CODE

	where	a.업적년월 = @업적년월
	and		a.사원코드 like @n사원코드
	and		a.보험사코드 like @n보험사코드
	order by s1.NO_SORT, a.납입회차
END

