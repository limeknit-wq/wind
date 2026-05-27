-- =============================================
-- Author:		오종민
-- Create date: 2017.11.16
-- Description:	Pay_예외처리_시책 조회
-- =============================================
CREATE PROCEDURE [dbo].[P_Pay_예외처리_시책_조회](
	@점포코드	varchar(10)	= ''
	, @업적년월	varchar(8)	= ''
	, @사원코드	varchar(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	select @사원코드 = isnull(@사원코드, '')

	select	b.본부명, b.지사명, b.지점명, b.팀명, a.사원코드, b.사원명
			, a.현금시책, a.유사수당, a.합계, a.소득세, a.주민세, a.세후지급공제, a.실지급액, a.비고
			, a.업적년월, a.일련번호
	from	Pay_예외처리_시책 as a (nolock)

			left outer join 사원마스터_시점별V as b (nolock)
			on a.사원코드 = b.사원코드
			and @업적년월 between b.시작년월 and b.종료년월

			inner join F_ORG_TopDown(@점포코드) as c
			on b.직상점포코드 = c.점포코드

			--inner join F_ORG_TopDown_과거시점조직연동(@점포코드, @업적년월) as c
			--on b.직상점포코드 = c.점포코드

	where	업적년월 = @업적년월
	and		(case when @사원코드 = '' then '1' else a.사원코드 end)
	=		(case when @사원코드 = '' then '1' else @사원코드 end)
END
