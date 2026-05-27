-- =============================================
-- Author:		S.H.J
-- Create date:	2016.04.19	
-- Description:	FP입보 신청 엑셀 업로드시 사원정보 조회
-- =============================================
CREATE PROCEDURE [dbo].[P_FPSuretyInsurance_사원정보]
 @NO_EMP		AS	NVARCHAR(10)
--,@NO_RES		AS	NVARCHAR(20)
AS
BEGIN
	
	SET NOCOUNT ON;

		SELECT	OG.점포코드		
		,		OG.점포명		
		,		HP.사원코드
		,		HP.사원명
		,		HR.NM_CODE	AS 직책
		FROM	사원마스터	HP
				LEFT OUTER JOIN 점포마스터	OG	ON	HP.지점 = OG.점포코드
				LEFT OUTER JOIN	SY_HRCODE	HR	ON  HR.CL_CODE = 'IS10' and HR.CD_CODE = HP.직책코드

		WHERE	HP.사원코드 = LTRIM(RTRIM(@NO_EMP))


END

