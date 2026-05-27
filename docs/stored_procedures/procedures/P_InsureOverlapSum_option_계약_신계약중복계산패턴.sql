-- =============================================
-- Author:		오종민
-- Create date: 2016.06.22
-- Description:	계약_신계약중복계산패턴 조회 및 처리

-- exec P_InsureOverlapSum_option_계약_신계약중복계산패턴 's', 'ISR101', '보험료'
-- =============================================
CREATE PROCEDURE [dbo].[P_InsureOverlapSum_option_계약_신계약중복계산패턴](
	@처리구분				varchar(2)	= ''
	, @보험사코드			varchar(10) = ''
	, @보험료_계산			varchar(10)	= ''
	, @월납환산P_계산		varchar(10)	= ''
	, @환산성적_계산		varchar(10)	= ''
	, @보험가입금액_계산	varchar(10)	= ''
	, @등록사원코드			varchar(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	if @처리구분 = 's'
	begin
		select	보험사코드, 보험료_계산, 월납환산P_계산, 환산성적_계산, 보험가입금액_계산
		from	계약_신계약중복계산패턴
		where	보험사코드	= @보험사코드
	end -- end of if @처리구분 = 's'

	if @처리구분 = 'i'
	begin
		update	a
		set		보험료_계산			= @보험료_계산
				, 월납환산P_계산	= @월납환산P_계산
				, 환산성적_계산		= @환산성적_계산
				, 보험가입금액_계산	= @보험가입금액_계산
				, 수정사원코드		= @등록사원코드
		from	계약_신계약중복계산패턴 a
		where	보험사코드			= @보험사코드

		if @@ROWCOUNT = 0
		begin
			insert into 계약_신계약중복계산패턴(보험사코드, 보험료_계산, 월납환산P_계산, 환산성적_계산, 보험가입금액_계산, 등록사원코드, 수정사원코드)
			values(@보험사코드, @보험료_계산, @월납환산P_계산, @환산성적_계산, @보험가입금액_계산, @등록사원코드, @등록사원코드)
		end
	end -- end of if @처리구분 = 'i'

	if @처리구분 = 'd'
	begin
		delete	a
		from	계약_신계약중복계산패턴 a
		where	보험사코드	= @보험사코드
	end -- end of if @처리구분 = 'd'
END

