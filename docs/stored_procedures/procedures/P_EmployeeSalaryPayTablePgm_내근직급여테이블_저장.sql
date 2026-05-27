-- =============================================
-- Author:		S.H.J
-- Create date: 2016.04.20
-- Description:	내근직 급여 테이블 조회
-- =============================================
CREATE PROCEDURE [dbo].[P_EmployeeSalaryPayTablePgm_내근직급여테이블_저장]
@MOD					AS NVARCHAR(2)
,@APP_YYMM				AS	NVARCHAR(6)
,@CD_JOBRES				AS	NVARCHAR(10)

,@YN_USE				AS	NVARCHAR(1)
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

,@NO_REGIST				AS  NVARCHAR(10)

AS
BEGIN

	SET NOCOUNT ON;

	IF @MOD = 'IU'
		BEGIN
		IF EXISTS	(
							SELECT	1
							FROM	FI_EMPLOYEE_SALARY_TABLE
							WHERE	APP_YYMM = @APP_YYMM
							AND		CD_JOBRES = @CD_JOBRES
							)
				BEGIN
					UPDATE 	FI_EMPLOYEE_SALARY_TABLE
					SET		YN_USE			= @YN_USE

					,		BASE_SALARY		= @BASE_SALARY
					,		NOTAX_FOOD		= @NOTAX_FOOD
					,		NOTAX_CAR		= @NOTAX_CAR
					,		BONUS_AMT		= @BONUS_AMT
					,		PREPAY_AMT		= @PREPAY_AMT
					,		ETC_AMT			= @ETC_AMT
					,		PS_FOURINS1		= @PS_FOURINS1
					,		PS_FOURINS2		= @PS_FOURINS2
					,		PS_FOURINS3		= @PS_FOURINS3
					,		PS_FOURINS4		= @PS_FOURINS4
					,		TAX_INCOME		= @TAX_INCOME
					,		TAX_AREA		= @TAX_AREA
					,		TAX_RURAL		= @TAX_RURAL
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
					,		PAY_TOTAL		= @PAY_TOTAL
					,		PERS_TOTAL		= @PERS_TOTAL
					,		CORP_TOTAL		= @CORP_TOTAL
					,		DEDUCT_TOTAL	= @DEDUCT_TOTAL
					,		SALARY_AMOUNT	= @SALARY_AMOUNT

					,		ETC_REMARK		= @ETC_REMARK                                      

					,		NO_MODIFY		= @NO_REGIST  
					,		DT_MODIFY		= GETDATE()

					WHERE	APP_YYMM = @APP_YYMM
					AND		CD_JOBRES = @CD_JOBRES
					;
				END
		ELSE
				BEGIN
					--신규 등록
					INSERT INTO FI_EMPLOYEE_SALARY_TABLE
								(	APP_YYMM
								,	CD_JOBRES

								,	YN_USE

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
							
								,	NO_REGIST
								,	DT_REGIST
								,	NO_MODIFY
								,	DT_MODIFY
								)
						VALUES	(	@APP_YYMM
								,	@CD_JOBRES

								,	@YN_USE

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
			DELETE FROM FI_EMPLOYEE_SALARY_TABLE
			WHERE	APP_YYMM		= @APP_YYMM
					AND CD_JOBRES	= @CD_JOBRES
		END
END

