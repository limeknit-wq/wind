-- =============================================
-- Author:		오종민
-- Create date: 2016.07.04
-- Description:	관심계약 소명서 조회

-- select * from 계약_관심계약소명서
-- exec P_InterestContractExplanation_관심계약소명서_조회 '0000000001', null, '20160701', '20160704', null
-- =============================================
CREATE PROCEDURE [dbo].[P_InterestContractExplanation_관심계약소명서_조회](
	@소명등록점포코드	varchar(10)	= ''
	, @소명등록사원코드	varchar(10)	= ''
	, @소명등록시작일자	varchar(8)	= ''
	, @소명등록종료일자	varchar(8)	= ''
	, @본부장승인상태	varchar(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	select @소명등록사원코드	= isnull(@소명등록사원코드, '')
	select @본부장승인상태		= isnull(@본부장승인상태, '')


	select	'0' as 체크, 소명등록일자, 소명등록점포코드, 소명등록사원코드, 소명등록사원명, 일련번호, b.본부명, b.지사명, b.지점명
			, 보험사코드, (select NM_CODE from SY_HRCODE where CL_CODE = 'IS01' and CD_CODE = a.보험사코드) as 보험사명, 증권번호
			, 계약자명, 피보험자명, 보험료, 상품명, 납기, 모집사원코드, 모집사원명, 계약체결과정, 계약유지능력, 모집자관련사항
			, 지사장승인사원코드, 지사장승인사원명, 지사장승인일자, 지사장승인상태
			, 본부장승인사원코드, 본부장승인사원명, 본부장승인일자, 본부장승인상태, a.논리삭제여부
	from	계약_관심계약소명서 as a (nolock)
			left outer join 사원마스터v as b
			on a.소명등록사원코드 = b.사원코드
			left outer join F_ORG_TopDown(@소명등록점포코드) as c
			on b.점포코드 = c.점포코드
	where	소명등록일자 between @소명등록시작일자 and @소명등록종료일자
	and		(case when @소명등록사원코드 = '' or @소명등록사원코드 = '%' then '1' else a.소명등록사원코드	end)
		=	(case when @소명등록사원코드 = '' or @소명등록사원코드 = '%' then '1' else @소명등록사원코드	end)

	and		(case when @본부장승인상태 = '' or @본부장승인상태 = '%' then '1' else a.본부장승인상태	end)
		=	(case when @본부장승인상태 = '' or @본부장승인상태 = '%' then '1' else @본부장승인상태	end)

	and     isnull(a.논리삭제여부, 'F') = 'F' -- 논리삭제건 제외
END

