-- =============================================
-- Author:		S.H.J
-- Create date: 2016.11.16
-- Description:	조직읽기권한 - 지사이하레벨 모두 불러오기

-- EXEC P_BoardModify_p03_지사이하레벨 '0000000180' 
-- =============================================
CREATE PROCEDURE [dbo].[P_BoardModify_p03_지사이하레벨]
@점포코드		AS NVARCHAR(10)

AS
BEGIN
	 
	SET NOCOUNT ON;
	
	SELECT	0 LVL,'' 점포코드,':: 없음 ::' 점포명, ''조직구분코드, 0 레벨,'T' 사용여부, 0 순서3
	
	UNION ALL
	
	SELECT	LVL, 점포코드
	,		점포명 
	,		조직구분코드, 레벨, 사용여부, 순서3
	FROM	F_ORG_TopDown_현시점(@점포코드)
	
	ORDER BY 순서3
	 

END

