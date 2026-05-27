-- =============================================
-- Author:		오종민
-- Create date: 2016.08.09
-- Description:	계약이관변경이력 조회
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractNewTransfer_이관변경이력_조회](
	@조회구분		varchar(10) = ''
	, @보험사코드	varchar(10)	= ''
	, @증권번호		varchar(20)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	if @조회구분 in ('장기', '자동차')
	begin
		select	보험사코드, 증권번호
				, 변경기준일자, case when 변경구분 = '01' then '신계약이관' else '계약관리자변경' end as 변경구분, 이관구분, 이관사유
				, 변경전_모집사원코드 as 변경전모집사원코드, s1.사원명 as 변경전모집사원명
				, 변경전_관리사원코드 as 변경전관리사원코드, s2.사원명 as 변경전관리사원명
				, 변경후_모집사원코드 as 변경후모집사원코드, s3.사원명 as 변경후모집사원명
				, 변경후_관리사원코드 as 변경후관리사원코드, s4.사원명 as 변경후관리사원명
				, a.등록사원코드, isnull(s5.사원명, '') as 등록사원명, convert(varchar(8), a.등록일자, 112) as 등록일자
				, a.수정사원코드, isnull(s6.사원명, '') as 수정사원명, convert(varchar(8), a.수정일자, 112) as 수정일자
		from	계약_이관변경이력 as a (nolock)
				left outer join 사원마스터 as s1 (nolock)
				on a.변경전_모집사원코드 = s1.사원코드

				left outer join 사원마스터 as s2 (nolock)
				on a.변경전_관리사원코드 = s2.사원코드

				left outer join 사원마스터 as s3 (nolock)
				on a.변경후_모집사원코드 = s3.사원코드

				left outer join 사원마스터 as s4 (nolock)
				on a.변경후_관리사원코드 = s4.사원코드

				left outer join 사원마스터 as s5 (nolock)
				on a.등록사원코드 = s5.사원코드

				left outer join 사원마스터 as s6 (nolock)
				on a.수정사원코드 = s6.사원코드
		where	a.보험사코드 = @보험사코드
		and		a.증권번호 = @증권번호
		order by 일련번호 desc
	end
END

