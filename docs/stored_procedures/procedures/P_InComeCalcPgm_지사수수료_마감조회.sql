
/***************************************************************/
-- 작성일	:	2016.02.25
-- 작성자	:	B.S.H
-- 설명		:	원수사/소속사코드별  마감 조회 

-- 변경이력	:	
-- 참고사항	: IS_ACCCOMPANY -> 점포마스터, HU_PERSON -> 사원마스터

-- PROC : EXEC [GaSysII]..[P_InComeCalcPgm_지사수수료_마감조회] '201510', '0000000001', 'ISR101'
-- Drop Proc P_InComeCalcPgm_지사수수료_마감조회
/***************************************************************/

CREATE PROC [dbo].[P_InComeCalcPgm_지사수수료_마감조회]    
 @업적년월		AS VARCHAR(6),
 @점포코드	    AS VARCHAR(10),
 @보험사코드	AS VARCHAR(10)
AS  
  
BEGIN    
SET QUOTED_IDENTIFIER ON    
SET NOCOUNT ON  

    --존재하지 않으면 기본값 저장(※2019.02.19 백성흠 추가)
   IF NOT EXISTS(SELECT 'X' FROM SY_마감관리_지사수수료_정산마감 WHERE 업적년월 = @업적년월 AND 보험사코드 = @보험사코드) 
   BEGIN
	  SELECT @업적년월 AS 업적년월, @보험사코드 AS 보험사코드, NM_CODE AS 보험사명, 
	         'F' AS 마감여부, '' AS 등록사원코드, '' AS 사원명, '' AS 등록일자
	    FROM SY_HRCODE (NOLOCK)
	   WHERE CD_CODE = @보험사코드 AND CL_CODE = 'IS01'
   END
   ELSE
   BEGIN
      --마감여부 조회
	  SELECT A.업적년월,A.보험사코드,B.NM_CODE 보험사명,A.수수료정산 AS 마감여부,A.등록사원코드,C.사원명, A.등록일자
	    FROM SY_마감관리_지사수수료_정산마감 A (NOLOCK)
	         INNER JOIN SY_HRCODE B  (NOLOCK)ON A.보험사코드 = B.CD_CODE AND B.CL_CODE='IS01'
	         LEFT OUTER JOIN 사원마스터 C  (NOLOCK)ON A.등록사원코드 = C.사원코드 
	   WHERE A.업적년월   = @업적년월
	     AND A.보험사코드 = @보험사코드
   END
END



