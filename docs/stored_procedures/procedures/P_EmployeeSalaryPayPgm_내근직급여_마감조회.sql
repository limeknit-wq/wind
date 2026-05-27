-- =============================================
-- Author:		S.H.J
-- Create date: 2016.04.26
-- Description:	내근직 급여 마감조회
-- exec P_EmployeeSalaryPayPgm_내근직급여_마감조회 '201604'
-- =============================================
CREATE PROCEDURE [dbo].[P_EmployeeSalaryPayPgm_내근직급여_마감조회]
@PAY_YYMM			AS	NVARCHAR(6)
AS
BEGIN
	
	SET NOCOUNT ON;

    SELECT	PAY_YYMM, CLOSE_YN
	FROM	FI_EMPLOYEE_SALARY_CLOSE
	WHERE	PAY_YYMM = @PAY_YYMM
	--AND		CLOSE_YN = 'T'

END

