

-- =============================================
-- Author:		오종민
-- Create date: 2016.04.18
-- Description:	분급대상 증권 등록 - 조회(분할지급이력)

-- exec P_DistributeTargetSecurity_분급대상증권_이력조회 'ISR118', '10524544'
-- =============================================
CREATE PROC [dbo].[P_DistributeTargetSecurity_분급대상증권_이력조회](
	@보험사코드		varchar(10) = ''
	, @증권번호		varchar(20) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	--지급이력
	select	RD.ISRCORPCD as 보험사코드, RD.CONTACTNO as 증권번호, RD.PAY_YYMM as 분급지급년월
			, RD.CD_BRANCH as 점포코드, RD.NO_EMP as 사원코드, RD.ACCYYMM as 업적년월
			, RD.PREMIUM_TOTAL as 분급수수료총액, RD.DIVIED_AMOUNT as 분급액
			, RD.HOLD_AMOUNT as 지급보류액, RD.BALANCE_AMOUNT as 분할지급차감액
			, RD.PAY_AMOUNT as 분할지급액, RD.PAY_TIMES as 분할지급회차
			, RD.YN_TARGET as 분할대상여부, RD.YN_FINISH as 차감지급완료여부
			, RD.EXP_YYMM as 제외처리년월, RD.EXP_NO_EMP as 제외처리사원코드
			, RD.EXP_REGDT as 제외대상처리일자, RD.EXP_REASON as 제외처리사유
	from	BR_DIVIEDPAY_HISTORY RD
	where	RD.ISRCORPCD = @보험사코드
	and		RD.CONTACTNO = @증권번호
	order by RD.PAY_YYMM
END
