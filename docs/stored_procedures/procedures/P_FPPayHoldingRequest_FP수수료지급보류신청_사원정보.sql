-- =============================================
-- Author:		S.H.J
-- Create date: 2016.05.2
-- Description:	FP수수료지급보류신청_사원정보
-- =============================================
CREATE PROCEDURE [dbo].[P_FPPayHoldingRequest_FP수수료지급보류신청_사원정보]
 @NO_EMP			AS	NVARCHAR(10)
AS
BEGIN
	
	SET NOCOUNT ON;

   
	IF EXISTS	(
				SELECT	1
				FROM	사원마스터--HU_PERSON
				WHERE	사원코드 = @NO_EMP
				)
		SELECT	A.본부명 --RG.CD_DEPT		AS CD_REGION
		,		A.지사명 --DV.CD_DEPT		AS CD_DIVISION
		,		A.지점명 --BR.CD_DEPT		AS CD_BRANCH
		,		HU.점포코드	
		,		HU.사원명
		FROM	사원마스터					HU
				
				LEFT OUTER JOIN 점포마스터V A	ON HU.점포코드 = A.점포코드

		WHERE	사원코드 = @NO_EMP
	ELSE
		SELECT	''	AS 본사명
		,		''	AS 지사명
		,		''	AS 지점명
		,		''	AS 점포코드

		,		''	AS 사원명
		;
END

