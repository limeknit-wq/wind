

/***************************************************************/
/*
-- 작성일	:	2016.06.28
-- 작성자	:	B.S.H
-- 설명		:	KB손보(ISR201)  FP건별 (계약상태, 환산, 부활, 환수환산성적) 계산 공통
                
-- 변경이력	:	

-- 참고사항
   --1. FP건별 자료를 위한 계산이므로 점포별 계산 및 이력은 하지 않는다.(※회사 전체 일괄계산만 적용)

-- 기존 PROC : EXEC	[K-TMAS]..[USP_FAPremiumLongShortInsDataV5_ISR201_ROWDATA] '201510'	,'','',''	,'','','',''		,'1','ADMIN'

-- PROC : EXEC [GaSysII]..[P_InComeCalcPgm_KB손보_FP건별_기초자료] '201603', '0000000001', 'BATCH', 'JISA',    'C01', '501', 'ADMIN'  --지사용
-- PROC : EXEC [GaSysII]..[P_InComeCalcPgm_KB손보_FP건별_기초자료] '201603', '0000000001', 'BATCH', 'COMPANY', 'C01', '501', 'ADMIN'  --회사용

-- Drop Proc [P_InComeCalcPgm_KB손보_FP건별_기초자료]
*/
/***************************************************************/

CREATE PROC [dbo].[P_InComeCalcPgm_KB손보_FP건별_기초자료]    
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

SET @보험사코드 = 'ISR201'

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
 금액                NUMERIC(26,8) DEFAULT 0,  --보험사지급액, 환수액, 부활액
 비고                VARCHAR(100)              --원장명
 )
CREATE CLUSTERED INDEX 결과_IDX ON #결과(점포코드,증권번호)

CREATE TABLE #실적상세(
 점포코드     VARCHAR(10) NOT NULL, 	
 항목구분코드 VARCHAR(10) NOT NULL, 
 항목코드     VARCHAR(10) NOT NULL, 
 금액         NUMERIC(26,8) DEFAULT 0
)
CREATE CLUSTERED INDEX 실적상세_idx ON #실적상세(점포코드,항목구분코드, 항목코드)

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
			  MIN(AA.회차)			AS 회차, 
			  AA.계약관리자, 
			  AA.계약구분정보, 
			  MAX(AA.계약상세정보)  AS 계약상세정보,
	          0						AS 금액,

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
				-- 신계약
               SELECT A.점포코드, 
			          A.증권번호, 
					  A.회차, 
	                  ISNULL(A.계약관리자,'')			AS 계약관리자,					  
					  'C02'                             AS 계약구분정보, --ISNULL(계약구분정보,'')	AS 계약구분정보,
		        	  ISNULL(A.계약상세정보,'')			AS 계약상세정보, 

		        	  '신계약'							AS 비고
                 FROM RAW_KB손보_신계약					A  (NOLOCK)
				      LEFT OUTER JOIN (
										SELECT  업적년월
                                        ,       점포코드
                                        ,       증권번호     AS 증권번호
                                        FROM    RAW_KB손보_신계약  WITH(NOLOCK)
                                        WHERE   업적년월 = @업적년월
                                        GROUP BY 업적년월, 점포코드, 증권번호
                                        HAVING SUM(보험료) = 0
                                        )   E   ON  A.업적년월 = E.업적년월 AND A.점포코드 = E.점포코드 AND A.증권번호 = E.증권번호
                WHERE A.업적년월 = @업적년월
				AND		E.증권번호 IS NULL
				AND     A.회차 <> '0'

				UNION ALL
						
				--장기성과
				SELECT A.점포코드, 
			           A.증권번호, 
					   A.회차, 
	                   ISNULL(A.계약관리자,'')			AS 계약관리자,
					   'C02'                            AS 계약구분정보, --ISNULL(계약구분정보,'')	AS 계약구분정보,
		        	   ISNULL(A.계약상세정보,'')		AS 계약상세정보, 

		        	   '장기성과'						AS 비고
				FROM   RAW_KB손보_장기성과						A  (NOLOCK)
					   --2013.11.14    손민
                       LEFT OUTER JOIN (
                                        SELECT  업적년월
                                        ,       점포코드
                                        ,       증권번호
                                        ,       회차
                                        FROM    RAW_KB손보_장기성과  (NOLOCK)
                                        WHERE   업적년월 = @업적년월
                                        AND     회차 <> '0'
                                        GROUP BY 업적년월, 점포코드, 증권번호, 회차
                                        HAVING SUM(보험료) <= 0
                                        )   E   ON      A.업적년월 = E.업적년월 AND A.점포코드 = E.점포코드 AND A.증권번호 = E.증권번호 AND A.회차 = E.회차
				WHERE   A.업적년월 = @업적년월
				AND     A.익월취소구분 <> '전월환수(完)'
                AND     A.회차 <> '0'
                --AND       A.INSURANCEFEE > 0
                AND     E.증권번호 IS NULL
                --2013.12.09    손민
                AND     A.구분 NOT IN ('부활','환수')

				UNION ALL
                --장기비례
                SELECT A.점포코드, 
			           A.증권번호, 
					   A.회차, 
	                   ISNULL(A.계약관리자,'')			AS 계약관리자,
					   'C02'                            AS 계약구분정보, --ISNULL(계약구분정보,'')	AS 계약구분정보,
		        	   ISNULL(A.계약상세정보,'')		AS 계약상세정보, 

		        	   '장기비례'						AS 비고
                FROM    RAW_KB손보_장기비례		                    A   (NOLOCK)
                        --2014.02.21    손민
                        LEFT OUTER JOIN (
                                        SELECT  업적년월
                                        ,       점포코드
                                        ,       증권번호
                                        ,       회차
                                        FROM    RAW_KB손보_장기성과  (NOLOCK)
                                        WHERE   업적년월 = @업적년월
                                        AND     회차 <> '0'
                                        GROUP BY 업적년월, 점포코드, 증권번호, 회차
                                        )   E   ON      A.업적년월 = E.업적년월 AND A.점포코드 = E.점포코드 AND A.증권번호 = E.증권번호 AND A.회차 = E.회차
                WHERE   A.업적년월 = @업적년월
                AND     A.지급형태 <> '부활'
                AND     A.보험료 > 0
                AND     E.증권번호 IS NULL

				) AA
				LEFT OUTER JOIN 계약마스터				BB	(NOLOCK) ON	BB.보험사코드 = @보험사코드 AND AA.증권번호 = BB.증권번호
		GROUP BY AA.점포코드, AA.증권번호, AA.계약관리자, AA.계약구분정보, AA.회차, BB.납입주기, BB.보종코드


       --1-2.환수 자료 생성
       INSERT #중간작업 (점포코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액, 비고_500, 비고_512, 비고_513)
	   SELECT CC.점포코드, 
			  CC.증권번호, 
			  
              (CASE WHEN MAX(CC.계약구분) IN ('실효','해지')
                    THEN CASE WHEN MIN(ISNULL(CONVERT(SMALLINT, CC.회차), 0)) > 1
                              THEN MIN(ISNULL(CONVERT(SMALLINT, CC.회차), 0)) - 1
                              ELSE MIN(ISNULL(CONVERT(SMALLINT, CC.회차), 0))
                              END
                    ELSE MIN(ISNULL(CONVERT(SMALLINT, CC.회차), 0))
                    END)                     AS 회차,

			  CC.계약관리자, 
			 
    		  (CASE
                   WHEN MAX(CC.계약구분) = '감액'     THEN 'C10' 
                   WHEN MAX(CC.계약구분) = '승환'     THEN 'C11' 
                   WHEN MAX(CC.계약구분) = '승환실효' THEN 'C11'
                   ELSE 'C08' 
    			   END)              AS 계약구분정보,     --C08(환수) OR C10(감액) OR C11(승환)
    
			  MAX(CC.계약상세정보)  AS 계약상세정보,
	          0						AS 금액,


			  MAX(CC.비고) AS 비고_500,
              (CASE WHEN ISNULL(BB.납입주기,'') = '' THEN '월납' ELSE BB.납입주기 END) AS 비고_512,
			  (CASE WHEN BB.보종코드 = '일반' 
			        THEN '일반' 
					ELSE (CASE WHEN BB.보종코드 = '일시' OR BB.납입주기 = '일시납' 
					           THEN '일시' 
							   ELSE ISNULL(BB.보종코드, '없음') 
							   END) 
					END) AS 비고_513

	     FROM (
					   SELECT A.점포코드, 
					          A.증권번호, 
							  A.회차, 
							  ISNULL(A.계약관리자,'')     AS 계약관리자, 
							  ''                          AS 계약구분정보,
		         			  ISNULL(A.계약상세정보,'')   AS 계약상세정보, 

							  0                           AS 보험료,
							  A.계약구분,
							  A.납방                      AS 납방1,
                              ''                          AS 납방2,
                              ''                          AS 납방3,
							  A.승환계약여부,
		         			  '장기성과'				  AS 비고
					   FROM RAW_KB손보_장기성과		A (NOLOCK)
					   WHERE   (
							   A.업적년월 = @업적년월
					   --2013.11.14    손민
					   AND     A.구분 = '환수'
					   AND     A.익월취소구분 <> '전월환수(完)'
					   AND     A.회차 <> '0'
							   )
					   OR
							   (--2013.11.21   손민
							   A.업적년월 = @업적년월
					   AND     A.계약구분 = '취소'
					   AND     A.익월취소구분 <> '전월환수(完)'
					   AND     A.회차 <> '0'
							   )

					   UNION ALL
					   --2013.12.09
					   --장기성과
					   SELECT A.점포코드, 
					          A.증권번호, 
							  A.회차, 
							  ISNULL(A.계약관리자,'')       AS 계약관리자, 		         			  
							  ''                            AS 계약구분정보, 
		         			  ISNULL(A.계약상세정보,'')     AS 계약상세정보, 

							  ISNULL(A.보험료, 0)			AS 보험료,
							  A.계약구분,
							  ''                            AS 납방1,
                              A.납방                        AS 납방2,
                              ''                            AS 납방3,
							  A.승환계약여부,
							  '장기성과'				    AS 비고
					   FROM    RAW_KB손보_장기성과				   A   (NOLOCK)
							   INNER JOIN  (
										   --2014.01.08        손민
										   SELECT  증권번호
										   ,       MIN(회차) AS 회차
										   FROM    RAW_KB손보_장기성과   (NOLOCK)
										   WHERE   업적년월 = @업적년월
										   AND     익월취소구분 <> '전월환수(完)'
										   AND     회차 <> '0'
										   AND     보험료 < 0
										   GROUP BY 증권번호
										   )   D
								   ON  A.증권번호 = D.증권번호 AND A.회차 = D.회차
							   --2014.01.08        손민
							   LEFT OUTER JOIN (
											   SELECT  증권번호
											   ,       회차
											   FROM    RAW_KB손보_장기성과   (NOLOCK)
											   WHERE   업적년월 = @업적년월
											   AND     익월취소구분 <> '전월환수(完)'
											   AND     회차 <> '0'
											   GROUP BY 증권번호, 회차
											   HAVING  COUNT(증권번호) >= 2
											   AND     SUM(보험료) >= 0
											   )   E
									   ON  A.증권번호 = E.증권번호 AND A.회차 = E.회차
									   AND     A.업적년월 = @업적년월
									   AND     A.익월취소구분 <> '전월환수(完)'
									   AND     A.회차 <> '0'
									   AND     A.보험료 < 0
							   --2014.01.08        유니온 위 조건 제거용
							   LEFT OUTER JOIN (
											   --장기성과
											   SELECT  A.일련번호
											   FROM    RAW_KB손보_장기성과				   A   (NOLOCK)
                                       
											   WHERE   (
													   A.업적년월 = @업적년월
											   AND     A.구분 = '환수'
											   AND     A.익월취소구분 <> '전월환수(完)'
											   AND     A.회차 <> '0'
													   )
											   OR
													   (
													   A.업적년월 = @업적년월
											   AND     A.계약구분 = '취소'
											   AND     A.익월취소구분 <> '전월환수(完)'
											   AND     A.회차 <> '0'
													   )
											   )   F   ON  A.일련번호 = F.일련번호

					   WHERE   A.업적년월 = @업적년월
					   --2014.01.08        손민
					   --AND       A.CONTACTGB = ''
					   AND     A.익월취소구분 <> '전월환수(完)'
					   AND     A.회차 <> '0'
					   AND     A.보험료 < 0
					   --2014.01.08        손민
					   AND     A.구분 <> '부활'
					   AND     E.증권번호 IS NULL
					   AND     F.일련번호 IS NULL

					   UNION ALL
					   --장기비례
					   SELECT A.점포코드, 
					          A.증권번호, 
							  A.회차, 
							  ISNULL(A.계약관리자,'')     AS 계약관리자, 
		         			  ''                          AS 계약구분정보, --ISNULL(계약구분정보,'')	AS 계약구분정보,
		         			  ISNULL(A.계약상세정보,'')   AS 계약상세정보, 
	           									  
							  ISNULL(A.보험료, 0)		  AS 보험료,
							  ''                          AS 계약구분,
							  ''                          AS 납방1,
                              ''                          AS 납방2,
                              ''                          AS 납방3,
							  ''                          AS 승환계약여부,
		         			  '장기비례'				  AS 비고
					   FROM    RAW_KB손보_장기비례	   A    (NOLOCK)

					   WHERE   A.업적년월 = @업적년월
					   --회차와 관계없이 전체
					   --AND       ISNULL(A.PAIDTIMES, 0) BETWEEN @S_PAIDTIMES AND @E_PAIDTIMES
					   AND     A.보험료 < 0

					   --2013.11.14    손민
					   --AND       A.CONTACTGB <> '감액'
					   --AND       (
					   --      --A.CONTACTGB IN ('실효','해지','감액','환수','해약')
					   --      A.CONTACTGB IN ('실효','해지','환수','해약')
					   --  OR  A.LONGSUNGGA < 0
					   --      )

                       --UNION ALL
					   --운영인센티브 (사용하지 않음)


					   UNION ALL
					   --2015.10.21  손민
					   --  신계약 환수조건 : 계약구분=해지 인 건
					   --  [회차는 -1 한 값, 승환계약여부=Y면 기준보험료의 60퍼센트한 값]
					   SELECT A.점포코드, 
					          A.증권번호, 
							  (A.회차 - 1)                  AS 회차, -- 월납회차 - 1
							  ISNULL(A.계약관리자,'')       AS 계약관리자, 		         			  
							  ''                            AS 계약구분정보,								   
		         			  ISNULL(A.계약상세정보,'')     AS 계약상세정보, 
	           									  
							  ISNULL(A.보험료, 0)		    AS 보험료,
							  A.계약구분,
							  ''                            AS 납방1,
                              ''                            AS 납방2,
                              ''                            AS 납방3,
							  A.승환계약여부                AS 승환계약여부,
		         			  '신계약'				        AS 비고
					   FROM    RAW_KB손보_신계약		A   (NOLOCK)
					   WHERE   A.업적년월 = @업적년월
					   AND     A.계약구분 = '해지' 
				) CC
				LEFT OUTER JOIN 계약마스터				BB	(NOLOCK) ON	BB.보험사코드 = @보험사코드 AND CC.증권번호 = BB.증권번호
			GROUP BY CC.점포코드, CC.증권번호, CC.계약관리자, CC.계약구분정보, BB.납입주기, BB.보종코드--, CC.회차


       --1-3.부활 자료 생성
	   INSERT #중간작업 (점포코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액, 비고_500, 비고_512, 비고_513)
	   SELECT BB.점포코드, 
			  BB.증권번호, 
			  BB.회차, 
			  BB.계약관리자, 
			  BB.계약구분정보, 
	          MAX(BB.계약상세정보) AS 계약상세정보,
	          0                    AS 금액,

			  MAX(BB.비고) AS 비고_500,
              (CASE WHEN ISNULL(CC.납입주기,'') = '' THEN '월납' ELSE CC.납입주기 END) AS 비고_512,
			  (CASE WHEN CC.보종코드 = '일반' 
			        THEN '일반' 
					ELSE (CASE WHEN CC.보종코드 = '일시' OR CC.납입주기 = '일시납' 
					           THEN '일시' 
							   ELSE ISNULL(CC.보종코드, '없음') 
							   END) 
					END) AS 비고_513

	     FROM (
					   --장기성과
					   SELECT A.점포코드, 
					          A.증권번호, 
							  A.회차, 
							  ISNULL(A.계약관리자,'')		AS 계약관리자, 
	           				  'C09'                         AS 계약구분정보, --ISNULL(계약구분정보,'')	AS 계약구분정보,
	           				  ISNULL(A.계약상세정보,'')		AS 계약상세정보,
	           				  '장기성과'					AS 비고
						 FROM RAW_KB손보_장기성과	A (NOLOCK)
						WHERE 업적년월 = @업적년월
						--AND       A.CONTACTGB = '부활'
						--2013.11.14    손민
						AND     A.익월취소구분 <> '전월환수(完)'
						AND     A.회차 <> '0'
						AND     A.구분 = '부활'

						UNION ALL
						--장기비례
						SELECT A.점포코드, 
						       A.증권번호, 
							   A.회차, 
							   ISNULL(A.계약관리자,'')		AS 계약관리자, 
	           				   'C09'                        AS 계약구분정보, --ISNULL(계약구분정보,'')	AS 계약구분정보,
	           				   ISNULL(A.계약상세정보,'')	AS 계약상세정보,
	           				   '장기비례'					AS 비고
						FROM    RAW_KB손보_장기비례  A  (NOLOCK)                
						WHERE  A.업적년월 = @업적년월
						AND    A.구분번호 = '부활'
              ) BB
			  LEFT OUTER JOIN 계약마스터				CC	(NOLOCK) ON	CC.보험사코드 = @보험사코드 AND BB.증권번호 = CC.증권번호
        GROUP BY BB.점포코드, BB.증권번호, BB.회차, BB.계약관리자, BB.계약구분정보, CC.납입주기, CC.보종코드


       --1-4.일반/화재(C13) 자료 생성
	   --------------------------------------------------------------------------------------------------------------------//시작
	   INSERT #중간작업 (점포코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액, 비고_500, 비고_512, 비고_513)
	   SELECT BB.점포코드,
			  BB.증권번호, 
	          1         AS 회차,			--신계약 유지는 회차 1로 설정 (탐스와 동일 처리) 2016.12.06 손민대리
	          BB.계약관리자, 
			  BB.계약구분정보, 
			  MAX(BB.계약상세정보) AS 계약상세정보,
	          0					   AS 금액,

			  MAX(BB.비고) AS 비고_500,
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
					  XX.회차, 
	                  ISNULL(XX.계약관리자,'')      AS 계약관리자, 
	           	      ISNULL(XX.계약구분정보,'')    AS 계약구분정보,
	           	      ISNULL(XX.계약상세정보,'')    AS 계약상세정보,
					  ISNULL(XX.월납기준보험료, 0)	AS 월납기준보험료,					  
	           	      '일반건별'				    AS 비고
                 FROM RAW_KB손보_일반건별	 		XX (NOLOCK)						       
                WHERE XX.업적년월 = @업적년월		 
				  AND ISNULL(XX.계약구분정보,'') = 'C13'  --C13(일반/화재)
              ) BB
			  LEFT OUTER JOIN 계약마스터				CC	(NOLOCK) ON	CC.보험사코드 = @보험사코드 AND BB.증권번호 = CC.증권번호
        GROUP BY BB.점포코드, BB.증권번호, BB.계약관리자, BB.계약구분정보, CC.납입주기, CC.보종코드  --, BB.회차
		HAVING SUM(BB.월납기준보험료) > 0


	   INSERT #중간작업 (점포코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액, 비고_500, 비고_512, 비고_513)
	   SELECT BB.점포코드,
			  BB.증권번호, 
	          MIN(CONVERT(SMALLINT, BB.회차))         AS 회차, 
	          BB.계약관리자, 
			  BB.계약구분정보, 
			  MAX(BB.계약상세정보) AS 계약상세정보,
	          0					   AS 금액,

			  MAX(BB.비고) AS 비고_500,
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
					  XX.회차, 
	                  ISNULL(XX.계약관리자,'')      AS 계약관리자, 
	           	      ISNULL(XX.계약구분정보,'')    AS 계약구분정보,
	           	      ISNULL(XX.계약상세정보,'')    AS 계약상세정보,
					  ISNULL(XX.월납기준보험료, 0)	AS 월납기준보험료,					  
	           	      '일반건별'				    AS 비고
                 FROM RAW_KB손보_일반건별	 		XX (NOLOCK)						       
                WHERE XX.업적년월 = @업적년월		 
				  AND ISNULL(XX.계약구분정보,'') = 'C13'  --C13(일반/화재)
              ) BB
			  LEFT OUTER JOIN 계약마스터				CC	(NOLOCK) ON	CC.보험사코드 = @보험사코드 AND BB.증권번호 = CC.증권번호
        GROUP BY BB.점포코드, BB.증권번호, BB.계약관리자, BB.계약구분정보, CC.납입주기, CC.보종코드  --, BB.회차
		HAVING SUM(BB.월납기준보험료) <= 0
	   --------------------------------------------------------------------------------------------------------------------//끝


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
       END

	   IF (@작업항목코드 IN ('513','ALL') AND EXISTS (SELECT 'X' FROM #임시계산항목 WHERE 항목코드 = '513'))
	   BEGIN
	         --1.작업항목코드[513] : 보종 저장
	         INSERT #결과 (점포코드, 항목구분코드, 항목코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액, 비고)
	         SELECT 점포코드, @작업항목구분코드, '513', 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액, 비고_513
	           FROM #중간작업
       END

	   TRUNCATE TABLE #중간작업;
	   --------------------------------------------------------------------------------------------------------------------//끝 
END

--2.신계약/유지 자료 생성
--  C01_502 : 보험료
--  C01_503 : 환산성적
--  C01_506 : 보험사지급액(신계약/유지)
IF (@작업항목구분코드 = 'C01' AND @작업항목코드 IN ('502','503','506','ALL') AND @작업내용 = 'JISA' AND @작업구분 IN ('BATCH','SPECIAL'))
BEGIN  
       INSERT #중간작업 (점포코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액_502, 금액_503, 금액_506, 비고)
	   SELECT AA.점포코드, 
			  AA.증권번호, 
			  MIN(AA.회차)			AS 회차, 
			  AA.계약관리자, 
			  AA.계약구분정보, 
			  MAX(AA.계약상세정보) AS 계약상세정보,

	          SUM(AA.보험료)       AS 금액_502,
			  SUM(AA.환산성적)     AS 금액_503,
			  SUM(AA.보험사지급액) AS 금액_506,
			  
			  MAX(AA.비고)	AS 비고
	     FROM (
			
			   -- 신계약
               SELECT A.점포코드, 
			          A.증권번호, 
					  A.회차, 
	                  ISNULL(A.계약관리자,'')			AS 계약관리자,
					  'C02'                             AS 계약구분정보, --ISNULL(계약구분정보,'')	AS 계약구분정보,
		        	  ISNULL(A.계약상세정보,'')			AS 계약상세정보, 

		        	  ISNULL(A.보험료, 0)				AS 보험료,
		        	  CASE WHEN A.승환계약여부 = 'Y'
                      THEN ISNULL(A.기준보험료, 0) * 0.6
                      ELSE ISNULL(A.기준보험료, 0)
                      END								AS 환산성적,

					  ISNULL(A.장기성과, 0)
                       +   ISNULL(A.유지관리수수료, 0)	AS 보험사지급액,
		        	  '신계약'							AS 비고
                 FROM RAW_KB손보_신계약					A  (NOLOCK)
				      LEFT OUTER JOIN (
										SELECT  업적년월
                                        ,       점포코드
                                        ,       증권번호     AS 증권번호
                                        FROM    RAW_KB손보_신계약  WITH(NOLOCK)
                                        WHERE   업적년월 = @업적년월
                                        GROUP BY 업적년월, 점포코드, 증권번호
                                        HAVING SUM(보험료) = 0
                                        )   E   ON  A.업적년월 = E.업적년월 AND A.점포코드 = E.점포코드 AND A.증권번호 = E.증권번호
                WHERE A.업적년월 = @업적년월
				AND		E.증권번호 IS NULL
				AND     A.회차 <> '0'

				UNION ALL
						
				--장기성과
				SELECT A.점포코드, 
			           A.증권번호, 
					   A.회차, 
	                   ISNULL(A.계약관리자,'')			AS 계약관리자,
					   'C02'                            AS 계약구분정보, --ISNULL(계약구분정보,'')	AS 계약구분정보,
		        	   ISNULL(A.계약상세정보,'')		AS 계약상세정보, 

		        	   ISNULL(A.보험료, 0)				AS 보험료, 
		        	   CASE WHEN A.보험종목 like '%실손의료비%' AND CONVERT(SMALLINT, A.회차) >= 13 THEN F.총환산P
					   ELSE
						   CASE WHEN A.계약구분 = '승환'
							   THEN ISNULL(A.기준보험료, 0) * 0.6
							   ELSE ISNULL(A.기준보험료, 0)
							   END
						END						AS 환산성적,
					   ISNULL(A.장기성과, 0)
					   +   ISNULL(A.유지관리수수료, 0)	AS 보험사지급액,
		        	   '장기성과'						AS 비고
				FROM   RAW_KB손보_장기성과						A  (NOLOCK)
					   --2013.11.14    손민
                       LEFT OUTER JOIN (
                                        SELECT  업적년월
                                        ,       점포코드
                                        ,       증권번호
                                        ,       회차
                                        FROM    RAW_KB손보_장기성과  (NOLOCK)
                                        WHERE   업적년월 = @업적년월
                                        AND     회차 <> '0'
                                        GROUP BY 업적년월, 점포코드, 증권번호, 회차
                                        HAVING SUM(보험료) <= 0
                                        )   E   ON      A.업적년월 = E.업적년월 AND A.점포코드 = E.점포코드 AND A.증권번호 = E.증권번호 AND A.회차 = E.회차
						LEFT OUTER JOIN 계약마스터 F ON A.증권번호 = F.증권번호 AND F.보험사코드 = @보험사코드
				WHERE   A.업적년월 = @업적년월
				AND     A.익월취소구분 <> '전월환수(完)'
                AND     A.회차 <> '0'
                --AND       A.INSURANCEFEE > 0
                AND     E.증권번호 IS NULL
                --2013.12.09    손민
                AND     A.구분 NOT IN ('부활','환수')

				UNION ALL
                --장기비례
                SELECT A.점포코드, 
			           A.증권번호, 
					   A.회차, 
	                   ISNULL(A.계약관리자,'')			AS 계약관리자,
					   'C02'                            AS 계약구분정보, --ISNULL(계약구분정보,'')	AS 계약구분정보,
		        	   ISNULL(A.계약상세정보,'')		AS 계약상세정보, 

		        	   ISNULL(A.보험료, 0)				AS 보험료,          --계약마스터(INSURANCEFEE) 대체
		        	   ISNULL(A.환산보험료, 0)			AS 환산성적,	
					   ISNULL(A.수수료, 0)				AS 보험사지급액,
		        	   '장기비례'						AS 비고
                FROM    RAW_KB손보_장기비례		                    A   (NOLOCK)	
                        --2014.02.21    손민
                        LEFT OUTER JOIN (
                                        SELECT  업적년월
                                        ,       점포코드
                                        ,       증권번호
                                        ,       회차
                                        FROM    RAW_KB손보_장기성과  (NOLOCK)
                                        WHERE   업적년월 = @업적년월
                                        AND     회차 <> '0'
                                        GROUP BY 업적년월, 점포코드, 증권번호, 회차
                                        )   E   ON      A.업적년월 = E.업적년월 AND A.점포코드 = E.점포코드 AND A.증권번호 = E.증권번호 AND A.회차 = E.회차
                WHERE   A.업적년월 = @업적년월
                AND     A.지급형태 <> '부활'
                AND     A.보험료 > 0
                AND     E.증권번호 IS NULL

              ) AA
		GROUP BY AA.점포코드, AA.증권번호, AA.회차, AA.계약관리자, AA.계약구분정보


       --1-4.일반/화재(C13) 자료 생성
	   --------------------------------------------------------------------------------------------------------------------//시작
	   INSERT #중간작업 (점포코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액_502, 금액_503, 금액_506, 비고)
	   SELECT BB.점포코드,
			  BB.증권번호, 
	          1        AS 회차,					--신계약 유지는 회차 1로 설정 (탐스와 동일 처리) 2016.12.06 손민대리
	          BB.계약관리자, 
			  BB.계약구분정보, 
			  MAX(BB.계약상세정보) AS 계약상세정보,
	          
			  MAX(BB.보험료)	   AS 금액_502,
			  MAX(BB.환산성적)	   AS 금액_503,
			  SUM(BB.보험사지급액) AS 금액_506,

			  MAX(BB.비고)	AS 비고
	     FROM (
               SELECT XX.점포코드, 
			          XX.증권번호, 
					  XX.회차, 
	                  ISNULL(XX.계약관리자,'')      AS 계약관리자, 
	           	      ISNULL(XX.계약구분정보,'')    AS 계약구분정보,
	           	      ISNULL(XX.계약상세정보,'')    AS 계약상세정보,

		        	  ISNULL(YY.실보험료, 0)		AS 보험료,       
		        	  0                      		AS 환산성적,	
					  ISNULL(XX.수수료계, 0)		AS 보험사지급액,

					  ISNULL(XX.월납기준보험료, 0)	AS 월납기준보험료,

	           	      '일반건별'				    AS 비고
                 FROM RAW_KB손보_일반건별	 	  XX (NOLOCK)
				      LEFT OUTER JOIN 계약마스터  YY (NOLOCK) ON YY.보험사코드 = @보험사코드 AND XX.증권번호 = YY.증권번호
                WHERE XX.업적년월 = @업적년월		 
				  AND ISNULL(XX.계약구분정보,'') = 'C13'  --C13(일반/화재)
              ) BB
        GROUP BY BB.점포코드, BB.증권번호, BB.계약관리자, BB.계약구분정보     --, BB.회차
		HAVING SUM(BB.월납기준보험료) > 0
	   --------------------------------------------------------------------------------------------------------------------//끝



	   -- 일시/일시납인 경우 지사수수료의 수수료총액 가져오는 로직임
	   --C01_506 : 보험사지급액(신계약/유지)
	   -- 손보에서 [일반/화재]인 경우 비례분만 지급 (성과부분 제외) 이므로 해당 로직을 사용하지 않음
	   /*
       IF (@작업항목구분코드 = 'C01' AND @작업항목코드 IN ('506','ALL') AND EXISTS (SELECT 'X' FROM #임시계산항목 WHERE 항목코드 = '506')) 
	   BEGIN
	        --1.지사수수료 총액 임시저장
			INSERT #지사수수료총액(증권번호, 회차, 계약구분정보, 금액)
            SELECT A.증권번호, A.회차, ISNULL(A.계약구분정보,'') AS 계약구분정보, ISNULL(SUM(A.금액), 0) AS 금액			  
              FROM #중간작업                       Z  --#결과 
			       INNER JOIN Pay_KB손보        A (NOLOCK) ON A.업적년월 = @업적년월 AND A.항목구분코드 <> 'C01' AND A.증권번호 = Z.증권번호 AND A.회차 = Z.회차 AND A.계약구분정보 = Z.계약구분정보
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
	   */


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

	          ABS(ZZ.보험료)   AS 금액_502,
			  ABS(ZZ.환수성적) AS 금액_504,
			  ZZ.보험사환수액  AS 금액_507,
			  0                AS 금액_509,
			  
			  ZZ.비고
         FROM (
	           SELECT AA.점포코드, 
	                  AA.증권번호, 	          

                     (CASE WHEN MAX(AA.계약구분) IN ('실효','해지')
                           THEN CASE WHEN MIN(ISNULL(CONVERT(SMALLINT, AA.회차), 0)) > 1
                                     THEN MIN(ISNULL(CONVERT(SMALLINT, AA.회차), 0)) - 1
                                     ELSE MIN(ISNULL(CONVERT(SMALLINT, AA.회차), 0))
                                     END
                           ELSE MIN(ISNULL(CONVERT(SMALLINT, AA.회차), 0))
                           END)             AS 회차,

	                  AA.계약관리자, 		        	  	          
		        	  
            		  (CASE
                           WHEN MAX(AA.계약구분) = '감액'     THEN 'C10' 
                           WHEN MAX(AA.계약구분) = '승환'     THEN 'C11' 
                           WHEN MAX(AA.계약구분) = '승환실효' THEN 'C11'
                           ELSE 'C08' 
            			   END)            AS 계약구분정보,     --C08(환수) OR C10(감액) OR C11(승환)
            
                      MAX(AA.계약상세정보) AS 계약상세정보,
                      
					  (CASE WHEN MAX(AA.납방1) = MAX(AA.납방2)
                            THEN MAX(AA.보험료)
                            ELSE SUM(AA.보험료)
                            END)           AS 보험료,

					  (CASE WHEN MAX(AA.승환계약여부) = 'Y'
                            THEN SUM(AA.환수성적) * 0.6
                            ELSE
                                 CASE WHEN MAX(AA.납방1) = MAX(AA.납방2)
                                 THEN MAX(AA.환수성적)
                                 ELSE SUM(AA.환수성적)
                                 END
                            END)           AS 환수성적,

		        	  SUM(AA.보험사환수액) AS 보험사환수액,
		        	  MAX(AA.비고)         AS 비고
	            FROM (
					   SELECT A.점포코드, 
					          A.증권번호, 
							  A.회차, 
							  ISNULL(A.계약관리자,'')       AS 계약관리자, 
							  ''                            AS 계약구분정보,								   
		         			  ISNULL(A.계약상세정보,'')     AS 계약상세정보, 
	           									  
							  ISNULL(A.보험료, 0)			AS 보험료,
		         			  ISNULL(A.기준보험료, 0)		AS 환수성적,
							  ISNULL(A.장기성과환수부활, 0) AS 보험사환수액,

							  A.계약구분,							  
                              A.납방              AS 납방1,
                              ''                  AS 납방2,
                              ''                  AS 납방3,
							  A.승환계약여부,
		         			  '장기성과'          AS 비고
					   FROM RAW_KB손보_장기성과		A (NOLOCK)
					   WHERE   (
							   업적년월 = @업적년월
					   --2013.11.14    손민
					   AND     A.구분 = '환수'
					   AND     A.익월취소구분 <> '전월환수(完)'
					   AND     A.회차 <> '0'
							   )
					   OR
							   (--2013.11.21   손민
							   업적년월 = @업적년월
					   AND     A.계약구분 = '취소'
					   AND     A.익월취소구분 <> '전월환수(完)'
					   AND     A.회차 <> '0'
							   )
					   UNION ALL
					   --2013.12.09
					   --장기성과
					   SELECT A.점포코드, 
					          A.증권번호, 
							  A.회차, 
							  ISNULL(A.계약관리자,'')       AS 계약관리자, 		         			  
							  ''                            AS 계약구분정보, 								   
		         			  ISNULL(A.계약상세정보,'')     AS 계약상세정보, 
							  ISNULL(A.보험료, 0)			AS 보험료,
							  ISNULL(A.기준보험료, 0)		AS 환수성적,
							  ISNULL(A.장기성과환수부활, 0) AS 보험사환수액,

							  A.계약구분,
                              ''                      AS 납방1,
                              A.납방                  AS 납방2,
                              ''                      AS 납방3,
							  A.승환계약여부,
							  '장기성과'	          AS 비고
					   FROM    RAW_KB손보_장기성과				   A   (NOLOCK)
							   INNER JOIN  (
										   --2014.01.08        손민
										   SELECT  증권번호
										   ,       MIN(회차) AS 회차
										   FROM    RAW_KB손보_장기성과   (NOLOCK)
										   WHERE   업적년월 = @업적년월
										   AND     익월취소구분 <> '전월환수(完)'
										   AND     회차 <> '0'
										   AND     보험료 < 0
										   GROUP BY 증권번호
										   )   D
								   ON  A.증권번호 = D.증권번호 AND A.회차 = D.회차
							   --2014.01.08        손민
							   LEFT OUTER JOIN (
											   SELECT  증권번호
											   ,       회차
											   FROM    RAW_KB손보_장기성과   (NOLOCK)
											   WHERE   업적년월 = @업적년월
											   AND     익월취소구분 <> '전월환수(完)'
											   AND     회차 <> '0'
											   GROUP BY 증권번호, 회차
											   HAVING  COUNT(증권번호) >= 2
											   AND     SUM(보험료) >= 0
											   )   E
									   ON  A.증권번호 = E.증권번호 AND A.회차 = E.회차
									   AND     A.업적년월 = @업적년월
									   AND     A.익월취소구분 <> '전월환수(完)'
									   AND     A.회차 <> '0'
									   AND     A.보험료 < 0
							   --2014.01.08        유니온 위 조건 제거용
							   LEFT OUTER JOIN (
											   --장기성과
											   SELECT  A.일련번호
											   FROM    RAW_KB손보_장기성과				   A   (NOLOCK)
                                       
											   WHERE   (
													   A.업적년월 = @업적년월
											   AND     A.구분 = '환수'
											   AND     A.익월취소구분 <> '전월환수(完)'
											   AND     A.회차 <> '0'
													   )
											   OR
													   (
													   A.업적년월 = @업적년월
											   AND     A.계약구분 = '취소'
											   AND     A.익월취소구분 <> '전월환수(完)'
											   AND     A.회차 <> '0'
													   )
											   )   F   ON  A.일련번호 = F.일련번호

					   WHERE   A.업적년월 = @업적년월
					   --2014.01.08        손민
					   --AND       A.CONTACTGB = ''
					   AND     A.익월취소구분 <> '전월환수(完)'
					   AND     A.회차 <> '0'
					   AND     A.보험료 < 0
					   --2014.01.08        손민
					   AND     A.구분 <> '부활'
					   AND     E.증권번호 IS NULL
					   AND     F.일련번호 IS NULL

					   UNION ALL
					   --장기비례
					   SELECT A.점포코드, 
					          A.증권번호, 
							  A.회차, 
							  ISNULL(A.계약관리자,'')     AS 계약관리자, 
		         			  ''                          AS 계약구분정보, --ISNULL(계약구분정보,'')	AS 계약구분정보,
		         			  ISNULL(A.계약상세정보,'')   AS 계약상세정보, 
	           									  
							  ISNULL(A.보험료, 0)		  AS 보험료,  
		         			  ISNULL(A.환산보험료, 0)	  AS 환수성적,
							  ISNULL(A.수수료, 0)		  AS 보험사환수액,

							  ''                          AS 계약구분,
                              ''                          AS 납방1,
                              ''                          AS 납방2,
                              ''                          AS 납방3,
							  ''                          AS 승환계약여부,
		         			  '장기비례'				  AS 비고
					   FROM    RAW_KB손보_장기비례						   A    (NOLOCK)

					   WHERE   A.업적년월 = @업적년월
					   --회차와 관계없이 전체
					   --AND       ISNULL(A.PAIDTIMES, 0) BETWEEN @S_PAIDTIMES AND @E_PAIDTIMES
					   AND     A.보험료 < 0

					   --2013.11.14    손민
					   --AND       A.CONTACTGB <> '감액'
					   --AND       (
					   --      --A.CONTACTGB IN ('실효','해지','감액','환수','해약')
					   --      A.CONTACTGB IN ('실효','해지','환수','해약')
					   --  OR  A.LONGSUNGGA < 0
					   --      )

					   --UNION ALL
					   ----운영인센티브
					   --SELECT    A.ACCYYMM
					   --,     C.CD_DEPT           AS CD_BRANCH_O
					   --,     B.ORIGINEMPNO       AS NO_EMP_O
					   --,     B.ORIGINEMPNM       AS NM_EMP_O
					   --,     A.CONTACTNO
					   --,     A.MONTHTIMES        AS PAIDTIMES

					   --,     B.CONTACTDT
					   --,     A.INSURANCEFEE
					   --,     A.STNDINSURANCEFEE  AS RETURN_CVTP
					   --,     A.REDEMPREVIVAL     AS ISR_RETURN
					   --FROM  IS_INCOMEISR201_TYPE6               A
					   --      LEFT OUTER JOIN IS_ORIGINCONTACT    B   ON  B.ISRCORPCD = 'ISR201' AND A.CONTACTNO = B.CONTACTNO
					   --      LEFT OUTER JOIN HU_PERSON           C   ON  B.ORIGINEMPNO = C.NO_EMP
					   --WHERE A.ACCYYMM = @ACCYYMM
					   --AND       A.REDEMPREVIVAL < 0

					   UNION ALL
					   --2015.10.21  손민
					   --  신계약 환수조건 : 계약구분=해지 인 건
					   --  [회차는 -1 한 값, 승환계약여부=Y면 기준보험료의 60퍼센트한 값]
					   SELECT A.점포코드, 
					          A.증권번호, 
							  (A.회차 - 1)                  AS 회차, -- 월납회차 - 1
							  ISNULL(A.계약관리자,'')       AS 계약관리자, 
							  ''                            AS 계약구분정보,								   
		         			  ISNULL(A.계약상세정보,'')     AS 계약상세정보, 
	           									  
							  ISNULL(A.보험료, 0)			    AS 보험료, 
		         			  ISNULL(A.보험료, 0)			    AS 환수성적,
							  ISNULL(A.장기성과_환수_부활, 0)	AS 보험사환수액,

							  A.계약구분,
                              ''                          AS 납방1,
                              ''                          AS 납방2,
                              ''                          AS 납방3,
							  A.승환계약여부              AS 승환계약여부,
		         			  '장기비례'	              AS 비고
					   FROM    RAW_KB손보_신계약		   A   (NOLOCK)
					   WHERE   A.업적년월 = @업적년월
					   AND     A.계약구분 = '해지'  -- 계약구분 = 해지
	              
					) AA
			  GROUP BY AA.점포코드, AA.증권번호, AA.계약관리자, AA.계약구분정보	--AA.회차,
			 ) ZZ

       --1-4.일반/화재(C13) 자료 생성
	   --------------------------------------------------------------------------------------------------------------------//시작
	   SELECT BB.점포코드,
			  --@작업항목구분코드 AS 항목구분코드, 
			  --@작업항목코드     AS 항목코드,
			  BB.증권번호, 
	          MIN(CONVERT(SMALLINT, BB.회차))         AS 회차, 
	          BB.계약관리자, 
			  BB.계약구분정보, 
			  MAX(BB.계약상세정보) AS 계약상세정보,
	          
	          MAX(BB.보험료)       AS 금액_502,
			  MAX(BB.환수성적)     AS 금액_504,
			  SUM(BB.보험사환수액) AS 금액_507,
			  0                    AS 금액_509,
			  
			  MAX(BB.비고)	AS 비고
         INTO #일반화재_결과
	     FROM (
               SELECT XX.점포코드, 
			          XX.증권번호, 
					  XX.회차, 
	                  ISNULL(XX.계약관리자,'')      AS 계약관리자, 
	           	      ISNULL(XX.계약구분정보,'')    AS 계약구분정보,
	           	      ISNULL(XX.계약상세정보,'')    AS 계약상세정보,

		        	  ISNULL(YY.실보험료, 0)		AS 보험료,       
		        	  ISNULL(YY.총환산P, 0) 		AS 환수성적,	
					  ISNULL(XX.수수료계, 0)		AS 보험사환수액,

					  ISNULL(XX.월납기준보험료, 0)	AS 월납기준보험료,

	           	      '일반건별'				    AS 비고
                 FROM RAW_KB손보_일반건별	 	  XX (NOLOCK)
				      LEFT OUTER JOIN 계약마스터  YY (NOLOCK) ON YY.보험사코드 = @보험사코드 AND XX.증권번호 = YY.증권번호
                WHERE XX.업적년월 = @업적년월		 
				  AND ISNULL(XX.계약구분정보,'') = 'C13'  --C13(일반/화재)
              ) BB
        GROUP BY BB.점포코드, BB.증권번호, BB.계약관리자, BB.계약구분정보    --, BB.회차
		HAVING SUM(BB.월납기준보험료) < 0


	   --보험료(502) 구할때 유지/환수 중복될 수 있으므로 유지건이 있을경우에는 환수에 대한 보험료는 계산하지 않는다.
	   IF (@작업항목구분코드 = 'C01' AND @작업항목코드 IN ('502','ALL'))
	   BEGIN
	       --1.유지/환수 동시 존재시 : 환수에 대한 보험료 삭제
	       DELETE A
		     FROM #일반화재_결과 A
			      INNER JOIN #결과 B ON B.항목코드 = '502'  AND B.항목구분코드 = 'C01'
				                    AND A.증권번호 = B.증권번호 AND A.계약구분정보 = B.계약구분정보
            WHERE A.계약구분정보 = 'C13'  --C13(일반/화재)
			  ;
       END
	   --*****************************************************************************************************************************//끝


	   --C01_509 : 기지급수수료총액(환수용)
       IF ((@작업항목구분코드 = 'C01' AND @작업항목코드 IN ('509','ALL') AND EXISTS (SELECT 'X' FROM #임시계산항목 WHERE 항목코드 = '509'))) 
	   BEGIN
	        --1.장기
	        UPDATE ZZ
			   SET 금액_509 =  (CASE WHEN ZZ.계약구분정보 = 'C10'   --C10(감액)
		                         THEN 0
		                         ELSE CASE WHEN YY.보종코드 = '일반'
		                         	       THEN ISNULL(EC.GNR_RETURN_RATE, 0) * ISNULL(PC.PAY_CHARGE, 0)
		                         	       ELSE
		                         	       	  CASE WHEN YY.보종코드 = '일시' OR YY.납입주기 = '일시납'
		                         	       	  THEN ISNULL(EC.ONE_RETURN_RATE, 0) * ISNULL(PC.PAY_CHARGE, 0)
		                         	       	  ELSE ISNULL(PC.PAY_CHARGE, 0)
		                         	       	  END
		                         	       END
		                         END) 
			  FROM #중간작업                          ZZ   --#결과
			       INNER JOIN 계약마스터              YY (NOLOCK) ON YY.보험사코드 = @보험사코드 AND ZZ.증권번호 = YY.증권번호
			       INNER JOIN FAV5_BRANCH_ETC_CONFIG  EC (NOLOCK) ON ZZ.점포코드 = EC.CD_DEPT
				   LEFT OUTER JOIN	(
								      SELECT CONTACTNO,
								             SUM(PAY_CHARGE)	AS PAY_CHARGE
								      FROM	FAV5_PREMIUM_EACHDATA_RESULT	--WITH(INDEX=IX_FAV5_PREMIUM_EACHDATA_RESULT NOLOCK)
								      WHERE	ACCYYMM < @업적년월
								      AND	LEFT(ACCITEMCODE, 3) = 'F01'	--모집,유지 수수료
								      AND	ISRCORPCD = @보험사코드
								      AND	YN_TARGET = 'T'
								      GROUP BY CONTACTNO
								      )			PC	ON	ZZ.증권번호 = PC.CONTACTNO
             WHERE ZZ.계약구분정보 <> 'C13' 


	        --2.C13(일반/화재)
	        UPDATE ZZ
			   SET 금액_509 =  (CASE WHEN ZZ.계약구분정보 = 'C10'   --C10(감액)
		                         THEN 0
		                         ELSE CASE WHEN YY.보종코드 = '일반'
		                         	       THEN ISNULL(EC.GNR_RETURN_RATE, 0) * DBO.UFN_GET_VALUE_F0301_PREMIUM_SUM_V5(@업적년월, @보험사코드, ZZ.증권번호)
		                         	       ELSE
		                         	       	  CASE WHEN YY.보종코드 = '일시' OR YY.납입주기 = '일시납'
		                         	       	  THEN ISNULL(EC.ONE_RETURN_RATE, 0) * DBO.UFN_GET_VALUE_F0301_PREMIUM_SUM_V5(@업적년월, @보험사코드, ZZ.증권번호)
		                         	       	  ELSE 0     --DBO.UFN_GET_VALUE_F0301_PREMIUM_SUM_V5(@업적년월, @보험사코드, ZZ.증권번호)
		                         	       	  END
		                         	       END
		                         END) 
			  FROM #일반화재_결과                     ZZ   --#결과
			       INNER JOIN 계약마스터              YY (NOLOCK) ON YY.보험사코드 = @보험사코드 AND ZZ.증권번호 = YY.증권번호
			       INNER JOIN FAV5_BRANCH_ETC_CONFIG  EC (NOLOCK) ON ZZ.점포코드 = EC.CD_DEPT
             WHERE ZZ.계약구분정보 = 'C13'  --C13(일반/화재)
	   END


   
	   --최종자료 저장
	   --------------------------------------------------------------------------------------------------------------------//시작
	   IF (@작업항목코드 IN ('502','ALL') AND EXISTS (SELECT 'X' FROM #임시계산항목 WHERE 항목코드 = '502'))
	   BEGIN
	         --1.작업항목코드[502] : 보험료 저장
	         INSERT #결과 (점포코드, 항목구분코드, 항목코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액, 비고)
	         SELECT 점포코드, @작업항목구분코드, '502', 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액_502, 비고
	           FROM #중간작업
             
	         --2.작업항목코드[502] : 보험료 저장   --> 일반/화재(C13)
	         INSERT #결과 (점포코드, 항목구분코드, 항목코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액, 비고)
	         SELECT 점포코드, @작업항목구분코드, '502', 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액_502, 비고
	           FROM #일반화재_결과
       END

	   IF (@작업항목코드 IN ('504','ALL') AND EXISTS (SELECT 'X' FROM #임시계산항목 WHERE 항목코드 = '504'))
	   BEGIN
	         --1.작업항목코드[504] : 환수성적 저장
	         INSERT #결과 (점포코드, 항목구분코드, 항목코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액, 비고)
	         SELECT 점포코드, @작업항목구분코드, '504', 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액_504, 비고
	           FROM #중간작업
			 
	         --2.작업항목코드[504] : 환수성적 저장   --> 일반/화재(C13)
	         INSERT #결과 (점포코드, 항목구분코드, 항목코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액, 비고)
	         SELECT 점포코드, @작업항목구분코드, '504', 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액_504, 비고
	           FROM #일반화재_결과
       END

	   IF (@작업항목코드 IN ('507','ALL') AND EXISTS (SELECT 'X' FROM #임시계산항목 WHERE 항목코드 = '507'))
	   BEGIN
	         --1.작업항목코드[507] : 보험사환수액(환수) 저장
	         INSERT #결과 (점포코드, 항목구분코드, 항목코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액, 비고)
	         SELECT 점포코드, @작업항목구분코드, '507', 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액_507, 비고
	           FROM #중간작업

	         --2.작업항목코드[507] : 보험사환수액(환수) 저장   --> 일반/화재(C13)
	         INSERT #결과 (점포코드, 항목구분코드, 항목코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액, 비고)
	         SELECT 점포코드, @작업항목구분코드, '507', 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액_507, 비고
	           FROM #일반화재_결과
       END

	   IF (@작업항목코드 IN ('509','ALL') AND EXISTS (SELECT 'X' FROM #임시계산항목 WHERE 항목코드 = '509'))
	   BEGIN
	         --1.작업항목코드[509] : 기지급수수료총액(환수용) 저장
	         INSERT #결과 (점포코드, 항목구분코드, 항목코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액, 비고)
	         SELECT 점포코드, @작업항목구분코드, '509', 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액_509, 비고
	           FROM #중간작업

	         --2.작업항목코드[509] : 기지급수수료총액(환수용) 저장   --> 일반/화재(C13)
	         INSERT #결과 (점포코드, 항목구분코드, 항목코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액, 비고)
	         SELECT 점포코드, @작업항목구분코드, '509', 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액_509, 비고
	           FROM #일반화재_결과
       END

	   TRUNCATE TABLE #중간작업;

	   --3.임시테이블 삭제
	   DROP TABLE #일반화재_결과;
	   --------------------------------------------------------------------------------------------------------------------//끝 
  END 

--4.부활 자료 생성
--  C01_502 : 보험료
--  C01_505 : 부활성적
--  C01_508 : 보험사부활액(부활)
--  C01_510 : 마지막환수금액(부활용) 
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
	           SELECT BB.점포코드, 
		        	  BB.증권번호, 
		        	  BB.회차, 
		        	  BB.계약관리자, 
		        	  BB.계약구분정보, 
                      MAX(BB.계약상세정보) AS 계약상세정보,
	                  MAX(BB.보험료)       AS 보험료,
	                  MAX(BB.부활성적)     AS 부활성적,
		        	  SUM(BB.보험사부활액) AS 보험사부활액,
		        	  MAX(BB.비고)         AS 비고
	             FROM (
					   --장기성과
					   SELECT A.점포코드, 
					          A.증권번호, 
							  A.회차, 
							  ISNULL(A.계약관리자,'')				AS 계약관리자, 
	           				  'C09'                                 AS 계약구분정보, --ISNULL(계약구분정보,'')	AS 계약구분정보,
	           				  ISNULL(A.계약상세정보,'')				AS 계약상세정보,

							  ISNULL(A.보험료, 0)					AS 보험료, 
	           				  ISNULL(A.기준보험료, 0)				AS 부활성적,
							  ISNULL(A.장기성과환수부활, 0)			AS 보험사부활액,
	           				  '장기성과'							AS 비고
						 FROM RAW_KB손보_장기성과				A (NOLOCK)
						WHERE 업적년월 = @업적년월
						--AND       A.CONTACTGB = '부활'
						--2013.11.14    손민
						AND     A.익월취소구분 <> '전월환수(完)'
						AND     A.회차 <> '0'
						AND     A.구분 = '부활'

						UNION ALL
						--장기비례
						SELECT A.점포코드, 
						       A.증권번호, 
							   A.회차, 
							   ISNULL(A.계약관리자,'')				AS 계약관리자, 
	           				   'C09'                                AS 계약구분정보, --ISNULL(계약구분정보,'')	AS 계약구분정보,
	           				   ISNULL(A.계약상세정보,'')			AS 계약상세정보,

							   ISNULL(A.보험료, 0)					AS 보험료, 
	           				   ISNULL(A.환산보험료, 0)				AS 부활성적,
							   ISNULL(A.수수료, 0)					AS 보험사부활액,
	           				   '장기비례'							AS 비고
						FROM    RAW_KB손보_장기비례                       A    (NOLOCK)
                
						WHERE  A.업적년월 = @업적년월
						AND    A.구분번호 = '부활'

					  ) BB
				GROUP BY BB.점포코드, BB.증권번호, BB.회차, BB.계약관리자, BB.계약구분정보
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
      INSERT Pay_KB손보 (업적년월, 점포코드, 항목구분코드, 항목코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액, 비고)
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
	        FROM Pay_KB손보 (NOLOCK)
	       WHERE 업적년월 = @업적년월
		     AND 항목구분코드 = 'C01'     --실적 (C01)
			 AND 항목코드 LIKE '5%'       --FP건별 생성 작업(C01_500번대)
	       GROUP BY 항목구분코드, 항목코드
	 END
	 ELSE IF (@작업항목코드 <> 'ALL')
	 BEGIN
          INSERT #실적상세(점포코드, 항목구분코드, 항목코드, 금액)
	      SELECT @점포코드, @작업항목구분코드, @작업항목코드, SUM(금액) AS 금액
	        FROM Pay_KB손보 (NOLOCK)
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


