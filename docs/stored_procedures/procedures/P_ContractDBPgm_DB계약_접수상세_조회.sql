
-- =============================================
-- Author:		 
-- Create date: 2018.01.08
-- Description:	DB계약 접수상세 조회
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractDBPgm_DB계약_접수상세_조회](
	  @DB접수일련번호	int			= 0
	, @점포코드		varchar(10)	= ''   -- 기존에 @본부코드를 점포코드로 사용....!!
	, @지사코드		varchar(10)	= ''
	, @지점코드		varchar(10)	= ''
	, @팀코드		varchar(10)	= ''
	, @신청사원코드	varchar(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;
	 
	select	a.일련번호, a.DB접수일련번호, b.접수년월, b.접수회차, a.신청일자
			, c.사업단명, c.본부명, c.지점명, c.팀명, 신청사원코드, c.사원명 as 신청사원명
			, 신청희망지역1, 신청희망지역2, 신청갯수, 배분상태
			, 분배갯수, 단가, DB금액, 선입금여부
	from	DB계약_접수상세 as a (nolock)
			inner join DB계약_접수마스터 as b (nolock)
			on a.DB접수일련번호 = b.일련번호

			inner join 사원마스터v as c (nolock) on a.신청사원코드 = c.사원코드
			inner join F_ORG_TopDown(@점포코드) org on c.직상점포코드 = org.점포코드
	where	DB접수일련번호 = @DB접수일련번호 
	and		case when @신청사원코드	= '' then '1' else 신청사원코드		end
	=		case when @신청사원코드	= '' then '1' else @신청사원코드	end

	order by a.일련번호 desc
END
