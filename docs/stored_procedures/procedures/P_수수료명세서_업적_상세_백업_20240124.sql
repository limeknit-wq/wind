

 

-- 제휴사 상세 리스트  -------------------------------------------------------------------
-- 2014.04.27
-- 제휴사 급여 리스트...( 수수료 항목별..)
-- EXEC P_수수료명세서_업적_상세 '현대해상','M050043','20151130','초회수수료' 
/*
 select top 10 * from [dbo].[수수료기유지지급액업로드] where 증권번호 = 'M2015G232826' 
*/

-- 신전산 MegaNet 반영 완료

CREATE proc [dbo].[P_수수료명세서_업적_상세_백업_20240124](
    @구분         VARCHAR(20) = ''
    ,@업적년월    VARCHAR(8) = ''
    ,@사원코드    VARCHAR(10) = ''
    ,@보험사코드  VARCHAR(10) = ''
    ,@본부코드    VARCHAR(10) = ''
)
AS
BEGIN
    SET NOCOUNT ON;

    /*
    IF @본부코드 = '0000000003'   -- 메가리치
    BEGIN
        EXEC P_수수료명세서_업적_상세_메가리치 @업적년월,@사원코드,@구분
        
        RETURN
    END -- END OF IF : 메가리치
    */

    SET @보험사코드 = ISNULL(@보험사코드,'')

    -- 결과테이블
    CREATE TABLE #결과(
        계약일자     VARCHAR(8)
        ,계약자      VARCHAR(50)
        ,사원명      VARCHAR(50)
        ,수금사원명  VARCHAR(50)
        ,조직        VARCHAR(100)
        ,수수료명    VARCHAR(100)
        ,보험사코드  VARCHAR(10)
        ,보험사명    VARCHAR(50)
        ,증권번호    VARCHAR(100)
        ,상품명      VARCHAR(200)
        ,회차        INT
        ,수수료구분  VARCHAR(20)
        ,납입보험료  NUMERIC(18,0)
        ,환산보험료  NUMERIC(18,0)
        ,지급액      NUMERIC(18,0)
        ,지급구분    VARCHAR(20)
        ,상품종류    VARCHAR(50)
    )

    IF @구분 = '당월업적' -- ds_month
    BEGIN
		----------------------------------------------------------//시작
		--1.현대해상(자동차) 제외 자료
        INSERT INTO #결과(계약일자,계약자,사원명,수금사원명,조직,수수료명,보험사코드,보험사명,증권번호,상품명,회차,수수료구분,납입보험료,환산보험료,지급액	,지급구분)
        SELECT   ISNULL(계약일자,'') AS 계약일자
                ,ISNULL(계약자,'') AS 계약자
                ,'' AS 사원명
                ,수금사원명 ,지점명 AS 조직,수수료명
                ,제휴사,제휴사명 ,증권번호 ,상품명 ,회차 ,수수료구분,ISNULL(납입보험료,0) 납입보험료, ISNULL(환산보험료,0) 환산보험료,지급액 ,지급구분 
        FROM    수수료상세_사원V A (NOLOCK)
        WHERE   업적년월 = @업적년월
        AND     사원코드 =  @사원코드         
        AND     지급액 <> 0
        AND    NOT(제휴사 = 'ISR207' AND 상품종류 = '자동차')    --※고정
        AND     (CASE WHEN @보험사코드 = '' THEN '1' ELSE 제휴사 END)
		      = (CASE WHEN @보험사코드 = '' THEN '1' ELSE @보험사코드 END)         

        --1.현대해상(자동차) : 자동차인 경우에는 SUM 처리 할것(※MEGA GA 조하나 과장 요청 : 2020.06.11)
        INSERT INTO #결과(계약일자,계약자,사원명,수금사원명,조직,수수료명,보험사코드,보험사명,증권번호,상품명,회차,수수료구분,납입보험료,환산보험료,지급액,지급구분)
        SELECT   MAX(ISNULL(계약일자,'')) AS 계약일자
                ,MAX(ISNULL(계약자,''))   AS 계약자
                ,'' AS 사원명
                ,MAX(수금사원명) AS 수금사원명
         	    ,MAX(지점명) AS 조직
         	    ,수수료명
                ,제휴사
         	    ,MAX(제휴사명) AS 제휴사명, 증권번호, MAX(상품명) AS 상품명, 회차, MAX(수수료구분) AS 수수료구분
         	    ,MAX(ISNULL(납입보험료,0)) AS 납입보험료
         	    ,MAX(ISNULL(환산보험료,0)) AS 환산보험료
         	    ,SUM(지급액) AS 지급액
         	    ,지급구분 
        FROM    수수료상세_사원V A (NOLOCK)
        WHERE   업적년월 = @업적년월
        AND     사원코드 = @사원코드         
        AND     (CASE WHEN @보험사코드 = '' THEN '1' ELSE 제휴사 END)
		      = (CASE WHEN @보험사코드 = '' THEN '1' ELSE @보험사코드 END) 
        AND     지급액 <> 0
        AND     제휴사 = 'ISR207'      --※고정             
		AND     상품종류 = '자동차'    --※고정
        GROUP BY 제휴사, 증권번호, 수수료명, 회차, 지급구분
         -------------------------------------------------------------//끝
        
		/*
        IF @보험사코드 <> ''
        BEGIN
            DELETE FROM #결과 WHERE 보험사코드 <> @보험사코드
        END
		*/

        UPDATE  A
        SET     계약자   = ISNULL(B.계약자명,'')
               ,계약일자 = ISNULL(B.계약일자,'')
        FROM    #결과 AS A
		        LEFT OUTER JOIN 수수료기유지지급액업로드 B (NOLOCK) ON A.증권번호 = B.증권번호 AND A.보험사코드 = B.보험사코드 AND B.마감월 = LEFT(@업적년월,6)
        WHERE   ISNULL(A.계약자,'') = ''

        UPDATE  A
        SET     계약자   = ISNULL(B.계약자,'')
               ,계약일자 = ISNULL(B.계약일자,'')
        FROM    #결과 AS A
		        LEFT OUTER JOIN 수수료계약업로드 B (NOLOCK) ON A.증권번호 = B.증권번호 AND A.보험사코드 = B.보험사 AND B.적용월 = LEFT(@업적년월,6)
        WHERE   ISNULL(A.계약자,'') = ''
        
		--결과조회
        SELECT  ROW_NUMBER() OVER (ORDER BY 증권번호) AS NO
		       ,계약일자,계약자,수금사원명,조직,수수료명,보험사명,증권번호,상품명,회차,수수료구분,납입보험료,환산보험료,지급액 
        FROM    #결과 
        WHERE   수수료명 IN ('초회수수료','모집수수료','환수수수료')
        AND     수수료구분 = 'FC'

        RETURN
    END -- END OF IF : 당월업적

    IF @구분 = '신계약' -- ds_newConDti
    BEGIN
		----------------------------------------------------------//시작
		--1.현대해상(자동차) 제외 자료
        INSERT  INTO #결과(계약일자,계약자,사원명,수금사원명,조직,수수료명,보험사코드,보험사명,증권번호,상품명,회차,수수료구분,납입보험료,환산보험료,지급액	,지급구분)
        SELECT   ISNULL(계약일자,'') AS 계약일자
                ,ISNULL(계약자,'') AS 계약자
                ,'' AS 사원명
                ,수금사원명 ,지점명 AS 조직,수수료명
                ,제휴사, 제휴사명 ,증권번호 ,상품명 ,회차 ,수수료구분,ISNULL(납입보험료,0) 납입보험료, ISNULL(환산보험료,0) 환산보험료,지급액 ,지급구분 
        FROM    수수료상세_사원V A (NOLOCK)
        WHERE   업적년월 = @업적년월
        AND     사원코드 =  @사원코드         
        AND     지급액 <> 0
        AND    NOT(제휴사 = 'ISR207' AND 상품종류 = '자동차')    --※고정
        AND     (CASE WHEN @보험사코드 = '' THEN '1' ELSE 제휴사 END)
		      = (CASE WHEN @보험사코드 = '' THEN '1' ELSE @보험사코드 END)         

        --1.현대해상(자동차) : 자동차인 경우에는 SUM 처리 할것(※MEGA GA 조하나 과장 요청 : 2020.06.11)
        INSERT INTO #결과(계약일자,계약자,사원명,수금사원명,조직,수수료명,보험사코드,보험사명,증권번호,상품명,회차,수수료구분,납입보험료,환산보험료,지급액,지급구분)
        SELECT   MAX(ISNULL(계약일자,'')) AS 계약일자
                ,MAX(ISNULL(계약자,''))   AS 계약자
                ,'' AS 사원명
                ,MAX(수금사원명) AS 수금사원명
         	    ,MAX(지점명) AS 조직
         	    ,수수료명
                ,제휴사
         	    ,MAX(제휴사명) AS 제휴사명, 증권번호, MAX(상품명) AS 상품명, 회차, MAX(수수료구분) AS 수수료구분
         	    ,MAX(ISNULL(납입보험료,0)) AS 납입보험료
         	    ,MAX(ISNULL(환산보험료,0)) AS 환산보험료
         	    ,SUM(지급액) AS 지급액
         	    ,지급구분 
        FROM    수수료상세_사원V A (NOLOCK)
        WHERE   업적년월 = @업적년월
        AND     사원코드 = @사원코드
        AND     (CASE WHEN @보험사코드 = '' THEN '1' ELSE 제휴사 END)
		      = (CASE WHEN @보험사코드 = '' THEN '1' ELSE @보험사코드 END) 
        AND     지급액 <> 0
        AND     제휴사 = 'ISR207'      --※고정             
		AND     상품종류 = '자동차'    --※고정
        GROUP BY 제휴사, 증권번호, 수수료명, 회차, 지급구분
         -------------------------------------------------------------//끝

		/*
        IF @보험사코드 <> ''
        BEGIN
            DELETE FROM #결과 WHERE 보험사코드 <> @보험사코드
        END
		*/

        UPDATE  A
        SET     계약자   = ISNULL(B.계약자명,'')
               ,계약일자 = ISNULL(B.계약일자,'')
        FROM    #결과 AS A
		        LEFT OUTER JOIN 수수료기유지지급액업로드 B (NOLOCK) ON A.증권번호 = B.증권번호 AND A.보험사코드 = B.보험사코드 AND B.마감월 = LEFT(@업적년월,6)
        WHERE   ISNULL(A.계약자,'') = ''

        UPDATE  A
        SET     계약자   = ISNULL(B.계약자,'')
               ,계약일자 = ISNULL(B.계약일자,'')
               ,회차     = (CASE WHEN ISNULL(B.종납회차,'') = '' THEN A.회차 ELSE ISNULL(B.종납회차,0) END)
        FROM    #결과 AS A
                LEFT OUTER JOIN 수수료계약업로드 B (NOLOCK) ON A.증권번호 = B.증권번호 AND A.보험사코드 = B.보험사 AND B.적용월 = LEFT(@업적년월,6)
        WHERE   ISNULL(A.계약자,'') = ''
        
		--결과조회
        SELECT  ROW_NUMBER() OVER (ORDER BY 증권번호) AS NO
		       ,계약일자,계약자,수금사원명,조직,수수료명,보험사명,증권번호,상품명,회차,수수료구분,납입보험료,환산보험료,지급액 
        FROM    #결과 
        WHERE   수수료명 IN ('초회수수료','모집수수료')-- AND 수수료구분 = 'FC'

        RETURN
    END -- END OF IF : 신계약

    IF @구분 = '유지계약' -- ds_conDti
    BEGIN
	     --로직변경 (※2020.06.11 백성흠) 
	     -------------------------------------------------------------//시작
		IF @보험사코드 <> 'ISR207' -- 현대해상(ISR207) 아닌경우
		BEGIN
           INSERT INTO #결과(계약일자,계약자,사원명,수금사원명,조직,수수료명,보험사코드,보험사명,증권번호,상품명,회차,수수료구분,납입보험료,환산보험료,지급액	,지급구분)
           SELECT  ISNULL(계약일자,'') AS 계약일자
                   ,ISNULL(계약자,'') AS 계약자
                   ,'' AS 사원명
                   ,수금사원명 ,지점명 AS 조직,수수료명
                   ,제휴사,제휴사명 ,증권번호 ,상품명 ,회차 ,수수료구분,ISNULL(납입보험료,0) 납입보험료, ISNULL(환산보험료,0) 환산보험료,지급액 ,지급구분 
           FROM    수수료상세_사원V A (NOLOCK)
           WHERE   업적년월 = @업적년월
           AND     사원코드 =  @사원코드 
           AND     제휴사 = @보험사코드
           AND     지급액 <> 0
           AND     (CASE WHEN @보험사코드 = '' THEN '1' ELSE 제휴사 END)
		         = (CASE WHEN @보험사코드 = '' THEN '1' ELSE @보험사코드 END) 
           AND     제휴사 <> 'ISR207'      --※고정
		END
		
		IF @보험사코드 IN ('','ISR207') -- 현대해상(ISR207) 경우
		BEGIN
		     --장기,일반
             INSERT INTO #결과(계약일자,계약자,사원명,수금사원명,조직,수수료명,보험사코드,보험사명,증권번호,상품명,회차,수수료구분,납입보험료,환산보험료,지급액	,지급구분)
             SELECT  ISNULL(계약일자,'') AS 계약일자
                     ,ISNULL(계약자,'') AS 계약자
                     ,'' AS 사원명
                     ,수금사원명 ,지점명 AS 조직,수수료명
                     ,제휴사,제휴사명 ,증권번호 ,상품명 ,회차 ,수수료구분,ISNULL(납입보험료,0) 납입보험료, ISNULL(환산보험료,0) 환산보험료,지급액 ,지급구분 
             FROM    수수료상세_사원V A (NOLOCK)
             WHERE   업적년월 = @업적년월
             AND     사원코드 = @사원코드              
             AND     지급액 <> 0
		     AND     상품종류 <> '자동차'
		     AND     제휴사 = 'ISR207'      --※고정

		     --자동차인 경우에는 SUM 처리 할것(※MEGA GA 조하나 과장 요청 : 2020.06.11)
             INSERT INTO #결과(계약일자,계약자,사원명,수금사원명,조직,수수료명,보험사코드,보험사명,증권번호,상품명,회차,수수료구분,납입보험료,환산보험료,지급액	,지급구분)
             SELECT   MAX(ISNULL(계약일자,'')) AS 계약일자
                     ,MAX(ISNULL(계약자,''))   AS 계약자
                     ,'' AS 사원명
                     ,MAX(수금사원명) AS 수금사원명
			  	     ,MAX(지점명) AS 조직
			  	     ,수수료명
                     ,제휴사
			  	     ,MAX(제휴사명) AS 제휴사명, 증권번호, MAX(상품명) AS 상품명, 회차, MAX(수수료구분) AS 수수료구분
			  	     ,MAX(ISNULL(납입보험료,0)) AS 납입보험료
			  	     ,MAX(ISNULL(환산보험료,0)) AS 환산보험료
			  	     ,SUM(지급액) AS 지급액  
			  	     ,지급구분 
             FROM    수수료상세_사원V A (NOLOCK)
             WHERE   업적년월 = @업적년월
             AND     사원코드 = @사원코드              
             AND     지급액 <> 0
		     AND     상품종류 = '자동차'
			 AND     제휴사 = 'ISR207'      --※고정
		     GROUP BY 제휴사, 증권번호, 수수료명, 회차, 지급구분
		END
	     -------------------------------------------------------------//끝

		/*
		--기존로직 주석처리 (※2020.06.11 백성흠)
        INSERT INTO #결과(계약일자,계약자,사원명,수금사원명,조직,수수료명,보험사코드,보험사명,증권번호,상품명,회차,수수료구분,납입보험료,환산보험료,지급액	,지급구분)
        SELECT   ISNULL(계약일자,'') AS 계약일자
                ,ISNULL(계약자,'') AS 계약자
                ,'' AS 사원명
                ,수금사원명 ,지점명 AS 조직,수수료명
                ,제휴사,제휴사명 ,증권번호 ,상품명 ,회차 ,수수료구분,ISNULL(납입보험료,0) 납입보험료, ISNULL(환산보험료,0) 환산보험료,지급액 ,지급구분 
        FROM    수수료상세_사원V A (NOLOCK)
        WHERE   업적년월 = @업적년월
        AND     사원코드 =  @사원코드 
        -- AND     제휴사명 =  @제휴사명
        AND     지급액 <> 0
        --AND		지급구분 NOT IN ('세전공제','세전지급','세후공제','세후지급','과표','비과표')

        IF @보험사코드 <> ''
        BEGIN
            DELETE FROM #결과 WHERE 보험사코드 <> @보험사코드
        END
		*/

        UPDATE  A
        SET     계약자   = ISNULL(B.계약자명,'')
               ,계약일자 = ISNULL(B.계약일자,'')
        FROM    #결과 AS A
		        LEFT OUTER JOIN 수수료기유지지급액업로드 B (NOLOCK) ON A.증권번호 = B.증권번호 AND A.보험사코드 = B.보험사코드 AND B.마감월 = LEFT(@업적년월,6)
        WHERE   ISNULL(A.계약자,'') = ''

        UPDATE  A
        SET     계약자   = ISNULL(B.계약자,'')
               ,계약일자 = ISNULL(B.계약일자,'')
        FROM    #결과 AS A
		        LEFT OUTER JOIN 수수료계약업로드 B (NOLOCK) ON A.증권번호 = B.증권번호 AND A.보험사코드 = B.보험사 AND B.적용월 = LEFT(@업적년월,6)
        WHERE   ISNULL(A.계약자,'') = ''
        
		--결과조회
        SELECT  ROW_NUMBER() OVER (ORDER BY 증권번호) AS NO
		       ,계약일자,계약자,수금사원명,조직,수수료명,보험사명,증권번호,상품명,회차,수수료구분,납입보험료,환산보험료,지급액 
        FROM    #결과 
        WHERE   수수료명 IN ('유지수수료','계약관리수수료','환수수수료')
        AND     수수료구분 = 'FC'

        RETURN
    END -- END OF IF : 유지계약

    IF @구분 = 'OV' -- ds_ovDti
    BEGIN
		----------------------------------------------------------//시작
		--1.현대해상(자동차) 제외 자료
        INSERT INTO #결과(계약일자,계약자	,사원명,수금사원명,조직,수수료명,보험사코드,보험사명,증권번호,상품명,회차,수수료구분,납입보험료,환산보험료,지급액	,지급구분)
        SELECT   ISNULL(계약일자,'') AS 계약일자
                ,ISNULL(계약자,'') AS 계약자
                ,'' AS 사원명
                ,수금사원명 ,지점명 AS 조직,수수료명
                ,제휴사,제휴사명 ,증권번호 ,상품명 ,회차 ,수수료구분 ,ISNULL(납입보험료,0) 납입보험료, ISNULL(환산보험료,0) 환산보험료,지급액 ,지급구분 
        FROM    수수료상세_사원V A (NOLOCK)
        WHERE   업적년월 = @업적년월
        AND     사원코드 =  @사원코드         
        AND     지급액 <> 0
        AND     수수료구분	NOT IN ('FC','예외처리','기타지급') -- AND     수수료구분	NOT IN ('FC','예외처리')
        AND     지급구분 NOT IN ('세전공제','세전지급','세후공제','세후지급','과표','비과표')
        AND    NOT(제휴사 = 'ISR207' AND 상품종류 = '자동차')    --※고정

        --1.현대해상(자동차) : 자동차인 경우에는 SUM 처리 할것(※MEGA GA 조하나 과장 요청 : 2020.06.11)
        INSERT INTO #결과(계약일자,계약자,사원명,수금사원명,조직,수수료명,보험사코드,보험사명,증권번호,상품명,회차,수수료구분,납입보험료,환산보험료,지급액,지급구분)
        SELECT   MAX(ISNULL(계약일자,'')) AS 계약일자
                ,MAX(ISNULL(계약자,''))   AS 계약자
                ,'' AS 사원명
                ,MAX(수금사원명) AS 수금사원명
         	    ,MAX(지점명) AS 조직
         	    ,수수료명
                ,제휴사
         	    ,MAX(제휴사명) AS 제휴사명, 증권번호, MAX(상품명) AS 상품명, 회차, MAX(수수료구분) AS 수수료구분
         	    ,MAX(ISNULL(납입보험료,0)) AS 납입보험료
         	    ,MAX(ISNULL(환산보험료,0)) AS 환산보험료
         	    ,SUM(지급액) AS 지급액
         	    ,지급구분 
        FROM    수수료상세_사원V A (NOLOCK)
        WHERE   업적년월 = @업적년월
        AND     사원코드 = @사원코드        
        AND     지급액 <> 0
        AND     수수료구분	NOT IN ('FC','예외처리','기타지급') -- AND     수수료구분	NOT IN ('FC','예외처리')
        AND     지급구분 NOT IN ('세전공제','세전지급','세후공제','세후지급','과표','비과표')        
        AND     제휴사 = 'ISR207'      --※고정             
		AND     상품종류 = '자동차'    --※고정
        GROUP BY 제휴사, 증권번호, 수수료명, 회차, 지급구분
         -------------------------------------------------------------//끝
		 		        
        UPDATE  A
        SET     계약자   =  ISNULL(B.계약자명,'')
               ,계약일자 = 	ISNULL(B.계약일자,'')
        FROM    #결과 AS A
		        LEFT OUTER JOIN 수수료기유지지급액업로드 B (NOLOCK) ON A.증권번호 = B.증권번호 AND A.보험사코드 = B.보험사코드 AND B.마감월 = LEFT(@업적년월,6)
        WHERE   ISNULL(A.계약자,'') = ''
        
        UPDATE  A
        SET     계약자   = ISNULL(B.계약자,'')
               ,계약일자 = ISNULL(B.계약일자,'')
        FROM    #결과 AS A
		        LEFT OUTER JOIN 수수료계약업로드 B (NOLOCK) ON A.증권번호 = B.증권번호 AND A.보험사코드 = B.보험사 AND B.적용월 = LEFT(@업적년월,6)
        WHERE   ISNULL(A.계약자,'') = ''
        
		--결과조회
        SELECT  ROW_NUMBER() OVER (ORDER BY 증권번호) AS NO
		       ,계약일자,계약자,수금사원명,조직,수수료명,보험사명,증권번호,상품명,회차,수수료구분,납입보험료,환산보험료,지급액
        FROM    #결과

        RETURN
    END -- END OF IF : OV

    IF @구분 ='기타' -- ds_etcDti
    BEGIN
	    ----------------------------------------------------------//시작
		--1.현대해상(자동차) 제외 자료
        SELECT  수수료명 AS 구분
                ,COUNT(*) AS 건수
                ,SUM(ISNULL(지급액,0)) AS 수수료
        INTO #임시
        FROM 수수료상세_사원 (NOLOCK)
        WHERE 업적년월 = @업적년월
        AND 사원코드 = @사원코드 
        AND 수수료구분 IN ('FC','기타지급') -- AND 수수료구분 IN ('FC')
        AND 지급구분 IN ('지급','환수')
        /*
        AND 수수료명 IN ('기타','성과수수료','장기근속수수료','교육수수료','DC지원금'
                        ,'증원수수료','증원유치자','우수FC지원수수료','장기근속수당','피유치증원수당','기초활동수당','유지율패널티'
						-- 2021.08.10 미래라이프 성과수수료II 추가
						,'성과수수료II')
        */
        AND (수수료명 IN ('기타','성과수수료','장기근속수수료','교육수수료','DC지원금'
                        ,'증원수수료','증원유치자','우수FC지원수수료','장기근속수당','피유치증원수당','기초활동수당','유지율패널티'
						-- 2021.08.10 미래라이프 성과수수료II 추가
						,'성과수수료II')
            OR 수수료구분 = '기타지급'
        )
        AND     NOT(제휴사 = 'ISR207' AND 상품종류 = '자동차')    --※고정 
        GROUP BY 수수료명 
        
		--1.현대해상(자동차) : 자동차인 경우에는 SUM 처리 할것(※MEGA GA 조하나 과장 요청 : 2020.06.11)
		INSERT INTO #임시(구분,건수,수수료)
        SELECT   수수료명 AS 구분
                ,COUNT(*) AS 건수
                , SUM(ISNULL(지급액,0)) AS 수수료
		FROM (
		      SELECT A.제휴사, A.증권번호, A.회차
			        ,SUM(A.지급액) AS 지급액  
			        ,A.지급구분 
					,A.수수료명
					,A.수수료구분
               FROM 수수료상세_사원 A (NOLOCK)
              WHERE A.업적년월 = @업적년월
                AND A.사원코드 = @사원코드				
                AND A.수수료구분 IN ('FC')
                AND A.지급구분 IN ('지급','환수','기타지급') -- AND A.지급구분 IN ('지급','환수')
                /*
                AND A.수수료명 IN ('기타','성과수수료','장기근속수수료','교육수수료','DC지원금'
                        ,'증원수수료','증원유치자','우수FC지원수수료','장기근속수당','피유치증원수당','기초활동수당','유지율패널티'
						-- 2021.08.10 미래라이프 성과수수료II 추가
						,'성과수수료II')
                */
                AND (A.수수료명 IN ('기타','성과수수료','장기근속수수료','교육수수료','DC지원금'
                        ,'증원수수료','증원유치자','우수FC지원수수료','장기근속수당','피유치증원수당','기초활동수당','유지율패널티'
						-- 2021.08.10 미래라이프 성과수수료II 추가
						,'성과수수료II')
                    OR A.지급구분 = '기타지급'
                )
                AND A.지급액 <> 0
				AND A.제휴사 = 'ISR207'      --※고정             
		        AND A.상품종류 = '자동차'    --※고정
		       GROUP BY A.제휴사,A.증권번호,A.회차,A.지급구분,A.수수료명,A.수수료구분
			  ) A	
        GROUP BY 수수료명
		----------------------------------------------------------//끝

		--결과조회
		SELECT 구분,건수,수수료
		  FROM #임시
		 ORDER BY 구분

        RETURN
    END -- END OF IF : 기타


    IF @구분 = '과표' -- ds_taxBaseDti
    BEGIN
        SELECT  A.업적년월
                ,LEFT(CONVERT(VARCHAR(10),DATEADD(MONTH, 1, A.업적년월+'01'),112),6) AS 지급월
                ,A.본부명, A.지사명, A.지점명, A.팀명, 사원명, A.증권번호
                ,'' AS 계약자
                ,'' AS 상품명
                ,A.수수료구분, A.지급구분,  A.비고
                -- ,납입보험료, 환산보험료, A.회차, 
                ,A.지급액
        FROM    수수료상세_사원V AS A WITH(NOLOCK)
        WHERE   A.업적년월 =  @업적년월
        AND     A.사원코드 =  @사원코드
        AND     A.지급구분 = '과표'

        RETURN
    END -- END OF IF : 과표

    IF @구분 = '원천세기공제' -- ds_withholdingTaxDti
    BEGIN
        SELECT  (CASE WHEN 해당사원직접반영='Y' THEN 수금사원명 ELSE 지사장명 END) AS 사원명
                ,지사명,지점명 ,증권번호,보험사명
                ,지급_공제항목 AS 지급공제항목,비고
                -- ,지급액
                ,FLOOR((ISNULL(지급액,0)-ISNULL(공제액,0))*1.0*3/1000)*10 + FLOOR((ISNULL(지급액,0)-ISNULL(공제액,0))*1.0*3/10000)*10 AS 공제세액
        FROM    PAY_수수료_예외처리2V WITH(NOLOCK)
        WHERE   업적년월 = @업적년월
        AND     수금사원 =  @사원코드
        AND     과표여부 ='Y'
        AND     원천세공제여부 = 'Y'
        AND     ISNULL(지급액,0) <> 0

        RETURN
    END -- END OF IF : 원천세기공제

    IF @구분 = '비과표' -- ds_nonTaxBaseDti
    BEGIN
        SELECT  A.업적년월
                ,LEFT(CONVERT(VARCHAR(10),DATEADD(MONTH, 1, A.업적년월+'01'),112),6) AS 지급월
                ,A.본부명, A.지사명, A.지점명, A.팀명, A.사원명, A.증권번호
                ,'' AS 계약자
                ,'' AS 상품명
                ,A.수수료구분, A.지급구분,  A.비고
                -- ,납입보험료, 환산보험료, A.회차, 
                ,A.지급액
        FROM    수수료상세_사원V AS A WITH(NOLOCK)
        WHERE   A.업적년월 =  @업적년월
        AND     A.사원코드 =  @사원코드
        AND     A.지급구분 = '비과표'

        RETURN
    END -- END OF IF : 비과표

    IF @구분 = '기지급공제' -- ds_basePayDeduction
    BEGIN
        SELECT  (CASE WHEN 해당사원직접반영='Y' THEN 수금사원명 ELSE 지사장명 END) AS 사원명
                ,지사명,지점명,  증권번호,보험사명
                ,지급_공제항목,비고
                ,지급액 - ABS(공제액) AS 지급액
        FROM    PAY_수수료_예외처리2V WITH(NOLOCK)
        WHERE   업적년월 = @업적년월
        AND     수금사원 =  @사원코드
        AND     기지급공제여부 = 'Y' 
        AND     과표여부 ='Y' 
        AND     (ISNULL(지급액, 0) <> 0 OR ISNULL(공제액, 0) <> 0)  --2017.04.27 백성흠 수정
        --AND ISNULL(지급액,0) <> 0  --기존에 사용된 로직

        RETURN
    END -- END OF IF : 기지급공제

    IF @구분 = 'OV2' -- ds_ovDti2
    BEGIN
	    ----------------------------------------------------------//시작
		--1.현대해상(자동차) 제외 자료
        INSERT INTO #결과(계약일자,계약자,사원명,수금사원명,조직,수수료명,보험사코드,보험사명,증권번호,상품종류,상품명,회차,수수료구분,납입보험료,환산보험료,지급액	,지급구분)
        SELECT  ISNULL(계약일자,'') AS 계약일자
                ,ISNULL(계약자,'') AS 계약자
                ,'' AS 사원명
                ,수금사원명 ,지점명 AS 조직,수수료명
                ,제휴사,제휴사명 ,증권번호 ,상품종류 ,상품명 ,회차 ,수수료구분 ,ISNULL(납입보험료,0) 납입보험료, ISNULL(환산보험료,0) 환산보험료,지급액 ,지급구분 
        FROM    수수료상세_사원V A (NOLOCK)
        WHERE   업적년월 = @업적년월
        AND     사원코드 =  @사원코드 
        AND     지급액 <> 0
        AND     수수료구분	NOT IN ('FC','예외처리','기타지급') -- AND     수수료구분	NOT IN ('FC','예외처리')
        AND     지급구분 NOT IN ('세전공제','세전지급','세후공제','세후지급','과표','비과표')
        AND    NOT(제휴사 = 'ISR207' AND 상품종류 = '자동차')    --※고정 

        --1.현대해상(자동차) : 자동차인 경우에는 SUM 처리 할것(※MEGA GA 조하나 과장 요청 : 2020.06.11)
        INSERT INTO #결과(계약일자,계약자,사원명,수금사원명,조직,수수료명,보험사코드,보험사명,증권번호,상품명,회차,수수료구분,납입보험료,환산보험료,지급액,지급구분)
        SELECT   MAX(ISNULL(계약일자,'')) AS 계약일자
                ,MAX(ISNULL(계약자,''))   AS 계약자
                ,'' AS 사원명
                ,MAX(수금사원명) AS 수금사원명
         	    ,MAX(지점명) AS 조직
         	    ,수수료명
                ,제휴사
         	    ,MAX(제휴사명) AS 제휴사명, 증권번호, MAX(상품명) AS 상품명, 회차, MAX(수수료구분) AS 수수료구분
         	    ,MAX(ISNULL(납입보험료,0)) AS 납입보험료
         	    ,MAX(ISNULL(환산보험료,0)) AS 환산보험료
         	    ,SUM(지급액) AS 지급액
         	    ,지급구분 
        FROM    수수료상세_사원V A (NOLOCK)
        WHERE   업적년월 = @업적년월
        AND     사원코드 = @사원코드
        AND     지급액 <> 0
        AND     수수료구분	NOT IN ('FC','예외처리','기타지급') -- AND     수수료구분	NOT IN ('FC','예외처리')
        AND     지급구분 NOT IN ('세전공제','세전지급','세후공제','세후지급','과표','비과표')
        AND     제휴사 = 'ISR207'      --※고정             
		AND     상품종류 = '자동차'    --※고정
        GROUP BY 제휴사, 증권번호, 수수료명, 회차, 지급구분
         -------------------------------------------------------------//끝
		 		        
        UPDATE  A
        SET     계약자   = ISNULL(B.계약자명,'')
               ,계약일자 = ISNULL(B.계약일자,'')
        FROM    #결과 AS A
		        LEFT OUTER JOIN 수수료기유지지급액업로드 B (NOLOCK) ON A.증권번호 = B.증권번호 AND A.보험사코드 = B.보험사코드 AND B.마감월 = @업적년월
        WHERE   ISNULL(A.계약자,'') = ''
        
        UPDATE  A
        SET     계약자   = ISNULL(B.계약자,'')
               ,계약일자 = ISNULL(B.계약일자,'')
        FROM    #결과 AS A
                LEFT OUTER JOIN 수수료계약업로드 B (NOLOCK) ON A.증권번호 = B.증권번호 AND A.보험사코드 = B.보험사 AND B.적용월 = @업적년월
        WHERE   ISNULL(A.계약자,'') = ''

        SELECT  보험사코드,보험사명
                ,SUM(CASE WHEN ISNULL(상품종류,'') NOT IN('일반','자동차') AND (수수료명 LIKE '초회%' OR 수수료명 LIKE '모집%') THEN 1 ELSE 0 END) AS 건수_장기_신계약
                ,SUM(CASE WHEN ISNULL(상품종류,'') NOT IN('일반','자동차') AND (수수료명 LIKE '초회%' OR 수수료명 LIKE '모집%') THEN 지급액 ELSE 0 END) AS 수수료_장기_신계약
                ,SUM(CASE WHEN ISNULL(상품종류,'') NOT IN('일반','자동차') AND (수수료명 NOT LIKE '초회%' AND 수수료명 NOT LIKE '모집%') THEN 1 ELSE 0 END) AS 건수_장기_유지계약
                ,SUM(CASE WHEN ISNULL(상품종류,'') NOT IN('일반','자동차') AND (수수료명 NOT LIKE '초회%' AND 수수료명 NOT LIKE '모집%') THEN 지급액 ELSE 0 END) AS 수수료_장기_유지계약
                ,SUM(CASE WHEN ISNULL(상품종류,'') = '일반' THEN 1 ELSE 0 END) AS 건수_일반
                ,SUM(CASE WHEN ISNULL(상품종류,'') = '일반' THEN 지급액 ELSE 0 END) AS 수수료_일반
                ,SUM(CASE WHEN ISNULL(상품종류,'') = '자동차' THEN 1 ELSE 0 END) AS 건수_자동차
                ,SUM(CASE WHEN ISNULL(상품종류,'') = '자동차' THEN 지급액 ELSE 0 END) AS 수수료_자동차
        FROM    #결과
        GROUP BY 보험사코드,보험사명
        ORDER BY 보험사명

        RETURN
    END -- END OF IF : OV2

    -- 2020-06-09 추가, 오버라이드상세-보험사별
    IF @구분 = 'OV2_INSU'
    BEGIN
	    ----------------------------------------------------------//시작
		--1.현대해상(자동차) 제외 자료
        INSERT INTO #결과(계약일자,계약자,사원명,수금사원명,조직,수수료명,보험사코드,보험사명,증권번호,상품명,회차,수수료구분,납입보험료,환산보험료,지급액,지급구분)
        SELECT   ISNULL(계약일자,'') AS 계약일자
                ,ISNULL(계약자,'') AS 계약자
                ,'' AS 사원명
                ,수금사원명
                ,(본부명
                    +CASE WHEN ISNULL(지사명,'') = '' THEN '' ELSE +'>'+지사명 END
                    +CASE WHEN ISNULL(지점명,'') = '' THEN '' ELSE +'>'+지점명 END
                    +CASE WHEN ISNULL(센터명,'') = '' THEN '' ELSE +'>'+센터명 END
                    +CASE WHEN ISNULL(팀명,'') = '' THEN '' ELSE +'>'+팀명 END
                ) AS 조직
                ,수수료명
                ,제휴사,제휴사명 ,증권번호 ,상품명 ,회차 ,수수료구분
                ,ISNULL(납입보험료,0) AS 납입보험료
                , ISNULL(환산보험료,0) AS 환산보험료
                ,지급액,지급구분
        FROM    수수료상세_사원V A (NOLOCK)
        WHERE   업적년월 = @업적년월
        AND     사원코드 =  @사원코드 
        AND     제휴사 = @보험사코드        
        AND     지급액 <> 0
        AND     수수료구분	NOT IN ('FC','예외처리','기타지급') -- AND     수수료구분	NOT IN ('FC','예외처리')
        AND     지급구분 NOT IN ('세전공제','세전지급','세후공제','세후지급','과표','비과표')
        AND    NOT(제휴사 = 'ISR207' AND 상품종류 = '자동차')    --※고정 


		--1.현대해상(자동차) : 자동차인 경우에는 SUM 처리 할것(※MEGA GA 조하나 과장 요청 : 2020.06.11)
		INSERT INTO #결과(계약일자,계약자,사원명,수금사원명,조직,수수료명,보험사코드,보험사명,증권번호,상품명,회차,수수료구분,납입보험료,환산보험료,지급액,지급구분)
        SELECT   ISNULL(계약일자,'') AS 계약일자
                ,ISNULL(계약자,'') AS 계약자
                ,'' AS 사원명
                ,수금사원명
                ,(본부명
                    +CASE WHEN ISNULL(지사명,'') = '' THEN '' ELSE +'>'+지사명 END
                    +CASE WHEN ISNULL(지점명,'') = '' THEN '' ELSE +'>'+지점명 END
                    +CASE WHEN ISNULL(센터명,'') = '' THEN '' ELSE +'>'+센터명 END
                    +CASE WHEN ISNULL(팀명,'') = '' THEN '' ELSE +'>'+팀명 END
                ) AS 조직
                ,수수료명
                ,제휴사,제휴사명 ,증권번호 ,상품명 ,회차 ,수수료구분
                ,ISNULL(납입보험료,0) AS 납입보험료
                ,ISNULL(환산보험료,0) AS 환산보험료
                ,지급액,지급구분
		FROM (
		      SELECT A.제휴사
		            ,MAX(A.제휴사명) AS 제휴사명
					,A.증권번호, A.회차
			        ,MAX(ISNULL(A.납입보험료,0)) AS 납입보험료
			        ,MAX(ISNULL(A.환산보험료,0)) AS 환산보험료
			        ,SUM(A.지급액) AS 지급액  
			        ,A.지급구분 
					,A.수수료명
					,MAX(A.상품종류) AS 상품종류
					,A.본부코드,A.지사코드,A.지점코드,A.센터코드,A.팀코드
					,MAX(ISNULL(A.본부명,'')) AS 본부명
					,MAX(ISNULL(A.지사명,'')) AS 지사명
					,MAX(ISNULL(A.지점명,'')) AS 지점명
					,MAX(ISNULL(A.센터명,'')) AS 센터명
					,MAX(ISNULL(A.팀명,''))   AS 팀명

					,MAX(ISNULL(A.계약일자,''))   AS 계약일자
					,MAX(ISNULL(A.계약자,''))     AS 계약자
					,MAX(ISNULL(A.수금사원명,'')) AS 수금사원명
					,MAX(ISNULL(A.상품명,''))     AS 상품명
					,A.수수료구분
               FROM 수수료상세_사원V A (NOLOCK)
              WHERE A.업적년월 = @업적년월
                AND A.사원코드 = @사원코드
				AND A.제휴사 = @보험사코드  
                AND A.수수료구분 NOT IN ('FC','예외처리','기타지급') -- AND A.수수료구분 NOT IN ('FC','예외처리')
                AND A.지급구분 NOT IN ('세전공제','세전지급','세후공제','세후지급','과표','비과표')
                AND A.지급액 <> 0
				AND A.제휴사 = 'ISR207'      --※고정             
		        AND A.상품종류 = '자동차'    --※고정
		       GROUP BY A.제휴사,A.증권번호,A.회차,A.지급구분,A.수수료명,A.본부코드,A.지사코드,A.지점코드,A.센터코드,A.팀코드,A.수수료구분
			  ) A	      
		----------------------------------------------------------//끝

        UPDATE  A
        SET     계약자   = ISNULL(B.계약자명,'')
               ,계약일자 = ISNULL(B.계약일자,'')
        FROM    #결과 AS A
		        LEFT OUTER JOIN 수수료기유지지급액업로드 B (NOLOCK) ON A.증권번호 = B.증권번호 AND A.보험사코드 = B.보험사코드 AND B.마감월 = @업적년월
        WHERE   ISNULL(A.계약자,'') = ''
        
        UPDATE  A
        SET     계약자   = ISNULL(B.계약자,'')
               ,계약일자 = ISNULL(B.계약일자,'')
        FROM    #결과 AS A
                LEFT OUTER JOIN 수수료계약업로드 B (NOLOCK) ON A.증권번호 = B.증권번호 AND A.보험사코드 = B.보험사 AND B.적용월 = @업적년월
        WHERE   ISNULL(A.계약자,'') = ''

        --결과조회
        SELECT  ROW_NUMBER() OVER (ORDER BY 증권번호) AS NO
		       ,계약일자,계약자,수금사원명,조직,수수료명,보험사명,증권번호,상품명,회차,수수료구분,납입보험료,환산보험료,지급액
        FROM    #결과

        RETURN
    END -- END OF IF : OV2_INSU
END
