-- =============================================
-- Author:		S.H.J
-- Create date: 2016.05.02
-- Description:	FP수수료지급보류신청_마감조회
-- =============================================
CREATE PROCEDURE [dbo].[P_FPPayHoldingRequest_FP수수료지급보류신청_마감조회]
@ACCYYMM		AS	NVARCHAR(6)
,@CD_DEPT		AS	NVARCHAR(10)
AS
BEGIN
	
	SET NOCOUNT ON;

   IF EXISTS	(
						SELECT	1
						FROM	FAV5_ACCOUNT_CLOSE
						WHERE	ACCYYMM = @ACCYYMM
						AND		CD_BRANCH = @CD_DEPT
						)
				--마감여부
				SELECT  ISNULL(YN_CLOSE, 'F')	AS CLOSED
				,		ISNULL(YN_ROWDATA, 'F')	AS YN_ROWDATA
				FROM	FAV5_ACCOUNT_CLOSE
				WHERE	ACCYYMM = @ACCYYMM
				AND		CD_BRANCH = @CD_DEPT
				;
			ELSE
				SELECT	'F' AS CLOSED
				,		'F' AS YN_ROWDATA
END

