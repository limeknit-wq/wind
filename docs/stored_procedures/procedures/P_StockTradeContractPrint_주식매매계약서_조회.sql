-- =============================================
-- Author:		S.H.J
-- Create date: 2017.01.10
-- Description:	주식매매계약서
-- =============================================
CREATE PROCEDURE [dbo].[P_StockTradeContractPrint_주식매매계약서_조회]
@시작일자	AS VARCHAR(8)
, @종료일자	AS VARCHAR(8)
, @매도인명	AS VARCHAR(30)
, @매수인명	AS VARCHAR(30)

AS
BEGIN
	
	SET NOCOUNT ON;

	SELECT  ST.REG_DATE
	,		ST.SEQNO

	,		ST.SEL_NO_EMP
	,		ST.SEL_NM_KORNAME
	,		ST.SEL_NO_RES
	,		ST.SEL_ADDR

	,		ST.BUY_NO_EMP
	,		ST.BUY_NM_KORNAME
	,		ST.BUY_NO_RES
	,		ST.BUY_ADDR

	,		ST.STC_DANGA
	,		ST.STC_QTY
	,		ST.STC_AMOUNT
	
	,		''				AS CAN_PRINT

    FROM    FI_STOCKTRADE_PRINT         ST

    WHERE   REG_DATE BETWEEN @시작일자 AND @종료일자

    AND     SEL_NM_KORNAME LIKE '%' + @매도인명 + '%'
    AND     BUY_NM_KORNAME LIKE '%' + @매수인명 + '%'

END

