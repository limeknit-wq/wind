-- =============================================
-- Author:		S.H.J
-- Create date: 2016.07.18
-- Description:	지사수수료 대비 FP송금액 
-- =============================================
CREATE PROCEDURE [dbo].[P_JisaPayContrastFPRemittance_지사수수료대비FP송금액]
@점포코드		AS NVARCHAR(10)
, @기준년월		AS NVARCHAR(6)

AS
BEGIN
	
	SET NOCOUNT ON;

	SELECT	DP.기준년월
	,		CD.본부명
	,		CD.지사명
	,		CD.지점명

	,		ISNULL(DP.지사수수료총액, 0)		AS 지사수수료총액
	,		ISNULL(DP.공제및경비, 0)		AS 공제및경비
	,		ISNULL(DP.지사실송금액, 0)		AS 지사실송금액

	,		ISNULL(AC.FP수수료송금액, 0)		AS FP수수료송금액
	,		ISNULL(AC.송금후잔액, 0)		AS 송금후잔액
	,		(CASE WHEN ISNULL(DP.지사실송금액, 0) = 0 THEN 0 ELSE ISNULL(AC.송금후잔액, 0) * 1.0 / ISNULL(DP.지사실송금액, 0) * 100 END) AS 입금비율
	
	FROM	(
			SELECT	ACCYYMM					AS 기준년월
			,		CD_BRANCH
					
			,		SUM(PREMIUM_TOTAL)		AS 지사수수료총액
			,		SUM(DEDUCT_AMT01
					+	DEDUCT_AMT02
					+	DEDUCT_AMT03
					+	DEDUCT_AMT04
					+	DEDUCT_AMT05
					+	DEDUCT_TAX)			AS 공제및경비
			,		SUM(SEND_AMOUNT)		AS 지사실송금액

			FROM	BR_DIVISION_PREMIUM_ACCOUNT
			WHERE	ACCYYMM = @기준년월
			AND		CD_COMPANY <> 'AAAA'
			GROUP BY ACCYYMM, CD_BRANCH
			)	DP
			LEFT OUTER JOIN (
							SELECT	ACCYYMM			
							,		CD_BRANCH
							,		SUM(SD_PAYTOTAL)	AS FP수수료송금액
							,		SUM(SD_BALANCE)		AS 송금후잔액
							FROM	FI_BR_PREMIUM_ACCOUNT_CHECK
							WHERE	ACCYYMM = @기준년월
							GROUP BY ACCYYMM, CD_BRANCH
							)			AC	ON	DP.기준년월 = AC.ACCYYMM AND DP.CD_BRANCH = AC.CD_BRANCH

			INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@기준년월) CD ON DP.CD_BRANCH = CD.점포코드
	

	WHERE	AC.ACCYYMM = @기준년월

	ORDER BY CD.순서3
  
END

