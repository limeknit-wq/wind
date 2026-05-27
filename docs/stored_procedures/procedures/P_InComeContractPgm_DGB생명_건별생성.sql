
/***************************************************************/
/*
-- 작성일	:	2016.04.27
-- 작성자	:	B.S.H
-- 설명		:	DGB생명 (ISR113) 지사수수료 - 증권번호건별 자료생성
		   
-- 변경이력	:	

-- PROC : EXEC [GaSysII]..[P_InComeContractPgm_DGB생명_건별생성] '201603', 'ADMIN'
-- Drop Proc [P_InComeContractPgm_DGB생명_건별생성]
*/
/***************************************************************/

CREATE PROC [dbo].[P_InComeContractPgm_DGB생명_건별생성]    
  @업적년월         VARCHAR(6),  
  @작업자	        VARCHAR(10)	
AS  
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;

DECLARE
 @보험사코드        VARCHAR(10),
 @성과지급율		NUMERIC(26,8),
 @사무수수료지급율	NUMERIC(26,8)

SET @보험사코드 = 'ISR113'

/***********************************************************************
            1.임시테이블 설정 (시작)
 ***********************************************************************/
 CREATE TABLE #계약정보(
  증권번호       VARCHAR(20) NOT NULL, 
  계약일자       VARCHAR(8),  
  계약자명       VARCHAR(60), 
  피보험자명     VARCHAR(60), 
  상품명         VARCHAR(200), 
  납입방법       VARCHAR(20), 
  보종코드       VARCHAR(20), 
  원보험료       NUMERIC(18,0) DEFAULT 0, 
  실보험료       NUMERIC(18,0) DEFAULT 0, 
  월납P          NUMERIC(18,0) DEFAULT 0, 	  
  월납환산P	     NUMERIC(18,0) DEFAULT 0,
  총환산P	     NUMERIC(18,0) DEFAULT 0
 )
 CREATE NONCLUSTERED INDEX BB_IDX on #계약정보(증권번호)

 CREATE TABLE #결과 (
 점포코드            VARCHAR(10),
 증권번호            VARCHAR(20) NOT NULL, 
 계약관리자          VARCHAR(10),   --FP코드
 계약구분정보        VARCHAR(20)  DEFAULT '',   --정상/환수/부활
 계약상세정보        VARCHAR(100) DEFAULT '',  --정상/환수/부활/실효후무효건환급…
 계약일자            VARCHAR(8),  
 계약자명            VARCHAR(60), 
 피보험자명          VARCHAR(60), 
 보종코드            VARCHAR(20) DEFAULT '', 
 상품명              VARCHAR(200), 
 납입방법            VARCHAR(20), 
 최종월도            VARCHAR(8),
 납입회차            INT DEFAULT 0,
 입금건수            INT DEFAULT 1,   --동양생명,흥국생명,메트라이프 -> 입금건수 반영, 나머지 원수사 = 1 설정 

 보험료대체여부      VARCHAR(1) DEFAULT 'N',    -- N:원장자료 사용, Y:계약마스터 [보험료]   대체
 환산성적대체여부    VARCHAR(1) DEFAULT 'N',    -- N:원장자료 사용, Y:계약마스터 [환산성적] 대체
 환수성적대체여부    VARCHAR(1) DEFAULT 'N',    -- N:원장자료 사용, Y:계약마스터 [환수성적] 대체
 부활성적대체여부    VARCHAR(1) DEFAULT 'N',    -- N:원장자료 사용, Y:계약마스터 [부활성적] 대체

 보험료              NUMERIC(18,0) DEFAULT 0, 
 환산성적            NUMERIC(18,0) DEFAULT 0, 
 환수성적            NUMERIC(18,0) DEFAULT 0, 
 부활성적            NUMERIC(18,0) DEFAULT 0, 

 비고                VARCHAR(100)             --원장이름(검증용)
)
CREATE NONCLUSTERED INDEX AA_IDX on #결과(증권번호, 납입회차, 계약구분정보, 계약상세정보)

 CREATE TABLE #지사수수료정산 (
 증권번호            VARCHAR(20) NOT NULL, 
 회차                INT DEFAULT 0,
 계약구분정보        VARCHAR(20)  DEFAULT '',   --정상/환수/부활
 계약상세정보        VARCHAR(100) DEFAULT '',  --정상/환수/부활/실효후무효건환급…

 성과지급율          NUMERIC(10,4) DEFAULT 0,
 수수료합계          NUMERIC(18,0) DEFAULT 0,  --원수사 -> MFS GA 지급하는 금액(성적 * 원수사 지급율)
 FP금액              NUMERIC(18,0) DEFAULT 0,
 FP지급율            NUMERIC(10,4) DEFAULT 0, 
 FP기준금액          NUMERIC(18,0) DEFAULT 0,  --MFS GA -> FP     지급하는 금액(성적 * MFS GA 지급율)
 FP기준지급율        NUMERIC(10,4) DEFAULT 0,  --MFS GA 지급율

 성과수수료          NUMERIC(18,0) DEFAULT 0, --S1008	[수수료] 성과
 모집유지수수료      NUMERIC(18,0) DEFAULT 0, --S1009	[수수료] 모집+유지
 기타수수료          NUMERIC(18,0) DEFAULT 0, --S1010	[수수료] 기타
 환수수수료          NUMERIC(18,0) DEFAULT 0, --S1012	[수수료] 환수 
 일반수수료          NUMERIC(18,0) DEFAULT 0, --S1011	[수수료] 일반
 일반성과수수료      NUMERIC(18,0) DEFAULT 0, --S1019	[수수료] 일반성과
 자동차수수료        NUMERIC(18,0) DEFAULT 0, --S1017	[수수료] 자동차
 자동차성과수수료    NUMERIC(18,0) DEFAULT 0, --S1018	[수수료] 자동차성과 

 점포코드            VARCHAR(10), 
 계약관리자          VARCHAR(10),   --FP코드
 계약일자            VARCHAR(8) ,  
 계약자명            VARCHAR(60), 
 피보험자명          VARCHAR(60), 
 보종코드            VARCHAR(20) DEFAULT '', 
 상품명              VARCHAR(200), 
 납입방법            VARCHAR(20), 
 최종월도            VARCHAR(8), 
 입금건수            INT DEFAULT 1,   --동양생명,흥국생명,메트라이프 -> 입금건수 반영, 나머지 원수사 = 1 설정 

 보험료              NUMERIC(18,0) DEFAULT 0, 
 환산성적            NUMERIC(18,0) DEFAULT 0, 
 환수성적            NUMERIC(18,0) DEFAULT 0, 
 부활성적            NUMERIC(18,0) DEFAULT 0, 

 비고                VARCHAR(100),             --원장이름(검증용)
 원증권번호          VARCHAR(20)
)
CREATE NONCLUSTERED INDEX AA_IDX on #지사수수료정산(증권번호, 회차, 계약구분정보, 계약상세정보)

CREATE TABLE #임시원장(
  증권번호       VARCHAR(20) NOT NULL, 
  회차           INT DEFAULT 0,
  계약구분정보   VARCHAR(20)  DEFAULT '',           
  계약상세정보   VARCHAR(100) DEFAULT '',
  보험료         NUMERIC(18,0) DEFAULT 0, 
  성적           NUMERIC(18,0) DEFAULT 0
)
CREATE NONCLUSTERED INDEX YY_IDX on #임시원장(증권번호, 회차, 계약구분정보, 계약상세정보)

CREATE TABLE #원장리스트(
  증권번호       VARCHAR(20) NOT NULL, 
  회차           INT DEFAULT 0,
  원장건수       INT DEFAULT 0,
  증권번호건수   INT DEFAULT 0,
  계약구분정보   VARCHAR(20)  DEFAULT '',            
  계약상세정보   VARCHAR(100) DEFAULT '',
  보험료최소값   NUMERIC(18,0) DEFAULT 0, 
  보험료최대값   NUMERIC(18,0) DEFAULT 0, 
  보험료합계     NUMERIC(18,0) DEFAULT 0,
  성적최소값     NUMERIC(18,0) DEFAULT 0, 
  성적최대값     NUMERIC(18,0) DEFAULT 0, 
  성적합계       NUMERIC(18,0) DEFAULT 0, 
  비고           VARCHAR(100) DEFAULT ''
)
CREATE NONCLUSTERED INDEX ZZ_IDX on #원장리스트(증권번호, 회차, 계약구분정보, 계약상세정보)
/***********************************************************************
            1.임시테이블 설정 (끝)
 ***********************************************************************/
 
BEGIN   


  /**********************************************************************************************************************
                            0.건별(증권번호) 수수료 합계 생성 작업 (시작)
   **********************************************************************************************************************/
  INSERT INTO #지사수수료정산(증권번호, 회차, 계약구분정보, 계약상세정보, 점포코드, 계약관리자, 
                              수수료합계, 성과지급율, FP금액, FP지급율, FP기준금액, FP기준지급율,
							  성과수수료, 모집유지수수료, 기타수수료, 환수수수료, 일반수수료, 원증권번호)
  SELECT A.증권번호, A.회차, 
		 MAX(A.계약구분정보) AS 계약구분정보, 
		 MAX(A.계약상세정보) AS 계약상세정보,
		 A.점포코드,
		 A.계약관리자, 
         		 
         ISNULL(SUM(A.금액), 0)  AS 금액, 
		 ISNULL(MAX(A.지급율),0) AS 성과지급율, 

         ISNULL(SUM(A.FP금액), 0)  AS FP금액, 
		 ISNULL(MAX(A.FP지급율),0) AS FP지급율, 
   	     
         ISNULL(SUM(A.FP기준금액), 0)  AS FP기준금액, 
		 ISNULL(MAX(A.FP기준지급율),0) AS FP기준지급율, 

		 ISNULL(SUM(CASE WHEN B.RPT_INITEMCD_TOT = 'S1008' THEN A.금액 ELSE 0 END), 0) AS 성과수수료,      --S1008	[수수료] 성과
   	     ISNULL(SUM(CASE WHEN B.RPT_INITEMCD_TOT = 'S1009' THEN A.금액 ELSE 0 END), 0) AS 모집유지수수료,  --S1009	[수수료] 모집+유지
		 ISNULL(SUM(CASE WHEN B.RPT_INITEMCD_TOT = 'S1010' THEN A.금액 ELSE 0 END), 0) AS 기타수수료,      --S1010	[수수료] 기타
   	     ISNULL(SUM(CASE WHEN B.RPT_INITEMCD_TOT = 'S1012' THEN A.금액 ELSE 0 END), 0) AS 환수수수료,      --S1012	[수수료] 환수
   	     ISNULL(SUM(CASE WHEN B.RPT_INITEMCD_TOT = 'S1011' THEN A.금액 ELSE 0 END), 0) AS 일반수수료,      --S1011	[수수료] 일반

		 A.증권번호 AS 원증권번호
    FROM Pay_DGB생명 A (NOLOCK) 
         INNER JOIN IS_INCOMEITEMCODE B (NOLOCK) ON A.항목구분코드 = B.INITEMGBCD AND A.항목코드 = B.INITEMCD AND B.ISRCORPCD = @보험사코드
	                                                AND B.USEYN  = 'T' --지사수수료 사용하는 항목만
											      --AND B.CALCYN = 'T' --자동 계산하는 수수료항목만   (※수기입력 항목은 F 이므로 해당 조건은 삭제함)
													AND ISNULL(B.RPT_INITEMCD_OUT,'') = 'A'   --A:수수료

		 LEFT OUTER JOIN IS_INCOMERESULT C (NOLOCK) ON C.ISRCORPCD = @보험사코드 AND C.INITEMGBCD = 'C01' AND C.INITEMCD = '112' AND C.CD_COMPANY = '0000000001' AND C.ACCYYMM = A.업적년월
		 LEFT OUTER JOIN IS_INCOMERESULT D (NOLOCK) ON D.ISRCORPCD = @보험사코드 AND D.INITEMGBCD = 'C01' AND D.INITEMCD = '114' AND D.CD_COMPANY = '0000000001' AND D.ACCYYMM = A.업적년월

   WHERE A.업적년월 = @업적년월
     AND A.항목구분코드 <> 'C01'
   GROUP BY A.증권번호, A.회차, A.점포코드, A.계약관리자	--, ISNULL(A.계약구분정보,''), ISNULL(A.계약상세정보,'')

  
   UPDATE A
   SET A.성과지급율 = B.CONTACTAMT + C.CONTACTAMT
   from #지사수수료정산 A
    left outer join IS_INCOMERESULT B  (NOLOCK) ON A.점포코드 = B.CD_COMPANY and B.ISRCORPCD = @보험사코드 and B.INITEMGBCD = 'C01' and B.INITEMCD = '112' and B.CD_COMPANY <> '0000000001' and B.ACCYYMM = @업적년월
	left outer join IS_INCOMERESULT C  (NOLOCK) ON A.점포코드 = C.CD_COMPANY and C.ISRCORPCD = @보험사코드 and C.INITEMGBCD = 'C01' and C.INITEMCD = '114' and C.CD_COMPANY <> '0000000001' and C.ACCYYMM = @업적년월
	where B.ACCYYMM IS NOT NULL
	and A.성과수수료 <> 0

  /**********************************************************************************************************************
                            0.건별(증권번호) 수수료 합계 생성 작업 (끝)
   **********************************************************************************************************************/
    
  /**********************************************************************************************************************
                                  1.건별(증권번호) DATA 생성 작업 (시작)
   **********************************************************************************************************************/
   --1.초회/유지 자료 생성
   INSERT #결과(점포코드, 증권번호, 계약관리자, 납입회차, 계약구분정보, 계약상세정보, 계약일자, 계약자명, 피보험자명, 상품명, 납입방법, 최종월도, 보험료, 환산성적, 비고)
   SELECT A.점포코드, 
          A.증권번호, 
		  A.계약관리자, 
		  A.회차, 
		  MAX(A.계약구분정보) AS 계약구분정보,
		  MAX(A.계약상세정보) AS 계약상세정보,
          MAX(A.계약일자)   AS 계약일자, 
          MAX(A.계약자명)   AS 계약자명, 
		  MAX(A.피보험자명) AS 피보험자명, 
		  MAX(A.상품명)     AS 상품명,
          MAX(A.납입방법)   AS 납입방법, 
		  MAX(A.최종월도)   AS 최종월도, 		  
  		  MAX(A.보험료)     AS 보험료, 
		  MAX(A.환산성적)   AS 환산성적,
		  MAX(A.비고)       AS 비고      --원장이름(검증용)
     FROM (
           SELECT 점포코드, 증권번호, ISNULL(계약관리자,'') AS 계약관리자,
		          ISNULL(계약구분정보,'')     AS 계약구분정보,  --C01(신규),C02(유지),C12(증액)
				  ISNULL(계약상세정보,'')     AS 계약상세정보,	--[없음 -> 계약상세정보 칼럼으로 대체]		    
		          LEFT(REPLACE(REPLACE(계약일,'/',''),'-',''),8) AS 계약일자, 
                  계약자명, 
				  피보험자명, 
				  상품명,
                  납입방법, 
				  ''       AS 최종월도, 
				  CONVERT(SMALLINT, 회차) AS 회차,
  	        	  ISNULL(합계보험료, 0)   AS 보험료,
				  ISNULL(환산보험료, 0)   AS 환산성적,
				  '신계약건별'            AS 비고
             FROM RAW_DGB생명_신계약건별 (NOLOCK)
            WHERE 업적년월 = @업적년월
			  AND ISNULL(계약구분정보,'') IN ('C01','C02','C12')  --C01(신규),C02(유지),C12(증액)	  
              AND 증권번호 NOT IN ('', '계', '합계')

		   UNION ALL
           SELECT 점포코드, 증권번호, ISNULL(계약관리자,'') AS 계약관리자,
		          ISNULL(계약구분정보,'')     AS 계약구분정보,  --C01(신규),C02(유지),C12(증액)
				  ISNULL(계약상세정보,'')     AS 계약상세정보,  --[계약상태명 -> 계약상세정보 칼럼으로 대체]   
		          LEFT(REPLACE(REPLACE(계약일자,'/',''),'-',''),8) AS 계약일자, 
                  ''             AS 계약자명, 
				  ''             AS 피보험자명, 
				  상품명,
                  납입주기명     AS 납입방법, 
				  최종납입년월   AS 최종월도, 
				  CONVERT(SMALLINT, 회차) AS 회차,
  	        	  ISNULL(합계보험료, 0)   AS 보험료,
				  ISNULL(최초환산성적, 0) AS 환산성적,
				  '비례'                  AS 비고
             FROM RAW_DGB생명_비례 (NOLOCK)
            WHERE 업적년월 = @업적년월
			  --AND ISNULL(계약구분정보,'') IN ('C01','C02','C12')  --C01(신규),C02(유지),C12(증액)
			  AND 증권번호 NOT IN ('', '계', '합계')
           ) A
     GROUP BY A.점포코드, A.증권번호, A.계약관리자, A.회차	--, A.계약구분정보	, A.계약상세정보


   --2.환수 자료 생성
   INSERT #결과(점포코드, 증권번호, 계약관리자, 납입회차, 계약구분정보, 계약상세정보, 계약일자, 계약자명, 피보험자명, 상품명, 납입방법, 최종월도, 보험료, 환수성적, 비고)
   SELECT A.점포코드, 
          A.증권번호, 
		  A.계약관리자, 
		  A.회차, 
		  MAX(A.계약구분정보) AS 계약구분정보,
		  MAX(A.계약상세정보) AS 계약상세정보,
          MAX(A.계약일자)   AS 계약일자, 
          MAX(A.계약자명)   AS 계약자명, 
		  MAX(A.피보험자명) AS 피보험자명, 
		  MAX(A.상품명)     AS 상품명,
          MAX(A.납입방법)   AS 납입방법, 
		  MAX(A.최종월도)   AS 최종월도,
  		  MAX(A.보험료)     AS 보험료, 
		  MAX(A.환수성적)   AS 환수성적,
		  MAX(A.비고)       AS 비고      --원장이름(검증용)
     FROM (
           SELECT 점포코드, 증권번호, ISNULL(계약관리자,'') AS 계약관리자, 
                  ISNULL(계약구분정보,'') AS 계약구분정보,   --C08(환수), C10(감액), C11(승환),C15(무효해지)
				  ISNULL(계약상세정보,'') AS 계약상세정보,   --[계약상태 -> 계약상세정보 칼럼으로 대체]	
		          LEFT(REPLACE(REPLACE(계약일자,'/',''),'-',''),8) AS 계약일자, 		          
                  ''             AS 계약자명, 
				  ''             AS 피보험자명, 
				  상품명,
                  납입주기명     AS 납입방법, 
				  최종납입년월   AS 최종월도, 
				  CONVERT(SMALLINT, 회차) AS 회차, 
				  ISNULL(합계보험료, 0)   AS 보험료,
				  ISNULL(환수환산성적, 0) AS 환수성적,
				  '환수'                  AS 비고
             FROM RAW_DGB생명_환수 (NOLOCK)
            WHERE 업적년월 = @업적년월	
			  AND ISNULL(계약구분정보,'') IN ('C08','C10','C11','C15')  --C08(환수), C10(감액), C11(승환),C15(무효해지)
              AND 증권번호 NOT IN ('', '계', '합계')

           ) A
     GROUP BY A.점포코드, A.증권번호, A.계약관리자, A.회차	--, A.계약구분정보, A.계약상세정보


   --3.부활 자료 생성
   INSERT #결과(점포코드, 증권번호, 계약관리자, 납입회차, 계약구분정보, 계약상세정보, 계약일자, 계약자명, 피보험자명, 상품명, 납입방법, 최종월도, 보험료, 부활성적, 비고)
   SELECT A.점포코드, 
          A.증권번호, 
		  A.계약관리자, 
		  A.회차, 
		  MAX(A.계약구분정보) AS 계약구분정보,
		  MAX(A.계약상세정보) AS 계약상세정보,
          MAX(A.계약일자)   AS 계약일자, 
          MAX(A.계약자명)   AS 계약자명, 
		  MAX(A.피보험자명) AS 피보험자명, 
		  MAX(A.상품명)     AS 상품명,
          MAX(A.납입방법)   AS 납입방법, 
		  MAX(A.최종월도)   AS 최종월도,
  		  MAX(A.보험료)     AS 보험료, 
		  MAX(부활성적)     AS 부활성적,
		  MAX(A.비고)       AS 비고      --원장이름(검증용)
     FROM (
           SELECT 점포코드, 증권번호, ISNULL(계약관리자,'') AS 계약관리자, 
                  ISNULL(계약구분정보,'') AS 계약구분정보,   --C09(부활)
				  ISNULL(계약상세정보,'') AS 계약상세정보,   --[계약상태 -> 계약상세정보 칼럼으로 대체]	
		          LEFT(REPLACE(REPLACE(계약일자,'/',''),'-',''),8) AS 계약일자, 		          
                  ''             AS 계약자명, 
				  ''             AS 피보험자명, 
				  상품명,
                  납입주기명     AS 납입방법, 
				  최종납입년월   AS 최종월도, 
				  CONVERT(SMALLINT, 회차) AS 회차, 
				  ISNULL(합계보험료, 0)   AS 보험료,
				  ISNULL(실효시환수P, 0)     AS 부활성적,
				  '부활'                  AS 비고
             FROM RAW_DGB생명_부활 (NOLOCK)
            WHERE 업적년월 = @업적년월	
			  AND ISNULL(계약구분정보,'') = 'C09'  --C09(부활)	  
              AND 증권번호 NOT IN ('', '계', '합계')
           ) A
     GROUP BY A.점포코드, A.증권번호, A.계약관리자, A.회차	--, A.계약구분정보, A.계약상세정보

  /**********************************************************************************************************************
                                  1.건별(증권번호) DATA 생성 작업 (끝)
   **********************************************************************************************************************/

 
  /**********************************************************************************************************************
                             2.건별(증권번호)에 대한 계약정보 조회/설정 (시작)

   보험료대체여부      VARCHAR(1) DEFAULT 'N',    -- N:원장자료 사용, Y:계약마스터 [보험료]   대체
   환산성적대체여부    VARCHAR(1) DEFAULT 'N',    -- N:원장자료 사용, Y:계약마스터 [환산성적] 대체
   환수성적대체여부    VARCHAR(1) DEFAULT 'N',    -- N:원장자료 사용, Y:계약마스터 [환수성적] 대체
   부활성적대체여부    VARCHAR(1) DEFAULT 'N',    -- N:원장자료 사용, Y:계약마스터 [부활성적] 대체

   --2016.05.09수정
   --1. 건별에서 불러온다. 2. 건별에 없을경우 보유계약에서 불러온다
   **********************************************************************************************************************/
  --1.계약정보 저장
  INSERT #계약정보(증권번호, 계약일자, 계약자명, 피보험자명, 상품명, 납입방법, 보종코드, 원보험료, 실보험료, 월납P, 월납환산P, 총환산P)
  SELECT A.증권번호, 
         B.계약일자, 
         ISNULL(B.계약자명, '')     AS 계약자명,
         ISNULL(B.주피보험자명, '') AS 피보험자명,
         ISNULL(B.상품명, '')       AS 상품명, 
         (CASE WHEN ISNULL(B.납입주기, '') = '' THEN '월납' ELSE B.납입주기 END) AS 납입방법,
		 ISNULL(B.보종코드, '')     AS 보종코드,
		 ISNULL(B.원보험료, 0)      AS 원보험료,
		 ISNULL(B.실보험료, 0)      AS 실보험료,
		 ISNULL(B.월납P, 0)         AS 월납P,
		 ISNULL(B.월납환산P, 0)     AS 월납환산P,
		 ISNULL(B.총환산P, 0)       AS 총환산P
    FROM #결과 A
	     INNER JOIN 계약마스터	B (NOLOCK)	ON	B.보험사코드 = @보험사코드 AND A.증권번호 = B.증권번호

  --2.계약정보 설정
  UPDATE A 
	 SET 계약일자   = (CASE WHEN A.계약일자   <> '' THEN A.계약일자   ELSE B.계약일자   END),
	     계약자명   = (CASE WHEN A.계약자명   <> '' THEN A.계약자명   ELSE B.계약자명   END),
	     피보험자명 = (CASE WHEN A.피보험자명 <> '' THEN A.피보험자명 ELSE B.피보험자명 END),
	     보종코드   = B.보종코드,
		 상품명     = (CASE WHEN A.상품명     <> '' THEN A.상품명     ELSE B.상품명     END),
		 납입방법   = (CASE WHEN A.납입방법   <> '' THEN A.납입방법   ELSE B.납입방법   END),
		 보험료     = (CASE WHEN A.보험료 <> 0 THEN A.보험료 ELSE B.원보험료 END),  --1. 건별에서 불러온다. 2. 건별에 없을경우 보유계약에서 불러온다
		 환산성적   = (CASE WHEN A.환산성적대체여부 = 'N' THEN A.환산성적 ELSE B.총환산P  END),
		 환수성적   = (CASE WHEN A.환수성적대체여부 = 'N' THEN A.환수성적 ELSE B.총환산P  END),
		 부활성적   = (CASE WHEN A.부활성적대체여부 = 'N' THEN A.부활성적 ELSE B.총환산P  END)
    FROM #결과 A
	     INNER JOIN #계약정보 B	ON A.증권번호 = B.증권번호
  /**********************************************************************************************************************
                             2.건별(증권번호)에 대한 계약정보 조회/설정 (끝)
   **********************************************************************************************************************/
    

	--1.계약정보 설정
  UPDATE A 
	 SET 계약일자       = B.계약일자,
		 계약자명       = B.계약자명,
		 피보험자명     = B.피보험자명,
		 보종코드       = B.보종코드,
		 상품명         = B.상품명,
		 납입방법       = B.납입방법,
		 최종월도       = B.최종월도,
		 보험료         = B.보험료,
		 환산성적       = B.환산성적,
		 환수성적       = B.환수성적,
		 부활성적       = B.부활성적,
		 비고           = B.비고
    FROM #지사수수료정산 A
	     INNER JOIN #결과 B ON A.증권번호 = B.증권번호 AND A.회차 = B.납입회차	-- AND A.계약구분정보 = B.계약구분정보AND A.계약상세정보 = B.계약상세정보  

  /**********************************************************************************************************************
    증번 앞 0 제거
	--MetLife GA : 사용하지 않음(※2019.01.23 백성흠)
   **********************************************************************************************************************/
    /*
	while 1=1 
	begin
		update a set a.증권번호 = substring(a.증권번호, 2, 100)
		from #지사수수료정산 a 
		where 증권번호 like '0%'
	
		if @@ROWCOUNT = 0  break
	end
	*/
	    
  /**********************************************************************************************************************
                                  4.실제 테이블 저장 (시작)
    -- Pay_증권번호별수수료
   **********************************************************************************************************************/
  --1.건별(증권번호) 삭제
  DELETE FROM Pay_증권번호별수수료 WHERE 업적년월 = @업적년월 AND 보험사코드 = @보험사코드;
  
  --2.저장
  INSERT INTO Pay_증권번호별수수료
        (업적년월,   점포코드,   보험사코드,     증권번호,   납입회차,   계약구분정보, 계약상세정보, FP코드, 계약일자, 계약자명, 피보험자명, 보종코드, 상품명, 
		 납입방법,   최종월도,   입금건수,       보험료,     환산성적,   환수성적,     부활성적, 
		 성과지급율, 성과수수료, 모집유지수수료, 기타수수료, 환수수수료, 일반수수료,   수수료합계, FP금액, FP기준금액,
		 비고,   --원장이름(검증용)
		 회사코드,   채널,       본부,           사업단,     지사,       지점,         팀,           점포코드01, 점포코드02, 점포코드03, 점포코드04, 
         원증권번호, 수정자, 등록자)
  SELECT @업적년월,    A.점포코드,   @보험사코드,      A.증권번호,   A.회차,   A.계약구분정보, A.계약상세정보, A.계약관리자 AS FP코드, A.계약일자, A.계약자명, A.피보험자명, A.보종코드, A.상품명, 
         A.납입방법,   A.최종월도,   A.입금건수,       
	     A.보험료,     A.환산성적,   A.환수성적,       A.부활성적, 
		 A.성과지급율, A.성과수수료, A.모집유지수수료, A.기타수수료, A.환수수수료, A.일반수수료, A.수수료합계, A.FP금액, A.FP기준금액,
		 A.비고,   --원장이름(검증용)
	     B.회사코드,   B.채널,       B.본부, B.사업단, B.지사,       B.지점,       B.팀,         B.점포코드01, B.점포코드02, B.점포코드03, B.점포코드04,  --해당년월 기준 조직 설정
	     A.원증권번호, @작업자, @작업자
    FROM #지사수수료정산 A
	     LEFT OUTER JOIN 사원점포변경이력 B (NOLOCK) ON A.계약관리자 = B.사원코드 AND (@업적년월 BETWEEN LEFT(B.시작년월,6) AND LEFT(B.종료년월,6))
  /**********************************************************************************************************************
                                  4.실제 테이블 저장 (끝)
   **********************************************************************************************************************/
  
END



