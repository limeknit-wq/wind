-- =============================================
-- Author:		S.H.J
-- Create date: 2016.11.01
-- Description:	정산수수료송금전체크 - 송금파일
-- =============================================
CREATE PROCEDURE [dbo].[P_CalcPayCheck_정산수수료송금전체크_송금파일]
@업적년월		AS NVARCHAR(6)
,@점포코드		AS NVARCHAR(10)
 
AS
BEGIN
	 
	SET NOCOUNT ON;
	
	SELECT	PD.BR_BANKNM		AS 입금은행
	,		PD.BR_ACCOUNTNUM	AS 입금계좌번호
	,		PD.SD_BALANCE		AS 입금액

	,		'수수료잔액'
		+	LEFT(CD.지사명, 3)	AS 내통장
	,		'수수료'
		+	LEFT(CD.지사명, 3)	AS 받는통장

	,		CD.본부명			
	,		CD.지사명			
	
	
	FROM	FI_PREMIUM_ACCOUNT_CHECK		PD
			INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) CD	ON  PD.CD_DIVISION = CD.점포코드
			 
			 
	WHERE	PD.ACCYYMM = @업적년월

	AND		ISNULL(PD.SD_BALANCE, 0) > 0	--실지급액 0원 이상
	--AND		ISNULL(PD.BR_ACCOUNTNUM, '') <> ''
	
	ORDER BY CD.순서3

END

