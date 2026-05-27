-- =============================================
-- Author:		S.H.J
-- Create date: 2017.01.05
-- Description:	FP수수료 계좌이체 요청(본사) 송금파일

-- EXEC P_PremiumAccountTransferRequest_계좌이체요청_송금파일 '201612','0000000001',''
-- =============================================
CREATE PROCEDURE [dbo].[P_PremiumAccountTransferRequest_계좌이체요청_송금파일]
 @업적년월			AS	VARCHAR(6)		 
,@점포코드			AS	VARCHAR(10)
,@송금상태			AS	VARCHAR(10)

AS
BEGIN
	
	SET NOCOUNT ON;

    --송금파일
	SELECT	PD.NO_EMP			AS 사원코드
	,		PD.NM_KORNAME		AS 사원명
	,		PD.BANKNAME			AS 입금은행
	,		PD.ACCOUNTNUM		AS 입금계좌번호
	--,		PD.TRANSFER_AMT		AS REALPAIDAMT
	--2015.09.23
	,		PD.PAY_AMOUNT		AS 입금액

	,		PD.NM_KORNAME
		+	'수수료'
		+	LEFT(CD.점포명_단축, 3)	AS 내통장
	,		'OOGA수수료'
		+	LEFT(CD.점포명_단축, 3)	AS 받는통장
	
	FROM	FI_FPPREMIUM_TRANSFER			PD
			INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드, @업적년월) CD ON PD.CD_DEPT = CD.점포코드

	WHERE	PD.ACCYYMM = @업적년월

	AND		PD.YN_SEND LIKE @송금상태 +'%'
		
	AND		ISNULL(PD.TRANSFER_AMT, 0) > 0	--실지급액 0원 이상
	
	ORDER BY CD.순서3, PD.NM_KORNAME

END

