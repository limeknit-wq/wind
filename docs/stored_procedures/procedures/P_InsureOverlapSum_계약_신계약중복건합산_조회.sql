-- =============================================
-- Author:		오종민
-- Create date: 2016.06.23
-- Description:	계약_신계약중복건합산 조회

-- exec P_InsureOverlapSum_계약_신계약중복건합산_조회 '조회', 'ISR101', ''
-- =============================================
CREATE PROCEDURE [dbo].[P_InsureOverlapSum_계약_신계약중복건합산_조회](
	@조회구분		varchar(4)	= ''
	, @보험사코드	varchar(10) = ''
	, @증권번호		varchar(20) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n증권번호				varchar(25)
		, @n보험료_계산			varchar(10)
		, @n월납환산P_계산		varchar(10)
		, @n환산성적_계산		varchar(10)
		, @n보험가입금액_계산	varchar(10)

	select	@n증권번호 = case when isnull(@증권번호, '') <> '' then '%' + @증권번호 + '%' else '%%' end


	if @조회구분 = '조회'
	begin
		select	'0' as 체크, 일련번호, 보험사코드, (select NM_CODE from SY_HRCODE where CL_CODE = 'IS01' and CD_CODE = 보험사코드) as 보험사명
				, 증권번호, FP코드, 보험료, 월납환산P, 환산성적, 보험가입금액
				, 계약일자, 계약자명, 주피보험자명
				, 상품명, 보종코드, 납입방법
				, 계약자주민번호, 계약자연락처, 계약자주소
				, 주피보험자주민번호, 주피보험자연락처, 주피보험자주소
				, 자동이체은행명, 자동이체계좌번호, 자동이체예금주명, 이체일
		from	계약_신계약중복건합산
		where	보험사코드 = @보험사코드
		and		증권번호 like @n증권번호
	end

	if @조회구분 = '합산'
	begin
		select	@n보험료_계산				= 보험료_계산
				, @n월납환산P_계산			= 월납환산P_계산
				, @n환산성적_계산			= 환산성적_계산
				, @n보험가입금액_계산		= 보험가입금액_계산
		from	계약_신계약중복계산패턴
		where	보험사코드 = @보험사코드


		select	보험사코드, (select NM_CODE from SY_HRCODE where CL_CODE = 'IS01' and CD_CODE = 보험사코드) as 보험사명
				, 증권번호, max(FP코드) as FP코드

				, case when @n보험료_계산 = 'SUM' then sum(보험료)
					   when @n보험료_계산 = 'MIN' then min(보험료)
					   when @n보험료_계산 = 'MAX' then max(보험료)
				  else 0 end as 보험료

				, case when @n월납환산P_계산 = 'SUM' then sum(월납환산P)
					   when @n월납환산P_계산 = 'MIN' then min(월납환산P)
					   when @n월납환산P_계산 = 'MAX' then max(월납환산P)
				  else 0 end as 월납환산P

				, case when @n환산성적_계산 = 'SUM' then sum(환산성적)
					   when @n환산성적_계산 = 'MIN' then min(환산성적)
					   when @n환산성적_계산 = 'MAX' then max(환산성적)
				  else 0 end as 환산성적

				, case when @n보험가입금액_계산 = 'SUM' then sum(보험가입금액)
					   when @n보험가입금액_계산 = 'MIN' then min(보험가입금액)
					   when @n보험가입금액_계산 = 'MAX' then max(보험가입금액)
				  else 0 end as 보험가입금액

				, max(계약일자) as 계약일자, max(계약자명) as 계약자명, max(주피보험자명) as 주피보험자명
				, max(상품명) as 상품명, max(보종코드) as 보종코드, max(납입방법) as 납입방법
				, max(계약자주민번호) as 계약자주민번호, max(계약자연락처) as 계약자연락처, max(계약자주소) as 계약자주소
				, max(주피보험자주민번호) as 주피보험자주민번호, max(주피보험자연락처) as 주피보험자연락처, max(주피보험자주소) as 주피보험자주소
				, max(자동이체은행명) as 자동이체은행명, max(자동이체계좌번호) as 자동이체계좌번호, max(자동이체예금주명) as 자동이체예금주명, max(이체일) as 이체일
		from	계약_신계약중복건합산
		where	보험사코드 = @보험사코드
		and		증권번호 like @n증권번호
		group by 보험사코드, 증권번호
	end
END

