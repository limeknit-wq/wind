-- =============================================
-- Author:		S.H.J
-- Create date:	2016.04.19	
-- Description:	FP입보 신청 엑셀 업로드시 사원정보 조회
-- =============================================
CREATE PROCEDURE [dbo].[P_FPSuretyInsurance_fp입보신청_엑셀]
 
AS
BEGIN
	
	SET NOCOUNT ON;

		SELECT	CASE WHEN ISNULL(OG.지점,'') = '' THEN OG.본부 ELSE OG.지점 END     AS 점포코드		
		,		CASE WHEN ISNULL(OG.지점명,'')='' THEN OG.본부명 ELSE OG.지점명 END AS 점포명	
		,		HP.사원코드
		,		HP.사원명
		,		HP.직책코드 AS 직책
		FROM	사원마스터V	HP
				LEFT OUTER JOIN 점포마스터V	OG	ON	HP.직상점포코드 = OG.점포코드
			 
		
END

