-- =============================================
-- Author:		오종민
-- Create date: 2016.08.19
-- Description:	불완전판매건별 조회

-- exec P_ContractImperfectSalesRowData_불완전판매건별_조회 '0000000001', '', NULL, NULL, '20160701', '20160731', NULL, NULL

-- 2017.01.02 s.h.j 항목 추가
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractImperfectSalesRowData_불완전판매건별_조회](
	@점포코드		varchar(10)		= ''
	, @보험사코드	varchar(10)		= ''
	, @증권번호		varchar(20)		= ''
	, @계약자명		varchar(50)		= ''
	, @조회시작일자	varchar(8)		= ''
	, @조회종료일자	varchar(8)		= ''
	, @수금사원코드	varchar(10)		= ''
	, @모집사원코드	varchar(10)		= ''	
)
AS
BEGIN
	SET NOCOUNT ON;

	select @보험사코드		= isnull(@보험사코드, '')
	select @증권번호		= isnull(@증권번호, '')
	select @계약자명		= isnull(@계약자명, '')
	select @조회시작일자	= case when isnull(@조회시작일자, '') = '' then '00000000' else @조회시작일자 end
	select @조회종료일자	= case when isnull(@조회종료일자, '') = '' then '99991231' else @조회종료일자 end
	select @수금사원코드	= isnull(@수금사원코드, '')
	select @모집사원코드	= isnull(@모집사원코드, '')

	
	select	isnull(s1.NM_CODE, '') as 보험사명, a.증권번호, a.최종월도, a.납입회차, a.소멸해지일자, a.해지사유, a.해지상세사유
			,'0' as 체크, a.보험사코드, a.상품명, a.계약자명, a.보험료
			, a.점포코드, b.점포명, a.수금사용인코드, a.수금사원코드, a.수금사원명
			, a.모집사용인코드, a.모집사원코드, a.모집사원명
			, a.계약일자, isnull(a.월납P,0) as 월납P, isnull(a.환산성적,0) as 환산성적, a.보험종목, a.납입방법
			, isnull(a.지급_성과,0) as 지급_성과,  isnull(a.지급_모집유지,0) as 지급_모집유지, isnull(a.지급_수수료합계,0) as 지급_수수료합계
			, b.단축본부명 as 본부, b.지사명 as 지사
	from	계약_불완전판매건별내역 as a

			inner join F_ORG_TopDown_현시점(@점포코드) as b
			on a.점포코드 = b.점포코드

			left outer join SY_HRCODE as s1
			on s1.CL_CODE = 'IS01'
			and a.보험사코드 = s1.CD_CODE
	where	a.보험사코드 like @보험사코드 + '%'
	and		a.증권번호 like @증권번호 + '%'
	and		a.계약자명 like @계약자명 + '%'
	and		a.소멸해지일자 between @조회시작일자 and @조회종료일자
	and		a.수금사원코드 like @수금사원코드 + '%'
	and		a.모집사원코드 like @모집사원코드 + '%'
	order by b.순서3, a.수금사원코드, a.보험사코드, a.소멸해지일자 desc
END

