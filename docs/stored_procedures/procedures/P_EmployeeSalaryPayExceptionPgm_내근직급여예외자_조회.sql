-- =============================================
-- Author:		S.H.J
-- Create date: 2016.04.21
-- Description:	내근직 급여 예외처리

-- exec [P_EmployeeSalaryPayExceptionPgm_내근직급여예외자_조회] 'M','0000000001','201604',''
-- =============================================
CREATE PROCEDURE [dbo].[P_EmployeeSalaryPayExceptionPgm_내근직급여예외자_조회]
@MOD				AS	NVARCHAR(2)
,@CD_DEPT			AS	NVARCHAR(10)
,@SPAY_YYMM			AS	NVARCHAR(6)
,@YN_SEND			AS	NVARCHAR(6)


AS
BEGIN

	SET NOCOUNT ON;

	IF @MOD = 'M'
		BEGIN
			--내근직 급여 Ver2
			SELECT
					B.순서2
			,		BS.PAY_YYMM
			,		BS.NO_EMP

			,		BS.CD_BRANCH
			,		B.본부명
			,		B.지사명
			,		B.지점명
			,		BS.NM_KORNAME
			,		BS.CD_JOBRES
			,		BS.DT_COENT
			,		BS.DT_RETIRE
			,		BS.NO_RES
			,		BS.BANK_NAME
			,		BS.ACCOUNTNUM
			,		BS.DEPOSITOR
			,		BS.BASE_SALARY
			,		BS.NOTAX_FOOD
			,		BS.NOTAX_CAR
			,		BS.BONUS_AMT
			,		BS.PREPAY_AMT
			,		BS.ETC_AMT
			,		BS.PS_FOURINS1
			,		BS.PS_FOURINS2
			,		BS.PS_FOURINS3
			,		BS.PS_FOURINS4
			,		BS.TAX_INCOME
			,		BS.TAX_AREA
			,		BS.TAX_RURAL
			,		BS.RTNTAX_INCOME
			,		BS.RTNTAX_AREA
			,		BS.ETC_DEDUCT
			,		BS.CP_FOURINS1
			,		BS.CP_FOURINS2
			,		BS.CP_FOURINS3
			,		BS.CP_FOURINS4
			,		BS.CP_FOURINS5
			,		BS.RETIRE_FUND
			,		BS.ADD_DEDUCT
			,		BS.PAY_TOTAL
			,		BS.PERS_TOTAL
			,		BS.CORP_TOTAL
			,		BS.DEDUCT_TOTAL
			,		BS.RETIRE_FUND + BS.PAY_TOTAL +	BS.CORP_TOTAL	AS BR_DEDUCT_TOTAL
			,		BS.SALARY_AMOUNT
			,		BS.ETC_REMARK
			,		BS.YN_CONFIRM
			,		BS.YN_SEND

			,		(case when SC.CLOSE_YN = 'T' then 1 else 0 end) AS YN_CLOSE 
			,		'0'							AS YN_TARGET -- T:1, F:0

			FROM	FI_EMPLOYEE_SALARY_PAY_VER2			BS
					INNER JOIN	F_ORG_TopDown(@CD_DEPT) A	ON BS.CD_BRANCH = A.점포코드
					LEFT OUTER JOIN FI_EMPLOYEE_SALARY_CLOSE	SC	ON	BS.PAY_YYMM = SC.PAY_YYMM
					LEFT OUTER JOIN	점포마스터V	B ON BS.CD_BRANCH = B.점포코드

			WHERE	BS.PAY_YYMM = @SPAY_YYMM
			AND		CASE WHEN @YN_SEND = '' OR @YN_SEND = '%' THEN '1' ELSE ISNULL(BS.YN_SEND, 'F') END
				=	CASE WHEN @YN_SEND = '' OR @YN_SEND = '%' THEN '1' ELSE @YN_SEND END

			ORDER BY B.순서2, BS.PAY_YYMM DESC
			;
		END
	
	IF @MOD = 'ET'
		BEGIN
			--내근직 급여 예외자
			SELECT	
					ET.NO_EMP

			,		ET.CD_BRANCH
			,		B.본부명
			,		B.지사명
			,		B.지점명	
			,		ET.NM_KORNAME
			,		ET.CD_JOBRES
			,		ET.DT_COENT
			,		ET.DT_RETIRE
			,		ET.NO_RES
			,		ET.BANK_NAME
			,		ET.ACCOUNTNUM
			,		ET.DEPOSITOR
			,		ET.BASE_SALARY
			,		ET.NOTAX_FOOD
			,		ET.NOTAX_CAR
			,		ET.BONUS_AMT
			,		ET.PREPAY_AMT
			,		ET.ETC_AMT
			,		ET.PS_FOURINS1
			,		ET.PS_FOURINS2
			,		ET.PS_FOURINS3
			,		ET.PS_FOURINS4
			,		ET.TAX_INCOME
			,		ET.TAX_AREA
			,		ET.TAX_RURAL
			,		ET.RTNTAX_INCOME
			,		ET.RTNTAX_AREA
			,		ET.ETC_DEDUCT
			,		ET.CP_FOURINS1
			,		ET.CP_FOURINS2
			,		ET.CP_FOURINS3
			,		ET.CP_FOURINS4
			,		ET.CP_FOURINS5
			,		ET.RETIRE_FUND
			,		ET.ADD_DEDUCT
			,		ET.PAY_TOTAL
			,		ET.PERS_TOTAL
			,		ET.CORP_TOTAL
			,		ET.DEDUCT_TOTAL
			,		ET.RETIRE_FUND + ET.PAY_TOTAL +	ET.CORP_TOTAL	AS BR_DEDUCT_TOTAL
			,		ET.SALARY_AMOUNT
			,		ET.ETC_REMARK

			,		'0'							AS YN_TARGET -- T:1, F:0

			FROM	FI_EMPLOYEE_SALARY_EXCEPTION		ET
					INNER JOIN	F_ORG_TopDown(@CD_DEPT) A	ON ET.CD_BRANCH = A.점포코드
					LEFT OUTER JOIN	점포마스터V	B ON ET.CD_BRANCH = B.점포코드

			ORDER BY B.순서2, ET.NO_EMP desc
			;
		END

END

