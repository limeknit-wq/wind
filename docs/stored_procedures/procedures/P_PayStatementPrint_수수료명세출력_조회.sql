-- =============================================
-- Author:		S.H.J
-- Create date: 2016.08.03
-- Description:	수수료명세출력_조회

-- EXEC P_PayStatementPrint_수수료명세출력_조회 'L','0000000285','ISR101','201605','201605','C01' 
-- =============================================
CREATE PROCEDURE [dbo].[P_PayStatementPrint_수수료명세출력_조회]
@MOD			AS NVARCHAR(1)
,@점포코드		AS NVARCHAR(10)
,@보험사코드	AS NVARCHAR(10)
,@시작년월		AS NVARCHAR(6)
,@종료년월		AS NVARCHAR(6)

,@항목구분코드	AS NVARCHAR(10)
AS
BEGIN

	SET NOCOUNT ON; 
	IF @MOD = 'M' -- 총소득
	BEGIN
		SELECT  IC.ACCYYMM	   AS 업적년월,	        
			    IC.CD_COMPANY	AS 점포코드,			    
	            CD.점포명      AS 점포명,
	            IC.ISRCORPCD   AS 보험사코드,
	            IC.PAYTOTAL	   AS 지급총액,
				ISNULL(IC.INCOMEAMT,0)   AS 소득금액,
				ISNULL(IC.RETURNAMT,0)   AS 공제금액
	      FROM  IS_INCOMETOTAL								 IC (NOLOCK) 
				--LEFT OUTER JOIN 점포마스터			AC (NOLOCK)	ON    IC.CD_COMPANY = AC.점포코드
				INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@시작년월) CD			ON IC.CD_COMPANY = CD.점포코드
	    	--	 
	     WHERE IC.ACCYYMM     = @시작년월 --AND @종료년월  
	       --AND IC.CD_COMPANY = @점포코드
	       AND IC.ISRCORPCD  = @보험사코드

		ORDER BY CD.순서3
	END

	ELSE IF @MOD = 'L' -- 소득, 공제
	BEGIN
		SELECT  ROW_NUMBER() OVER (ORDER BY A.INITEMGBCD, A.INITEMCD) AS 일련번호,
				A.ACCYYMM       AS 업적년월,    
				A.CD_COMPANY    AS 점포코드,    
				A.ISRCORPCD     AS 보험사코드,    
				A.INITEMGBCD    AS 항목구분코드,    
				A.INITEMCD      AS 항목코드,    			
				(CASE WHEN ISNULL(B.INITEMNM,'') = '' THEN A.INITEMCD ELSE B.INITEMNM END) AS 항목명,  	        
				A.INCOMEAMT               AS 금액

	   FROM		IS_INCOMEDETAIL A (NOLOCK)
				INNER JOIN IS_INCOMEITEMCODE B (NOLOCK) ON A.ISRCORPCD = B.ISRCORPCD AND A.INITEMGBCD = B.INITEMGBCD AND A.INITEMCD = B.INITEMCD 
				                                                AND B.YN_RPT_INCOME = 'T' --지사수수료 명세서 출력여부
	  WHERE		A.ACCYYMM    = @시작년월
	    AND		A.CD_COMPANY = @점포코드
	    AND		A.ISRCORPCD  = @보험사코드
	    AND		A.INITEMGBCD = @항목구분코드    --소득(C02),지원(C03),공제(C04)
      ORDER BY	A.INITEMCD ASC
	END

	ELSE IF @MOD = 'R' -- 실적
	BEGIN
	  SELECT  ROW_NUMBER() OVER (ORDER BY A.INITEMGBCD, A.INITEMCD) AS 일련번호,
	        A.ACCYYMM             AS 업적년월,    
	        A.CD_COMPANY          AS 점포코드,    
	        A.ISRCORPCD           AS 보험사코드,    
	        A.INITEMGBCD          AS 항목구분코드,    
	        A.INITEMCD            AS 항목코드,    
			(CASE WHEN ISNULL(B.INITEMNM,'') = '' THEN A.INITEMCD ELSE B.INITEMNM END) AS 항목명,
	        ISNULL(A.CONTACTAMT,0)    AS 금액
	       	
	   FROM	IS_INCOMERESULT A (NOLOCK)
	        INNER JOIN IS_INCOMEITEMCODE B (NOLOCK) ON A.ISRCORPCD = B.ISRCORPCD AND A.INITEMGBCD = B.INITEMGBCD AND A.INITEMCD = B.INITEMCD
				                                            AND B.YN_RPT_INCOME = 'T' --지사수수료 명세서 출력여부
	  WHERE	A.ACCYYMM    = @시작년월   
	    AND	A.CD_COMPANY = @점포코드
	    AND	A.ISRCORPCD  = @보험사코드
	    AND	A.INITEMGBCD = 'C01'       --실적 (C01)
      ORDER BY A.INITEMCD ASC
	END
	




END

