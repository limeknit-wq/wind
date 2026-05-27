-- =============================================
-- Author:	서정배
-- Create date: 2017.01.17
-- Description:	주식보관증 조회
-- =============================================
CREATE PROCEDURE [dbo].[P_StockClaimtag_주식보관증_조회]
@시작일자	AS VARCHAR(8)
, @종료일자	AS VARCHAR(8)
, @주주명	AS VARCHAR(30)

AS
BEGIN
	
	SET NOCOUNT ON;

	SELECT ST.REG_DATE
	      ,ST.SEQNO
		  ,ST.NO_EMP
		  ,ST.NM_KORNAME
		  ,ST.NO_RES
		  ,ST.ADDR
		  ,ST.STC_DANGA
		  ,ST.STC_QTY
		  ,ST.STC_AMOUNT
		  ,ST.NO_REGIST
		  ,ST.DT_REGIST
		  ,ST.NO_MODIFY
		  ,'' AS CAN_PRINT
	FROM   FI_STOCK_CLAIMTAG ST
	WHERE  REG_DATE BETWEEN @시작일자 AND @종료일자
	AND    NM_KORNAME LIKE '%' + @주주명 + '%'

END

