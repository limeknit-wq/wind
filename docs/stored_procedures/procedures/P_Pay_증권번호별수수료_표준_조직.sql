
/******************************************************************************
             MEGA GA : 수수료건별리스트(표준)_조직기준

 1.화면 : 수수료 > 지급수수료 > 지급수수료정산 > 수수료건별리스트(표준)_조직기준
                      (PayContractDetailList_STD_NEW.xfdl)
 2.설명 : Pay_증권번호별수수료 테이블에서 모집조직(사원)/수금조직(사원)별로 조회 
 
 8.변경이력

 9.생성일자 : 2020.08.06 백성흠

-- EXEC P_Pay_증권번호별수수료_표준_조직 '202006','','ISR122','','','','','','전체','','전체','모집'
*******************************************************************************/
CREATE proc [dbo].[P_Pay_증권번호별수수료_표준_조직]
  @업적년월	    VARCHAR(8)  =''
 ,@사원코드	    VARCHAR(10) =''
 ,@보험사코드   VARCHAR(10) =''
 ,@본부코드	    VARCHAR(10) =''
 ,@지사코드	    VARCHAR(10) =''
 ,@지점코드	    VARCHAR(10) =''
 ,@센터코드	    VARCHAR(10) =''
 ,@팀코드	    VARCHAR(10) =''
 ,@구분		    VARCHAR(10) =''  --조회구분(정상,예외,시책제외,전체)
 ,@증권번호     VARCHAR(30) =''
 ,@보험사구분   VARCHAR(10) =''  --전체,생보,손보
 ,@조회조직구분 VARCHAR(10) =''  --모집,수금
AS 
BEGIN

SET NOCOUNT ON;

 IF (@업적년월 <= '202005' AND @조회조직구분 = '수금') 
 BEGIN
     Raiserror('[업적년월 : 2020.05월] 이전 자료는 [수금조직]기준으로 조회 불가!',16, 1, '', '', '')
     RETURN    
 END

 --임시테이블 생성
 ------------------------------------------------------------------//시작
 CREATE TABLE #결과(
    수령사원코드	 VARCHAR(10) NULL   --모집사원기준
   ,사업단코드		 VARCHAR(10) NULL
   ,본부코드		 VARCHAR(10) NULL
   ,지점코드		 VARCHAR(10) NULL
   ,센터코드		 VARCHAR(10) NULL
   ,팀코드			 VARCHAR(10) NULL

   ,증권번호		 VARCHAR(50) NULL
   ,상품구분		 VARCHAR(50) NULL
   ,상품명		     VARCHAR(200) NULL
   ,계약일자		 VARCHAR(10)  NULL
   ,보험사코드		 VARCHAR(10) NULL
   ,보험사명		 VARCHAR(30) NULL
   ,계약자명		 VARCHAR(100) NULL
   ,납입방법		 VARCHAR(20) NULL
   ,납입회차		 INT DEFAULT 0
   ,최종납입일	     VARCHAR(10) NULL
   ,구분			 VARCHAR(50) NULL
   ,상세구분		 VARCHAR(50) NULL
   ,상태			 VARCHAR(50) NULL
   ,차량번호		 VARCHAR(50) NULL
   ,보험료		     NUMERIC(18, 0) DEFAULT 0
   ,환산보험료	     NUMERIC(18, 0) DEFAULT 0
   ,OA환산		     NUMERIC(18, 0) DEFAULT 0
   ,초회수수료	     NUMERIC(18, 0) DEFAULT 0
   ,유지수수료	     NUMERIC(18, 0) DEFAULT 0
   ,환수수수료	     NUMERIC(18, 0) DEFAULT 0
   ,OA수수료	     NUMERIC(18, 0) DEFAULT 0
   ,기타수수료	     NUMERIC(18, 0) DEFAULT 0
   ,수수료총액	     NUMERIC(18, 0) DEFAULT 0
   ,지급수수료	     NUMERIC(18, 0) DEFAULT 0
   ,자동차비례수수료 NUMERIC(18, 0) DEFAULT 0
   ,자동차성과수수료 NUMERIC(18, 0) DEFAULT 0
   ,수금수수료       NUMERIC(18, 0) DEFAULT 0
   ,보험사구분		 VARCHAR(10) NULL
   ,보종		     VARCHAR(50) NULL

   ,수금사원코드	 VARCHAR(10) NULL   --수금사원기준(수입수수료 원장기준)
   ,수금사업단코드	 VARCHAR(10) NULL
   ,수금본부코드	 VARCHAR(10) NULL
   ,수금지점코드	 VARCHAR(10) NULL
   ,수금센터코드	 VARCHAR(10) NULL
   ,수금팀코드   	 VARCHAR(10) NULL
 ) 
 ------------------------------------------------------------------//끝

    SELECT @사원코드 = (CASE WHEN @사원코드	 = '' THEN '%' ELSE @사원코드+'%' END);

    SELECT @본부코드 = (CASE WHEN @본부코드 IN ('00000','0000000000') THEN '%' ELSE @본부코드+'%' END);
    SELECT @지사코드 = (CASE WHEN @지사코드 IN ('00000','0000000000') THEN '%' ELSE @지사코드+'%' END);
    SELECT @지점코드 = (CASE WHEN @지점코드 IN ('00000','0000000000') THEN '%' ELSE @지점코드+'%' END);
    SELECT @센터코드 = (CASE WHEN @센터코드 IN ('00000','0000000000') THEN '%' ELSE @센터코드+'%' END);
	SELECT @팀코드	 = (CASE WHEN @팀코드   IN ('00000','0000000000') THEN '%' ELSE @팀코드+'%'  END);
	
    SET @보험사구분 = (CASE WHEN @보험사구분 = 'L' THEN '생보'
						    WHEN @보험사구분 = 'N' THEN '손보'
						    ELSE ''
				            END);

    IF @보험사코드 IN ('전체','00000') 	SET @보험사코드 = '';

   -- if @구분 = '전체'   select @구분 = ''
    -- MEGA GA : 보험료/환산보험료 각각 계산할 것 (SUM 처리 하지 말것) (※2016.12.15 백성흠 추가)
    -- Pay_증권번호별수수료 테이블  PK 없어짐.

    IF @구분 IN ('정상','전체','시책제외')
    BEGIN
       --1. 생보 + 손보[일반/자동차] : 기존 로직처럼 GROUP 처리
       INSERT #결과
             (수령사원코드, 사업단코드, 본부코드, 지점코드, 센터코드, 팀코드, 증권번호, 상품구분, 상품명, 계약일자
             ,보험사코드,보험사명, 계약자명, 납입방법, 납입회차, 최종납입일, 구분, 상세구분, 상태, 차량번호, 보험료, 환산보험료, OA환산
             ,초회수수료, 유지수수료, 환수수수료, OA수수료, 기타수수료, 수수료총액, 자동차비례수수료, 자동차성과수수료, 수금수수료
   		     ,보험사구분, 보종
		     ,수금사원코드, 수금사업단코드, 수금본부코드, 수금지점코드, 수금센터코드, 수금팀코드)
       SELECT 수령사원코드             
		      ,MAX(본부코드)   AS 사업단코드
		      ,MAX(지사코드)   AS 본부코드
		      ,MAX(지점코드)   AS 지점코드
		      ,MAX(센터코드)   AS 센터코드
			  ,MAX(팀코드)     AS 팀코드
              ,증권번호
		      ,상품구분
		      ,MAX(상품명)   AS 상품명
		      ,MAX(계약일자) AS 계약일자
			  ,MAX(보험사코드) AS 보험사코드
		      ,MAX(보험사명) AS 보험사명
		      ,MAX(계약자명) AS 계약자명
		      ,납입방법
		      ,납입회차
		      ,MAX(최종납입일) AS 최종납입일
		      ,구분
		      ,상세구분
              ,상태
		      ,MAX(차량번호) AS 차량번호
   	   
   	          ,MAX(보험료)     AS 보험료
   	          ,환산보험료      AS 환산보험료 
   	      
   	          ,SUM(OA환산)     AS OA환산 
   	          ,SUM(초회수수료) AS 초회수수료 
		      ,SUM(유지수수료) AS 유지수수료
		      ,SUM(환수수수료) AS 환수수수료 
		      ,SUM(OA수수료)   AS OA수수료 
		      ,SUM(기타수수료) AS 기타수수료
   	          ,SUM(초회수수료+유지수수료+환수수수료+기타수수료) AS 수수료총액
          	
   	          ,SUM(자동차비례수수료) AS 자동차비례수수료 
   	          ,SUM(자동차성과수수료) AS 자동차성과수수료
   	          ,SUM(수금수수료) AS 수금수수료
   	          ,MAX(보험사구분) AS 보험사구분 
		      ,MAX(보종) AS 보종

			  ,수금사원코드                 --수금자 기준 조직    
		      ,MAX(수금본부코드)   AS 수금사업단코드
		      ,MAX(수금지사코드)   AS 수금본부코드
		      ,MAX(수금지점코드)   AS 수금지점코드
		      ,MAX(수금센터코드)   AS 수금센터코드
			  ,MAX(수금팀코드)     AS 수금팀코드
         FROM Pay_증권번호별수수료_조직기준V A (NOLOCK)
        WHERE 업적년월 = @업적년월
		  AND (CASE WHEN @조회조직구분 = '모집' THEN 수령사원코드 ELSE 수금사원코드 END) LIKE @사원코드
          
          AND (CASE WHEN @조회조직구분 = '모집' THEN 본부코드 ELSE 수금본부코드 END) LIKE @본부코드
          AND (CASE WHEN @조회조직구분 = '모집' THEN 지사코드 ELSE 수금지사코드 END) LIKE @지사코드 
          AND (CASE WHEN @조회조직구분 = '모집' THEN 지점코드 ELSE 수금지점코드 END) LIKE @지점코드 
          AND (CASE WHEN @조회조직구분 = '모집' THEN 센터코드 ELSE 수금센터코드 END) LIKE @센터코드 
		  AND (CASE WHEN @조회조직구분 = '모집' THEN 팀코드   ELSE 수금팀코드   END) LIKE @팀코드
		  		  
		  AND (CASE WHEN @보험사코드 = '' THEN '1' ELSE 보험사코드  END) 
		    = (CASE WHEN @보험사코드 = '' THEN '1' ELSE @보험사코드 END)

		  AND (CASE WHEN @보험사구분 = '' THEN '1' ELSE 보험사구분  END) 
		    = (CASE WHEN @보험사구분 = '' THEN '1' ELSE @보험사구분 END)

          AND ISNULL(구분,'') = '정상'
          AND (CASE WHEN @증권번호 = '' THEN '1' ELSE 증권번호  END)
		    = (CASE WHEN @증권번호 = '' THEN '1' ELSE @증권번호 END)

	      AND ( (보험사구분 = '생보') OR (보험사구분 = '손보' AND 상품구분 <> '장기') )
        GROUP BY 수령사원코드,수금사원코드,증권번호,상품구분,납입방법,납입회차,구분,상세구분,상태,환산보험료
	  

       --2. 손보[장기] : 원장 그대로 저장
       INSERT #결과
             (수령사원코드, 사업단코드, 본부코드, 지점코드, 센터코드, 팀코드, 증권번호, 상품구분, 상품명, 계약일자
             ,보험사코드,보험사명, 계약자명, 납입방법, 납입회차, 최종납입일, 구분, 상세구분, 상태, 차량번호, 보험료, 환산보험료, OA환산
             ,초회수수료, 유지수수료, 환수수수료, OA수수료, 기타수수료, 수수료총액, 자동차비례수수료, 자동차성과수수료, 수금수수료
   		     ,보험사구분, 보종
		     ,수금사원코드, 수금사업단코드, 수금본부코드, 수금지점코드, 수금센터코드, 수금팀코드)
       SELECT 수령사원코드             
		      ,본부코드   AS 사업단코드
		      ,지사코드   AS 본부코드
		      ,지점코드
		      ,센터코드
			  ,팀코드
              ,증권번호,상품구분,상품명,계약일자,보험사코드,보험사명,계약자명,납입방법,납입회차,최종납입일,구분,상세구분,상태,차량번호
   	   
   	          ,보험료,환산보험료
   	      
   	          ,0 AS OA환산
   	          ,초회수수료
		      ,유지수수료
		      ,환수수수료
		      ,OA수수료 
		      ,기타수수료
   	          ,(초회수수료+유지수수료+환수수수료+기타수수료) AS 수수료총액
			  		    
   	          ,자동차비례수수료 
			  ,자동차성과수수료
   	          ,수금수수료
   	          
			  ,보험사구분, 보종
			  
			  ,수금사원코드                 --수금자 기준 조직    
		      ,수금본부코드   AS 수금사업단코드
		      ,수금지사코드   AS 수금본부코드
		      ,수금지점코드
		      ,수금센터코드
			  ,수금팀코드
         FROM Pay_증권번호별수수료_조직기준V A (NOLOCK)
        WHERE 업적년월 = @업적년월
		  AND (CASE WHEN @조회조직구분 = '모집' THEN 수령사원코드 ELSE 수금사원코드 END) LIKE @사원코드
         
          AND (CASE WHEN @조회조직구분 = '모집' THEN 본부코드 ELSE 수금본부코드 END) LIKE @본부코드
          AND (CASE WHEN @조회조직구분 = '모집' THEN 지사코드 ELSE 수금지사코드 END) LIKE @지사코드 
          AND (CASE WHEN @조회조직구분 = '모집' THEN 지점코드 ELSE 수금지점코드 END) LIKE @지점코드 
          AND (CASE WHEN @조회조직구분 = '모집' THEN 센터코드 ELSE 수금센터코드 END) LIKE @센터코드 
		  AND (CASE WHEN @조회조직구분 = '모집' THEN 팀코드   ELSE 수금팀코드   END) LIKE @팀코드

          AND (CASE WHEN @보험사코드 = '' THEN '1' ELSE 보험사코드  END) 
		    = (CASE WHEN @보험사코드 = '' THEN '1' ELSE @보험사코드 END)

		  AND (CASE WHEN @보험사구분 = '' THEN '1' ELSE 보험사구분  END) 
		    = (CASE WHEN @보험사구분 = '' THEN '1' ELSE @보험사구분 END)

          AND ISNULL(구분,'') = '정상'
          AND (CASE WHEN @증권번호 = '' THEN '1' ELSE 증권번호  END)
		    = (CASE WHEN @증권번호 = '' THEN '1' ELSE @증권번호 END)
	      AND (보험사구분 = '손보' AND 상품구분 = '장기' )
    END

    IF @구분 IN ('전체','예외')
    BEGIN
		INSERT #결과
			   (수령사원코드, 사업단코드, 본부코드, 지점코드, 센터코드, 팀코드, 증권번호
			   ,보험사코드, 보험사명, 구분, 상세구분, 상태, 기타수수료, 수수료총액 
   			   ,보험사구분, 보종
			   ,수금사원코드, 수금사업단코드, 수금본부코드, 수금지점코드, 수금센터코드, 수금팀코드)
		SELECT 수금사원
              ,본부코드   AS 사업단코드
		      ,지사코드   AS 본부코드
		      ,지점코드
		      ,센터코드
			  ,팀코드
			  ,ISNULL(증권번호,'')	AS 증권번호
			  ,ISNULL(A.보험사코드,'') AS 보험사코드
			  ,MAX(ISNULL(A.보험사명,'')) AS 보험사명
	   	   
			  ,(CASE WHEN ISNULL(과표여부,'') = 'Y' THEN '과표' ELSE '비과표' END) AS 구분
			  ,지급_공제항목	AS 상세구분
			  ,(CASE WHEN 시책여부 = 'Y' THEN '시책' ELSE '예외처리' END) AS 상태

			  ,SUM(ISNULL(지급액,0) - ISNULL(공제액,0))	AS 기타수수료
			  ,SUM(ISNULL(지급액,0) - ISNULL(공제액,0))	AS 수수료총액
			 
			  ,보험사구분
			  ,'' AS 보종

			  ,수금사원   AS 수금사원코드     --수금자 기준 조직    
              ,본부코드   AS 수금사업단코드
		      ,지사코드   AS 수금본부코드
		      ,지점코드   AS 수금지점코드
		      ,센터코드   AS 수금센터코드
			  ,팀코드	  AS 수금팀코드
		  FROM Pay_수수료_예외처리2V A (NOLOCK)
		 WHERE 업적년월 = @업적년월
		   AND 보험사코드   LIKE @보험사코드 
		   AND 본부코드 LIKE @본부코드 
		   AND 지사코드 LIKE @지사코드 
		   AND 지점코드 LIKE @지점코드 
		   AND 센터코드 LIKE @센터코드 
		   AND 팀코드   LIKE @팀코드
		   AND 예외처리구분 = '수입' 
		   AND 수금사원 LIKE @사원코드
		   AND 보험사구분 LIKE @보험사구분
	     GROUP BY 수금사원,본부코드,지사코드,지점코드,센터코드,팀코드,
			      증권번호,보험사코드,과표여부,지급_공제항목,시책여부,보험사구분
    END   
   
    IF @구분 IN ('시책제외')
    BEGIN
		INSERT #결과
			   (수령사원코드, 사업단코드, 본부코드, 지점코드, 센터코드, 팀코드, 증권번호
			   ,보험사코드, 보험사명, 구분, 상세구분, 상태, 기타수수료, 수수료총액 
   			   ,보험사구분, 보종
			   ,수금사원코드, 수금사업단코드, 수금본부코드, 수금지점코드, 수금센터코드, 수금팀코드)
		SELECT 수금사원
              ,본부코드   AS 사업단코드
		      ,지사코드   AS 본부코드
		      ,지점코드
		      ,센터코드
			  ,팀코드
			  ,ISNULL(증권번호,'')	AS 증권번호
			  ,ISNULL(A.보험사코드,'') AS 보험사코드
			  ,MAX(ISNULL(A.보험사명,'')) AS 보험사명
	   	   
			  ,(CASE WHEN ISNULL(과표여부,'') = 'Y' THEN '과표' ELSE '비과표' END) AS 구분
			  ,지급_공제항목	AS 상세구분
			  ,(CASE WHEN 시책여부 = 'Y' THEN '시책' ELSE '예외처리' END) AS 상태

			  ,SUM(ISNULL(지급액,0)-ISNULL(공제액,0))	기타수수료
			  ,SUM(ISNULL(지급액,0)-ISNULL(공제액,0))	수수료총액
			  
			  ,보험사구분
			  ,'' 보종

			  ,수금사원   AS 수금사원코드     --수금자 기준 조직    
              ,본부코드   AS 수금사업단코드
		      ,지사코드   AS 수금본부코드
		      ,지점코드   AS 수금지점코드
		      ,센터코드   AS 수금센터코드
			  ,팀코드	  AS 수금팀코드
		  FROM Pay_수수료_예외처리2V A (NOLOCK)
		 WHERE 업적년월 = @업적년월
		   AND 보험사코드   LIKE @보험사코드 
		   AND 본부코드 LIKE @본부코드 
		   AND 지사코드 LIKE @지사코드 
		   AND 지점코드 LIKE @지점코드 
		   AND 센터코드 LIKE @센터코드 
		   AND 팀코드   LIKE @팀코드
		   AND 예외처리구분 = '수입'
		   AND 시책여부 <> 'Y' 
		   AND 보험사구분 LIKE @보험사구분
		 GROUP BY 수금사원,본부코드,지사코드,지점코드,센터코드,팀코드,
				  증권번호,보험사코드,과표여부,지급_공제항목,시책여부,보험사구분
    END   
   

    --결과 조회 (※생보인경우 상품구분은 Default Value = 장기)
	--------------------------------------------------------------------------------------------//시작
    SELECT 수령사원코드, S01.사원명 AS 수령사원명  --모집사원 조직
	      ,A.사업단코드, ISNULL(J01.점포명,'') AS 사업단명
		  ,A.본부코드,   ISNULL(J02.점포명,'') AS 본부명
		  ,A.지점코드,   ISNULL(J03.점포명,'') AS 지점명
		  ,A.센터코드,   ISNULL(J04.점포명,'') AS 센터명
		  ,A.팀코드,     ISNULL(J05.점포명,'') AS 팀명
	     
		  ,증권번호
          ,(CASE WHEN 보험사구분 = '생보' AND 상품구분 = '' THEN '장기' ELSE 상품구분 END) AS 상품구분
	      ,상품명, 계약일자
          ,보험사코드, 보험사명, 계약자명, 납입방법, 납입회차, 최종납입일, 구분, 상세구분, 상태, 차량번호
	       
		  ,보험료, 환산보험료, OA환산
          ,초회수수료, 유지수수료, 환수수수료, OA수수료, 기타수수료
	      ,(수수료총액) AS 수수료총액
	      ,(수수료총액 - OA수수료) AS 총액OA제외


	      ,0 AS 지급수수료 --지급수수료는 여기 로직에서는 구하지 않는다.
	      ,자동차비례수수료, 자동차성과수수료, 수금수수료
		  ,보험사구분, 보종

		  --수금사원 조직
		  ,A.수금사원코드, S02.사원명 AS 수금사원명
	      ,A.수금사업단코드, ISNULL(J06.점포명,'') AS 수금사업단명
		  ,A.수금본부코드,   ISNULL(J07.점포명,'') AS 수금본부명
		  ,A.수금지점코드,   ISNULL(J08.점포명,'') AS 수금지점명
		  ,A.수금센터코드,   ISNULL(J09.점포명,'') AS 수금센터명
		  ,A.수금팀코드,     ISNULL(J10.점포명,'') AS 수금팀명
     FROM #결과 A
	      INNER JOIN 사원마스터 S01 (NOLOCK) ON A.수령사원코드 = S01.사원코드
		  LEFT OUTER JOIN 사원마스터 S02 (NOLOCK) ON A.수금사원코드 = S02.사원코드

		  LEFT OUTER JOIN 점포마스터 AS J01 WITH (NOLOCK) ON A.사업단코드 = J01.점포코드  --모집자기준 조직
          LEFT OUTER JOIN 점포마스터 AS J02 WITH (NOLOCK) ON A.본부코드   = J02.점포코드
          LEFT OUTER JOIN 점포마스터 AS J03 WITH (NOLOCK) ON A.지점코드   = J03.점포코드
          LEFT OUTER JOIN 점포마스터 AS J04 WITH (NOLOCK) ON A.센터코드   = J04.점포코드
	      LEFT OUTER JOIN 점포마스터 AS J05 WITH (NOLOCK) ON A.팀코드     = J05.점포코드

		  LEFT OUTER JOIN 점포마스터 AS J06 WITH (NOLOCK) ON A.수금사업단코드 = J06.점포코드  --수금자기준 조직
          LEFT OUTER JOIN 점포마스터 AS J07 WITH (NOLOCK) ON A.수금본부코드   = J07.점포코드
          LEFT OUTER JOIN 점포마스터 AS J08 WITH (NOLOCK) ON A.수금지점코드   = J08.점포코드
          LEFT OUTER JOIN 점포마스터 AS J09 WITH (NOLOCK) ON A.수금센터코드   = J09.점포코드
	      LEFT OUTER JOIN 점포마스터 AS J10 WITH (NOLOCK) ON A.수금팀코드     = J10.점포코드
     ORDER BY A.보험사구분,A.보험사코드,A.수령사원코드,A.수금사원코드 DESC
	--------------------------------------------------------------------------------------------//끝
END
