-- =============================================
-- Author:		오종민
-- Create date: 2016.06.21
-- Description:	보유계약 조회/수정 상세조회

-- exec P_ContractList_보유계약_상세조회 'ISR208', '41624346180000'
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractList_보유계약_상세조회](
	@보험사코드	varchar(10) = ''
	, @증권번호	varchar(20) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

    select	a.증권번호, a.보험사명, a.계약일자, a.원보험료 as 보험료, a.월납P
			, a.상품명, isnull(s1.NM_CODE, '') as 보험종목
			, a.계약상태명, a.지사_계약상태명, a.원수사_계약상태, a.수금상태
			, a.계약자명, a.주피보험자명, a.보험개시일자, a.보험종기일자, a.도래회차 
			, (select 최종입금일 from F_수금마스터(a.보험사코드, a.증권번호, convert(varchar(8), getdate(), 112), 0)) as 당월입금일
			, (select 최종월도 from F_수금마스터(a.보험사코드, a.증권번호, convert(varchar(8), getdate(), 112), 0)) as 당월최종월도
			, (select 최종입금일 from F_수금마스터(a.보험사코드, a.증권번호, convert(varchar(8), getdate(), 112), 1)) as 전월입금일
			, (select 최종월도 from F_수금마스터(a.보험사코드, a.증권번호, convert(varchar(8), getdate(), 112), 1)) as 전월최종월도
			, (select 최종입금일 from F_수금마스터(a.보험사코드, a.증권번호, convert(varchar(8), getdate(), 112), 2)) as 전전월입금일
			, (select 최종월도 from F_수금마스터(a.보험사코드, a.증권번호, convert(varchar(8), getdate(), 112), 2)) as 전전월최종월도
			, a.관리인사용인코드 as 관리FP코드, a.관리사원코드, a.관리_사원명 as 관리사원명
	from	계약마스터_상세v as a
			left outer join SY_HRCODE as s1
			on a.보종코드 = s1.CD_CODE
			and s1.CL_CODE = 'IS22'

			left outer join SY_HRCODE as s2
			on a.계약상태 = s2.CD_CODE
			and s2.CL_CODE = 'IS139'
	where	a.보험사코드 = @보험사코드
	and		a.증권번호 = @증권번호
END

