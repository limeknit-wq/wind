-- =============================================
-- Author:		S.H.J
-- Create date: 2017.01.12
-- Description:	주식매매계약서 리포트
-- =============================================
CREATE PROCEDURE [dbo].[P_StockTradeContractPrint_주식매매계약서_리포트]
@작성일자	AS VARCHAR(8)
,@일련번호	AS INT

AS
BEGIN
	 
	SET NOCOUNT ON;
	 
	SELECT	SUBSTRING(ST.REG_DATE, 1, 4)	AS 년도		 
	,		SUBSTRING(ST.REG_DATE, 5, 2)	AS 월		 
	,		SUBSTRING(ST.REG_DATE, 7, 2)	AS 일자		 

	,		ST.SEL_NM_KORNAME				AS 매도인	
	,		ST.SEL_NO_RES					AS 매도인주민
	,		ST.SEL_ADDR						AS 매도인주소

	,		ST.BUY_NM_KORNAME				AS 매수인
	,		ST.BUY_NO_RES					AS 매수인주민
	,		ST.BUY_ADDR						AS 매수인주소	 

	,		ST.STC_DANGA					AS 한주당단가
	,		ST.STC_QTY						AS 주식수
	,		ST.STC_AMOUNT					AS 주식금액 
	,		dbo.UF_NUMTOKOR(ST.STC_AMOUNT)	AS 한글금액

	FROM	FI_STOCKTRADE_PRINT			ST
	--		LEFT OUTER JOIN 사원마스터	H1	ON	ST.SEL_NO_EMP = H1.사원코드

	WHERE	REG_DATE = @작성일자
	AND		SEQNO = @일련번호
END

