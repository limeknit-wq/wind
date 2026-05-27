
/***************************************************************/
-- 작성일	:	2016.02.25
-- 작성자	:	B.S.H
-- 설명		:	원수사별 총소득 내역 조회 

-- 변경이력	:	
-- 참고사항	: IS_ACCCOMPANY -> 점포마스터, HU_PERSON -> 사원마스터

-- PROC : EXEC [GaSysII]..[P_InComeCalcPgm_지사수수료_총소득조회] '201510', '0000000001', 'ISR101'
-- Drop Proc P_InComeCalcPgm_지사수수료_총소득조회
/***************************************************************/

CREATE PROC [dbo].[P_InComeCalcPgm_지사수수료_총소득조회]    
 @업적년월		AS VARCHAR(6),
 @점포코드	    AS VARCHAR(10),
 @보험사코드	AS VARCHAR(10)
AS  
  
BEGIN    
SET QUOTED_IDENTIFIER ON    
SET NOCOUNT ON    

    --총소득 
	IF EXISTS(SELECT CD_COMPANY FROM IS_INCOMETOTAL  (NOLOCK) WHERE ACCYYMM = @업적년월 AND CD_COMPANY = @점포코드 AND ISRCORPCD = @보험사코드)
	BEGIN
	    SELECT  IC.ACCYYMM	   AS 업적년월,	        
			    IC.CD_COMPANY  AS 점포코드,			    
	            AC.점포명      AS 점포명,
	            IC.ISRCORPCD   AS 보험사코드,
	            IC.PAYTOTAL	   AS 지급총액,
				IC.INCOMEAMT   AS 소득금액,
				IC.RETURNAMT   AS 공제금액
	      FROM  IS_INCOMETOTAL IC (NOLOCK) 
	    		LEFT OUTER JOIN 점포마스터 AC (NOLOCK) ON IC.CD_COMPANY = AC.점포코드 
	     WHERE IC.ACCYYMM    = @업적년월
	       AND IC.CD_COMPANY = @점포코드
	       AND IC.ISRCORPCD  = @보험사코드
    END
	ELSE
	BEGIN
	     --DATA 존재하지 않으면 새롭게 생성함.		 
         SELECT @업적년월      AS 업적년월,	        
	    		점포코드       AS 점포코드,
	            점포명         AS 점포명,
	            @보험사코드    AS 보험사코드,
	            0	           AS 지급총액,
				0	           AS 소득금액,
				0	           AS 공제금액	            
		   FROM 점포마스터 (NOLOCK)          
		  WHERE 사용여부 = 'T' 		    
			AND	소득정산대상유무 = 'T'
			AND 점포코드 = @점포코드
    END
END

