
/***************************************************************/
-- 작성일	:	2016.02.25
-- 작성자	:	B.S.H
-- 설명		:	원수사별 실적(성적) 내역 조회 

-- 변경이력	:	
-- 참고사항	: 

-- PROC : EXEC [GaSysII]..[P_InComeCalcPgm_지사수수료_실적조회] '201510', '0000000001', 'ISR101'
-- Drop Proc P_InComeCalcPgm_지사수수료_실적조회
/***************************************************************/

CREATE PROC [dbo].[P_InComeCalcPgm_지사수수료_실적조회]    
 @업적년월		AS NVARCHAR(6),
 @점포코드   	AS NVARCHAR(10),
 @보험사코드	AS NVARCHAR(10)
AS  
  
BEGIN    
SET QUOTED_IDENTIFIER ON    
SET NOCOUNT ON    
		
	--실적    
	SELECT  ROW_NUMBER() OVER (ORDER BY A.INITEMGBCD, A.INITEMCD) AS 일련번호,
	        A.ACCYYMM             AS 업적년월,    
	        A.CD_COMPANY          AS 점포코드,    
	        A.ISRCORPCD           AS 보험사코드,    
	        A.INITEMGBCD          AS 항목구분코드,    
	        A.INITEMCD            AS 항목코드,    
			(CASE WHEN ISNULL(B.INITEMNM,'') = '' THEN A.INITEMCD ELSE B.INITEMNM END) AS 항목명,
	        ISNULL(A.CONTACTAMT,0)    AS 금액,  
	        ISNULL(A.TEXT_VAL,'')     AS 문자,
			ISNULL(B.YN_CALC_BTN,'F') AS YN_CALC_BTN,  --지사수수료 정산버튼 활성화 여부 (T:활성, F:비활성)
			'1'                       AS 체크          --체크값 (1:기존자료, 나머지:신규로 생성된 자료)			
	   FROM	IS_INCOMERESULT A (NOLOCK)
	        LEFT OUTER JOIN IS_INCOMEITEMCODE B (NOLOCK) ON A.ISRCORPCD = B.ISRCORPCD AND A.INITEMGBCD = B.INITEMGBCD AND A.INITEMCD = B.INITEMCD
	  WHERE	A.ACCYYMM    = @업적년월   
	    AND	A.CD_COMPANY = @점포코드
	    AND	A.ISRCORPCD  = @보험사코드
	    AND	A.INITEMGBCD = 'C01'       --실적 (C01)
		AND B.USEYN = 'T'
      ORDER BY B.SORTNUM ASC
END

