-- =============================================
-- Author:		S.H.J
-- Create date: 2016.07.25
-- Description:	더존코드 조회
-- =============================================
CREATE PROCEDURE [dbo].[P_FPWithHoldingTheZoneCode_더존코드_조회]
@주민번호		AS NVARCHAR(13)
, @더존코드		AS NVARCHAR(13)
, @이름			AS NVARCHAR(50)
AS
BEGIN
	
	SET NOCOUNT ON;

    SELECT	DZ.NO_RES
	,		DZ.DZ_CODE
	,		DZ.NM_EMP

	,		'' as 엑셀

	FROM	IS_DZEMPCODE	DZ
			
	WHERE	DZ.NO_RES LIKE @주민번호 +'%'
	AND		DZ.DZ_CODE LIKE @더존코드 +'%'
	AND		DZ.NM_EMP LIKE @이름 +'%'

	ORDER BY DZ.DZ_CODE

END

