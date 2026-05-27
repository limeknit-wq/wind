

/***************************************************************/
/*
-- 작성일	:	2016.06.28
-- 작성자	:	B.S.H
-- 설명		:	흥국화재(ISR208)  FP건별 (계약상태, 환산, 부활, 환수환산성적) 계산 공통
                
-- 변경이력	:	

-- 참고사항
   --1. FP건별 자료를 위한 계산이므로 점포별 계산 및 이력은 하지 않는다.(※회사 전체 일괄계산만 적용)
   
-- 기존 PROC : EXEC	[K-TMAS]..[USP_FAPremiumLongShortInsDataV5_ISR208_ROWDATA] '201510'	,'','',''	,'','','',''		,'1','ADMIN'

-- PROC : EXEC [GaSysII]..[P_InComeCalcPgm_흥국화재_FP건별_기초자료_일괄테스트] '201701', '0000000001', 'BATCH', 'JISA',    'C01', 'ALL', 'ADMIN'  --지사용
-- PROC : EXEC [GaSysII]..[P_InComeCalcPgm_흥국화재_FP건별_기초자료_일괄테스트] '201701', '0000000001', 'BATCH', 'COMPANY', 'C01', 'ALL', 'ADMIN'  --회사용

-- Drop Proc [P_InComeCalcPgm_흥국화재_FP건별_기초자료]
*/
/***************************************************************/

CREATE PROC [dbo].[P_InComeCalcPgm_흥국화재_FP건별_기초자료]    
  @업적년월         VARCHAR(6),
  @점포코드         VARCHAR(10),
  @작업구분         VARCHAR(10),  --BATCH(일괄작업) / INDIVIDUAL(개별작업) / SPECIAL(특정수수료항목)
  @작업내용         VARCHAR(10),  --JISA(지사) / COMPANY(회사)
  @작업항목구분코드	VARCHAR(10),  --항목구분코드별 작업시 / 특정수수료항목계산(SPECIAL) (입력값: 항목구분코드 = C01)
  @작업항목코드	    VARCHAR(10),  --특정수수료항목계산:SPECIAL 일때만 사용 (입력값: 항목코드 = 501, 502, 503), FP건별 일괄정상시 = ALL
  @작업자	        VARCHAR(10)	
AS  
SET QUOTED_IDENTIFIER ON    
SET NOCOUNT ON   

DECLARE
 @보험사코드              VARCHAR(10)

SET @보험사코드 = 'ISR208'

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
                         1.[FP건별사용] 수수료항목 임시저장 작업 (시작)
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
                         1.[FP건별사용] 수수료항목 임시저장 작업 (끝)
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
               --계약건별실적
               SELECT XX.점포코드, 
			          XX.증권번호, 			          
					  (CASE WHEN XX.납방 = '년납'
							THEN DATEDIFF(MM, XX.계약일, @업적년월 + '01') + 1
							ELSE XX.회차
							END) 				 AS 회차,
	                  ISNULL(XX.계약관리자,'')   AS 계약관리자,
			   	      'C02'                      AS 계약구분정보,  --ISNULL(XX.계약구분정보,'') AS 계약구분정보,
		        	  ISNULL(XX.계약상세정보,'') AS 계약상세정보, 
		        	  
			   
					  (ISNULL(XX.계약관리, 0)    +
					   ISNULL(XX.고객관리, 0)    +
					   ISNULL(XX.종판수수료, 0)  +
					   ISNULL(XX.유지보수, 0)    +
					   ISNULL(XX.모집, 0)  )     AS 보험사환수액,
			    
					  '계약건별실적'             AS 비고
                 FROM RAW_흥국화재_계약건별실적        XX (NOLOCK)
			       --LEFT OUTER JOIN 계약마스터 YY (NOLOCK) ON	YY.보험사코드 = @보험사코드 AND XX.증권번호 = YY.증권번호
			  	  LEFT OUTER JOIN (
			  	  				   SELECT 업적년월,
			  	  				          점포코드,
			  	  				   	      증권번호
			  	  				     FROM RAW_흥국화재_계약건별실적  (NOLOCK) 
			  	  				    WHERE 업적년월 = @업적년월
			  	  				    --2014.09.18손민
			  	  				    --2015.01.19 주석처리 손민
			  	  				    --AND		SAVEDT < '201406'
			  	  				    GROUP BY 업적년월, 점포코드, 증권번호
			  	  				    HAVING (  ISNULL(SUM(계약관리),0)
			  	  				   	        + ISNULL(SUM(고객관리),0)
			  	  				   	        + ISNULL(SUM(종판수수료),0)
			  	  				   	        + ISNULL(SUM(유지보수),0)
			  	  				   	        + ISNULL(SUM(모집),0)
			  	  				   		   ) = 0
			  	  				   ) EE ON XX.업적년월 = EE.업적년월 AND XX.점포코드 = EE.점포코드 AND XX.증권번호 = EE.증권번호
                WHERE XX.업적년월 = @업적년월
				   AND XX.보험료 >= 0
				   --2013.11.15	손민
				   AND XX.상태 IN ('신규','계속','계속분취소','증감','오류입금취','입금취소','')	--상태 공백추가 OH.J.S
					  --2014.09.18	손민
				   AND (
                  			 ISNULL(XX.계약관리,0)
                  		   + ISNULL(XX.고객관리,0)
                  		   + ISNULL(XX.종판수수료,0)
                  		   + ISNULL(XX.유지보수,0)
                  		   + ISNULL(XX.모집,0)
                  			) > 0
				   AND EE.증권번호 IS NULL
				) AA
				LEFT OUTER JOIN (
			  					   --계약건별실적 증권번호 합산 (-)마이너스 제외하기 위해
			  					   SELECT 업적년월,
			  				    		  점포코드,
			  				    		  증권번호
			  						 FROM RAW_흥국화재_계약건별실적  (NOLOCK) 
			  						WHERE 업적년월 = @업적년월
			  						  --AND ISNULL(CONVERT(SMALLINT, 회차), 0) BETWEEN @S_PAIDTIMES AND @E_PAIDTIMES
			  						GROUP BY 업적년월, 점포코드, 증권번호
			  	  					HAVING (  ISNULL(SUM(계약관리),0)
			  	  							+ ISNULL(SUM(고객관리),0)
			  	  							+ ISNULL(SUM(종판수수료),0)
			  	  							+ ISNULL(SUM(유지보수),0)
			  	  							+ ISNULL(SUM(모집),0)
			  	  						   ) < 0
			  					 )	WW	ON	@업적년월 = WW.업적년월 AND AA.점포코드 = WW.점포코드 AND AA.증권번호 = WW.증권번호
				LEFT OUTER JOIN 계약마스터				BB	(NOLOCK) ON	BB.보험사코드 = @보험사코드 AND AA.증권번호 = BB.증권번호
				
		WHERE WW.증권번호 IS NULL
		GROUP BY AA.점포코드, AA.증권번호, AA.회차, AA.계약관리자, AA.계약구분정보, BB.납입주기, BB.보종코드
		HAVING SUM(AA.보험사환수액) >= 0
		;
		

		--2015.01.20
		--계약일 201406월이후 회차 3~6회차 지급수수료=0 포함
		--2015.12.09
		--계약일 201505월이후 회차 2~6회차 지급수수료=0 포함
		--2015.12.10
		--상태 <> '취소'
		--2015.12.15
		--계약일 201406월이후 원복
		INSERT #중간작업 (점포코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액, 비고_500, 비고_512, 비고_513)
		SELECT AA.점포코드, 
			  AA.증권번호, 
			  AA.회차, 
			  AA.계약관리자, 
			  AA.계약구분정보, 
			  MAX(AA.계약상세정보)  AS 계약상세정보,
	          0						AS 금액,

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
                  SELECT XX.업적년월,
		              XX.점포코드, 
		              XX.증권번호, 
		              (CASE WHEN XX.납방 = '년납'
							THEN DATEDIFF(MM, XX.계약일, @업적년월 + '01') + 1
							ELSE XX.회차
							END) 				 AS 회차,
	                  ISNULL(XX.계약관리자,'')   AS 계약관리자,
		       	      'C02'                      AS 계약구분정보,  --ISNULL(XX.계약구분정보,'') AS 계약구분정보,
		           	  ISNULL(XX.계약상세정보,'') AS 계약상세정보, 
		        
					  XX.상태,
					'계약건별실적'               AS 비고
                 FROM RAW_흥국화재_계약건별실적        XX (NOLOCK)
		           --LEFT OUTER JOIN 계약마스터 YY (NOLOCK) ON	YY.보험사코드 = @보험사코드 AND XX.증권번호 = YY.증권번호				        	  
                WHERE XX.업적년월 = @업적년월
					AND XX.계약일 >= '201406'
					AND ISNULL(CONVERT(SMALLINT, XX.회차), 0) BETWEEN 2 AND 6                         
                    AND (
                         ISNULL(XX.계약관리,0)
                       + ISNULL(XX.고객관리,0)
                       + ISNULL(XX.종판수수료,0)
                       + ISNULL(XX.유지보수,0)
                       + ISNULL(XX.모집,0)
                    	) = 0
                     AND XX.상태 <> '부활'
                  ) AA
				  LEFT OUTER JOIN 계약마스터				BB	(NOLOCK) ON	BB.보험사코드 = @보험사코드 AND AA.증권번호 = BB.증권번호
			WHERE	1=1
			AND		AA.업적년월 = @업적년월
		    GROUP BY AA.점포코드, AA.증권번호, AA.회차, AA.계약관리자, AA.계약구분정보, BB.납입주기, BB.보종코드
		    --2015.12.10
				--HAVING MAX(AA.상태) <> '취소'
				--2016.08.05
				HAVING MAX(AA.상태) = '계속'
           ;
           
			--부활건 중 유지분
		   INSERT #중간작업 (점포코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액, 비고_500, 비고_512, 비고_513)
	       SELECT AA.점포코드, 
			  AA.증권번호, 
			  AA.회차, 
			  AA.계약관리자, 
			  AA.계약구분정보, 
			  MAX(AA.계약상세정보)  AS 계약상세정보,
	          0						AS 금액,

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
                  SELECT XX.업적년월,
		              XX.점포코드, 
		              XX.증권번호, 
		              XX.회차, 
	                  ISNULL(XX.계약관리자,'')   AS 계약관리자,
		       	      'C02'                      AS 계약구분정보,  --ISNULL(XX.계약구분정보,'') AS 계약구분정보,
		           	  ISNULL(XX.계약상세정보,'') AS 계약상세정보, 
		           	  
			          XX.상태,
		              '계약건별실적'             AS 비고
                 FROM RAW_흥국화재_계약건별실적        XX (NOLOCK)
		           --LEFT OUTER JOIN 계약마스터 YY (NOLOCK) ON	YY.보험사코드 = @보험사코드 AND XX.증권번호 = YY.증권번호
		      	   -- LEFT OUTER JOIN (
		      	   -- 				   SELECT 업적년월,
		      	   -- 				          점포코드,
		      	   -- 				   	      증권번호,
				   --					  MIN(CONVERT(SMALLINT, 회차))	AS 회차
		      	   -- 				     FROM RAW_흥국화재_계약건별실적  (NOLOCK) 
		      	   -- 				    WHERE 업적년월 = @업적년월
				   --				  AND 상태 = '부활'
		      	   -- 				    GROUP BY 업적년월, 점포코드, 증권번호
		      	   -- 				   ) EE ON XX.업적년월 = EE.업적년월 AND XX.점포코드 = EE.점포코드 AND XX.증권번호 = EE.증권번호 AND XX.회차 = CONVERT(SMALLINT, EE.회차)
                   WHERE XX.업적년월 = @업적년월				         
                     AND XX.상태 = '부활'
					 AND XX.보험료 <> 0
					 --AND EE.증권번호 IS NOT NULL
				) AA
				LEFT OUTER JOIN 계약마스터				BB	(NOLOCK) ON	BB.보험사코드 = @보험사코드 AND AA.증권번호 = BB.증권번호
		GROUP BY AA.업적년월, AA.점포코드, AA.증권번호, AA.회차, AA.계약관리자, AA.계약구분정보, BB.납입주기, BB.보종코드
		;

       --1-2.환수 자료 생성
       --INSERT #결과 (점포코드, 항목구분코드, 항목코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액, 비고)
	   INSERT #중간작업 (점포코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액, 비고_500, 비고_512, 비고_513)
	   SELECT CC.점포코드,
			  CC.증권번호, 
			  MIN(ISNULL(CONVERT(SMALLINT,CC.회차), 0))	AS 회차, 
			  CC.계약관리자, 
			  CC.계약구분정보, 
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
				--계약건별실적(취소건 제외)
                SELECT XX.점포코드, 
		               XX.증권번호,
					   --2015.02.16 손민
					   --CASE WHEN XX.상태 IN ('해지','실효','증감')
					   --2016.08.09		손민
					   (CASE WHEN XX.상태 IN ('해지','실효','증감','고지위반해','고지위반해지','무보상해지')
					      THEN CAST(XX.회차 AS SMALLINT) - 1
					      ELSE XX.회차
					      END)						AS 회차, 
					   ISNULL(XX.계약관리자,'')     AS 계약관리자, 

		               (CASE WHEN XX.상태 = '증감' 
							 THEN 'C10' 
							 ELSE 'C08' 
							 END)                   AS 계약구분정보,   --C08(환수), C10(감액), C11(승환)

		               ISNULL(XX.계약상세정보,'')   AS 계약상세정보, 
		               
                       XX.상태						AS 계약구분,	           
		               '계약건별실적'				AS 비고
                FROM RAW_흥국화재_계약건별실적   XX (NOLOCK)
		            LEFT OUTER JOIN 계약마스터 YY (NOLOCK) ON	YY.보험사코드 = @보험사코드 AND XX.증권번호 = YY.증권번호
				    LEFT OUTER JOIN (
				     				   SELECT 업적년월,
				      				   	      증권번호,
											  회차
				    	  	  	         FROM RAW_흥국화재_계약건별실적  (NOLOCK) 
				    	  				WHERE 업적년월 = @업적년월
				    	  			 GROUP BY 업적년월, 증권번호, 회차
				    	  			   HAVING (  ISNULL(SUM(계약관리),0)
				    	  				       + ISNULL(SUM(고객관리),0)
				    	  				       + ISNULL(SUM(종판수수료),0)
				    	  				       + ISNULL(SUM(유지보수),0)
				    	  				       + ISNULL(SUM(모집),0)
				    	  				      ) = 0
								              AND COUNT(증권번호) > 1
				    	  				   ) EE ON XX.업적년월 = EE.업적년월 AND XX.증권번호 = EE.증권번호 AND XX.회차 = EE.회차
										                       
                    --전체 수수료합 < 0인 건만 환수건으로 반영(※2016.11.03 백성흠 추가)
				    LEFT OUTER JOIN (
				     				   SELECT 업적년월,
				      				   	      증권번호,
											  회차,
											  (  ISNULL(SUM(계약관리),0)
				    	  				       + ISNULL(SUM(고객관리),0)
				    	  				       + ISNULL(SUM(종판수수료),0)
				    	  				       + ISNULL(SUM(유지보수),0)
				    	  				       + ISNULL(SUM(모집),0)
				    	  				      ) AS 전체수수료금액
				    	  	  	         FROM RAW_흥국화재_계약건별실적  (NOLOCK) 
				    	  				WHERE 업적년월 = @업적년월
										AND 상태 IN ('고지위반해지','해지','실효','철회','인수거부','취소','환불(기타)','이재소멸','증감','','무보상해지')			--2017.03.10 추가
				    	  			    GROUP BY 업적년월, 증권번호, 회차	
				    	  				   ) FF ON XX.업적년월 = FF.업적년월 AND XX.증권번호 = FF.증권번호 AND XX.회차 = FF.회차
                   
                   WHERE XX.업적년월 = @업적년월
				     AND XX.상태 IN ('고지위반해지','해지','실효','철회','인수거부','취소','환불(기타)','이재소멸','증감','','무보상해지')                  
		             AND (   ISNULL(XX.계약관리,0)
                     	   + ISNULL(XX.고객관리,0)
                     	   + ISNULL(XX.종판수수료,0)
                     	   + ISNULL(XX.유지보수,0)
                     	   + ISNULL(XX.모집,0)
                     		) < 0
                     AND EE.증권번호 IS NULL
			         AND FF.전체수수료금액 < 0  --(-)금액만 반영
				) CC
				LEFT OUTER JOIN 계약마스터				BB	(NOLOCK) ON	BB.보험사코드 = @보험사코드 AND CC.증권번호 = BB.증권번호
			GROUP BY CC.점포코드, CC.증권번호, CC.계약관리자, CC.계약구분정보, BB.납입주기, BB.보종코드  --, CC.회차

       --1-3.부활 자료 생성
	   --INSERT #결과 (점포코드, 항목구분코드, 항목코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액, 비고)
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
			   --성과
               SELECT XX.점포코드, 
					  XX.증권번호, 
					  XX.회차, 
	                  ISNULL(XX.계약관리자,'')      AS 계약관리자, 
	           	      'C09'                         AS 계약구분정보,  --ISNULL(XX.계약구분정보,'') AS 계약구분정보,
	           	      ISNULL(XX.계약상세정보,'')    AS 계약상세정보,

	           	      '계약건별실적'                AS 비고
                 FROM RAW_흥국화재_계약건별실적    XX (NOLOCK)
			 	  INNER JOIN (
			 	  			   SELECT 업적년월,
			 	  			   	      증권번호,
									  MIN(CONVERT(SMALLINT, 회차)) AS 회차
			 	  			     FROM RAW_흥국화재_계약건별실적  (NOLOCK) 
			 	  			    WHERE 업적년월 = @업적년월
								  AND 상태 = '부활'
			 	  			 GROUP BY 업적년월, 증권번호
			 	  			   ) EE ON XX.업적년월 = EE.업적년월 AND XX.증권번호 = EE.증권번호 AND XX.회차 = EE.회차						   
							WHERE XX.업적년월 = @업적년월
							  AND XX.상태 = '부활'
              ) BB
			  LEFT OUTER JOIN 계약마스터				CC	(NOLOCK) ON	CC.보험사코드 = @보험사코드 AND BB.증권번호 = CC.증권번호
        GROUP BY BB.점포코드, BB.증권번호, BB.회차, BB.계약관리자, BB.계약구분정보, CC.납입주기, CC.보종코드
		;

       --1-4.일반/화재(C13) 자료 생성
	   --------------------------------------------------------------------------------------------------------------------//시작	   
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
	           	      '일반'					    AS 비고
                 FROM RAW_흥국화재_일반	 		XX (NOLOCK)						       
                WHERE XX.업적년월 = @업적년월		 
				  AND ISNULL(XX.계약구분정보,'') = 'C13'  --C13(일반/화재)
              ) BB
			  LEFT OUTER JOIN 계약마스터				CC	(NOLOCK) ON	CC.보험사코드 = @보험사코드 AND BB.증권번호 = CC.증권번호
        GROUP BY BB.점포코드, BB.증권번호, BB.계약관리자, BB.계약구분정보, CC.납입주기, CC.보종코드      --, BB.회차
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
--  C01_512 : 납입주기
--  C01_513 : 보종 
IF (@작업항목구분코드 = 'C01' AND @작업항목코드 IN ('502','503','506','ALL') AND @작업내용 = 'JISA' AND @작업구분 IN ('BATCH','SPECIAL'))
BEGIN  
       
	   INSERT #중간작업 (점포코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액_502, 금액_503, 금액_506, 비고)
	   SELECT RD.점포코드, 
			  RD.증권번호, 
			  RD.회차, 
			  RD.계약관리자, 
			  RD.계약구분정보, 
			  MAX(RD.계약상세정보) AS 계약상세정보,

	          MAX(RD.보험료)   AS 금액_502,
			  MAX(RD.환산성적) AS 금액_503,
			  SUM(RD.금액)	   AS 금액_506,

			  MAX(RD.비고)	AS 비고
	     FROM (
		       --1.로직
	           SELECT AA.점포코드, 
	             	  AA.증권번호, 
	             	  AA.회차, 
	             	  AA.계약관리자, 
	             	  AA.계약구분정보, 
	             	  MAX(AA.계약상세정보) AS 계약상세정보,
	                  MAX(AA.보험료)       AS 보험료,   
	           	      MAX(AA.환산성적)     AS 환산성적,
	           	      SUM(AA.보험사지급액) AS 금액,
	           	      MAX(AA.비고)         AS 비고
	            FROM (
					  --계약건별실적
                      SELECT XX.업적년월,
			                 XX.점포코드, 
			                 XX.증권번호, 
			                 (CASE WHEN XX.납방 = '년납'
							       THEN DATEDIFF(MM, XX.계약일, @업적년월 + '01') + 1
							       ELSE XX.회차
							       END) 			    AS 회차,
	                         ISNULL(XX.계약관리자,'')   AS 계약관리자,
			          	     'C02'                      AS 계약구분정보,  --ISNULL(XX.계약구분정보,'') AS 계약구분정보,
		               	     ISNULL(XX.계약상세정보,'') AS 계약상세정보, 
		               	  
                             XX.보험료                  AS 보험료,       --원장 보험료 사용
			                 XX.수정보험료              AS 환산성적,					  			  
			          	     ISNULL(XX.모집, 0)         AS 보험사지급액,
			          
					         (ISNULL(XX.계약관리, 0)    +
					          ISNULL(XX.고객관리, 0)    +
					          ISNULL(XX.종판수수료, 0)  +
					          ISNULL(XX.유지보수, 0)    +
					          ISNULL(XX.모집, 0)  )     AS 보험사환수액,
					         
					         '계약건별실적'             AS 비고
                        FROM RAW_흥국화재_계약건별실적        XX (NOLOCK)
				             --LEFT OUTER JOIN 계약마스터 YY (NOLOCK) ON	YY.보험사코드 = @보험사코드 AND XX.증권번호 = YY.증권번호
				        	  LEFT OUTER JOIN (
				        	  				   SELECT 업적년월,
				        	  				          점포코드,
				        	  				   	      증권번호
				        	  				     FROM RAW_흥국화재_계약건별실적  (NOLOCK) 
				        	  				    WHERE 업적년월 = @업적년월
				        	  				   --2014.09.18손민
				        	  				   --2015.01.19 주석처리 손민
				        	  				   --AND		SAVEDT < '201406'
				        	  				    GROUP BY 업적년월, 점포코드, 증권번호
				        	  				    HAVING (  ISNULL(SUM(계약관리),0)
				        	  				   	        + ISNULL(SUM(고객관리),0)
				        	  				   	        + ISNULL(SUM(종판수수료),0)
				        	  				   	        + ISNULL(SUM(유지보수),0)
				        	  				   	        + ISNULL(SUM(모집),0)
				        	  				   		   ) = 0
				        	  				   ) EE ON XX.업적년월 = EE.업적년월 AND XX.점포코드 = EE.점포코드 AND XX.증권번호 = EE.증권번호
                       WHERE XX.업적년월 = @업적년월
				         AND XX.보험료 >= 0
				         --2013.11.15	손민
				         AND XX.상태 IN ('신규','계속','계속분취소','증감','오류입금취','입금취소','')	--상태 공백추가 OH.J.S
                         --2014.09.18	손민
                         AND (
                         	     ISNULL(XX.계약관리,0)
                         	   + ISNULL(XX.고객관리,0)
                         	   + ISNULL(XX.종판수수료,0)
                         	   + ISNULL(XX.유지보수,0)
                         	   + ISNULL(XX.모집,0)
                         		) > 0
                         AND EE.증권번호 IS NULL
                      ) AA
                        LEFT OUTER JOIN (
				        				   --계약건별실적 증권번호 합산 (-)마이너스 제외하기 위해
				        				   SELECT 업적년월,
				        				    	  점포코드,
				        				    	  증권번호
				        				     FROM RAW_흥국화재_계약건별실적  (NOLOCK) 
				        				    WHERE 업적년월 = @업적년월
				        				      --AND ISNULL(CONVERT(SMALLINT, 회차), 0) BETWEEN @S_PAIDTIMES AND @E_PAIDTIMES
				        				    GROUP BY 업적년월, 점포코드, 증권번호
				        	  				HAVING (  ISNULL(SUM(계약관리),0)
				        	  				        + ISNULL(SUM(고객관리),0)
				        	  				        + ISNULL(SUM(종판수수료),0)
				        	  				        + ISNULL(SUM(유지보수),0)
				        	  				        + ISNULL(SUM(모집),0)
				        	  					   ) < 0
				        				 )	WW	ON	AA.업적년월 = WW.업적년월 AND AA.점포코드 = WW.점포코드 AND AA.증권번호 = WW.증권번호
                WHERE WW.증권번호 IS NULL
		        GROUP BY AA.점포코드, AA.증권번호, AA.회차, AA.계약관리자, AA.계약구분정보
		        HAVING SUM(AA.보험사환수액) >= 0

               UNION ALL

			   --2.로직
			   --2015.01.20
			   --계약일 201406월이후 회차 3~6회차 지급수수료=0 포함
			   --2015.12.09
			   --계약일 201505월이후 회차 2~6회차 지급수수료=0 포함
			   --2015.12.10
			   --상태 <> '취소'
			   --2015.12.15
			   --계약일 201406월이후 원복
	           SELECT AA.점포코드, 
	             	  AA.증권번호, 
	             	  AA.회차, 
	             	  AA.계약관리자, 
	             	  AA.계약구분정보, 
	             	  MAX(AA.계약상세정보) AS 계약상세정보,
	                  MAX(AA.보험료)       AS 보험료,   
	           	      MAX(AA.환산성적)     AS 환산성적,
	           	      SUM(AA.보험사지급액) AS 금액,
	           	      MAX(AA.비고)         AS 비고
	            FROM (
                      SELECT XX.업적년월,
			                 XX.점포코드, 
			                 XX.증권번호, 
			                 (CASE WHEN XX.납방 = '년납'
							       THEN DATEDIFF(MM, XX.계약일, @업적년월 + '01') + 1
							       ELSE XX.회차
							       END) 			    AS 회차,
	                         ISNULL(XX.계약관리자,'')   AS 계약관리자,
			          	     'C02'                      AS 계약구분정보,  --ISNULL(XX.계약구분정보,'') AS 계약구분정보,
		               	     ISNULL(XX.계약상세정보,'') AS 계약상세정보, 
		               	  
                             XX.보험료                  AS 보험료,       --원장 보험료 사용
			                 XX.수정보험료              AS 환산성적,					  			  
			          	     ISNULL(XX.모집, 0)         AS 보험사지급액,
			          
					         (ISNULL(XX.계약관리, 0)    +
					          ISNULL(XX.고객관리, 0)    +
					          ISNULL(XX.종판수수료, 0)  +
					          ISNULL(XX.유지보수, 0)    +
					          ISNULL(XX.모집, 0)  )     AS 보험사환수액,
					         
							 XX.상태,
					         '계약건별실적'             AS 비고
                        FROM RAW_흥국화재_계약건별실적        XX (NOLOCK)
				             --LEFT OUTER JOIN 계약마스터 YY (NOLOCK) ON	YY.보험사코드 = @보험사코드 AND XX.증권번호 = YY.증권번호				        	  
                       WHERE XX.업적년월 = @업적년월
				         AND XX.계약일 >= '201406'
				         AND ISNULL(CONVERT(SMALLINT, XX.회차), 0) BETWEEN 2 AND 6                         
                         AND (
                         	     ISNULL(XX.계약관리,0)
                         	   + ISNULL(XX.고객관리,0)
                         	   + ISNULL(XX.종판수수료,0)
                         	   + ISNULL(XX.유지보수,0)
                         	   + ISNULL(XX.모집,0)
                         		) = 0
                         AND XX.상태 <> '부활'
                      ) AA
		        GROUP BY AA.점포코드, AA.증권번호, AA.회차, AA.계약관리자, AA.계약구분정보
		        --2015.12.10
				--HAVING MAX(AA.상태) <> '취소'
				--2016.08.05
				HAVING MAX(AA.상태) = '계속'

               UNION ALL

			   --3.로직
			   --부활건 중 유지분
	           SELECT AA.점포코드, 
	             	  AA.증권번호, 
	             	  AA.회차, 
	             	  AA.계약관리자, 
	             	  AA.계약구분정보, 
	             	  AA.계약상세정보,
	                  AA.보험료,   
	           	      AA.환산성적,
	           	      AA.보험사지급액  AS 금액,
	           	      AA.비고
	            FROM (
                      SELECT XX.업적년월,
			                 XX.점포코드, 
			                 XX.증권번호, 
			                 XX.회차, 
	                         ISNULL(XX.계약관리자,'')   AS 계약관리자,
			          	     'C02'                      AS 계약구분정보,  --ISNULL(XX.계약구분정보,'') AS 계약구분정보,
		               	     ISNULL(XX.계약상세정보,'') AS 계약상세정보, 
		               	  
                             XX.보험료                  AS 보험료,       --원장 보험료 사용
			                 XX.수정보험료              AS 환산성적,					  			  
			          	     ISNULL(XX.모집, 0)         AS 보험사지급액,
					         
							 XX.상태,
					         '계약건별실적'             AS 비고
                        FROM RAW_흥국화재_계약건별실적        XX (NOLOCK)
				             --LEFT OUTER JOIN 계약마스터 YY (NOLOCK) ON	YY.보험사코드 = @보험사코드 AND XX.증권번호 = YY.증권번호
				        	 -- LEFT OUTER JOIN (
				        	 -- 				   SELECT 업적년월,
				        	 -- 				          점포코드,
				        	 -- 				   	      증권번호,
							--						  MIN(CONVERT(SMALLINT, 회차))	AS 회차
				        	 -- 				     FROM RAW_흥국화재_계약건별실적  (NOLOCK) 
				        	 -- 				    WHERE 업적년월 = @업적년월
							--					  AND 상태 = '부활'
				        	 -- 				    GROUP BY 업적년월, 점포코드, 증권번호
				        	 -- 				   ) EE ON XX.업적년월 = EE.업적년월 AND XX.점포코드 = EE.점포코드 AND XX.증권번호 = EE.증권번호 AND XX.회차 = CONVERT(SMALLINT, EE.회차)
                       WHERE XX.업적년월 = @업적년월				         
                         AND XX.상태 = '부활'
						 AND XX.보험료 <> 0
						 --AND EE.증권번호 IS NOT NULL
                      ) AA		        
		        ) RD
			GROUP BY RD.점포코드, RD.증권번호, RD.회차, RD.계약관리자, RD.계약구분정보


       --1-4.일반/화재(C13) 자료 생성
	   --------------------------------------------------------------------------------------------------------------------//시작	   
	   INSERT #중간작업 (점포코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액_502, 금액_503, 금액_506, 비고)
	   SELECT BB.점포코드,
			  BB.증권번호, 
	          MIN(CONVERT(SMALLINT, BB.회차))         AS 회차, 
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

		        	  ISNULL(XX.보험료, 0)		    AS 보험료,       
		        	  ISNULL(YY.총환산P, 0)			AS 환산성적,	
					  ISNULL(XX.모집, 0)			AS 보험사지급액,

	           	      '일반'					    AS 비고
                 FROM RAW_흥국화재_일반	 		  XX (NOLOCK)
				      LEFT OUTER JOIN 계약마스터  YY (NOLOCK) ON YY.보험사코드 = @보험사코드 AND XX.증권번호 = YY.증권번호
                WHERE XX.업적년월 = @업적년월		 
				  AND ISNULL(XX.계약구분정보,'') = 'C13'  --C13(일반/화재)
				  AND XX.보험료 > 0
              ) BB
        GROUP BY BB.점포코드, BB.증권번호, BB.계약관리자, BB.계약구분정보     --, BB.회차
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
			       INNER JOIN Pay_흥국화재      A (NOLOCK) ON A.업적년월 = @업적년월 AND A.항목구분코드 <> 'C01' AND A.증권번호 = Z.증권번호 AND A.회차 = Z.회차 AND A.계약구분정보 = Z.계약구분정보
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
	           SELECT CC.점포코드, 
	                  CC.증권번호, 	          
		        	  MIN(ISNULL(CONVERT(SMALLINT,CC.회차), 0))		AS 회차, 
	                  CC.계약관리자, 
		        	  	          
		        	  MAX(CC.계약구분정보) AS 계약구분정보, 
                      MAX(CC.계약상세정보) AS 계약상세정보,
                      MAX(CC.계약구분)     AS 계약구분,
	           
	                  MIN(CC.보험료)       AS 보험료, 
	                  MAX(CC.환수성적)     AS 환수성적,
		        	  SUM(CC.보험사환수액) AS 보험사환수액,

		        	  MAX(CC.비고)         AS 비고
	            FROM (
					  --계약건별실적(취소건 제외)
                      SELECT XX.점포코드, 
		        	         XX.증권번호,
							 --2015.02.16 손민
							 --CASE WHEN XX.상태 IN ('해지','실효','증감')
							 --2016.08.09		손민
							 (CASE WHEN XX.상태 IN ('해지','실효','증감','고지위반해','고지위반해지','무보상해지')
								   THEN CAST(XX.회차 AS SMALLINT) - 1
								   ELSE XX.회차
								   END)					 AS 회차, 
	                         ISNULL(XX.계약관리자,'')    AS 계약관리자, 
		                 	 
                             (CASE WHEN XX.상태 = '증감' 
							       THEN 'C10' 
								   ELSE 'C08' 
								   END)                  AS 계약구분정보,   --C08(환수), C10(감액), C11(승환)
							 
		                 	 ISNULL(XX.계약상세정보,'')  AS 계약상세정보, 
		        	          
		        			 (CASE WHEN XX.상태 IN ('고지위반해지','해지','','무보상해지')
								   THEN YY.실보험료
								   ELSE XX.보험료
								   END)				     AS 보험료,    
		        			 -XX.수정보험료               AS 환수성적,	           
		        			 
	                         (ISNULL(XX.계약관리, 0)    +
					          ISNULL(XX.고객관리, 0)    +
					          ISNULL(XX.종판수수료, 0)  +
					          ISNULL(XX.유지보수, 0)    +
					          ISNULL(XX.모집, 0)  )     AS 보험사환수액,

                             XX.상태                    AS 계약구분,	           
		                 	 '계약건별실적'             AS 비고
                        FROM RAW_흥국화재_계약건별실적   XX (NOLOCK)
		        		      LEFT OUTER JOIN 계약마스터 YY (NOLOCK) ON	YY.보험사코드 = @보험사코드 AND XX.증권번호 = YY.증권번호
				        	  LEFT OUTER JOIN (
				        	  				   SELECT 업적년월,
				        	  				   	      증권번호,
													  회차
				        	  				     FROM RAW_흥국화재_계약건별실적  (NOLOCK) 
				        	  				    WHERE 업적년월 = @업적년월
				        	  				    GROUP BY 업적년월, 증권번호, 회차
				        	  				    HAVING (  ISNULL(SUM(계약관리),0)
				        	  				            + ISNULL(SUM(고객관리),0)
				        	  				            + ISNULL(SUM(종판수수료),0)
				        	  				            + ISNULL(SUM(유지보수),0)
				        	  				            + ISNULL(SUM(모집),0)
				        	  				    	   ) = 0
												       AND COUNT(증권번호) > 1
				        	  				   ) EE ON XX.업적년월 = EE.업적년월 AND XX.증권번호 = EE.증권번호 AND XX.회차 = EE.회차
							   --전체 수수료합 < 0인 건만 환수건으로 반영(※2016.11.03 백성흠 추가)
								LEFT OUTER JOIN (
				     							   SELECT 업적년월,
				      				   					  증권번호,
														  회차,
														  (  ISNULL(SUM(계약관리),0)
				    	  								   + ISNULL(SUM(고객관리),0)
				    	  								   + ISNULL(SUM(종판수수료),0)
				    	  								   + ISNULL(SUM(유지보수),0)
				    	  								   + ISNULL(SUM(모집),0)
				    	  								  ) AS 전체수수료금액
				    	  	  						 FROM RAW_흥국화재_계약건별실적  (NOLOCK) 
				    	  							WHERE 업적년월 = @업적년월
													AND 상태 IN ('고지위반해지','해지','실효','철회','인수거부','취소','환불(기타)','이재소멸','증감','','무보상해지')			--2017.03.10 추가
				    	  							GROUP BY 업적년월, 증권번호, 회차
				    	  							   ) FF ON XX.업적년월 = FF.업적년월 AND XX.증권번호 = FF.증권번호 AND XX.회차 = FF.회차
                       WHERE XX.업적년월 = @업적년월
					     AND XX.상태 IN ('고지위반해지','해지','실효','철회','인수거부','취소','환불(기타)','이재소멸','증감','','무보상해지')                  
		                 AND (   ISNULL(XX.계약관리,0)
                         	   + ISNULL(XX.고객관리,0)
                         	   + ISNULL(XX.종판수수료,0)
                         	   + ISNULL(XX.유지보수,0)
                         	   + ISNULL(XX.모집,0)
                         		) < 0
                         AND EE.증권번호 IS NULL
						 AND FF.전체수수료금액 < 0  --(-)금액만 반영
                     ) CC
               GROUP BY CC.점포코드, CC.증권번호, CC.계약관리자, CC.계약구분정보		--AA.회차,
			 ) ZZ

       --1-4.일반/화재(C13) 자료 생성
	   --*****************************************************************************************************************************//시작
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

		        	  ISNULL(XX.보험료, 0)		    AS 보험료,       
		        	  ISNULL(YY.총환산P, 0)			AS 환수성적,	
					  ISNULL(XX.모집, 0)			AS 보험사환수액,

	           	      '일반'					    AS 비고
                 FROM RAW_흥국화재_일반	 		  XX (NOLOCK)
				      LEFT OUTER JOIN 계약마스터  YY (NOLOCK) ON YY.보험사코드 = @보험사코드 AND XX.증권번호 = YY.증권번호
					  --2015.12.16
					  --INNER JOIN (
						--		    SELECT	업적년월
						--		    ,		점포코드
						--		    ,		증권번호
						--		    FROM	RAW_흥국화재_일반 (NOLOCK)
						--		    WHERE	업적년월 = @업적년월
						--		    AND		보험료 < 0
						--		    GROUP BY 업적년월, 점포코드, 증권번호
						--		    HAVING	COUNT(증권번호) >= 2
						--		    AND		SUM(보험료) < 0
						--		 )	DD	ON	XX.업적년월 = DD.업적년월 AND XX.점포코드 = DD.점포코드 AND XX.증권번호 = DD.증권번호
                WHERE XX.업적년월 = @업적년월		 
				  AND ISNULL(XX.계약구분정보,'') = 'C13'  --C13(일반/화재)
				  AND XX.보험료 < 0
              ) BB
        GROUP BY BB.점포코드, BB.증권번호, BB.계약관리자, BB.계약구분정보     --, BB.회차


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
					   --성과
                       SELECT XX.점포코드, 
		        	          XX.증권번호, 
		        	          XX.회차, 
	                          ISNULL(XX.계약관리자,'')      AS 계약관리자, 
	                   	      'C09'                         AS 계약구분정보,  --ISNULL(XX.계약구분정보,'') AS 계약구분정보,
	                   	      ISNULL(XX.계약상세정보,'')    AS 계약상세정보,

		        			  XX.보험료                     AS 보험료,          --원장 보험료 사용
	                   	      XX.수정보험료                 AS 부활성적,
							  	           
		        		      (ISNULL(XX.계약관리, 0)    +
					           ISNULL(XX.고객관리, 0)    +
					           ISNULL(XX.종판수수료, 0)  +					           
					           ISNULL(XX.모집, 0)  )        AS 보험사부활액,
	           											    
	                   	      '계약건별실적'                    AS 비고
                         FROM RAW_흥국화재_계약건별실적    XX (NOLOCK)
				        	  INNER JOIN (
				        	  			   SELECT 업적년월,
				        	  			   	      증권번호,
												  MIN(CONVERT(SMALLINT, 회차)) AS 회차
				        	  			     FROM RAW_흥국화재_계약건별실적  (NOLOCK) 
				        	  			    WHERE 업적년월 = @업적년월
											  AND 상태 = '부활'
				        	  			    GROUP BY 업적년월, 증권번호
				        	  			   ) EE ON XX.업적년월 = EE.업적년월 AND XX.증권번호 = EE.증권번호 AND XX.회차 = EE.회차						   
                        WHERE XX.업적년월 = @업적년월
	                      AND XX.상태 = '부활'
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
      INSERT Pay_흥국화재 (업적년월, 점포코드, 항목구분코드, 항목코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액, 비고)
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
	        FROM Pay_흥국화재 (NOLOCK)
	       WHERE 업적년월 = @업적년월
		     AND 항목구분코드 = 'C01'     --실적 (C01)
			 AND 항목코드 LIKE '5%'       --FP건별 생성 작업(C01_500번대)
	       GROUP BY 항목구분코드, 항목코드
	 END
	 ELSE IF (@작업항목코드 <> 'ALL')
	 BEGIN
          INSERT #실적상세(점포코드, 항목구분코드, 항목코드, 금액)
	      SELECT @점포코드, @작업항목구분코드, @작업항목코드, SUM(금액) AS 금액
	        FROM Pay_흥국화재 (NOLOCK)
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



