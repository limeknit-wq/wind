-- =============================================
-- Author:		S.H.J
-- Create date: 2016.08.22
-- Description:	FP원천징수용 신고 현황 _인별 엑셀 조회

-- EXEC  P_FPWithHoldingReportCurr_FP원천징수용신고현황_인별_엑셀  
-- =============================================
CREATE PROCEDURE [dbo].[P_FPWithHoldingReportCurr_FP원천징수용신고현황_인별_엑셀]
 


AS
BEGIN

	SET NOCOUNT ON;



	SELECT	B.사원코드, B.사원명, A.NO_RES as 주민번호 , B.점포코드, B.점포명, A.DZ_CODE
	
	FROM	IS_DZEMPCODE			A
	LEFT OUTER JOIN 사원마스터v		B	ON  B.주민번호 = A.NO_RES

	
	 
 
END

