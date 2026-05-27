-- =============================================
-- Author:		S.H.J
-- Create date: 2016.07.26
-- Description:	정산수수료송금전체크_조회

-- EXEC P_CalcPayCheck_정산수수료송금전체크_조회 '0000000001','201510'
-- =============================================
CREATE PROCEDURE [dbo].[P_CalcPayCheck_정산수수료송금전체크_조회]
@점포코드		AS NVARCHAR(10)
, @업적년월		AS NVARCHAR(6)

AS
BEGIN

	SET NOCOUNT ON;
	 
	SELECT	AC.ACCYYMM
	,		CD.본부명
	,		CD.지사명	
	,		AC.CD_DIVISION

	,		AC.BR_PREPAY
		+	AC.BR_LASTPAY
		+	AC.BR_PAYTOTAL		AS BR_TOTAL
	
	,		AC.BR_PREPAY
	,		AC.BR_LASTPAY
	,		AC.BR_PAYTOTAL
	,		AC.FP_PAYTOTAL
	,		AC.FP_SENDTOTAL
	,		AC.SD_PAYTOTAL
	,		AC.BR_HOLDOFFAMT
	,		AC.BO_HOLDOFFAMT
	
	,		AC.BR_BALANCE
	,		AC.SD_BALANCE

	,		CASE WHEN AC.BR_PREPAY + AC.BR_LASTPAY + AC.BR_PAYTOTAL = 0
			THEN 0
			ELSE AC.SD_BALANCE / (AC.BR_PREPAY + AC.BR_LASTPAY + AC.BR_PAYTOTAL) * 100
			END					AS RATE_BALANCE

	,		AC.FP_SENDDATE
	,		AC.BR_SENDDATE

	,		AC.BR_ACCOUNTNUM
	,		AC.BR_DEPOSITOR
	,		AC.BR_BANKNM
	,		AC.ETC_REMARK

	,		ISNULL(CS.YN_CLOSE, 'F')	AS YN_CLOSE
	FROM	FI_PREMIUM_ACCOUNT_CHECK	AC
			INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) CD ON AC.CD_DIVISION = CD.점포코드
			--마감정보
			LEFT OUTER JOIN (
							SELECT	FI.ACCYYMM
							,		BR.지사		AS CD_DIVISION
							,		MAX(FI.YN_CLOSE)	AS YN_CLOSE
							FROM	FI_TRANSFER_CLOSE		FI
									LEFT OUTER JOIN 점포마스터	BR	ON	FI.CD_BRANCH = BR.점포코드
							WHERE	ACCYYMM =  @업적년월
							GROUP BY FI.ACCYYMM, BR.지사
							)			CS	ON	AC.ACCYYMM = CS.ACCYYMM AND AC.CD_DIVISION = CS.CD_DIVISION

	WHERE	AC.ACCYYMM = @업적년월

	ORDER BY CD.순서3

	
END

