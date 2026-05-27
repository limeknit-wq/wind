-- =============================================
-- Author:		오종민
-- Create date: 2016.08.10
-- Description:	신계약이관 조회 - 자동차 보험

-- exec P_ContractNewTransfer_자동차신계약이관_조회 '0000000001', '', '', '20160601', '20160630', '접수'
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractNewTransfer_자동차신계약이관_조회](
	@점포코드		varchar(10)	= ''
	, @사원코드		varchar(10)	= ''
	, @보험사코드	varchar(10)	= ''
	, @조회시작일자	varchar(8)	= ''
	, @조회종료일자	varchar(8)	= ''
	, @접수상태		varchar(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	select @보험사코드 = isnull(@보험사코드, '')

	select	'0' as 체크
			, b.본부 as 본부코드, b.지사 as 지사코드, b.지점 as 지점코드, b.팀 as 팀코드
			, b.본부명, b.지사명, b.지점명, b.팀명
			, a.업적년월, a.보험사코드, isnull(s1.NM_CODE, '') as 보험사명, a.증권번호
			, a.모집사용인코드, a.모집사원코드, isnull(b.사원명, '') as 모집사원명
			, a.보험료 as 보험료, 0 as 환산초회P
			, a.영수일자, a.계약자 as 계약자명, a.피보험자 as 주피보험자명, a.상품명
	from	계약_자동차신계약업로드 as a
			
			inner join 사원마스터v as b
			on a.모집사원코드 = b.사원코드

			inner join F_ORG_TopDown(@점포코드) as c
			on b.팀 = c.점포코드

			left outer join SY_HRCODE as s1
			on s1.CL_CODE = 'IS01'
			and a.보험사코드 = s1.CD_CODE
	where	a.영수일자 between @조회시작일자 and @조회종료일자
	and		a.보험사코드 like @보험사코드 + '%'
	order by c.순서3, s1.NO_SORT, b.사원명
END

