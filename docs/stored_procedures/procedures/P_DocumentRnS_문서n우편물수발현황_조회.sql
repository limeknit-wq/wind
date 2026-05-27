-- =============================================
-- Author:		S.H.J
-- Create date: 2016.05.03
-- Description:	문서&우편물 수발현황 조회
-- EXEC P_DocumentRnS_문서n우편물수발현황_조회 '0000000001','20150101','20151230'
-- =============================================
CREATE PROCEDURE [dbo].[P_DocumentRnS_문서n우편물수발현황_조회]
@점포코드		AS NVARCHAR(10)
,@FROM_DATE		AS NVARCHAR(8)
,@TO_DATE		AS NVARCHAR(8)

AS
BEGIN
	
	SET NOCOUNT ON;

    SELECT	a.CD_BRANCH, B.점포명, a.ISRCORP_NAME, a.RCV_DATE,a.DOC_NUMBER, a.DOC_CONTENT, a.ETC_BIGO, a.SEQNO
	
	FROM	ET_BRANCH_DOC_SENDING A INNER JOIN F_ORG_TopDown(@점포코드) B	ON A.CD_BRANCH = B.점포코드 
	
	WHERE a.RCV_DATE BETWEEN @FROM_DATE AND @TO_DATE
	
	ORDER BY a.SEQNO asc



END


