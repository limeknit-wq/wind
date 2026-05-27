

CREATE PROC [dbo].[P_EmployeeSalaryPayPgm_내근직급여_송금파일]
/*========================================================*/
-- 작성일	:	2016.04.26
-- 작성자	:	S.H.J
-- 설명		:	내근직 급여 - 송금파일 
-- 변경이력	:	
-- EXEC [P_EmployeeSalaryPayPgm_내근직급여_송금파일] '0000000001', '201701', ''
-- select * from FI_EMPLOYEE_SALARY_PAY_VER2
/*========================================================*/
 @CD_DEPT			AS	VARCHAR(10)
,@PAY_YYMM			AS	VARCHAR(6)
,@YN_SEND			AS	VARCHAR(1)
,@YN_CONFIRM		AS	VARCHAR(1)
AS

BEGIN

SET NOCOUNT ON
 
	--송금파일
	SELECT	PD.NO_EMP
	,		PD.NM_KORNAME
	,		PD.BANK_NAME
	,		PD.ACCOUNTNUM

	,		PD.SALARY_AMOUNT	AS REALPAIDAMT

	,		LEFT(PD.NM_KORNAME + '급여'+ A.점포명, 9)	AS MY_ACC
	,		LEFT('급여' + A.점포명, 9)				AS U_ACC
	
	FROM	FI_EMPLOYEE_SALARY_PAY_VER2			PD
			--LEFT OUTER JOIN 사원마스터			HU	ON	PD.NO_EMP = HU.사원코드 
			INNER JOIN	F_ORG_TopDown_과거시점조직연동(@CD_DEPT,@PAY_YYMM) A	ON PD.CD_BRANCH = A.점포코드

	WHERE	PD.PAY_YYMM = @PAY_YYMM	

	AND		ISNULL(PD.YN_SEND, 'F') LIKE @YN_SEND +'%'
	AND		ISNULL(PD.YN_CONFIRM, 'F') LIKE @YN_CONFIRM +'%'

	
	ORDER BY A.순서1, PD.NM_KORNAME
	;

END

