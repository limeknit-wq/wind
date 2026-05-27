-- =============================================
-- Author:		S.H.J
-- Create date: 2016.04.20
-- Description:	내근직 급여테이블 조회
-- =============================================
CREATE PROCEDURE [dbo].[P_EmployeeSalaryPayTablePgm_내근직급여테이블_조회]
@YN_USE			AS	NVARCHAR(1)
,@SAPP_YYMM			AS	NVARCHAR(6)
,@EAPP_YYMM			AS	NVARCHAR(6)

AS
BEGIN
	
	SET NOCOUNT ON;

    --내근직 급여 테이블
	SELECT	ST.APP_YYMM
	,		ST.CD_JOBRES

	,		ST.YN_USE

	,		ST.BASE_SALARY
	,		ST.NOTAX_FOOD
	,		ST.NOTAX_CAR
	,		ST.BONUS_AMT
	,		ST.PREPAY_AMT
	,		ST.ETC_AMT
	,		ST.PS_FOURINS1
	,		ST.PS_FOURINS2
	,		ST.PS_FOURINS3
	,		ST.PS_FOURINS4
	,		ST.TAX_INCOME
	,		ST.TAX_AREA
	,		ST.TAX_RURAL
	,		ST.RTNTAX_INCOME
	,		ST.RTNTAX_AREA
	,		ST.ETC_DEDUCT
	,		ST.CP_FOURINS1
	,		ST.CP_FOURINS2
	,		ST.CP_FOURINS3
	,		ST.CP_FOURINS4
	,		ST.CP_FOURINS5
	,		ST.RETIRE_FUND
	,		ST.ADD_DEDUCT
	,		ST.PAY_TOTAL
	,		ST.PERS_TOTAL
	,		ST.CORP_TOTAL
	,		ST.DEDUCT_TOTAL
	,		ST.SALARY_AMOUNT

	,		ST.ETC_REMARK

	FROM	FI_EMPLOYEE_SALARY_TABLE	ST
	
	WHERE	ST.APP_YYMM BETWEEN @SAPP_YYMM AND @EAPP_YYMM

	AND		CASE WHEN @YN_USE = '' OR @YN_USE = '%' THEN '1' ELSE ST.YN_USE END
		=	CASE WHEN @YN_USE = '' OR @YN_USE = '%' THEN '1' ELSE @YN_USE  END

	ORDER BY ST.APP_YYMM DESC

END

