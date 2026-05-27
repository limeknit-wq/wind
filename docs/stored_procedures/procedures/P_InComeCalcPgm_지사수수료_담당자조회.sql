
/***************************************************************/
-- 작성일	:	2017.03.06
-- 작성자	:	BSPARK
-- 설명		:	해당 원수사 정산 담당자 여부 체크

-- 변경이력	:	
-- 참고사항	: 
/***************************************************************/

CREATE PROC [dbo].[P_InComeCalcPgm_지사수수료_담당자조회]    
 @보험사코드	AS VARCHAR(10)
,@사원코드		AS VARCHAR(10)
AS  
  
BEGIN    
SET QUOTED_IDENTIFIER ON    
SET NOCOUNT ON  

	 IF NOT EXISTS(select *  from SY_보험사별업무담당자 where 보험사코드 = @보험사코드 and 사원코드 = @사원코드 and 담당업무 = '수수료정산담당자')
	 BEGIN
		 SELECT 'F' AS 수수료담당자여부
	 END
	 ELSE
	 BEGIN
		SELECT 'T' AS 수수료담당자여부
	 END


END



