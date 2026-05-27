-- =============================================
-- Author:		오종민
-- Create date: 2017.12.05
-- Description:	시험 접수자 조회

-- exec P_ExamBoardRequest_시험접수_조회 '0000000001',192
-- select * from 사원_시험접수 where 접수일련번호 = 1
-- =============================================
CREATE PROCEDURE [dbo].[P_ExamBoardRequest_시험접수_조회](
	@점포코드		varchar(10)	= ''
	, @시험일련번호	int			= 0
)
AS
BEGIN
	SET NOCOUNT ON;

	select	접수일련번호, 시험일련번호, 신청일자, 신청자명, 신청자주민번호, 주소, 소속점포코드, b.본부명, b.지사명, b.지점명
			, 응시지역, 시험종목, cd2.NM_CODE as 시험종목명, 핸드폰번호, 유선번호
			, 사진파일명, 사진URL, 사진유무, 사진사이즈
			, 접수상태, cd3.NM_CODE as 접수상태명, 수험표파일명, 수험표URL, 수험번호, 시험일자, 시험시간, 시험장소, a.비고
			, 시험점수_보험, 시험점수_3보험, 합격여부, case when 합격여부 = 'T' then '합격' else '불합격' end as 합격여부명, 전송, '0' as 체크
			, a.등록사원코드, sw1.사원명 as 등록사원명, a.수정사원코드, sw2.사원명 as 수정사원명
	from	사원_시험접수 as a (nolock)
			inner join F_ORG_TopDown(@점포코드) as b
			on a.소속점포코드 = b.점포코드

			left outer join SY_HRCODE as cd2 (nolock)
			on cd2.CD_CODE = a.시험종목
			and cd2.CL_CODE = 'HU220'

			left outer join SY_HRCODE as cd3 (nolock)
			on cd3.CD_CODE = a.접수상태
			and cd3.CL_CODE = 'HU221'

			left outer join 사원마스터 as sw1 (nolock)
			on a.등록사원코드 = sw1.사원코드

			left outer join 사원마스터 as sw2 (nolock)
			on a.수정사원코드 = sw2.사원코드
	where	시험일련번호 = @시험일련번호
END
