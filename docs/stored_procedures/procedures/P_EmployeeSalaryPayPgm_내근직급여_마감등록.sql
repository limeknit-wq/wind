-- =============================================
-- Author:		S.H.J
-- Create date: 2016.04.20
-- Description:	내근직 급여 마감등록
-- =============================================
CREATE PROCEDURE [dbo].[P_EmployeeSalaryPayPgm_내근직급여_마감등록]
 @PAY_YYMM			AS	NVARCHAR(6)
,@NO_REGIST			AS	NVARCHAR(10)
AS
BEGIN

	SET NOCOUNT ON;


	IF EXISTS	(	
				SELECT	1
				FROM	FI_EMPLOYEE_SALARY_CLOSE
				WHERE	PAY_YYMM = @PAY_YYMM		
				)
	BEGIN
		UPDATE	FI_EMPLOYEE_SALARY_CLOSE
		SET		CLOSE_YN	= 'T'

		,		NO_MODIFY	= @NO_REGIST
		,		DT_MODIFY	= GETDATE()

		WHERE	PAY_YYMM = @PAY_YYMM
		;
	END
	ELSE
	BEGIN
		INSERT INTO FI_EMPLOYEE_SALARY_CLOSE
				(	PAY_YYMM
				,	CLOSE_YN

				,	NO_REGIST
				,	DT_REGIST
				,	NO_MODIFY
				,	DT_MODIFY
				)
		VALUES	(	@PAY_YYMM
				,	'T'

				,	@NO_REGIST
				,	GETDATE()
				,	@NO_REGIST
				,	GETDATE()
				)
		;
	END 

END

