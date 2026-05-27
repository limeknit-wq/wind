-- =============================================
-- Author:		오종민
-- Create date: 2016.07.04
-- Description:	관심계약 선택 팝업 조회

-- exec P_InterestContractExplanation_p01_관심계약선택팝업_조회 '0000000001', '201604', '201606'
-- =============================================
CREATE PROCEDURE [dbo].[P_InterestContractExplanation_p01_관심계약선택팝업_조회](
	@점포코드		varchar(10)	= ''
	, @업적시작년월	varchar(8)	= ''
	, @업적종료년월	varchar(8)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	select	b.본부명, b.지사명, b.지점명, 모집인사원코드, isnull(모집인사원명, b.사원명) as 모집인사원명
			, a.보험사코드, isnull(s1.NM_CODE, '') as 보험사명
			, a.증권번호, a.계약일자, a.계약자명, a.주피보험자 as 피보험자명, a.원보험료 as 보험료, a.상품명
			, isnull(G.납기명, '') as 납기명
	from	계약_장기신계약업로드 as a (nolock)
			left outer join 사원마스터v as b
			on a.모집인사원코드 = b.사원코드
			
			left outer join F_ORG_TopDown(@점포코드) as c
			on b.점포코드 = c.점포코드

			left outer join 계약마스터 as G (nolock)
			on a.보험사코드 = G.보험사코드
			and a.증권번호 = G.증권번호

			left outer join SY_HRCODE as s1 (nolock)
			on s1.CD_CODE = a.보험사코드
			and s1.CL_CODE = 'IS01'

			left outer join (
				select	보험사코드, 증권번호
				from	계약_관심계약소명서 (nolock)
				group by 보험사코드, 증권번호
			) as IE
			on a.보험사코드 = IE.보험사코드
			and a.증권번호 = IE.증권번호
	where	a.증권번호 is not null
	and		case when left(a.보험사코드, 4) = 'ISR2' and G.보종코드 = '일반' then '0' else '1' end
		=	case when left(a.보험사코드, 4) = 'ISR2' and G.보종코드 = '일반' then '1' else '1' end

	and		G.납입주기 = '월납'
	and		left(a.보험사코드, 4) = 'ISR1'
	and		(left(a.보험사코드, 4) = 'ISR1' and G.납입주기 = '월납' and G.보종코드 = '생종' and a.월납P >= 400000)
	and		IE.증권번호 is null
	and		left(G.계약일자, 6) between @업적시작년월 and @업적종료년월
	order by c.순서1, a.모집인사원코드
END

