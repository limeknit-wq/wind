-- =============================================
-- Author:		S.H.J
-- Create date: 2016.11.01
-- Description:	출석현황관리 - 해당조직 사원조회
-- =============================================
CREATE PROCEDURE [dbo].[P_SY_MySchedule_Admin_출석현황관리_조직별사원조회]
@점포코드		AS NVARCHAR(10)
 
AS
BEGIN
 
	SET NOCOUNT ON;
	
	SELECT	HM.사원코드
	,		HM.사원명
	,		HM.직책

	FROM	사원마스터V										HM WITH(NOLOCK)
			INNER JOIN F_ORG_TopDown_현시점(@점포코드)		CD ON HM.직상점포코드 = CD.점포코드
	
	WHERE	HM.퇴직여부 = 'F' 

 
END

