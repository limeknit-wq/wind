-- =============================================
-- Author:		S.H.J
-- Create date: 2017.01.06
-- Description:	지사운영경비요청 - 송금파일

-- EXEC P_JisaOperCostReqPgm_지사운영경비요청_송금파일 '','','',''
-- =============================================
CREATE PROCEDURE [dbo].[P_JisaOperCostReqPgm_지사운영경비요청_송금파일]
@점포코드		AS	VARCHAR(10)
,@시작일자		AS	VARCHAR(8)
,@종료일자		AS	VARCHAR(8)
,@APP_STATUS	AS	VARCHAR(10)

AS
BEGIN

	SET NOCOUNT ON;

	--송금파일용
	SELECT	A.PAYCHASU		AS 지급차수
	,		A.BANKNM		AS 은행명
	,		A.ACCOUNTNUM	AS 계좌번호
	,		A.APP_AMOUNT	AS 송금
	,		A.MEMO1			AS 송금계좌표시
	,		A.MEMO2			AS 입금계좌표시
	,		A.점포명		AS 지사
	FROM	(
			SELECT	FI.PAYCHASU
			,		FI.BANKNM
			,		FI.ACCOUNTNUM
			,		ISNULL(FI.APP_AMOUNT, 0)						AS APP_AMOUNT
			,		'지사경비(' + REPLACE(FI.DEPOSITOR, 'OOGA', '')	AS MEMO1		--송금계좌표시
			,		'OOGA지사경비'									AS MEMO2		--입금계좌표시

			,		CD.점포명								--지사
			,		FI.CD_COMPANY								--지사코드
			,		CD.순서3

			FROM	FI_EXPENSE_COST_APPLY			FI
					INNER JOIN F_ORG_TopDown_현시점(@점포코드) CD ON FI.CD_COMPANY = CD.점포코드
					
			WHERE	FI.APP_DATE BETWEEN @시작일자 AND @종료일자
			AND		FI.APP_STATUS LIKE @APP_STATUS +'%'

			)								A
			 
	WHERE	A.APP_AMOUNT <> 0

	ORDER BY A.순서3

END

