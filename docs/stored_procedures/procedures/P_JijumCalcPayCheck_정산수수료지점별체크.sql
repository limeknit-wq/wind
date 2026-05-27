-- =============================================
-- Author:		S.H.J
-- Create date: 2016.07.25
-- Description:	정산수수료 지점별 체크

-- EXEC P_JijumCalcPayCheck_정산수수료지점별체크 '0000000001','201510'
-- =============================================
CREATE PROCEDURE [dbo].[P_JijumCalcPayCheck_정산수수료지점별체크]
@점포코드		AS NVARCHAR(10)
, @업적년월		AS NVARCHAR(6)

AS
BEGIN
	
	SET NOCOUNT ON;

	SELECT	AC.ACCYYMM						AS 업적년월
	,		CD.본부명	
	,		CD.지사명
	,		CD.지점명	

	,		ISNULL(AC.BR_PAYTOTAL, 0)		AS 총수수료
	,		ISNULL(AC.FP_PAYTOTAL, 0)		AS FP총액
	,		ISNULL(AC.FP_SENDTOTAL, 0)		AS FP부치보류제외
	,		ISNULL(AC.SD_PAYTOTAL, 0)		AS 송금요청총액
	,		ISNULL(AC.BR_BALANCE, 0)		AS FP차감잔액
	,		ISNULL(AC.SD_BALANCE, 0)		AS 송금요청차감잔액
	,		ISNULL(AC.FP_SENDDATE, '')		AS FP송금일
	,		ISNULL(AC.BR_SENDDATE, '')		AS 지사송금일
	,		ISNULL(AC.BR_ACCOUNTNUM, '')	AS 계좌번호
	,		ISNULL(AC.BR_DEPOSITOR, '')		AS 예금주
	,		ISNULL(AC.BR_BANKNM, '')		AS 은행명
	,		ISNULL(AC.ETC_REMARK, '')		AS 비고

	,		ISNULL(CS.YN_CLOSE, 'F')		AS 마감상태
	
	FROM	FI_BR_PREMIUM_ACCOUNT_CHECK	AC(nolock)
			INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) CD ON AC.CD_BRANCH = CD.점포코드 
			--마감정보
			LEFT OUTER JOIN (
							SELECT	FI.ACCYYMM
							,		BR.점포코드		AS CD_DIVISION
							,		MAX(FI.YN_CLOSE)	AS YN_CLOSE
							FROM	FI_TRANSFER_CLOSE		FI(nolock)
									LEFT OUTER JOIN 점포마스터	BR	ON	FI.CD_BRANCH = BR.점포코드
							WHERE	ACCYYMM = @업적년월
							GROUP BY FI.ACCYYMM, BR.점포코드
							)			CS	ON	AC.ACCYYMM = CS.ACCYYMM AND CD.점포코드 = CS.CD_DIVISION

	WHERE	AC.ACCYYMM = @업적년월

	ORDER BY CD.순서3

END

