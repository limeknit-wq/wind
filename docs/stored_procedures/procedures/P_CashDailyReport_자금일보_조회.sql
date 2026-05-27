-- =============================================
-- Author:		S.H.J
-- Create date: 2016.08.01
-- Description:	자금일보 조회

-- TAMS USP_CashDailyReport_Sel01 

-- exec [P_CashDailyReport_자금일보_조회] '0','20160801','20160801',N'',N'',N'',N'',N'',N''
-- =============================================
CREATE PROCEDURE [dbo].[P_CashDailyReport_자금일보_조회]
@TABINDEX		AS NVARCHAR(1)
, @시작일자		AS NVARCHAR(8)
, @종료일자		AS NVARCHAR(8)
, @내용			AS NVARCHAR(50)	
, @거래처		AS NVARCHAR(50)
, @비고			AS NVARCHAR(50)
, @수입			AS NVARCHAR(15)
, @지출			AS NVARCHAR(15)
, @항목			AS NVARCHAR(30)


AS
BEGIN
	
	SET NOCOUNT ON;

	IF @TABINDEX = '0'
		--자금일보
		SELECT	A.DT_ENTRY
		,		A.NM_ITEM
		,		A.NM_SUMMARY
		
		,		A.NM_CUSTOMER
		,		A.IM_AMOUNT
		,		A.EX_AMOUNT
		,		A.BIGO

		,		A.SEQNO
		,		A.CD_ACC_D
		,		A.CD_ACC_C

		,		'' AS 엑셀

		FROM	FI_CASH_DAILY A
		WHERE	A.DT_ENTRY BETWEEN @시작일자 AND @종료일자
		AND		A.NM_SUMMARY LIKE '%' + @내용 + '%'
		AND		A.NM_CUSTOMER LIKE '%' + @거래처 + '%'
		AND		A.BIGO LIKE '%' + @비고 + '%'
		AND		A.IM_AMOUNT LIKE @수입 + '%'
		AND		A.EX_AMOUNT LIKE @지출 + '%'
		AND		ISNULL(A.NM_ITEM, '') LIKE '%' + @항목 + '%'
		ORDER BY A.SEQNO
		;

	ELSE IF @TABINDEX = '1'
		--계좌별잔액
		SELECT	A.DT_ENTRY
		,		A.ACCOUNTNUM
		,		A.BANKNAME
		,		A.DEPOSIT_KIND
		,		A.PRE_BALANCE
		,		A.IM_AMOUNT
		,		A.EX_AMOUNT
		,		A.CUR_BALANCE

		,		'' AS 엑셀

		FROM	FI_BANKBOOK_BALANCE A
		WHERE	A.DT_ENTRY BETWEEN @시작일자 AND @종료일자
		AND		A.IM_AMOUNT LIKE @수입 + '%'
		AND		A.EX_AMOUNT LIKE @지출 + '%'
		ORDER BY A.ACCOUNTNUM
		;

	ELSE IF @TABINDEX = '2'
		--집행예정 및 미환수내역
		SELECT	A.DT_ENTRY
		,		A.NM_SUMMARY
		,		A.NM_CUSTOMER
		,		A.IM_EXPECT
		,		A.EX_EXPECT
		,		A.BIGO

		,		A.SEQNO	
		,		A.YN_FINISH
		,		'' AS 엑셀

		FROM	FI_BE_EXPECTED A
		WHERE	A.DT_ENTRY BETWEEN @시작일자 AND @종료일자
		AND		A.BIGO LIKE '%' + @비고 + '%'
		AND		A.IM_EXPECT LIKE @수입 + '%'
		AND		A.EX_EXPECT LIKE @지출 + '%'
		ORDER BY A.SEQNO
		;

	IF @TABINDEX = '3'
		--자금일보
		SELECT	A.NM_ITEM

		,		ISNULL(SUM(A.IM_AMOUNT), 0)		AS IM_AMOUNT
		,		ISNULL(SUM(A.EX_AMOUNT), 0)		AS EX_AMOUNT

		FROM	FI_CASH_DAILY A
		WHERE	A.DT_ENTRY BETWEEN @시작일자 AND @종료일자
		AND		A.NM_SUMMARY LIKE '%' + @내용 + '%'
		AND		A.NM_CUSTOMER LIKE '%' + @거래처 + '%'
		AND		A.BIGO LIKE '%' + @비고 + '%'
		AND		ISNULL(A.NM_ITEM, '') LIKE '%' + @항목 + '%'
		GROUP BY A.NM_ITEM
		;

END

