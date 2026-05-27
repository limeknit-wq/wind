-- =============================================
-- Author:		S.H.J
-- Create date: 2016.09.09
-- Description:	수수료 명세서 리포트

-- EXEC P_PayStatementPrint_수수료명세출력_리포트 '201605','ISR101','0000000286'
-- =============================================
CREATE PROCEDURE [dbo].[P_PayStatementPrint_수수료명세출력_리포트_]
 @업적년월		AS NVARCHAR(6)
,@보험사코드	AS NVARCHAR(10)
,@점포코드		AS NVARCHAR(max)
 


AS
BEGIN
 
	SET NOCOUNT ON;

	--본문
	SELECT	IC.CD_COMPANY	AS 점포코드
		 
	FROM	IS_INCOMETOTAL			IC (NOLOCK) 
			INNER JOIN 점포마스터	CM (NOLOCK)  ON IC.CD_COMPANY = CM.점포코드

	WHERE	IC.CD_COMPANY IN (SELECT VAL1 FROM dbo.[FN_SPLIT](@점포코드,','))

	GROUP BY IC.CD_COMPANY,CM.순서3
	ORDER BY CM.순서3
	;
	
	--총소득
	SELECT  IC.ACCYYMM						AS 업적년월,	        
			IC.CD_COMPANY					AS 점포코드,			    
	        '<![CDATA['+CM.점포명+']]>'	AS 점포명,
			SY.NM_CODE+' 수수료명세서'		AS 보험사명,
	        IC.PAYTOTAL						AS 지급총액,
			ISNULL(IC.INCOMEAMT,0)			AS 소득금액,
			ISNULL(IC.RETURNAMT,0)			AS 공제금액

	 FROM	IS_INCOMETOTAL			IC (NOLOCK) 
			INNER JOIN 점포마스터	CM  (NOLOCK) ON IC.CD_COMPANY = CM.점포코드
			INNER JOIN SY_HRCODE	SY  (NOLOCK) ON SY.CL_CODE = 'IS01' AND IC.ISRCORPCD = SY.CD_CODE

	 WHERE	IC.ACCYYMM    = @업적년월
	 AND	IC.CD_COMPANY IN (SELECT VAL1 FROM dbo.[FN_SPLIT](@점포코드,','))
	 AND	IC.ISRCORPCD  = @보험사코드
	; 

	-- 실적

	 SELECT  
	        A.CD_COMPANY          AS 점포코드,    
			(CASE WHEN ISNULL(B.INITEMNM,'') = '' THEN A.INITEMCD ELSE '<![CDATA['+B.INITEMNM+']]>' END) AS 항목명,
	        ISNULL(A.CONTACTAMT,0)    AS 금액
	       	
	   FROM	IS_INCOMERESULT A (NOLOCK)
	        INNER JOIN IS_INCOMEITEMCODE B (NOLOCK) ON A.ISRCORPCD = B.ISRCORPCD AND A.INITEMGBCD = B.INITEMGBCD AND A.INITEMCD = B.INITEMCD
				                                            AND B.YN_RPT_INCOME = 'T' --지사수수료 명세서 출력여부
	  WHERE	A.ACCYYMM     =  @업적년월
	    AND	A.CD_COMPANY  IN (SELECT VAL1 FROM dbo.[FN_SPLIT](@점포코드,','))
	    AND	A.ISRCORPCD   =  @보험사코드
	    AND	A.INITEMGBCD = 'C01'       --실적 (C01)
      ORDER BY A.INITEMCD ASC
	;
	-- 소득
	SELECT  	A.CD_COMPANY    AS 점포코드,    		
				(CASE WHEN ISNULL(B.INITEMNM,'') = '' THEN A.INITEMCD ELSE '<![CDATA['+B.INITEMNM+']]>' END) AS 항목명,  	        
				A.INCOMEAMT               AS 금액

	   FROM		IS_INCOMEDETAIL A (NOLOCK)
				INNER JOIN IS_INCOMEITEMCODE B (NOLOCK) ON A.ISRCORPCD = B.ISRCORPCD AND A.INITEMGBCD = B.INITEMGBCD AND A.INITEMCD = B.INITEMCD 
				                                                AND B.YN_RPT_INCOME = 'T' --지사수수료 명세서 출력여부
	  WHERE		A.ACCYYMM    =  @업적년월
	    AND		A.CD_COMPANY IN (SELECT VAL1 FROM dbo.[FN_SPLIT](@점포코드,','))
	    AND		A.ISRCORPCD  =  @보험사코드
	    AND		A.INITEMGBCD = 'C02' 
      ORDER BY	A.INITEMCD ASC
	;

	-- 공제
	SELECT   	
				A.CD_COMPANY    AS 점포코드,    		
				(CASE WHEN ISNULL(B.INITEMNM,'') = '' THEN A.INITEMCD ELSE '<![CDATA['+B.INITEMNM+']]>' END) AS 항목명,  	        
				A.INCOMEAMT               AS 금액

	   FROM		IS_INCOMEDETAIL A (NOLOCK)
				INNER JOIN IS_INCOMEITEMCODE B (NOLOCK) ON A.ISRCORPCD = B.ISRCORPCD AND A.INITEMGBCD = B.INITEMGBCD AND A.INITEMCD = B.INITEMCD 
				                                                AND B.YN_RPT_INCOME = 'T' --지사수수료 명세서 출력여부
	  WHERE		A.ACCYYMM    =  @업적년월
	    AND		A.CD_COMPANY IN (SELECT VAL1 FROM dbo.[FN_SPLIT](@점포코드,','))
	    AND		A.ISRCORPCD  =  @보험사코드
	    AND		A.INITEMGBCD = 'C04'

      ORDER BY	A.INITEMCD ASC
	;
  
END

