-- =============================================
-- Author:	서정배
-- Create date: 2017.01.17
-- Description:	주식매매계약서 리포트

-- exec P_StockClaimtag_주식보관증_리포트 '20170118','12'
-- =============================================
CREATE PROCEDURE [dbo].[P_StockClaimtag_주식보관증_리포트]
 @작성일자	AS VARCHAR(8)
,@일련번호	AS INT

AS
BEGIN
	 
	SET NOCOUNT ON;
	 
	SELECT	SUBSTRING(ST.REG_DATE, 1, 4)		AS 년도		 
	,		SUBSTRING(ST.REG_DATE, 5, 2)		AS 월		 
	,		SUBSTRING(ST.REG_DATE, 7, 2)		AS 일자	
	,		ST.REG_DATE							AS 발행일
	,		ST.NM_KORNAME						AS 성명
	,		ST.NO_RES							AS 주민번호
	,		ST.ADDR								AS 주소
	,		ST.STC_DANGA						AS 한주당단가
	,		ST.STC_QTY							AS 주식수
	--,		ST.STC_AMOUNT						AS 주식금액 
	--,		dbo.UF_NUMTOKOR(ST.STC_AMOUNT)		AS 한글금액


	FROM	FI_STOCK_CLAIMTAG			ST

	WHERE	REG_DATE	= @작성일자
	AND		SEQNO		= @일련번호

END

