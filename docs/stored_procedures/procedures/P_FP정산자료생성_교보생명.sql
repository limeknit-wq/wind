
/***************************************************************/
-- 작성일	:	2016.04.20
-- 작성자	:	B.S.H
-- 설명		:	교보생명(ISR101) FP 정산자료 불러오기 - 교보생명 정산대상 자료 생성
-- 변경이력	:	

-- 신 PROC : EXEC [P_FP정산자료생성_교보생명] '201510', '0000000001', '1', '999', '19000101', '20151031', '1', 'ADMIN'  --초회/유지 계산
-- 신 PROC : EXEC [P_FP정산자료생성_교보생명] '201510', '0000000001', '1', '999', '19000101', '20151031', '2', 'ADMIN'  --환수 계산
-- 신 PROC : EXEC [P_FP정산자료생성_교보생명] '201510', '0000000001', '1', '999', '19000101', '20151031', '3', 'ADMIN'  --부활 계산

-- DROP PROC P_FP정산자료생성_교보생명
/***************************************************************/

CREATE PROC [dbo].[P_FP정산자료생성_교보생명]
 @마감년월			AS	VARCHAR(6),    
 @점포코드		    AS  VARCHAR(10),   
 @시작회차		    AS	SMALLINT,      
 @종료회차		    AS	SMALLINT,      
 @시작계약일자		AS	VARCHAR(8),    
 @종료계약일자		AS	VARCHAR(8),     
 @쉬트번호			AS	VARCHAR(1),   
 @등록자			AS	VARCHAR(10)
AS
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;

/********************************************************************************************
                           0.임시 테이블 생성 (시작)
 ********************************************************************************************/
CREATE TABLE #임시(
 마감년월                VARCHAR(6),
 점포코드                VARCHAR(10), 
 관리사원코드            VARCHAR(10), 
 사원명                  VARCHAR(30), 
 증권번호                VARCHAR(20), 
 회차                    SMALLINT, 
 계약일자                VARCHAR(8), 
 계약구분                VARCHAR(20), 
 보험료                  NUMERIC(18,0) DEFAULT 0, 
 환산보험료              NUMERIC(18,0) DEFAULT 0, 
 환수보험료              NUMERIC(18,0) DEFAULT 0, 
 부활환산보험료          NUMERIC(18,0) DEFAULT 0, 
 원수사수수료            NUMERIC(18,0) DEFAULT 0,   --초회/유지수수료, 부활수수료
 원수사환수수수료        NUMERIC(18,0) DEFAULT 0,   --환수수수료
 원수사총지급수수료      NUMERIC(18,0) DEFAULT 0,   --총지급수수료 (환수인 경우 사용)
 원수사마지막환수수수료  NUMERIC(18,0) DEFAULT 0,   --마지막환수수수료 (부활인 경우 사용)
)
CREATE NONCLUSTERED INDEX aa_IDX ON #임시(증권번호, 계약일자)

CREATE TABLE #임시_총지급수수료(
 증권번호       VARCHAR(20),  
 총지급수수료   NUMERIC(18,0) DEFAULT 0,   --총지급수수료 (환수인 경우 사용)
 총환수수수료   NUMERIC(18,0) DEFAULT 0    --총환수수수료 (부활인 경우 사용)
)
CREATE NONCLUSTERED INDEX aa_IDX ON #임시_총지급수수료(증권번호)
/********************************************************************************************
                           0.임시 테이블 생성 (끝)
 ********************************************************************************************/

BEGIN 
    /********************************************************************************************
	                           1.신계약/유지 자료 생성 (시작)

     -- TABLE : (구) FAV5_PREMIUM_PAYDATA_LONGSHORT -> (신) 증권번호지급수수료기초자료_초회유지
	 ********************************************************************************************/
	IF @쉬트번호 = '1'
	BEGIN
	    --0.기존 자료 삭제
	    --------------------------------------------------------------------------------//시작		
		DELETE	A
		  FROM	증권번호지급수수료기초자료_초회유지	A
		        INNER JOIN F_ORG_TopDown_과거조직연동(@점포코드) B ON A.점포코드 = B.점포코드 AND (@마감년월 BETWEEN LEFT(B.시작일,6) AND LEFT(B.종료일,6))  --※선택한 조직으로 하위조직 조회
		WHERE	A.마감년월 = @마감년월
		AND		A.장단구분 = 'S01'
		AND		A.원수사코드 = 'ISR101'
		AND		ISNULL(A.회차, 0) BETWEEN @시작회차 AND @종료회차
	    --------------------------------------------------------------------------------//끝

	    --1.기초자료 임시테이블 저장
	    --------------------------------------------------------------------------------//시작
		INSERT #임시(마감년월, 점포코드, 관리사원코드, 사원명, 증권번호, 회차, 계약일자, 보험료, 환산보험료, 원수사수수료)
		SELECT A.마감년월, A.점포코드, A.관리사원코드, A.사원명, A.증권번호, 
		       CONVERT(SMALLINT, A.회차) AS 회차,
			   MAX(A.계약일자)	         AS 계약일자,  
			   MAX(A.보험료)	         AS 보험료,    
			   MAX(A.환산보험료)         AS 환산보험료,
			   SUM(A.수수료)	         AS 원수사수수료 
         FROM (
		        --1-1.건별데이타(1회차만)	
		        SELECT	A.마감년월,
		                C.점포코드,      
		                B.관리사원코드,	
		                C.사원명,        
		                A.증권번호,		
		                A.회차,          
		                B.계약일자,		 
		                A.보험료,		       
		                (CASE ISNULL(PS.CVT_GUBUN, 'A')
		                      WHEN 'A' THEN A.환산월초1차 + A.환산월초2차
		                      WHEN 'B' THEN A.환산월초1차
		                      ELSE A.환산월초1차 + A.환산월초2차
		                      END) AS 환산보험료,              
		                (A.고객설계	+ A.고객서비스)	AS 수수료  
		          FROM	RAW_교보생명_건별데이타					A  (NOLOCK)--IS_INCOMEISR101_TYPE2	
		         		LEFT OUTER JOIN 계약마스터			    B  (NOLOCK) ON	B.보험사코드 = 'ISR101' AND A.증권번호 = B.증권번호 
		         		LEFT OUTER JOIN 사원마스터_전체V		C  (NOLOCK) ON	B.관리사원코드 = C.사원코드 AND (@마감년월 BETWEEN LEFT(C.시작년월,6) AND LEFT(C.종료년월,6))                       
		         		LEFT OUTER JOIN FAV5_CONTRACT_PAYTYPE	PT (NOLOCK) ON	B.보험사코드 = PT.ISRCORPCD AND B.증권번호 = PT.CONTACTNO
		         		LEFT OUTER JOIN FAV5_PAYRATE_TABLE_F01	PS (NOLOCK) ON	PT.CD_PAYTYPE = PS.CD_PAYTYPE AND PS.CD_DEPT = '0000000001'  --기본값으로 회사 전체값 적용		 
		         WHERE	A.마감년월 = @마감년월
                   AND	ISNULL(CONVERT(SMALLINT, A.회차), 0) = 1
                   AND	ISNULL(A.고객설계, 0) + ISNULL(A.고객서비스, 0) > 0
                   AND  ISNULL(CONVERT(SMALLINT, A.회차), 0) BETWEEN @시작회차 AND @종료회차
                UNION ALL
		        --1-2.건별데이타
		        SELECT	A.마감년월,
		                C.점포코드,      
		                B.관리사원코드,	
		                C.사원명,        
		                A.증권번호,		
		                A.회차,          
		                B.계약일자,		 
		                A.보험료,		       
		                (CASE ISNULL(PS.CVT_GUBUN, 'A')
		                      WHEN 'A' THEN A.환산월초1차 + A.환산월초2차
		                      WHEN 'B' THEN A.환산월초1차
		                      ELSE A.환산월초1차 + A.환산월초2차
		                      END) AS 환산보험료,              
		                (A.고객설계	+ A.고객서비스)	AS 수수료  
		          FROM	RAW_교보생명_건별데이타					A  (NOLOCK)--IS_INCOMEISR101_TYPE2	
		         		LEFT OUTER JOIN 계약마스터			    B  (NOLOCK) ON	B.보험사코드 = 'ISR101' AND A.증권번호 = B.증권번호 
		         		LEFT OUTER JOIN 사원마스터_전체V		C  (NOLOCK) ON	B.관리사원코드 = C.사원코드 AND (@마감년월 BETWEEN LEFT(C.시작년월,6) AND LEFT(C.종료년월,6))                       
		         		LEFT OUTER JOIN FAV5_CONTRACT_PAYTYPE	PT (NOLOCK) ON	B.보험사코드 = PT.ISRCORPCD AND B.증권번호 = PT.CONTACTNO
		         		LEFT OUTER JOIN FAV5_PAYRATE_TABLE_F01	PS (NOLOCK) ON	PT.CD_PAYTYPE = PS.CD_PAYTYPE AND PS.CD_DEPT = '0000000001'  --기본값으로 회사 전체값 적용		 
		         WHERE	A.마감년월 = @마감년월
				   AND	ISNULL(CONVERT(SMALLINT, A.회차), 0) > 1
                   AND  ISNULL(CONVERT(SMALLINT, A.회차), 0) BETWEEN @시작회차 AND @종료회차
			  ) A
		WHERE ISNULL(CONVERT(SMALLINT, A.회차), 0) BETWEEN @시작회차 AND @종료회차
		GROUP BY A.마감년월, A.점포코드, A.관리사원코드, A.사원명, A.증권번호, CONVERT(SMALLINT, A.회차)
	    --------------------------------------------------------------------------------//끝

		--2.초회/유지 자료 저장
	    --------------------------------------------------------------------------------//시작        
		INSERT INTO 증권번호지급수수료기초자료_초회유지
		           (마감년월,     점포코드,              사원번호,              원수사코드,            증권번호,              회차,    장단구분,  계약구분,  입금회차,
		            사원명,       계약일자,              도래회차,              계약상태,              납입방법,              상품명,  보종코드,  보험료,    환산보험료,
		            원수사지급액, 공통지급율_일반일시납, 공통지급액_일반일시납, 추가지급율_일반일시납, 추가지급액_일반일시납,
		            정산지급타입, 정산대상여부,
		            등록자코드,   등록일자, 수정자코드, 수정일자)

        SELECT AA.마감년월, AA.점포코드 AS 소속코드, AA.관리사원코드 AS 사원번호, 'ISR101' AS 원수사코드, AA.증권번호,		
		       AA.회차, 
		      'S01' AS 장단구분,
		      (CASE WHEN AA.회차 = 1 THEN 'C01' ELSE 'C02' END) AS 계약구분,
			  0 AS 입금회차,  --새롭게 추가됨(로직 반영해야 함)
			  AA.사원명,
			  AA.계약일자,
		      (CASE WHEN ISDATE(AA.계약일자) = 1 
					THEN DATEDIFF(MM, AA.계약일자, AA.마감년월 + '01') + 1
					ELSE 0 
					END) AS 도래회차,
		      (CASE WHEN
						(CASE WHEN ISDATE(AA.계약일자) = 1 
						      THEN DATEDIFF(MM, AA.계약일자, AA.마감년월 + '01') + 1
						      ELSE ''
						      END) - AA.회차 = 0
					THEN 'C1'
					ELSE 'D1'
					END) AS 계약상태,		
		      (CASE WHEN ISNULL(OC.납입주기, '') = '' THEN '월납' ELSE OC.납입주기 END) AS 납입방법,
		      ISNULL(OC.상품명, '') AS 상품명,

			  --납방이 일시납인 경우 보종코드 강제 일시납으로 변경
		      (CASE WHEN OC.보종코드 = '일시' OR OC.납입주기 = '일시납'
					THEN '일시'
					ELSE ISNULL(OC.보종코드, '없음')
					END) AS 보종코드,
		
		      ABS(CASE WHEN ISNULL(AA.보험료, 0) = 0 THEN OC.원보험료 ELSE ISNULL(AA.보험료, 0) END) AS 보험료,

		      (CASE WHEN OC.보종코드 = '일시' OR OC.납입주기 = '일시납'
					THEN 0
					ELSE ABS(CASE WHEN ISNULL(AA.환산보험료, 0) = 0 THEN OC.총환산P ELSE ISNULL(AA.환산보험료, 0) END)
					END) AS 환산보험료,

		      ISNULL(AA.원수사수수료, 0) AS 원수사지급액,

		      (CASE WHEN OC.보종코드 = '일시' OR OC.납입주기 = '일시납'
					THEN ISNULL(EC.ONE_RATE, 0)
					ELSE 0
					END) AS 공통지급율_일반일시납,
		      (CASE WHEN OC.보종코드 = '일시' OR OC.납입주기 = '일시납'
					THEN ISNULL(EC.ONE_RATE, 0) * ISNULL(AA.원수사수수료, 0)
					ELSE 0
					END) AS 공통지급액_일반일시납,

		      0 AS 추가지급율_일반일시납,
		      0 AS 추가지급액_일반일시납,

		      ISNULL(PT.CD_PAYTYPE, '') AS 정산지급타입,

		      (CASE WHEN AA.계약일자 < ISNULL(EC.APPLY_DATE, '19000101')
					THEN 'F'
					ELSE ISNULL(PT.YN_ACCOUNT, 'T')
					END) AS 정산대상여부,
	
		      @등록자,
		      GETDATE(),
		      @등록자,
		      GETDATE()
          FROM #임시 AA
			   LEFT OUTER JOIN 계약마스터		        OC (NOLOCK)	ON	OC.보험사코드 = 'ISR101' AND AA.증권번호 = OC.증권번호
			   LEFT OUTER JOIN FAV5_CONTRACT_PAYTYPE	PT (NOLOCK)	ON	PT.ISRCORPCD  = 'ISR101' AND OC.증권번호 = PT.CONTACTNO
			   LEFT OUTER JOIN FAV5_BRANCH_ETC_CONFIG	EC (NOLOCK)	ON	AA.점포코드 = EC.CD_DEPT			   
			   LEFT OUTER JOIN F_ORG_TopDown_과거조직연동(@점포코드) BR	ON	AA.점포코드 = BR.점포코드 AND (@마감년월 BETWEEN LEFT(BR.시작일,6) AND LEFT(BR.종료일,6))  --※선택한 조직으로 하위조직 조회
			   
		 WHERE AA.계약일자 BETWEEN @시작계약일자 AND @종료계약일자
		   AND AA.점포코드 = BR.점포코드
		   AND (@마감년월 BETWEEN LEFT(BR.시작일,6) AND LEFT(BR.종료일,6))
	    --------------------------------------------------------------------------------//끝
	END
    /********************************************************************************************
	                           1.신계약/유지 자료 생성 (끝)
	 ********************************************************************************************/

    /********************************************************************************************
	                           2.환수 자료 생성 (시작)

     -- TABLE : (구) FAV5_PREMIUM_RETURNDATA_LONGSHORT -> (신) 증권번호지급수수료기초자료_환수
	 ********************************************************************************************/
	ELSE IF @쉬트번호 = '2'
	BEGIN
	    --0.환수 기존 자료 삭제(※회차의 관계없이 전체)
	    --------------------------------------------------------------------------------//시작		
		DELETE	A
		FROM	증권번호지급수수료기초자료_환수	A
				INNER JOIN F_ORG_TopDown_과거조직연동(@점포코드) B ON A.점포코드 = B.점포코드 AND (@마감년월 BETWEEN LEFT(B.시작일,6) AND LEFT(B.종료일,6))  --※선택한 조직으로 하위조직 조회
		WHERE	A.마감년월 = @마감년월
		AND		A.장단구분 = 'S01'
		AND		A.원수사코드 = 'ISR101'
	    --------------------------------------------------------------------------------//끝

	    --1.환수 기초자료 임시테이블 저장
	    --------------------------------------------------------------------------------//시작
		INSERT #임시(마감년월, 점포코드, 관리사원코드, 사원명, 증권번호, 회차, 계약일자, 보험료, 환수보험료, 원수사환수수수료, 계약구분)
		SELECT A.마감년월, A.점포코드, A.관리사원코드, A.사원명, A.증권번호, 
		       MIN(ISNULL(CONVERT(SMALLINT, A.회차), 0)) AS 회차,
			   MAX(A.계약일자)	  AS 계약일자,  
			   MAX(A.보험료)	  AS 보험료,    
			   MAX(A.환수보험료)  AS 환수보험료,
			   SUM(A.환수수수료)  AS 원수사환수수수료,
			   MAX(A.계약상태)	  AS 계약구분
         FROM (
		        --1-1.환수	
		        SELECT	A.마감년월,
		                C.점포코드,      
		                B.관리사원코드,	
		                C.사원명,        
		                A.증권번호,		
		                A.회차, 
		                B.계약일자,		 
		                A.월납환산초회료  AS 보험료,	 
						A.환수CGAP        AS 환수보험료, 			
						     
		                (CASE WHEN A.계약상태 = '무효해지'
		                      THEN ISNULL(A.기지급고객설계, 0) + ISNULL(A.기지급서비스, 0) + ISNULL(A.선지급수당환수, 0)
							  ELSE ISNULL(A.선지급수당환수, 0)
		                      END)	AS 환수수수료,  

		                A.계약상태  
		          FROM	RAW_교보생명_무효해지미유지	      A  (NOLOCK)  --IS_INCOMEISR101_TYPE3
		         		LEFT OUTER JOIN 계약마스터	      B  (NOLOCK) ON B.보험사코드 = 'ISR101' AND A.증권번호 = B.증권번호 
						LEFT OUTER JOIN 사원마스터_전체V  C  (NOLOCK) ON B.관리사원코드 = C.사원코드 AND (@마감년월 BETWEEN LEFT(C.시작년월,6) AND LEFT(C.종료년월,6))  		         		
						LEFT OUTER JOIN (
										 SELECT	일련번호
										   FROM	RAW_교보생명_무효해지미유지 (NOLOCK)
										  WHERE	마감년월 = @마감년월
										    AND	계약상태 = '해약'
										    AND	환수CGAP = 0
										    AND	선지급수당환수 = 0
										 ) D ON	A.일련번호 = D.일련번호
		         WHERE	A.마감년월 = @마감년월
                   AND	D.일련번호 IS NULL
			  ) A		
		GROUP BY A.마감년월, A.점포코드, A.관리사원코드, A.사원명, A.증권번호
	    --------------------------------------------------------------------------------//끝
		
		--2.환수 자료의 기지급 수수료 저장
	    --------------------------------------------------------------------------------//시작
		--2-1.기존 시스템에서 지급된 수수료 합
		INSERT #임시_총지급수수료(증권번호, 총지급수수료)
		SELECT A.증권번호, (B.PAY_CHARGE) 총지급수수료
		  FROM #임시 A
			   INNER JOIN (
							SELECT	CONTACTNO,
							        SUM(PAY_CHARGE)	AS PAY_CHARGE
							FROM	FAV5_PREMIUM_EACHDATA_RESULT (NOLOCK)
							WHERE	ACCYYMM < @마감년월
							AND		LEFT(ACCITEMCODE, 3) = 'F01'	--모집,유지 수수료
							AND		ISRCORPCD = 'ISR101'
							AND		YN_TARGET = 'T'
							GROUP BY CONTACTNO
							) B	ON	A.증권번호 = B.CONTACTNO
 		 
		--2-2.총지급수수료 반영
		UPDATE A SET 원수사총지급수수료 = B.총지급수수료
		  FROM #임시 A
		       INNER JOIN #임시_총지급수수료 B ON A.증권번호 = B.증권번호
			   
        TRUNCATE TABLE #임시_총지급수수료
		
		--2-3.신 시스템에서 지급된 수수료 합 (※추후 로직 반영할 것)
        --UPDATE A SET 총지급수수료 = A.총지급수수료 + 신시스템에서 지급된 총수수료

		--2-4.총지급수수료 반영
		UPDATE A SET 원수사총지급수수료 = A.원수사총지급수수료 + B.총지급수수료
		  FROM #임시 A
		       INNER JOIN #임시_총지급수수료 B ON A.증권번호 = B.증권번호
	    --------------------------------------------------------------------------------//끝

		--3.환수 자료 저장
	    --------------------------------------------------------------------------------//시작     
		INSERT INTO 증권번호지급수수료기초자료_환수
		           (마감년월,         점포코드,     사원번호,     원수사코드,  증권번호, 회차,	   장단구분,			   
				    계약구분,         사원명,       계약일자,     납입방법,    상품명,   보종코드, 보험료,   환수보험료, 원수사환수액,
                    기지급수수료총액, 정산환수타입, 정산대상여부, 
                    등록자코드,       등록일자,     수정자코드,   수정일자)

		SELECT	AA.마감년월, AA.점포코드 AS 소속코드, AA.관리사원코드 AS 사원번호, 'ISR101' AS 원수사코드, AA.증권번호, AA.회차,
		        'S01'AS 장단구분,
	   	        (CASE WHEN AA.계약구분 = '감액' THEN 'C10' ELSE 'C08' END) AS 계약구분,
				AA.사원명,
				AA.계약일자,
		        (CASE WHEN ISNULL(OC.납입주기, '') = '' THEN '월납' ELSE OC.납입주기 END) AS 납입방법,
		        ISNULL(OC.상품명, '') AS 상품명,
				--납방이 일시납인 경우 보종코드 강제 일시납으로 변경
		        (CASE WHEN OC.보종코드 = '일시' OR OC.납입주기 = '일시납'
				      THEN '일시'
				      ELSE ISNULL(OC.보종코드, '없음')
				      END) AS 보종코드,		
		        ABS(ISNULL(AA.보험료, 0))      AS 보험료,
		        ABS(ISNULL(AA.환수보험료, 0))  AS 환수보험료,
		        ISNULL(AA.원수사환수수수료, 0) AS 원수사환수액,

		        (CASE WHEN OC.보종코드 = '일반'
					  THEN	ISNULL(EC.GNR_RETURN_RATE, 0) * ISNULL(AA.원수사총지급수수료, 0)
					  ELSE
					  		(CASE WHEN OC.보종코드 = '일시' OR OC.납입주기 = '일시납'
					  		 THEN ISNULL(EC.ONE_RETURN_RATE, 0) * ISNULL(AA.원수사총지급수수료, 0)
					  		 ELSE ISNULL(AA.원수사총지급수수료, 0)
					  		 END)
					  END) AS 기지급수수료총액,
									
		        ISNULL(PT.CD_PAYTYPE, '') AS 정산환수타입,
		        (CASE WHEN AA.계약일자 < ISNULL(EC.APPLY_DATE, '19000101')
				      THEN 'F'
				      ELSE ISNULL(PT.YN_ACCOUNT, 'T')
				      END) AS 정산대상여부,
					  	
		        @등록자,
		        GETDATE(),
		        @등록자,
		        GETDATE()
          FROM #임시 AA
			   LEFT OUTER JOIN 계약마스터		        OC (NOLOCK)	ON	OC.보험사코드 = 'ISR101' AND AA.증권번호 = OC.증권번호
			   LEFT OUTER JOIN FAV5_CONTRACT_PAYTYPE	PT (NOLOCK)	ON	PT.ISRCORPCD  = 'ISR101' AND OC.증권번호 = PT.CONTACTNO
			   LEFT OUTER JOIN FAV5_BRANCH_ETC_CONFIG	EC (NOLOCK)	ON	AA.점포코드 = EC.CD_DEPT
			   LEFT OUTER JOIN F_ORG_TopDown_과거조직연동(@점포코드) BR	ON	AA.점포코드 = BR.점포코드 AND (@마감년월 BETWEEN LEFT(BR.시작일,6) AND LEFT(BR.종료일,6))  --※선택한 조직으로 하위조직 조회			   
		
		 WHERE AA.계약일자 BETWEEN @시작계약일자 AND @종료계약일자
		   AND AA.점포코드 = BR.점포코드
		   AND (@마감년월 BETWEEN LEFT(BR.시작일,6) AND LEFT(BR.종료일,6))
	    --------------------------------------------------------------------------------//끝
	END
    /********************************************************************************************
	                           2.환수 자료 생성 (끝)
	 ********************************************************************************************/


    /********************************************************************************************
	                           3.부활 자료 생성 (시작)

     -- TABLE : (구) FAV5_PREMIUM_REPAYDATA_LONGSHORT -> (신) 증권번호지급수수료기초자료_부활
	 ********************************************************************************************/
	ELSE IF @쉬트번호 = '3'
	BEGIN	    
	    --0.부활 기존 자료 삭제
	    --------------------------------------------------------------------------------//시작		
		DELETE	A
		FROM	증권번호지급수수료기초자료_부활	A
				INNER JOIN F_ORG_TopDown_과거조직연동(@점포코드) B ON A.점포코드 = B.점포코드 AND (@마감년월 BETWEEN LEFT(B.시작일,6) AND LEFT(B.종료일,6))  --※선택한 조직으로 하위조직 조회
		WHERE	A.마감년월 = @마감년월
		AND		A.장단구분 = 'S01'
		AND		A.원수사코드 = 'ISR101'
		AND		ISNULL(A.회차, 0) BETWEEN @시작회차 AND @종료회차
	    --------------------------------------------------------------------------------//끝

	    --1.부활 기초자료 임시테이블 저장
	    --------------------------------------------------------------------------------//시작
		INSERT #임시(마감년월, 점포코드, 관리사원코드, 사원명, 증권번호, 회차, 계약일자, 보험료, 부활환산보험료, 원수사수수료)
		SELECT A.마감년월, A.점포코드, A.관리사원코드, A.사원명, A.증권번호, 
		       MIN(A.회차)            AS 회차,
			   MAX(A.계약일자)	      AS 계약일자,  
			   MAX(A.보험료)	      AS 보험료,    
			   MAX(A.부활환산보험료)  AS 부활환산보험료,
			   SUM(A.부활수당)        AS 원수사수수료
         FROM (
		        --1-1.부활
		        SELECT	A.마감년월,
		                C.점포코드,      
		                B.관리사원코드,	
		                C.사원명,        
		                A.증권번호,		
		                0 AS 회차,       
		                B.계약일자,			 
		                ISNULL(B.원보험료, 0)  AS 보험료,	      
						A.부활CGAP             AS 부활환산보험료, 
		                ISNULL(A.부활수당,0)   AS 부활수당        
		          FROM	RAW_교보생명_부활	              A  (NOLOCK)  --IS_INCOMEISR101_TYPE6
		         		LEFT OUTER JOIN 계약마스터	      B  (NOLOCK) ON B.보험사코드 = 'ISR101' AND A.증권번호 = B.증권번호 		         		
						LEFT OUTER JOIN 사원마스터_전체V  C  (NOLOCK) ON B.관리사원코드 = C.사원코드 AND (@마감년월 BETWEEN LEFT(C.시작년월,6) AND LEFT(C.종료년월,6))  
		         WHERE	A.마감년월 = @마감년월                   
			  ) A		
		GROUP BY A.마감년월, A.점포코드, A.관리사원코드, A.사원명, A.증권번호
	    --------------------------------------------------------------------------------//끝
		
		--2.부활 자료의 기환수 수수료 저장(원수사 마지막 환수수수료)
	    --------------------------------------------------------------------------------//시작
		--2-1.신 시스템에서 기환수 수수료 합 (※추후 로직 반영할 것)
        

		--2-2.원수사마지막환수수수료 반영
		UPDATE A SET 원수사마지막환수수수료 = B.총환수수수료
		  FROM #임시 A
		       INNER JOIN #임시_총지급수수료 B ON A.증권번호 = B.증권번호
 		 WHERE A.원수사마지막환수수수료 = 0

        TRUNCATE TABLE #임시_총지급수수료

		--2-3.기존 시스템에서 기환수 수수료 합(단, 신시스템에서 기환수 수수료를 구해서 해당 증번에 자료가 없으면 구시스템에서 찾는다.)
		INSERT #임시_총지급수수료(증권번호, 총환수수수료)
		SELECT A.증권번호, (B.RETURN_CHARGE) 총환수수수료
		  FROM #임시 A
			   INNER JOIN (
							SELECT A.CONTACTNO,
								   SUM(A.PAY_CHARGE)	AS RETURN_CHARGE
							  FROM FAV5_PREMIUM_EACHDATA_RESULT A (NOLOCK)
								   INNER JOIN (
									           SELECT CONTACTNO,
									                  MAX(ACCYYMM)	AS ACCYYMM
									             FROM FAV5_PREMIUM_EACHDATA_RESULT (NOLOCK)
									            WHERE ACCYYMM < @마감년월
									              AND ACCITEMCODE = 'F3001'
									              AND ISRCORPCD = 'ISR101'
									              AND YN_TARGET = 'T'
									            GROUP BY CONTACTNO
									          ) B	ON	A.CONTACTNO = B.CONTACTNO AND A.ACCYYMM = B.ACCYYMM
							 WHERE A.ACCYYMM < @마감년월
							   AND A.ACCITEMCODE = 'F3001'
							   AND A.ISRCORPCD = 'ISR101'
							   AND A.YN_TARGET = 'T'
							 GROUP BY A.CONTACTNO
							) B	ON	A.증권번호 = B.CONTACTNO
		 WHERE A.원수사마지막환수수수료 = 0

		--2-4.원수사마지막환수수수료 반영
		UPDATE A SET 원수사마지막환수수수료 = B.총환수수수료
		  FROM #임시 A
		       INNER JOIN #임시_총지급수수료 B ON A.증권번호 = B.증권번호
 		 WHERE A.원수사마지막환수수수료 = 0

        TRUNCATE TABLE #임시_총지급수수료
	    --------------------------------------------------------------------------------//끝

		--3.부활 자료 저장
	    --------------------------------------------------------------------------------//시작     
		INSERT INTO 증권번호지급수수료기초자료_부활
		           (마감년월,   점포코드,       사원번호,     원수사코드,     증권번호,     회차, 
				    장단구분,   사원명,         계약일자,     납입방법,       상품명,       보종코드, 
					보험료,     부활환산보험료, 원수사부활액, 마지막환수금액, 정산대상여부, 
					등록자코드, 등록일자,       수정자코드,   수정일자)

		SELECT	AA.마감년월, AA.점포코드 AS 소속코드, AA.관리사원코드 AS 사원번호, 'ISR101' AS 원수사코드, AA.증권번호, AA.회차,
		        'S01' AS 장단구분,
				AA.사원명,
				AA.계약일자,
		        (CASE WHEN ISNULL(OC.납입주기, '') = '' THEN '월납' ELSE OC.납입주기 END) AS 납입방법,
		        ISNULL(OC.상품명, '') AS 상품명,
				--납방이 일시납인 경우 보종코드 강제 일시납으로 변경
		        (CASE WHEN OC.보종코드 = '일시' OR OC.납입주기 = '일시납'
				      THEN '일시'
				      ELSE ISNULL(OC.보종코드, '없음')
				      END) AS 보종코드,	
		        ABS(ISNULL(AA.보험료, 0))            AS 보험료,
		        ABS(ISNULL(AA.부활환산보험료, 0))    AS 부활환산보험료,
		        ISNULL(AA.원수사수수료, 0)           AS 원수사부활액,
		        ISNULL(AA.원수사마지막환수수수료, 0) AS 마지막환수금액,

		        (CASE WHEN AA.계약일자 < ISNULL(EC.APPLY_DATE, '19000101')
				      THEN 'F'
				      ELSE ISNULL(PT.YN_ACCOUNT, 'T')
				      END) AS 정산대상여부,

		        @등록자,
		        GETDATE(),
		        @등록자,
		        GETDATE()	
          FROM #임시 AA
			   LEFT OUTER JOIN 계약마스터		        OC (NOLOCK)	ON	OC.보험사코드 = 'ISR101' AND AA.증권번호 = OC.증권번호
			   LEFT OUTER JOIN FAV5_CONTRACT_PAYTYPE	PT (NOLOCK)	ON	PT.ISRCORPCD  = 'ISR101' AND OC.증권번호 = PT.CONTACTNO
			   LEFT OUTER JOIN FAV5_BRANCH_ETC_CONFIG	EC (NOLOCK)	ON	AA.점포코드 = EC.CD_DEPT
			   LEFT OUTER JOIN F_ORG_TopDown_과거조직연동(@점포코드) BR	ON	AA.점포코드 = BR.점포코드 AND (@마감년월 BETWEEN LEFT(BR.시작일,6) AND LEFT(BR.종료일,6))  --※선택한 조직으로 하위조직 조회
		
		 WHERE AA.계약일자 BETWEEN @시작계약일자 AND @종료계약일자
		   AND AA.점포코드 = BR.점포코드
		   AND (@마감년월 BETWEEN LEFT(BR.시작일,6) AND LEFT(BR.종료일,6))
	    --------------------------------------------------------------------------------//끝
	END
    /********************************************************************************************
	                           3.부활 자료 생성 (끝)
	 ********************************************************************************************/
END

