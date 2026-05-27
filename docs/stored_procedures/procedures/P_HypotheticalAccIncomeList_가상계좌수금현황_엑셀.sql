-- =============================================
-- Author:		S.H.J
-- Create date: 2016.09.30
-- Description:	가상계좌수금현황 업로드시 사원정보 조회
-- =============================================
CREATE PROCEDURE [dbo].[P_HypotheticalAccIncomeList_가상계좌수금현황_엑셀]
@보험사코드		AS NVARCHAR(10)

AS
BEGIN
	 
	SET NOCOUNT ON;

	SELECT	RA.사용인코드, RA.사원코드, HM.사원명, HM.점포명
	FROM	사원_사용인코드				RA 
			INNER JOIN 사원마스터V		HM	ON RA.사원코드 = HM.사원코드 
	WHERE	RA.보험사코드 = @보험사코드
 
	/*SELECT  *
	FROM	SY_HRCODE 
	WHERE	CL_CODE = 'HU108'
	AND		CD_CODE <> '*'
	;*/
END

