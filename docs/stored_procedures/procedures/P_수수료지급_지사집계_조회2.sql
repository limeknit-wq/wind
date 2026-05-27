-- =============================================
-- Author:		오종민
-- Create date: 2017.07.28
-- Description:	지사 정산분 조회

-- =============================================
CREATE PROCEDURE [dbo].[P_수수료지급_지사집계_조회2](
	@업적년월		varchar(8)	= ''
	, @점포코드		varchar(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	select	a.사원코드,b.사원명,b.지사 as 지사코드,b.지사명
			,a.구분,a.원장수수료,a.지급수수료,a.분담금,a.미수환입
			,a.세전누적미수금,a.세전경비,a.기타지급공제,a.지사수당합계
			,a.지사장유사수당
			,a.지사장현금시책
			,a.과표
			,a.소득세,a.주민세,a.세후경비,a.기지급액,a.세후지급액,a.사원공제,a.세후전월정산,a.선지급액,a.적립금액,isnull(a.입금액,0) as 입금액,a.실지급액
	from	수수료지급_지사집계 a (nolock)
			inner join 사원마스터v as b (nolock)
					on a.사원코드 = b.사원코드

			inner join F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) as c
					on b.직상점포코드 = c.점포코드

	where   a.업적년월 = @업적년월
	order by b.지사명
END
