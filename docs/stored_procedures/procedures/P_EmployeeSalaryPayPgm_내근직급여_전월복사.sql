

CREATE PROC [dbo].[P_EmployeeSalaryPayPgm_내근직급여_전월복사]
/*========================================================*/
-- 작성일	:	2016.04.26
-- 작성자	:	S.H.J
-- 설명		:	내근직 급여 - 전월복사
-- 변경이력	:	
-- EXEC USP_EmployeeSalaryPayVer2_Batch02 '201402', 'ADMIN'
-- TRUNCATE TABLE FI_EMPLOYEE_SALARY_PAY_VER2
/*========================================================*/
 @PAY_YYMM			AS	NVARCHAR(6)

,@NO_REGIST			AS	NVARCHAR(20)
AS

BEGIN
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;

DECLARE @MESSAGE		AS  NVARCHAR(200)
,		@PRE_YYMM		AS	NVARCHAR(6)
;

	SET @PRE_YYMM = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -1, CONVERT(DATETIME, @PAY_YYMM + '01')), 112), 1, 6);

	--마감 여부 체크(조회할 수 없는 날짜)
	/*IF EXISTS	(
				SELECT	1
				FROM	FI_EMPLOYEE_SALARY_CLOSE
				WHERE	PAY_YYMM = @PAY_YYMM
				AND		CLOSE_YN = 'T'
				)
		BEGIN
			SET @MESSAGE = '이미 마감되어 자료를 생성하실 수 없습니다.';
			RAISERROR(@MESSAGE, 16, -1);
			RETURN;
		END
		*/
	--기존데이터 DELETE
	DELETE	
	FROM	FI_EMPLOYEE_SALARY_PAY_VER2 
	WHERE	PAY_YYMM = @PAY_YYMM
	;

	INSERT INTO	FI_EMPLOYEE_SALARY_PAY_VER2
			(	PAY_YYMM
			,	NO_EMP
			,	CD_BRANCH
			,	NM_KORNAME
			,	CD_JOBRES
			,	DT_COENT
			,	DT_RETIRE
			,	NO_RES

			,	BANK_NAME
			,	ACCOUNTNUM
			,	DEPOSITOR

			,	BASE_SALARY
			,	NOTAX_FOOD
			,	NOTAX_CAR
			,	BONUS_AMT
			,	PREPAY_AMT
			,	ETC_AMT
			,	PS_FOURINS1
			,	PS_FOURINS2
			,	PS_FOURINS3
			,	PS_FOURINS4
			,	TAX_INCOME
			,	TAX_AREA
			,	TAX_RURAL
			,	RTNTAX_INCOME
			,	RTNTAX_AREA
			,	ETC_DEDUCT
			,	CP_FOURINS1
			,	CP_FOURINS2
			,	CP_FOURINS3
			,	CP_FOURINS4
			,	CP_FOURINS5
			,	RETIRE_FUND
			,	ADD_DEDUCT
			,	PAY_TOTAL
			,	PERS_TOTAL
			,	CORP_TOTAL
			,	DEDUCT_TOTAL
			,	SALARY_AMOUNT
			,	ETC_REMARK
			,	YN_CONFIRM
			,	YN_SEND

			,	NO_REGIST
			,	DT_REGIST
			,	NO_MODIFY
			,	DT_MODIFY

			) 
	SELECT	@PAY_YYMM
	,		NO_EMP
	,		CD_BRANCH
	,		NM_KORNAME
	,		CD_JOBRES
	,		DT_COENT
	,		DT_RETIRE
	,		NO_RES
	,		BANK_NAME
	,		ACCOUNTNUM
	,		DEPOSITOR
	,		BASE_SALARY
	,		NOTAX_FOOD
	,		NOTAX_CAR
	,		BONUS_AMT
	,		PREPAY_AMT
	,		ETC_AMT
	,		PS_FOURINS1
	,		PS_FOURINS2
	,		PS_FOURINS3
	,		PS_FOURINS4
	,		TAX_INCOME
	,		TAX_AREA
	,		TAX_RURAL
	,		RTNTAX_INCOME
	,		RTNTAX_AREA
	,		ETC_DEDUCT
	,		CP_FOURINS1
	,		CP_FOURINS2
	,		CP_FOURINS3
	,		CP_FOURINS4
	,		CP_FOURINS5
	,		RETIRE_FUND
	,		ADD_DEDUCT
	,		PAY_TOTAL
	,		PERS_TOTAL
	,		CORP_TOTAL
	,		DEDUCT_TOTAL
	,		SALARY_AMOUNT
	,		ETC_REMARK
	,		''
	,		'F'
	
	,		@NO_REGIST
	,		GETDATE()
	,		@NO_REGIST
	,		GETDATE()
	
	FROM	FI_EMPLOYEE_SALARY_PAY_VER2
	WHERE	PAY_YYMM = @PRE_YYMM
	;

END

