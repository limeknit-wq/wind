-- =============================================
-- Author:		S.H.J
-- Create date: 2016.06.10
-- Description:	지사소득정산항목등록 조회

--exec [P_IncomeCalItemMaster_지사소득정산항목_상세] 'isr101','c01'
-- =============================================
CREATE PROCEDURE [dbo].[P_IncomeCalItemMaster_지사소득정산항목_상세]
@ISRCORPCD		AS NVARCHAR(10)
,@INITEMGBCD	AS NVARCHAR(10)
,@INITEMGBNM	AS NVARCHAR(30)

AS
BEGIN

	SET NOCOUNT ON;

	SELECT	ISRCORPCD, INITEMGBCD, INITEMCD, INITEMNM, SORTNUM, (case when USEYN = 'T' then 1 else 0 end) AS USEYN
			, (case when YN_FPTARGET = 'T' then 1 else 0 end) AS YN_FPTARGET
			, (case when YN_INCOMESUM = 'T' then 1 else 0 end) AS YN_INCOMESUM
			, (case when YN_RETURNSUM = 'T' then 1 else 0 end) AS YN_RETURNSUM
			, (case when YN_RATE = 'T' then 1 else 0 end) AS YN_RATE
			, (case when YN_CALC_BTN = 'T' then 1 else 0 end) AS YN_CALC_BTN
			, CALCNUM
			, (case when CALCYN = 'T' then 1 else 0 end) AS CALCYN
			, (case when YN_INCOMESUM_COMP = 'T' then 1 else 0 end) AS YN_INCOMESUM_COMP
			, (case when YN_INCOMESUM_JISA = 'T' then 1 else 0 end) AS YN_INCOMESUM_JISA
			, BIGO, CSDBFAF
			, RPT_INITEMCD_DTL
			, RPT_INITEMCD_TOT
			, RPT_INITEMCD_OUT
			, FP_INITEMCD
			, case when INITEMCD like '5%' then  '0' else INITEMCD  end as INITEMNO
	        , ISNULL(FP_RATE,0) AS FP_RATE
	FROM	IS_INCOMEITEMCODE (NOLOCK)
	
	WHERE	ISRCORPCD = @ISRCORPCD
	AND		INITEMGBCD = @INITEMGBCD

	ORDER BY SORTNUM ASC	
    
END

