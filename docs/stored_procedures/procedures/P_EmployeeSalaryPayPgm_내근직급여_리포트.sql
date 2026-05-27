-- =============================================
-- Author:		S.H.J
-- Create date: 2016.11.25
-- Description:	내근직급여_리포트

-- exec [P_EmployeeSalaryPayPgm_내근직급여_리포트] '201609','201014'
-- =============================================
CREATE PROCEDURE [dbo].[P_EmployeeSalaryPayPgm_내근직급여_리포트]
@업적년월		AS NVARCHAR(6)
, @사원코드		AS NVARCHAR(10)

AS
BEGIN
	 
	SET NOCOUNT ON;
	
	--내근직 급여 Ver2
	SELECT	LEFT(BS.PAY_YYMM,4)+'년 '+RIGHT(BS.PAY_YYMM,2)+'월분 급여 명세서' AS 타이틀
	,		BS.NO_EMP			AS 사원코드
	,		BS.NM_KORNAME		AS 사원명
	,		''					AS 입사일자--HM.입사일자		
	,		HM.지점명			AS 소속조직명		
	,		HM.직책

	,		BS.BASE_SALARY		AS 기본급
	,		BS.BONUS_AMT		AS 상여
	,		BS.NOTAX_FOOD		AS 식대
	,		BS.NOTAX_CAR		AS 자가운전비

	,		BS.PS_FOURINS1		AS 국민연금
	,		BS.PS_FOURINS2		AS 건강보험
	,		BS.PS_FOURINS3		AS 장기요양보험
	,		BS.PS_FOURINS4		AS 고용보험
	,		BS.TAX_INCOME		AS 소득세
	,		BS.TAX_AREA			AS 지방소득세

	,		BS.RTNTAX_INCOME	AS 연말정산환급_소득세
	,		BS.RTNTAX_AREA		AS 연말정산환급_주민세
	
	,		BS.BASE_SALARY	
			+BS.BONUS_AMT	
			+BS.NOTAX_FOOD	
			+BS.NOTAX_CAR		AS 지급액계
	
	,		BS.PS_FOURINS1	
			+BS.PS_FOURINS2	
			+BS.PS_FOURINS3	
			+BS.PS_FOURINS4	
			+BS.TAX_INCOME	
			+BS.TAX_AREA			AS 공제액계


	,		(BS.BASE_SALARY+BS.BONUS_AMT+BS.NOTAX_FOOD+BS.NOTAX_CAR)
			- (BS.PS_FOURINS1+BS.PS_FOURINS2+BS.PS_FOURINS3 +BS.PS_FOURINS4+BS.TAX_INCOME+BS.TAX_AREA)	AS 차인지급액
	 
	FROM	FI_EMPLOYEE_SALARY_PAY_VER2			BS
			
			LEFT OUTER JOIN 사원마스터V			HM  ON BS.NO_EMP = HM.사원코드

	WHERE	BS.PAY_YYMM = @업적년월

	AND		BS.NO_EMP   = @사원코드
 
END

