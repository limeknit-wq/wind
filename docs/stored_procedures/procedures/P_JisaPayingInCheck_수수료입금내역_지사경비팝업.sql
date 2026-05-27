-- =============================================
-- Author:			S.H.J
-- Create date:	2017.02.22
-- Description:		

-- EXEC P_JisaPayingInCheck_수수료입금내역_지사경비팝업 '201701','0000000210'
-- =============================================
CREATE PROCEDURE [dbo].[P_JisaPayingInCheck_수수료입금내역_지사경비팝업]
@업적년월		AS VARCHAR(6)
, @점포코드		AS VARCHAR(10)
AS
BEGIN
	 
	SET NOCOUNT ON;

	declare @지급년월 as varchar(6)

	SET @지급년월 =  convert(varchar(6), dateadd(month, 1, convert(datetime, @업적년월 + '01', 112)), 112)
	
	--경비
	SELECT	CD_DIVISION,  sum(BRANCHEXPENSE) as 경비
	INTO		#TEMP_경비
	FROM		(
			         SELECT	 
			            (case when BR.지점합산여부 = 'T' then BR.직할점포코드 else BR.점포코드 end) AS CD_DIVISION
							,		isnull(FI.APP_AMOUNT,0)		AS BRANCHEXPENSE
							FROM	FI_EXPENSE_COST_APPLY		FI
									inner join F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) CD on FI.CD_COMPANY = cd.점포코드
									LEFT OUTER JOIN 점포마스터	BR	ON FI.CD_COMPANY = BR.점포코드	
							WHERE	LEFT(FI.APP_DATE, 6) = @지급년월
						 
							--AND		FI.PAYCHASU = 1
							--2016.02.23
							--AND		FI.PAYCHASU IN (1, 2) 
                       ) EEA
    GROUP BY CD_DIVISION				  
     
	-- 급여      

    SELECT	CD_DIVISION,    sum(BRANCHEXPENSE) as 급여
	INTO		#TEMP_급여
	FROM (
			        SELECT	(case when BR.지점합산여부 = 'T' then BR.직할점포코드 else BR.점포코드 end) AS CD_DIVISION 
					,			ISNULL(FI.PAY_TOTAL,0)+isnull(FI.CORP_TOTAL,0)	AS BRANCHEXPENSE
					FROM		FI_EMPLOYEE_SALARY_PAY_VER2											FI 
								inner join F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) CD on FI.CD_BRANCH = cd.점포코드
								LEFT OUTER JOIN 점포마스터													BR	ON FI.CD_BRANCH = BR.점포코드  
					WHERE	FI.PAY_YYMM = @지급년월
					AND		FI.CD_BRANCH NOT IN ('0000000001','0000000010')
					  ) FFA
	 GROUP BY CD_DIVISION
	 
	--최종
	SELECT  ISNULL(A.급여,0) AS 급여, ISNULL(B.경비,0) AS 경비
	FROM		#TEMP_급여				A
				FULL JOIN #TEMP_경비	B ON A.CD_DIVISION = B.CD_DIVISION	


END

