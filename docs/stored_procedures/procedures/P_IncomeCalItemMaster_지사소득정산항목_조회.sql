-- =============================================
-- Author:		S.H.J
-- Create date: 2016.06.10
-- Description:	지사소득정산항목등록 조회
-- =============================================
CREATE PROCEDURE [dbo].[P_IncomeCalItemMaster_지사소득정산항목_조회]
@ISRCORPCD		AS NVARCHAR(10)
,@INITEMGBCD	AS NVARCHAR(10)
,@INITEMGBNM	AS NVARCHAR(30)

AS
BEGIN

	SET NOCOUNT ON;

	SELECT	ISRCORPCD, INITEMGBCD, INITEMGBNM, SORTNUM, (case when USEYN = 'T' then 1 else 0 end) AS USEYN
	FROM	IS_INCOMEITEMGUBUN (NOLOCK)
	WHERE	ISRCORPCD LIKE  @ISRCORPCD +'%'
	AND		INITEMGBCD LIKE @INITEMGBCD +'%'
	AND		INITEMGBNM LIKE '%'+@INITEMGBNM+'%'

	ORDER BY ISRCORPCD, SORTNUM ASC	
    
END

