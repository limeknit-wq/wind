

/***************************************************************/
/*
-- 작성일	:	2016.06.28
-- 작성자	:	B.S.H
-- 설명		:	한화생명(ISR107)  FP건별 (계약상태, 환산, 부활, 환수환산성적) 계산 공통
                
-- 변경이력	:	

-- 참고사항
   --1. FP건별 자료를 위한 계산이므로 점포별 계산 및 이력은 하지 않는다.(※회사 전체 일괄계산만 적용)

-- 기존 PROC : EXEC	[K-TMAS]..[USP_FAPremiumLongShortInsDataV5_ISR107_ROWDATA] '201510'	,'','',''	,'','','',''		,'1','ADMIN'

-- PROC : EXEC [GaSysII]..[P_InComeCalcPgm_한화생명_FP건별_기초자료] '201603', '0000000001', 'BATCH', 'JISA',    'C01', '501', 'ADMIN'  --지사용
-- PROC : EXEC [GaSysII]..[P_InComeCalcPgm_한화생명_FP건별_기초자료] '201603', '0000000001', 'BATCH', 'COMPANY', 'C01', '501', 'ADMIN'  --회사용

-- Drop Proc [P_InComeCalcPgm_한화생명_FP건별_기초자료]
*/
/***************************************************************/

CREATE PROC [dbo].[P_InComeCalcPgm_한화생명_FP건별_기초자료]    
  @업적년월         VARCHAR(6),
  @점포코드         VARCHAR(10),
  @작업구분         VARCHAR(10),  --BATCH(일괄작업) / INDIVIDUAL(개별작업) / SPECIAL(특정수수료항목)
  @작업내용         VARCHAR(10),  --JISA(지사) / COMPANY(회사)
  @작업항목구분코드	VARCHAR(10),  --항목구분코드별 작업시 / 특정수수료항목계산(SPECIAL) (입력값: 항목구분코드 = C01)
  @작업항목코드	    VARCHAR(10),  --특정수수료항목계산:SPECIAL 일때만 사용 (입력값: 항목코드 = 501, 502, 503)  
  @작업자	        VARCHAR(10)	
AS  
SET QUOTED_IDENTIFIER ON    
SET NOCOUNT ON   

DECLARE
 @보험사코드              VARCHAR(10)

SET @보험사코드 = 'ISR107'

/***********************************************************************
            1.임시테이블 설정 (시작)
 ***********************************************************************/
CREATE TABLE #결과(
 점포코드            VARCHAR(10),
 항목구분코드        VARCHAR(10), 
 항목코드            VARCHAR(10),
 증권번호            VARCHAR(20),
 회차                INT DEFAULT 0,
 계약관리자          VARCHAR(10),
 계약구분정보        VARCHAR(20),
 계약상세정보        VARCHAR(100),
 금액                NUMERIC(18,0) DEFAULT 0,
 비고                VARCHAR(100)              --원장명
 )
CREATE CLUSTERED INDEX 결과_IDX ON #결과(점포코드,증권번호)

CREATE TABLE #실적상세(
 점포코드     VARCHAR(10) NOT NULL, 	
 항목구분코드 VARCHAR(10) NOT NULL, 
 항목코드     VARCHAR(10) NOT NULL, 
 금액         NUMERIC(26,8) DEFAULT 0
)
CREATE CLUSTERED INDEX 실적상세_IDX ON #실적상세(점포코드,항목구분코드, 항목코드)

CREATE TABLE #지사수수료총액(
 증권번호            VARCHAR(20),
 회차                INT DEFAULT 0,
 계약구분정보        VARCHAR(20),
 계약상세정보        VARCHAR(100),
 금액                NUMERIC(18,0) DEFAULT 0
 )
CREATE CLUSTERED INDEX 총액_IDX ON #지사수수료총액(증권번호,회차,계약구분정보)


CREATE TABLE #중간작업(
 점포코드            VARCHAR(10), 
 증권번호            VARCHAR(20),
 회차                INT DEFAULT 0,
 계약관리자          VARCHAR(10),
 계약구분정보        VARCHAR(20),
 계약상세정보        VARCHAR(100),
 금액                NUMERIC(26,8) DEFAULT 0,  --보험사지급액, 환수액, 부활액
 금액_502            NUMERIC(26,8) DEFAULT 0,  --보험료
 금액_503            NUMERIC(26,8) DEFAULT 0,  --환산성적
 금액_504            NUMERIC(26,8) DEFAULT 0,  --환수성적
 금액_505            NUMERIC(26,8) DEFAULT 0,  --부활성적

 금액_506            NUMERIC(26,8) DEFAULT 0,  --보험사지급액(신계약/유지) 
 금액_507            NUMERIC(26,8) DEFAULT 0,  --보험사환수액(환수)
 금액_508            NUMERIC(26,8) DEFAULT 0,  --보험사부활액(부활)
 금액_509            NUMERIC(26,8) DEFAULT 0,  --기지급수수료총액(환수용)
 금액_510            NUMERIC(26,8) DEFAULT 0,  --마지막환수금액(부활용) 

 비고                VARCHAR(100),
 비고_500            VARCHAR(100),
 비고_512            VARCHAR(100),
 비고_513            VARCHAR(100)
 )
CREATE NONCLUSTERED INDEX 결과_IDX ON #중간작업(증권번호) 


CREATE TABLE #임시계산항목(
 항목구분코드 VARCHAR(10) NOT NULL, 
 항목코드     VARCHAR(10) NOT NULL
)
CREATE CLUSTERED INDEX AA_idx ON #임시계산항목(항목코드)
/***********************************************************************
            1.임시테이블 설정 (끝)
 ***********************************************************************/

BEGIN    
/**********************************************************************************************************************
                         0.[FP건별사용] 수수료항목 임시저장 작업 (시작)
 **********************************************************************************************************************/
IF (@작업항목코드 = 'ALL')
BEGIN
      INSERT #임시계산항목(항목구분코드, 항목코드)
	  SELECT INITEMGBCD AS 항목구분코드, A.INITEMCD	AS 항목코드
	   FROM	IS_INCOMEITEMCODE A (NOLOCK)
	  WHERE	A.ISRCORPCD  = @보험사코드
	    AND	A.INITEMGBCD = 'C01'      --실적 (C01)
		AND A.INITEMCD LIKE '5%'      --FP건별 생성 작업(C01_500번대)
		AND A.CALCYN = 'T'            --계산하는 수수료항목만
END
ELSE 
BEGIN
      INSERT #임시계산항목(항목구분코드, 항목코드)
	  SELECT @작업항목구분코드, @작업항목코드
END
/**********************************************************************************************************************
                         0.[FP건별사용] 수수료항목 임시저장 작업 (끝)
 **********************************************************************************************************************/
  

/**********************************************************************************************************************
                                   1.수수료항목 계산 작업 (시작)

 --※ 회사전체일때만 계산함(점포별 개별정산시에는 계산하지 않는다.)
 **********************************************************************************************************************/
 --1.[C01_500 : 계약상태] 자료 생성
IF (@작업항목구분코드 = 'C01' AND @작업항목코드 IN ('500','512','513','ALL') AND @작업내용 = 'JISA' AND @작업구분 IN ('BATCH','SPECIAL'))
BEGIN  
       --1-1.초회/유지 자료 생성
       INSERT #중간작업 (점포코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액, 비고_500, 비고_512, 비고_513)
	   SELECT AA.점포코드, 
			  AA.증권번호, 
			  AA.회차, 
			  AA.계약관리자, 
			  AA.계약구분정보, 
			  MAX(AA.계약상세정보) AS 계약상세정보,
	          0                    AS 금액,
			  
			  MAX(AA.비고)          AS 비고_500,
              (CASE WHEN ISNULL(BB.납입주기,'') = '' THEN '월납' ELSE BB.납입주기 END) AS 비고_512,
			  (CASE WHEN BB.보종코드 = '일반' 
			        THEN '일반' 
					ELSE (CASE WHEN BB.보종코드 = '일시' OR BB.납입주기 = '일시납' 
					           THEN '일시' 
							   ELSE ISNULL(BB.보종코드, '없음') 
							   END) 
					END) AS 비고_513

	     FROM (		
		       --1.RAW_한화생명_신계약건별업적       
               SELECT XX.점포코드, 
			          XX.증권번호, 
					  XX.회차, 
	                  ISNULL(XX.계약관리자,'')   AS 계약관리자,
					  ISNULL(XX.계약구분정보,'') AS 계약구분정보,
		        	  ISNULL(XX.계약상세정보,'') AS 계약상세정보, 
		        	 						     
					  '신계약건별업적'           AS 비고
                 FROM RAW_한화생명_신계약건별업적   XX (NOLOCK)
                WHERE XX.업적년월 = @업적년월
				  AND ISNULL(XX.계약구분정보,'') IN ('C01','C02','C12')  --C01(신규),C02(유지),C12(증액) 

               UNION ALL
			   --2.RAW_한화생명_초년도FYC
               SELECT XX.점포코드, 
			          XX.증권번호, 
					  XX.회차,
					  ISNULL(XX.계약관리자,'')    AS 계약관리자, 
		              ISNULL(XX.계약구분정보,'')  AS 계약구분정보,  --C01(신규),C02(유지),C12(증액)
				      ISNULL(XX.계약상세정보,'')  AS 계약상세정보,
		          
				     '초년도FYC'                  AS 비고
                FROM RAW_한화생명_초년도FYC   XX (NOLOCK)
               WHERE XX.업적년월 = @업적년월
			     AND ISNULL(XX.계약구분정보,'') IN ('C01','C02','C12')  --C01(신규),C02(유지),C12(증액)
				 AND XX.회차 >= 13

               UNION ALL
			   --3.RAW_한화생명_당월FYC
               SELECT XX.점포코드, 
			          XX.증권번호, 
					  XX.회차,
					  ISNULL(XX.계약관리자,'')    AS 계약관리자, 
		              ISNULL(XX.계약구분정보,'')  AS 계약구분정보,  --C01(신규),C02(유지),C12(증액)
				      ISNULL(XX.계약상세정보,'')  AS 계약상세정보,
		          
				     '당월FYC'                    AS 비고
                FROM RAW_한화생명_당월FYC   XX (NOLOCK)
               WHERE XX.업적년월 = @업적년월
			     AND ISNULL(XX.계약구분정보,'') IN ('C01','C02','C12')  --C01(신규),C02(유지),C12(증액)
				 AND XX.회차 >= 2

               UNION ALL
			   --4.RAW_한화생명_기타수수료
               SELECT XX.점포코드, 
			          XX.증권번호, 
					  XX.회차,
					  ISNULL(계약관리자,'')    AS 계약관리자, 
		              ISNULL(계약구분정보,'')  AS 계약구분정보,  --C01(신규),C02(유지),C12(증액)
				      ISNULL(계약상세정보,'')  AS 계약상세정보,
				 
				     '기타수수료'              AS 비고
                FROM RAW_한화생명_기타수수료   XX (NOLOCK)
               WHERE 업적년월 = @업적년월
			     AND ISNULL(계약구분정보,'') IN ('C01','C02','C12')  --C01(신규),C02(유지),C12(증액)             
              ) AA
			  LEFT OUTER JOIN 계약마스터				BB	(NOLOCK) ON	BB.보험사코드 = @보험사코드 AND AA.증권번호 = BB.증권번호
		GROUP BY AA.점포코드, AA.증권번호, AA.회차, AA.계약관리자, AA.계약구분정보, BB.납입주기, BB.보종코드


       --1-2.환수 자료 생성
       INSERT #중간작업 (점포코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액, 비고_500, 비고_512, 비고_513)
	   SELECT AA.점포코드, 
			  AA.증권번호, 
			  AA.회차,	  --환수업적에 자료가 없을 경우 환수수수료에서 미유지회차를 구하기 때문에(또는 환수수수료에는 회차가 없고, 환수업적에는 회차가 있으므로)
			  AA.계약관리자, 
			  AA.계약구분정보, 
			  MAX(AA.계약상세정보) AS 계약상세정보,
	          0                    AS 금액,
			  
			  MAX(AA.비고) AS 비고_500,
              (CASE WHEN ISNULL(BB.납입주기,'') = '' THEN '월납' ELSE BB.납입주기 END) AS 비고_512,
			  (CASE WHEN BB.보종코드 = '일반' 
			        THEN '일반' 
					ELSE (CASE WHEN BB.보종코드 = '일시' OR BB.납입주기 = '일시납' 
					           THEN '일시' 
							   ELSE ISNULL(BB.보종코드, '없음') 
							   END) 
					END) AS 비고_513

	     FROM (
			   --1.RAW_한화생명_환수수수료
               SELECT XX.업적년월,
					  XX.점포코드, 
			          XX.증권번호, 
					  (CASE WHEN ISNULL(CONVERT(SMALLINT, XX.회차),0) = 0
				        THEN DATEDIFF(MM, LEFT(XX.계약일자,6)+'01', LEFT(XX.최종납월,6)+'01')+2
						ELSE ISNULL(CONVERT(SMALLINT, XX.회차),0)
						END
				      )                          AS 회차,
	                  ISNULL(XX.계약관리자,'')   AS 계약관리자,
					  ISNULL(XX.계약구분정보,'') AS 계약구분정보,
		        	  ISNULL(XX.계약상세정보,'') AS 계약상세정보,
					  '환수수수료'               AS 비고
                 FROM RAW_한화생명_환수수수료					XX (NOLOCK)
					--LEFT OUTER JOIN RAW_한화생명_환수업적		BB (NOLOCK) ON XX.업적년월 = BB.업적년월 AND XX.증권번호 = BB.증권번호
                WHERE XX.업적년월 = @업적년월
				  AND ISNULL(XX.계약구분정보,'') IN ('C08','C10','C11')  --C08(환수), C10(감액), C11(승환)
				  --AND XX.환수수수료 > 0
              ) AA
			  
			  LEFT OUTER JOIN 계약마스터				BB	(NOLOCK) ON	BB.보험사코드 = @보험사코드 AND AA.증권번호 = BB.증권번호
		GROUP BY AA.점포코드, AA.증권번호, AA.회차, AA.계약관리자, AA.계약구분정보, BB.납입주기, BB.보종코드


       --1-3.부활 자료 생성
       INSERT #중간작업 (점포코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액, 비고_500, 비고_512, 비고_513)
	   SELECT AA.점포코드, 
			  AA.증권번호, 
			  MIN(AA.회차)         AS 회차, 
			  AA.계약관리자, 
			  AA.계약구분정보, 
			  MAX(AA.계약상세정보) AS 계약상세정보,
	          0                    AS 금액,
			  
			  MAX(AA.비고) AS 비고_500,
              (CASE WHEN ISNULL(CC.납입주기,'') = '' THEN '월납' ELSE CC.납입주기 END) AS 비고_512,
			  (CASE WHEN CC.보종코드 = '일반' 
			        THEN '일반' 
					ELSE (CASE WHEN CC.보종코드 = '일시' OR CC.납입주기 = '일시납' 
					           THEN '일시' 
							   ELSE ISNULL(CC.보종코드, '없음') 
							   END) 
					END) AS 비고_513

	     FROM (		       
               SELECT XX.점포코드, 
			          XX.증권번호, 
					  CONVERT(SMALLINT, XX.회차) AS 회차,		--201701
	                  ISNULL(XX.계약관리자,'')   AS 계약관리자,
					  ISNULL(XX.계약구분정보,'') AS 계약구분정보,
		        	  ISNULL(XX.계약상세정보,'') AS 계약상세정보,
					  '환수수수료'               AS 비고
                 FROM RAW_한화생명_환수수수료    XX (NOLOCK)
				  LEFT OUTER JOIN RAW_한화생명_환수업적 BB (NOLOCK) ON XX.업적년월 = BB.업적년월 and XX.증권번호 = BB.증권번호
                WHERE XX.업적년월 = @업적년월
				  AND ISNULL(XX.계약구분정보,'') = 'C09'  --C09(부활)
              ) AA
			  LEFT OUTER JOIN 계약마스터				CC	(NOLOCK) ON	CC.보험사코드 = @보험사코드 AND AA.증권번호 = CC.증권번호
		GROUP BY AA.점포코드, AA.증권번호, AA.계약관리자, AA.계약구분정보, CC.납입주기, CC.보종코드    --, AA.회차



	   --최종 자료 저장
	   --------------------------------------------------------------------------------------------------------------------//시작
	   IF (@작업항목코드 IN ('500','ALL') AND EXISTS (SELECT 'X' FROM #임시계산항목 WHERE 항목코드 = '500'))
	   BEGIN
	         --1.작업항목코드[500] : 계약상태 저장
	         INSERT #결과 (점포코드, 항목구분코드, 항목코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액, 비고)
	         SELECT 점포코드, @작업항목구분코드, '500', 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액, 비고_500
	           FROM #중간작업
       END

	   IF (@작업항목코드 IN ('512','ALL') AND EXISTS (SELECT 'X' FROM #임시계산항목 WHERE 항목코드 = '512'))
	   BEGIN
	         --1.작업항목코드[512] : 납입방법 저장
	         INSERT #결과 (점포코드, 항목구분코드, 항목코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액, 비고)
	         SELECT 점포코드, @작업항목구분코드, '512', 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액, 비고_512
	           FROM #중간작업
			  ;
       END

	   IF (@작업항목코드 IN ('513','ALL') AND EXISTS (SELECT 'X' FROM #임시계산항목 WHERE 항목코드 = '513'))
	   BEGIN
	         --1.작업항목코드[513] : 보종 저장
	         INSERT #결과 (점포코드, 항목구분코드, 항목코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액, 비고)
	         SELECT 점포코드, @작업항목구분코드, '513', 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액, 비고_513
	           FROM #중간작업
			   ;
       END

	   TRUNCATE TABLE #중간작업;
	   --------------------------------------------------------------------------------------------------------------------//끝 
END


--2.신계약/유지 자료 생성
--  C01_502 : 보험료
--  C01_503 : 환산성적
--  C01_506 : 보험사지급액(신계약/유지)
--  C01_512 : 납입주기
--  C01_513 : 보종 
IF (@작업항목구분코드 = 'C01' AND @작업항목코드 IN ('502','503','506','ALL') AND @작업내용 = 'JISA' AND @작업구분 IN ('BATCH','SPECIAL'))
BEGIN  
       INSERT #중간작업 (점포코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액_502, 금액_503, 금액_506, 비고)
	   SELECT AA.점포코드, 
			  AA.증권번호, 
			  AA.회차, 
			  AA.계약관리자, 
			  AA.계약구분정보, 
			  MAX(AA.계약상세정보) AS 계약상세정보,

	          MAX(AA.보험료)       AS 금액_502,
			  MAX(AA.환산성적)     AS 금액_503,
			  SUM(AA.보험사지급액) AS 금액_506,

			  MAX(AA.비고)	AS 비고
	     FROM (
		       --1.RAW_한화생명_신계약건별업적
               SELECT XX.점포코드, 
			          XX.증권번호, 
					  XX.회차, 
	                  ISNULL(XX.계약관리자,'')      AS 계약관리자,
					  ISNULL(XX.계약구분정보,'')    AS 계약구분정보,
		        	  ISNULL(XX.계약상세정보,'')    AS 계약상세정보, 
		        	  						  						    
					  ISNULL(XX.보험료, 0)          AS 보험료,
				      
					  (CASE ISNULL(PS.CVT_GUBUN, 'A')
							WHEN 'A' THEN XX.총환산
							--WHEN 'B' THEN XX.총환산
							ELSE XX.총환산
							END)					AS 환산성적,

					  0                             AS 보험사지급액,
		        	 						     
					  '신계약건별업적'              AS 비고
                 FROM RAW_한화생명_신계약건별업적               XX (NOLOCK)
				      LEFT OUTER JOIN 계약마스터                YY (NOLOCK) ON	YY.보험사코드 = @보험사코드 AND XX.증권번호 = YY.증권번호
					  LEFT OUTER JOIN FAV5_CONTRACT_PAYTYPE		PT (NOLOCK)	ON	PT.ISRCORPCD  = @보험사코드 AND XX.증권번호 = PT.CONTACTNO
					  LEFT OUTER JOIN FAV5_PAYRATE_TABLE_F01	PS (NOLOCK)	ON	PT.CD_PAYTYPE = PS.CD_PAYTYPE AND PS.CD_DEPT = '0000000001'  --기본값으로 회사 전체값 적용
                WHERE XX.업적년월 = @업적년월
				  AND ISNULL(XX.계약구분정보,'') IN ('C01','C02','C12')  --C01(신규),C02(유지),C12(증액) 

               UNION ALL
			   --2.RAW_한화생명_초년도FYC
               SELECT XX.점포코드, 
			          XX.증권번호, 
					  XX.회차, 
	                  ISNULL(XX.계약관리자,'')      AS 계약관리자,
					  ISNULL(XX.계약구분정보,'')    AS 계약구분정보,
		        	  ISNULL(XX.계약상세정보,'')    AS 계약상세정보, 
		        	  						  						    
					  ISNULL(YY.실보험료, 0)        AS 보험료,
				      
					  (CASE ISNULL(PS.CVT_GUBUN, 'A')
							WHEN 'A' THEN YY.총환산P
							--WHEN 'B' THEN YY.총환산P
							ELSE YY.총환산P
							END)					AS 환산성적,

					  ISNULL(XX.수당금액, 0)        AS 보험사지급액,
		        	 						     
					  '초년도FYC'                   AS 비고
                 FROM RAW_한화생명_초년도FYC                    XX (NOLOCK)
				      LEFT OUTER JOIN 계약마스터                YY (NOLOCK) ON	YY.보험사코드 = @보험사코드 AND XX.증권번호 = YY.증권번호
					  LEFT OUTER JOIN FAV5_CONTRACT_PAYTYPE		PT (NOLOCK)	ON	PT.ISRCORPCD  = @보험사코드 AND XX.증권번호 = PT.CONTACTNO
					  LEFT OUTER JOIN FAV5_PAYRATE_TABLE_F01	PS (NOLOCK)	ON	PT.CD_PAYTYPE = PS.CD_PAYTYPE AND PS.CD_DEPT = '0000000001'  --기본값으로 회사 전체값 적용
                WHERE XX.업적년월 = @업적년월
				  AND ISNULL(XX.계약구분정보,'') IN ('C01','C02','C12')  --C01(신규),C02(유지),C12(증액) 
				  AND XX.회차 >= 13

               UNION ALL
			   --3.RAW_한화생명_당월FYC
               SELECT XX.점포코드, 
			          XX.증권번호, 
					  XX.회차, 
	                  ISNULL(XX.계약관리자,'')      AS 계약관리자,
					  ISNULL(XX.계약구분정보,'')    AS 계약구분정보,
		        	  ISNULL(XX.계약상세정보,'')    AS 계약상세정보, 
		        	  						  						    
					  ISNULL(YY.실보험료, 0)        AS 보험료,
				      
					  (CASE ISNULL(PS.CVT_GUBUN, 'A')
							WHEN 'A' THEN YY.총환산P
							--WHEN 'B' THEN YY.총환산P
							ELSE YY.총환산P
							END)					AS 환산성적,

					  ISNULL(XX.수당금액, 0)        AS 보험사지급액,
		        	 						     
					  '당월FYC'                     AS 비고
                 FROM RAW_한화생명_당월FYC                      XX (NOLOCK)
				      LEFT OUTER JOIN 계약마스터                YY (NOLOCK) ON	YY.보험사코드 = @보험사코드 AND XX.증권번호 = YY.증권번호
					  LEFT OUTER JOIN FAV5_CONTRACT_PAYTYPE		PT (NOLOCK)	ON	PT.ISRCORPCD  = @보험사코드 AND XX.증권번호 = PT.CONTACTNO
					  LEFT OUTER JOIN FAV5_PAYRATE_TABLE_F01	PS (NOLOCK)	ON	PT.CD_PAYTYPE = PS.CD_PAYTYPE AND PS.CD_DEPT = '0000000001'  --기본값으로 회사 전체값 적용
                WHERE XX.업적년월 = @업적년월
				  AND ISNULL(XX.계약구분정보,'') IN ('C01','C02','C12')  --C01(신규),C02(유지),C12(증액) 
				  AND XX.회차 >= 2

               UNION ALL
			   --4.RAW_한화생명_기타수수료
               SELECT XX.점포코드, 
			          XX.증권번호, 
					  XX.회차, 
	                  ISNULL(XX.계약관리자,'')      AS 계약관리자,
					  ISNULL(XX.계약구분정보,'')    AS 계약구분정보,
		        	  ISNULL(XX.계약상세정보,'')    AS 계약상세정보, 
		        	  						  						    
					  ISNULL(YY.실보험료, 0)        AS 보험료,
				      
					  (CASE ISNULL(PS.CVT_GUBUN, 'A')
							WHEN 'A' THEN YY.총환산P
							--WHEN 'B' THEN YY.총환산P
							ELSE YY.총환산P
							END)					AS 환산성적,

					  0                             AS 보험사지급액,
		        	 						     
					  '기타수수료'                  AS 비고
                 FROM RAW_한화생명_기타수수료                   XX (NOLOCK)
				      LEFT OUTER JOIN 계약마스터                YY (NOLOCK) ON	YY.보험사코드 = @보험사코드 AND XX.증권번호 = YY.증권번호
					  LEFT OUTER JOIN FAV5_CONTRACT_PAYTYPE		PT (NOLOCK)	ON	PT.ISRCORPCD  = @보험사코드 AND XX.증권번호 = PT.CONTACTNO
					  LEFT OUTER JOIN FAV5_PAYRATE_TABLE_F01	PS (NOLOCK)	ON	PT.CD_PAYTYPE = PS.CD_PAYTYPE AND PS.CD_DEPT = '0000000001'  --기본값으로 회사 전체값 적용
                WHERE XX.업적년월 = @업적년월
				  AND ISNULL(XX.계약구분정보,'') IN ('C01','C02','C12')  --C01(신규),C02(유지),C12(증액) 
              ) AA
		GROUP BY AA.점포코드, AA.증권번호, AA.회차, AA.계약관리자, AA.계약구분정보


	   -- 일시/일시납인 경우 지사수수료의 수수료총액 가져오는 로직임
	   --C01_506 : 보험사지급액(신계약/유지)
       IF (@작업항목구분코드 = 'C01' AND @작업항목코드 IN ('506','ALL') AND EXISTS (SELECT 'X' FROM #임시계산항목 WHERE 항목코드 = '506'))
	   BEGIN
	        --1.지사수수료 총액 임시저장
			INSERT #지사수수료총액(증권번호, 회차, 계약구분정보, 금액)
            SELECT A.증권번호, A.회차, ISNULL(A.계약구분정보,'') AS 계약구분정보, ISNULL(SUM(A.금액), 0) AS 금액			  
              FROM #중간작업                       Z  --#결과
			       INNER JOIN Pay_한화생명      A (NOLOCK) ON A.업적년월 = @업적년월 AND A.항목구분코드 <> 'C01' AND A.증권번호 = Z.증권번호 AND A.회차 = Z.회차 AND A.계약구분정보 = Z.계약구분정보
                   INNER JOIN IS_INCOMEITEMCODE B (NOLOCK) ON A.항목구분코드 = B.INITEMGBCD AND A.항목코드 = B.INITEMCD AND B.ISRCORPCD = @보험사코드
	                                                          AND B.USEYN  = 'T' --지사수수료 사용하는 항목만
	          										        --AND B.CALCYN = 'T' --자동 계산하는 수수료항목만   (※수기입력 항목은 F 이므로 해당 조건은 삭제함)
	          												  AND ISNULL(B.RPT_INITEMCD_OUT,'') = 'A'   --A:수수료
                   INNER JOIN 계약마스터         YY (NOLOCK) ON YY.보험사코드 = @보험사코드 AND Z.증권번호 = YY.증권번호 AND (YY.보종코드 = '일시' OR YY.납입주기 = '일시납')
             GROUP BY A.증권번호, A.회차, ISNULL(A.계약구분정보,'')
			 ;

			--2.보험사지급액(지사수수료 총액) 설정
	        UPDATE ZZ
			   SET 금액_506 = YY.금액
			  FROM #중간작업                     ZZ  --#결과 
			       INNER JOIN #지사수수료총액    YY (NOLOCK) ON ZZ.증권번호 = YY.증권번호 AND ZZ.회차 = YY.회차 AND ZZ.계약구분정보 = YY.계약구분정보
            ;
	   END

	   --최종 자료 저장
	   --------------------------------------------------------------------------------------------------------------------//시작
	   IF (@작업항목코드 IN ('502','ALL') AND EXISTS (SELECT 'X' FROM #임시계산항목 WHERE 항목코드 = '502'))
	   BEGIN
	         --1.작업항목코드[502] : 보험료 저장
	         INSERT #결과 (점포코드, 항목구분코드, 항목코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액, 비고)
	         SELECT 점포코드, @작업항목구분코드, '502', 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액_502, 비고
	           FROM #중간작업
       END

	   IF (@작업항목코드 IN ('503','ALL') AND EXISTS (SELECT 'X' FROM #임시계산항목 WHERE 항목코드 = '503'))
	   BEGIN
	         --1.작업항목코드[503] : 환산성적 저장
	         INSERT #결과 (점포코드, 항목구분코드, 항목코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액, 비고)
	         SELECT 점포코드, @작업항목구분코드, '503', 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액_503, 비고
	           FROM #중간작업
       END

	   IF (@작업항목코드 IN ('506','ALL') AND EXISTS (SELECT 'X' FROM #임시계산항목 WHERE 항목코드 = '506'))
	   BEGIN
	         --1.작업항목코드[506] : 보험사지급액(신계약/유지) 저장
	         INSERT #결과 (점포코드, 항목구분코드, 항목코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액, 비고)
	         SELECT 점포코드, @작업항목구분코드, '506', 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액_506, 비고
	           FROM #중간작업
       END

	   TRUNCATE TABLE #중간작업;
	   --------------------------------------------------------------------------------------------------------------------//끝 
END


--3.환수 자료 생성
--  C01_502 : 보험료
--  C01_504 : 환수성적
--  C01_507 : 보험사환수액(환수)
--  C01_509 : 기지급수수료총액(환수용) 
--  C01_512 : 납입주기
--  C01_513 : 보종 
IF (@작업항목구분코드 = 'C01' AND @작업항목코드 IN ('502','504','507','509','ALL') AND @작업내용 = 'JISA' AND @작업구분 IN ('BATCH','SPECIAL'))
BEGIN  
       INSERT #중간작업 (점포코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액_502, 금액_504, 금액_507, 금액_509, 비고)   
	   SELECT ZZ.점포코드, 
	          ZZ.증권번호, 	          
			  ZZ.회차, 
	          ZZ.계약관리자, 
		      ZZ.계약구분정보,
              ZZ.계약상세정보,            

	          ZZ.보험료	      AS 금액_502,
			  ZZ.환수성적	  AS 금액_504,
			  ZZ.보험사환수액 AS 금액_507,
			  0               AS 금액_509,

			  ZZ.비고
         FROM (
	           SELECT AA.점포코드, 
	                  AA.증권번호, 	          
		        	  AA.회차, 
	                  AA.계약관리자, 		        	  	          
		        	  AA.계약구분정보, 
                      MAX(AA.계약상세정보) AS 계약상세정보,
                      	           
	                  MAX(AA.보험료)       AS 보험료, 
	                  MAX(AA.환수성적)     AS 환수성적,
		        	  SUM(AA.보험사환수액) AS 보험사환수액,
		        	  MAX(AA.비고)         AS 비고
	            FROM (
					  --1.RAW_한화생명_환수수수료
                      SELECT XX.점포코드, 
		        	         XX.증권번호, 
		        			 (CASE WHEN ISNULL(CONVERT(SMALLINT, XX.회차),0) = 0
									THEN DATEDIFF(MM, LEFT(XX.계약일자,6)+'01', LEFT(XX.최종납월,6)+'01')+2
									ELSE ISNULL(CONVERT(SMALLINT, XX.회차),0)
									END
							  )                          AS 회차,      -- 환수수수료의 회차 가 없으면 계산 있으면 그값으로 (OLD)[RAW_한화생명_환수수수료]에서 회차 생성시 환수업적을 참조하는데.. 이때 환수업적에 없을 경우에는 환수수수료에서 미유지회차를 계산한다.
	                         ISNULL(XX.계약관리자,'')      AS 계약관리자, 
		                 	 ISNULL(XX.계약구분정보,'')    AS 계약구분정보, 
		                 	 ISNULL(XX.계약상세정보,'')    AS 계약상세정보, 
		        	          							   
		        			 ISNULL(YY.실보험료, 0)        AS 보험료, 
		        			 --ISNULL(BB.환수업적, 0)        AS 환수성적,
							 --2016.10.12 김선숙 대리           
							 CASE WHEN ISNULL(BB.환수업적,0) <> 0
							 THEN ISNULL(BB.환수업적,0)
							 ELSE 
								CASE WHEN XX.감소구분코드명 IN ('민원해지', '마감후청약철회','계약부해지', '무효', '품질보증해지', '품질보증해지중2회미유지')
								THEN YY.총환산P
								--ELSE (YY.총환산P * (18 - (CASE WHEN ISNULL(CONVERT(SMALLINT, XX.회차),0) = 0
								--	THEN DATEDIFF(MM, LEFT(XX.계약일자,6)+'01', LEFT(XX.최종납월,6)+'01')+2
								--	ELSE ISNULL(CONVERT(SMALLINT, XX.회차),0)
								--	END	) + 1)/18)
								ELSE (YY.총환산P * (18 - XX.회차)/18)  -- 20170222
								END
							 END 	AS 환수성적,
		        			 ISNULL(XX.환수수수료, 0)      AS 보험사환수액,

		                 	 '환수수수료'                  AS 비고
                        FROM RAW_한화생명_환수수수료               XX (NOLOCK)
						     LEFT OUTER JOIN RAW_한화생명_환수업적 BB (NOLOCK) ON XX.업적년월 = BB.업적년월 AND XX.증권번호 = BB.증권번호
		        		     LEFT OUTER JOIN 계약마스터            YY (NOLOCK) ON YY.보험사코드 = @보험사코드 AND XX.증권번호 = YY.증권번호
                       WHERE XX.업적년월 = @업적년월
					     AND ISNULL(XX.계약구분정보,'') IN ('C08','C10','C11')  --C08(환수), C10(감액), C11(승환)

                     ) AA
               GROUP BY AA.점포코드, AA.증권번호, AA.회차, AA.계약관리자, AA.계약구분정보
              ) ZZ
			  


	   --C01_509 : 기지급수수료총액(환수용)
       IF ((@작업항목구분코드 = 'C01' AND @작업항목코드 IN ('509','ALL') AND EXISTS (SELECT 'X' FROM #임시계산항목 WHERE 항목코드 = '509')))  
	   BEGIN
	        UPDATE ZZ
			   SET 금액_509 =  (CASE WHEN ZZ.계약구분정보 = 'C10'   --C10(감액)
		                         THEN 0
		                         ELSE CASE WHEN YY.보종코드 = '일반'
		                         	       THEN ISNULL(EC.GNR_RETURN_RATE, 0) * DBO.UFN_GET_VALUE_F01_PREMIUM_SUM_V5(@업적년월, @보험사코드, ZZ.증권번호)
		                         	       ELSE
		                         	       	  CASE WHEN YY.보종코드 = '일시' OR YY.납입주기 = '일시납'
		                         	       	  THEN ISNULL(EC.ONE_RETURN_RATE, 0) * DBO.UFN_GET_VALUE_F01_PREMIUM_SUM_V5(@업적년월, @보험사코드, ZZ.증권번호)
		                         	       	  ELSE DBO.UFN_GET_VALUE_F01_PREMIUM_SUM_V5(@업적년월, @보험사코드, ZZ.증권번호)
		                         	       	  END
		                         	       END
		                         END) 
			  FROM #중간작업                          ZZ   --#결과
			       INNER JOIN 계약마스터              YY (NOLOCK) ON YY.보험사코드 = @보험사코드 AND ZZ.증권번호 = YY.증권번호
			       INNER JOIN FAV5_BRANCH_ETC_CONFIG  EC (NOLOCK) ON ZZ.점포코드 = EC.CD_DEPT
	   END


	   --최종자료 저장
	   --------------------------------------------------------------------------------------------------------------------//시작
	   IF (@작업항목코드 IN ('502','ALL') AND EXISTS (SELECT 'X' FROM #임시계산항목 WHERE 항목코드 = '502'))
	   BEGIN
	         --1.작업항목코드[502] : 보험료 저장
	         INSERT #결과 (점포코드, 항목구분코드, 항목코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액, 비고)
	         SELECT 점포코드, @작업항목구분코드, '502', 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액_502, 비고
	           FROM #중간작업
       END

	   IF (@작업항목코드 IN ('504','ALL') AND EXISTS (SELECT 'X' FROM #임시계산항목 WHERE 항목코드 = '504'))
	   BEGIN
	         --1.작업항목코드[504] : 환수성적 저장
	         INSERT #결과 (점포코드, 항목구분코드, 항목코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액, 비고)
	         SELECT 점포코드, @작업항목구분코드, '504', 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액_504, 비고
	           FROM #중간작업
       END

	   IF (@작업항목코드 IN ('507','ALL') AND EXISTS (SELECT 'X' FROM #임시계산항목 WHERE 항목코드 = '507'))
	   BEGIN
	         --1.작업항목코드[507] : 보험사환수액(환수) 저장
	         INSERT #결과 (점포코드, 항목구분코드, 항목코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액, 비고)
	         SELECT 점포코드, @작업항목구분코드, '507', 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액_507, 비고
	           FROM #중간작업
       END

	   IF (@작업항목코드 IN ('509','ALL') AND EXISTS (SELECT 'X' FROM #임시계산항목 WHERE 항목코드 = '509'))
	   BEGIN
	         --1.작업항목코드[509] : 기지급수수료총액(환수용) 저장
	         INSERT #결과 (점포코드, 항목구분코드, 항목코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액, 비고)
	         SELECT 점포코드, @작업항목구분코드, '509', 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액_509, 비고
	           FROM #중간작업
       END

	   TRUNCATE TABLE #중간작업;
	   --------------------------------------------------------------------------------------------------------------------//끝 
END


--4.부활 자료 생성
--  C01_502 : 보험료
--  C01_505 : 부활성적
--  C01_508 : 보험사부활액(부활)
--  C01_510 : 마지막환수금액(부활용) 
--  C01_512 : 납입주기
--  C01_513 : 보종 
IF (@작업항목구분코드 = 'C01' AND @작업항목코드 IN ('502','505','508','510','ALL') AND @작업내용 = 'JISA' AND @작업구분 IN ('BATCH','SPECIAL'))
BEGIN  
       INSERT #중간작업 (점포코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액_502, 금액_505, 금액_508, 금액_510, 비고)
	   SELECT ZZ.점포코드, 
			  ZZ.증권번호, 
			  ZZ.회차, 
			  ZZ.계약관리자, 
			  ZZ.계약구분정보, 
			  ZZ.계약상세정보,

	          ZZ.보험료        AS 금액_502,
			  ZZ.부활성적      AS 금액_505,
			  ZZ.보험사부활액  AS 금액_508,
			  0                AS 금액_510,
   
			  ZZ.비고
         FROM (
	           SELECT AA.점포코드, 
		        	  AA.증권번호, 
		        	  MIN(AA.회차)         AS 회차,
		        	  AA.계약관리자, 
		        	  AA.계약구분정보, 
                      MAX(AA.계약상세정보) AS 계약상세정보,
	                  MAX(AA.보험료)       AS 보험료,
	                  MAX(AA.부활성적)     AS 부활성적,
		        	  SUM(AA.보험사부활액) AS 보험사부활액,
		        	  MAX(AA.비고)         AS 비고
	             FROM (
                       SELECT XX.점포코드, 
		        	          XX.증권번호, 
		        	          CONVERT(SMALLINT, XX.회차) AS 회차,      --환수수수료 에 회차가 들어옴. 201701	[RAW_한화생명_환수수수료]에서 회차 생성시 환수업적을 참조하는데.. 이때 환수업적에 없을 경우에는 환수수수료에서 미유지회차를 계산한다.
	                          ISNULL(XX.계약관리자,'')      AS 계약관리자, 
	                   	      ISNULL(XX.계약구분정보,'')    AS 계약구분정보, 
	                   	      ISNULL(XX.계약상세정보,'')    AS 계약상세정보,
		        			  
							  ISNULL(YY.실보험료, 0)        AS 보험료, 
				              ISNULL(BB.환수업적, 0)        AS 부활성적,           
		        		      ISNULL(XX.환수수수료, 0)      AS 보험사부활액,
	           											    
	                   	      '환수수수료'                  AS 비고
                         FROM RAW_한화생명_환수수수료               XX (NOLOCK)
						      LEFT OUTER JOIN RAW_한화생명_환수업적 BB (NOLOCK) ON XX.업적년월 = BB.업적년월 AND XX.증권번호 = BB.증권번호
						      LEFT OUTER JOIN 계약마스터            YY (NOLOCK) ON	YY.보험사코드 = @보험사코드 AND XX.증권번호 = YY.증권번호    
                        WHERE XX.업적년월 = @업적년월
	                      AND ISNULL(XX.계약구분정보,'') = 'C09'  --C09(부활)
                      ) AA
                GROUP BY AA.점포코드, AA.증권번호, AA.계약관리자, AA.계약구분정보, AA.회차			--회차 추가 2016.08.04
              ) ZZ
			


	   --C01_510 : 마지막환수금액(부활용)
       IF ((@작업항목구분코드 = 'C01' AND @작업항목코드 IN ('510','ALL') AND EXISTS (SELECT 'X' FROM #임시계산항목 WHERE 항목코드 = '510')))  
	   BEGIN
            --5-2.부활대상자의 마지막 환수년월 조회
            SELECT BB.CONTACTNO,
	               MAX(BB.ACCYYMM) AS ACCYYMM
              INTO #임시대상년월
              FROM #중간작업 AA   --#결과
                   INNER JOIN FAV5_PREMIUM_EACHDATA_RESULT BB (NOLOCK) ON AA.증권번호 = BB.CONTACTNO AND BB.ACCYYMM < @업적년월  --WITH(INDEX=IX_FAV5_PREMIUM_EACHDATA_RESULT)	  					
                                                                      AND BB.ACCITEMCODE = 'F3001' AND BB.ISRCORPCD = @보험사코드 AND BB.YN_TARGET = 'T'
            GROUP BY BB.CONTACTNO
            
	        CREATE NONCLUSTERED INDEX AA_IDX ON #임시대상년월(CONTACTNO, ACCYYMM);

	        --5-3.부활대상자의 마지막환수금액 조회
	        SELECT EE.CONTACTNO,
	               SUM(EE.PAY_CHARGE) AS RETURN_CHARGE
              INTO #임시마지막환수금액
	          FROM #임시대상년월 AA
	               INNER JOIN FAV5_PREMIUM_EACHDATA_RESULT EE (NOLOCK) ON EE.CONTACTNO = AA.CONTACTNO AND EE.ACCYYMM = AA.ACCYYMM --WITH(INDEX=IX_FAV5_PREMIUM_EACHDATA_RESULT)
	                                                                  AND EE.ACCITEMCODE = 'F3001' AND EE.ISRCORPCD = @보험사코드 AND EE.YN_TARGET = 'T'
	         GROUP BY EE.CONTACTNO
	        
            CREATE NONCLUSTERED INDEX BB_IDX ON #임시마지막환수금액(CONTACTNO);
       
           --5-4.부활대상자의 마지막환수금액 반영
	       UPDATE YY
	          SET 금액_510 = XX.RETURN_CHARGE
	         FROM #중간작업 YY   --#결과
	              INNER JOIN #임시마지막환수금액 XX ON YY.증권번호 = XX.CONTACTNO;
	   END


	   --최종자료 저장
	   --------------------------------------------------------------------------------------------------------------------//시작
	   IF (@작업항목코드 IN ('502','ALL') AND EXISTS (SELECT 'X' FROM #임시계산항목 WHERE 항목코드 = '502'))
	   BEGIN
	         --1.작업항목코드[502] : 보험료 저장
	         INSERT #결과 (점포코드, 항목구분코드, 항목코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액, 비고)
	         SELECT 점포코드, @작업항목구분코드, '502', 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액_502, 비고
	           FROM #중간작업
       END

	   IF (@작업항목코드 IN ('505','ALL') AND EXISTS (SELECT 'X' FROM #임시계산항목 WHERE 항목코드 = '505'))
	   BEGIN
	         --1.작업항목코드[505] : 부활성적 저장
	         INSERT #결과 (점포코드, 항목구분코드, 항목코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액, 비고)
	         SELECT 점포코드, @작업항목구분코드, '505', 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액_505, 비고
	           FROM #중간작업
       END

	   IF (@작업항목코드 IN ('508','ALL') AND EXISTS (SELECT 'X' FROM #임시계산항목 WHERE 항목코드 = '508'))
	   BEGIN
	         --1.작업항목코드[508] : 보험사부활액(부활) 저장
	         INSERT #결과 (점포코드, 항목구분코드, 항목코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액, 비고)
	         SELECT 점포코드, @작업항목구분코드, '508', 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액_508, 비고
	           FROM #중간작업
       END

	   IF (@작업항목코드 IN ('510','ALL') AND EXISTS (SELECT 'X' FROM #임시계산항목 WHERE 항목코드 = '510'))
	   BEGIN
	         --1.작업항목코드[510] : 마지막환수금액(부활용)  저장
	         INSERT #결과 (점포코드, 항목구분코드, 항목코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액, 비고)
	         SELECT 점포코드, @작업항목구분코드, '510', 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액_510, 비고
	           FROM #중간작업
       END

	   TRUNCATE TABLE #중간작업;
	   --------------------------------------------------------------------------------------------------------------------//끝 
END
/**********************************************************************************************************************
                                   1.수수료항목 계산 작업 (끝)
 **********************************************************************************************************************/

/**********************************************************************************************************************
                                2.각 지사(소속사)별 계산 (시작)
 -- @작업내용 = JISA(지사)
 **********************************************************************************************************************/
IF (@작업내용 = 'JISA')
BEGIN
     /**********************************************************************************************************************
                                        건별(개인/증권번호) 단위 저장 작업 (시작)
      **********************************************************************************************************************/
      INSERT Pay_한화생명 (업적년월, 점포코드, 항목구분코드, 항목코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액, 비고)
      SELECT @업적년월, 점포코드, 항목구분코드, 항목코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액, 비고
        FROM #결과
     /**********************************************************************************************************************
                                        건별(개인/증권번호) 단위 저장 작업 (끝)
      **********************************************************************************************************************/

	  
     /*********************************************************************
                  1.사업장별 수수료 항목 저장 (시작)

     --1. FP건별 자료를 위한 계산이므로 점포별 계산 및 이력은 하지 않는다.(※회사 전체 일괄계산만 적용)
      *********************************************************************/

     /*********************************************************************
                  1.사업장별 수수료 항목 저장 (끝)
      *********************************************************************/
END
/**********************************************************************************************************************
                                2.각 지사(소속사)별 계산 (끝)
 -- @작업내용 = JISA(지사)
 **********************************************************************************************************************/
  

/**********************************************************************************************************************
                                3.회사 계산 (시작)
 -- @작업내용 = COMPANY(회사)
 **********************************************************************************************************************/
ELSE IF (@작업내용 = 'COMPANY') --회사전체 계산
BEGIN

     /*********************************************************************
                  1.회사전체 수수료 항목 저장 (시작)

     -- [FP건별사용] 5XX: 점포별 계산 및 이력은 하지 않는다. (※회사 전체 일괄계산만 작업완료여부 적용)
      *********************************************************************/
     --DEFAULT VALUE 저장 -> 정산 화면에서 해당 수수료 항목이 보여줘야 함으로
	 IF (@작업항목코드 = 'ALL')
	 BEGIN
          INSERT #실적상세(점포코드, 항목구분코드, 항목코드, 금액)
	      SELECT @점포코드, 항목구분코드, 항목코드, SUM(금액) AS 금액
	        FROM Pay_한화생명 (NOLOCK)
	       WHERE 업적년월 = @업적년월
		     AND 항목구분코드 = 'C01'     --실적 (C01)
			 AND 항목코드 LIKE '5%'       --FP건별 생성 작업(C01_500번대)
	       GROUP BY 항목구분코드, 항목코드
	 END
	 ELSE IF (@작업항목코드 <> 'ALL')
	 BEGIN
          INSERT #실적상세(점포코드, 항목구분코드, 항목코드, 금액)
	      SELECT @점포코드, @작업항목구분코드, @작업항목코드, SUM(금액) AS 금액
	        FROM Pay_한화생명 (NOLOCK)
	       WHERE 업적년월 = @업적년월
	         AND 항목구분코드 = @작업항목구분코드
	      	 AND 항목코드 = @작업항목코드
	 END
     /*********************************************************************
                  1.회사전체 수수료 항목 저장 (끝)
      *********************************************************************/
END
/**********************************************************************************************************************
                                3.회사 계산 (끝)
 -- @작업내용 = COMPANY(회사)
 **********************************************************************************************************************/
  


/**********************************************************************************************************************
                                3.실제 테이블 저장 (시작)

  -- IS_INCOMERESULT(소득정산_지급조서_실적상세), IS_INCOMEDETAIL(소득정산_지급조서_소득상세)
 **********************************************************************************************************************/

--2-1. [IS_INCOMERESULT : 소득정산지급조서실적상세] 반영
--------------------------------------------------------------------------------------------//시작
IF EXISTS (SELECT 점포코드 FROM #실적상세)
BEGIN
     --1.기존자료 (UPDATE)
     UPDATE A
        SET CONTACTAMT = B.금액,
		    TEXT_VAL   = '수정완료',
   		    NO_MODIFY  = @작업자,
   		    DT_MODIFY  = GETDATE()
       FROM IS_INCOMERESULT A
   	        INNER JOIN #실적상세 B ON A.CD_COMPANY = B.점포코드 AND A.INITEMGBCD = B.항목구분코드 AND A.INITEMCD = B.항목코드
      WHERE A.ACCYYMM   = @업적년월     
        AND A.ISRCORPCD = @보험사코드
   	 	 
	 --2.기존자료에 존재하는 자료는 임시테이블에서 자료 삭제
	 DELETE B
       FROM IS_INCOMERESULT A (NOLOCK)
   	        INNER JOIN #실적상세 B ON A.CD_COMPANY = B.점포코드 AND A.INITEMGBCD = B.항목구분코드 AND A.INITEMCD = B.항목코드
      WHERE A.ACCYYMM   = @업적년월     
        AND A.ISRCORPCD = @보험사코드
		;

     --3.신규자료 (INSERT)
     INSERT INTO IS_INCOMERESULT(ACCYYMM, CD_COMPANY, ISRCORPCD, INITEMGBCD, INITEMCD, CONTACTAMT, TEXT_VAL, 
                                 NO_REGIST, DT_REGIST, NO_MODIFY, DT_MODIFY)
     SELECT  @업적년월, A.점포코드, @보험사코드, A.항목구분코드, A.항목코드, A.금액, '집계완료', 
	         @작업자, GETDATE(), @작업자, GETDATE()
       FROM  #실적상세 A
END
--------------------------------------------------------------------------------------------//끝

DROP TABLE #임시계산항목;
DROP TABLE #중간작업;
/**********************************************************************************************************************
                                3.실제 테이블 저장 (끝)
 **********************************************************************************************************************/

END


