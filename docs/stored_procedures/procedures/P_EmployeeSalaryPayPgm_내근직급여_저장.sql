-- =============================================
-- Author:		S.H.J
-- Create date: 2016.04.19
-- Description:	내근직 급여 저장
-- =============================================
CREATE PROCEDURE [dbo].[P_EmployeeSalaryPayPgm_내근직급여_저장]
@MOD					AS	NVARCHAR(2)		
,@OVER_WRITE			AS	NVARCHAR(1)
,@PAY_YYMM				AS	NVARCHAR(6)
,@NO_EMP				AS	NVARCHAR(10)

,@CD_BRANCH				AS	NVARCHAR(10)
,@NM_KORNAME			AS	NVARCHAR(30)
,@CD_JOBRES				AS	NVARCHAR(10)
,@DT_COENT				AS	NVARCHAR(8)
,@DT_RETIRE				AS	NVARCHAR(8)
,@NO_RES				AS	NVARCHAR(13)
,@BANK_NAME				AS	NVARCHAR(20)
,@ACCOUNTNUM			AS	NVARCHAR(20)
,@DEPOSITOR				AS	NVARCHAR(30)
,@BASE_SALARY			AS	NUMERIC(18, 0)
,@NOTAX_FOOD			AS	NUMERIC(18, 0)
,@NOTAX_CAR				AS	NUMERIC(18, 0)
,@BONUS_AMT				AS	NUMERIC(18, 0)
,@PREPAY_AMT			AS	NUMERIC(18, 0)
,@ETC_AMT				AS	NUMERIC(18, 0)
,@PS_FOURINS1			AS	NUMERIC(18, 0)
,@PS_FOURINS2			AS	NUMERIC(18, 0)
,@PS_FOURINS3			AS	NUMERIC(18, 0)
,@PS_FOURINS4			AS	NUMERIC(18, 0)
,@TAX_INCOME			AS	NUMERIC(18, 0)
,@TAX_AREA				AS	NUMERIC(18, 0)
,@TAX_RURAL				AS	NUMERIC(18, 0)
,@RTNTAX_INCOME			AS	NUMERIC(18, 0)
,@RTNTAX_AREA			AS	NUMERIC(18, 0)
,@ETC_DEDUCT			AS	NUMERIC(18, 0)
,@CP_FOURINS1			AS	NUMERIC(18, 0)
,@CP_FOURINS2			AS	NUMERIC(18, 0)
,@CP_FOURINS3			AS	NUMERIC(18, 0)
,@CP_FOURINS4			AS	NUMERIC(18, 0)
,@CP_FOURINS5			AS	NUMERIC(18, 0)
,@RETIRE_FUND			AS	NUMERIC(18, 0)
,@ADD_DEDUCT			AS	NUMERIC(18, 0)
,@PAY_TOTAL				AS	NUMERIC(18, 0)
,@PERS_TOTAL			AS	NUMERIC(18, 0)
,@CORP_TOTAL			AS	NUMERIC(18, 0)
,@DEDUCT_TOTAL			AS	NUMERIC(18, 0)
,@SALARY_AMOUNT			AS	NUMERIC(18, 0)
,@ETC_REMARK			AS	NVARCHAR(100)
,@YN_CONFIRM			AS	NVARCHAR(10)
,@YN_SEND				AS	NVARCHAR(1)

,@NO_REGIST				AS  NVARCHAR(10)
AS

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

		--
		IF @MOD = 'IU'
			BEGIN
			IF EXISTS	(
						SELECT	1
						FROM	FI_EMPLOYEE_SALARY_PAY_VER2
						WHERE	PAY_YYMM = @PAY_YYMM
						AND		NO_EMP = @NO_EMP
						)
			BEGIN
				IF @OVER_WRITE = 'T'	--덮어쓰기 설정인 경우만
				BEGIN
					UPDATE 	FI_EMPLOYEE_SALARY_PAY_VER2
					SET		CD_BRANCH		= @CD_BRANCH
					,		NM_KORNAME		= @NM_KORNAME
					,		CD_JOBRES			= @CD_JOBRES
					,		DT_COENT			= @DT_COENT
					,		DT_RETIRE			= @DT_RETIRE
					,		NO_RES				= @NO_RES
					,		BANK_NAME			= @BANK_NAME
					,		ACCOUNTNUM		= @ACCOUNTNUM
					,		DEPOSITOR			= @DEPOSITOR
					,		BASE_SALARY		= @BASE_SALARY
					,		NOTAX_FOOD		= @NOTAX_FOOD
					,		NOTAX_CAR			= @NOTAX_CAR
					,		BONUS_AMT		= @BONUS_AMT
					,		PREPAY_AMT		= @PREPAY_AMT
					,		ETC_AMT			= @ETC_AMT
					,		PS_FOURINS1		= @PS_FOURINS1
					,		PS_FOURINS2		= @PS_FOURINS2
					,		PS_FOURINS3		= @PS_FOURINS3
					,		PS_FOURINS4		= @PS_FOURINS4
					,		TAX_INCOME		= @TAX_INCOME
					,		TAX_AREA			= @TAX_AREA
					,		TAX_RURAL			= @TAX_RURAL
					,		RTNTAX_INCOME	= @RTNTAX_INCOME
					,		RTNTAX_AREA		= @RTNTAX_AREA
					,		ETC_DEDUCT		= @ETC_DEDUCT
					,		CP_FOURINS1		= @CP_FOURINS1
					,		CP_FOURINS2		= @CP_FOURINS2
					,		CP_FOURINS3		= @CP_FOURINS3
					,		CP_FOURINS4		= @CP_FOURINS4
					,		CP_FOURINS5		= @CP_FOURINS5
					,		RETIRE_FUND		= @RETIRE_FUND
					,		ADD_DEDUCT		= @ADD_DEDUCT
					,		PAY_TOTAL			= @PAY_TOTAL
					,		PERS_TOTAL		= @PERS_TOTAL
					,		CORP_TOTAL		= @CORP_TOTAL
					,		DEDUCT_TOTAL	= @DEDUCT_TOTAL
					,		SALARY_AMOUNT	= @SALARY_AMOUNT
					,		ETC_REMARK		= @ETC_REMARK
					,		YN_CONFIRM		= @YN_CONFIRM
					,		YN_SEND			= @YN_SEND

					,		NO_MODIFY		= @NO_REGIST  
					,		DT_MODIFY		= GETDATE() 
					WHERE	PAY_YYMM = @PAY_YYMM
					AND		NO_EMP = @NO_EMP
					;
				END
			END
			ELSE
			BEGIN
				--신규 등록
				INSERT INTO FI_EMPLOYEE_SALARY_PAY_VER2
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
					VALUES	(	@PAY_YYMM
							,	@NO_EMP

							,	@CD_BRANCH
							,	@NM_KORNAME
							,	@CD_JOBRES
							,	@DT_COENT
							,	@DT_RETIRE
							,	@NO_RES
							,	@BANK_NAME
							,	@ACCOUNTNUM
							,	@DEPOSITOR
							,	@BASE_SALARY
							,	@NOTAX_FOOD
							,	@NOTAX_CAR
							,	@BONUS_AMT
							,	@PREPAY_AMT
							,	@ETC_AMT
							,	@PS_FOURINS1
							,	@PS_FOURINS2
							,	@PS_FOURINS3
							,	@PS_FOURINS4
							,	@TAX_INCOME
							,	@TAX_AREA
							,	@TAX_RURAL
							,	@RTNTAX_INCOME
							,	@RTNTAX_AREA
							,	@ETC_DEDUCT
							,	@CP_FOURINS1
							,	@CP_FOURINS2
							,	@CP_FOURINS3
							,	@CP_FOURINS4
							,	@CP_FOURINS5
							,	@RETIRE_FUND
							,	@ADD_DEDUCT
							,	@PAY_TOTAL
							,	@PERS_TOTAL
							,	@CORP_TOTAL
							,	@DEDUCT_TOTAL
							,	@SALARY_AMOUNT
							,	@ETC_REMARK
							,	@YN_CONFIRM
							,	@YN_SEND
						
							,	@NO_REGIST
							,	GETDATE()
							,	@NO_REGIST
							,	GETDATE()
							)
				;
			END
		END

	IF @MOD = 'D'
		BEGIN
			DELETE FROM FI_EMPLOYEE_SALARY_PAY_VER2
			WHERE	PAY_YYMM = @PAY_YYMM
			AND		NO_EMP = @NO_EMP
		END

END

