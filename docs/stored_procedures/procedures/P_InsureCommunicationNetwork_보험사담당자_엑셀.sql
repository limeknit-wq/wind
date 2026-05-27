-- =============================================
-- Author:		S.H.J
-- Create date: 2016.06.20
-- Description:	보험사 담당자 엑셀매칭
-- EXEC P_InsureCommunicationNetwork_보험사담당자_엑셀 '교보생명'
-- =============================================
CREATE PROCEDURE [dbo].[P_InsureCommunicationNetwork_보험사담당자_엑셀]


AS
BEGIN
	
	SET NOCOUNT ON;

	SELECT	CD_CODE	AS 보험사코드
	,		NM_CODE AS 보험사명
	FROM	SY_HRCODE
	WHERE	CL_CODE = 'IS01'
	--AND		NM_CODE = RTRIM(LTRIM(@보험사코드))
    
END

