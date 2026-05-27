
 -- 신전산 MegaNet 반영 완료
-- =============================================
-- Author:		<김인철>
-- Create date: <2015.07.22>
-- Description:	<수수료명세서(사원) - 당월업적,신계약수수료,유지수수료 >
-- exec P_수수료명세서_업적 '20150531','130805','유지계약'

-- select 비밀번호,* from 사원마스터 where 사원명 like '%이건%'
-- =============================================
CREATE PROCEDURE [dbo].[P_수수료명세서_업적_메가리치]( 
    @업적년월 VARCHAR(8)  = '',
    @사원코드 VARCHAR(20) = '',
    @구분     VARCHAR(20)  = ''
)
AS
BEGIN 
    SET NOCOUNT ON;

    DECLARE
        @N수수료총계 NUMERIC(18, 0)

    SET @N수수료총계 = 0

    -- 결과테이블
    CREATE TABLE #당월업적(
        수수료명    VARCHAR(30) NULL
        ,보험사코드 VARCHAR(10) NULL
        ,보험사명   VARCHAR(30) NULL

        ,장기_건수            INT DEFAULT 0
        ,장기_보험료          NUMERIC(13,0) DEFAULT 0
        ,장기_환산보험료      NUMERIC(13,0) DEFAULT 0
        ,장기_수수료          NUMERIC(13,0) DEFAULT 0
        ,일반_건수            INT DEFAULT 0
        ,일반_보험료          NUMERIC(13,0) DEFAULT 0
        ,일반_수수료          NUMERIC(13,0) DEFAULT 0
        ,자동차_건수          INT DEFAULT 0
        ,자동차_보험료        NUMERIC(13,0) DEFAULT 0
        ,자동차_수수료        NUMERIC(13,0) DEFAULT 0
        ,신계약_장기_건수     INT DEFAULT 0
        ,신계약_장기_수수료   NUMERIC(13,0) DEFAULT 0
        ,유지계약_장기_건수   INT DEFAULT 0
        ,유지계약_장기_수수료 NUMERIC(13,0) DEFAULT 0
        ,건수                 INT DEFAULT 0
        ,수수료               NUMERIC(13,0) DEFAULT 0
    )

	-- 초회수수료
	-- 유지수수료   구분자 필요. 

    IF @구분 = '당월업적'  -- ds_month
    BEGIN
        -- 당월업적
		----------------------------------------------------------//시작
		--1.현대해상(자동차) 제외 자료
        SELECT  B.NM_CODE AS 보험사명
                ,A.상품종류,COUNT(*) AS 건수
                ,SUM(ISNULL(납입보험료,0)) AS 보험료
                ,SUM(ISNULL(환산보험료,0)) AS 환산보험료
                ,SUM(ISNULL(지급액,0)) AS 수수료 
        INTO    #TMP 
       FROM    수수료상세_사원_메가리치 A (NOLOCK)
		        INNER JOIN SY_HRCODE B (NOLOCK) ON A.제휴사 = B.CD_CODE AND B.CL_CODE = 'IS01'
        WHERE   업적년월 = @업적년월
        AND     사원코드 = @사원코드 
        AND     (수수료명 LIKE '초회%' OR 수수료명 LIKE '모집수수료%')
		AND		지급액 > 0
        AND     수수료구분 = 'FC'
        AND     ISNULL(상품종류,'') NOT IN ('시상','시상환수','사무지원','수금수당','생보성과')  --메가리치에서는 시상항목 -> 기타수수료에서 보여줌
        AND    NOT(제휴사 = 'ISR207' AND ISNULL(상품종류,'') = '자동차')    --※고정 
        GROUP BY B.NM_CODE,A.상품종류

		--1.현대해상(자동차) : 자동차인 경우에는 SUM 처리 할것(※MEGA GA 조하나 과장 요청 : 2020.06.11)
		INSERT #TMP(보험사명,상품종류,건수,보험료,환산보험료,수수료)
		SELECT 제휴사명 AS 보험사명
              ,상품종류,COUNT(*) AS 건수
              ,SUM(ISNULL(납입보험료,0)) AS 보험료
              ,SUM(ISNULL(환산보험료,0)) AS 환산보험료
              ,SUM(ISNULL(지급액,0)) AS 수수료 
		FROM (
		      SELECT A.제휴사
		            ,MAX(B.NM_CODE) AS 제휴사명
					,A.증권번호, A.회차
			        ,MAX(ISNULL(A.납입보험료,0)) AS 납입보험료
			        ,MAX(ISNULL(A.환산보험료,0)) AS 환산보험료
			        ,SUM(A.지급액) AS 지급액  
			        ,A.지급구분 
					,MAX(A.상품종류) AS 상품종류
               FROM 수수료상세_사원_메가리치 A (NOLOCK)
				    INNER JOIN SY_HRCODE B (NOLOCK) ON A.제휴사 = B.CD_CODE AND B.CL_CODE = 'IS01'
              WHERE A.업적년월 = @업적년월
                AND A.사원코드 = @사원코드             
				AND     (수수료명 LIKE '초회%' OR 수수료명 LIKE '모집수수료%')
				AND A.수수료구분 = 'FC'
				AND ISNULL(상품종류,'') NOT IN ('시상','시상환수','사무지원','수금수당','생보성과')  --메가리치에서는 시상항목 -> 기타수수료에서 보여줌
				AND	지급액 > 0
				AND A.제휴사 = 'ISR207'      --※고정             
		        AND ISNULL(상품종류,'') = '자동차'    --※고정
		       GROUP BY A.제휴사,A.증권번호,A.회차,A.지급구분
			  ) A
	      GROUP BY 제휴사명,상품종류
		----------------------------------------------------------//끝
		        
        INSERT INTO #당월업적(수수료명,장기_건수,장기_보험료,장기_환산보험료)
        SELECT '신계약',건수,보험료,환산보험료 FROM #TMP WHERE (ISNULL(상품종류,'') NOT IN ('일반','자동차'))
        
        INSERT INTO #당월업적(수수료명,일반_건수,일반_보험료)
        SELECT '신계약',건수,보험료 FROM #TMP WHERE 상품종류 ='일반'
        
        INSERT INTO #당월업적(수수료명,자동차_건수,자동차_보험료)
        SELECT '신계약',건수,보험료 FROM #TMP WHERE 상품종류 ='자동차'
        
        -- 환수...
		----------------------------------------------------------//시작
		--1.현대해상(자동차) 제외 자료
        select  B.NM_CODE AS 보험사명
		       ,A.상품종류,count(*) 건수
                ,SUM(ISNULL(납입보험료,0)) 보험료
                ,SUM(ISNULL(환산보험료,0)) 환산보험료
                ,SUM(ISNULL(지급액,0)) 수수료 
        INTO    #TMP_환수
        FROM    수수료상세_사원_메가리치 A (NOLOCK)
		        INNER JOIN SY_HRCODE B (NOLOCK) ON A.제휴사 = B.CD_CODE AND B.CL_CODE = 'IS01'
        WHERE   업적년월 = @업적년월
        AND     사원코드 = @사원코드 
        AND		지급구분 LIKE '환수%'
        AND     수수료구분 = 'FC'		  
        AND     ISNULL(상품종류,'') NOT IN ('시상','시상환수','사무지원','수금수당','생보성과')  --메가리치에서는 시상항목 -> 기타수수료에서 보여줌
        AND     지급액 < 0
		AND    NOT(제휴사 = 'ISR207' AND ISNULL(상품종류,'') = '자동차')    --※고정 
        GROUP BY B.NM_CODE,A.상품종류

		--1.현대해상(자동차) : 자동차인 경우에는 SUM 처리 할것(※MEGA GA 조하나 과장 요청 : 2020.06.11)
		INSERT #TMP_환수(보험사명,상품종류,건수,보험료,환산보험료,수수료)
		SELECT 제휴사명 AS 보험사명
              ,상품종류,COUNT(*) AS 건수
              ,SUM(ISNULL(납입보험료,0)) AS 보험료
              ,SUM(ISNULL(환산보험료,0)) AS 환산보험료
              ,SUM(ISNULL(지급액,0)) AS 수수료 
		FROM (
		      SELECT A.제휴사
		            ,MAX(B.NM_CODE) AS 제휴사명
					,A.증권번호, A.회차
			        ,MAX(ISNULL(A.납입보험료,0)) AS 납입보험료
			        ,MAX(ISNULL(A.환산보험료,0)) AS 환산보험료
			        ,SUM(A.지급액) AS 지급액  
			        ,A.지급구분 
					,MAX(A.상품종류) AS 상품종류
               FROM 수수료상세_사원_메가리치 A (NOLOCK)
				    INNER JOIN SY_HRCODE B (NOLOCK) ON A.제휴사 = B.CD_CODE AND B.CL_CODE = 'IS01'
              WHERE A.업적년월 = @업적년월
                AND A.사원코드 = @사원코드 
                AND A.지급구분 LIKE '환수%'
                AND A.수수료구분 ='FC'				                
			    AND ISNULL(상품종류,'') NOT IN ('시상','시상환수','사무지원','수금수당','생보성과')  --메가리치에서는 시상항목 -> 기타수수료에서 보여줌
				AND A.지급액 < 0
				AND A.제휴사 = 'ISR207'      --※고정            
		        AND ISNULL(상품종류,'') = '자동차'    --※고정
		       GROUP BY A.제휴사,A.증권번호,A.회차,A.지급구분
			  ) A
	      GROUP BY 제휴사명,상품종류
		----------------------------------------------------------//끝
		        
        INSERT INTO #당월업적(수수료명,장기_건수,장기_보험료,장기_환산보험료)
        SELECT '환수',건수,보험료,환산보험료 FROM #TMP_환수 WHERE (ISNULL(상품종류,'') NOT IN ('일반','자동차'))
        
        INSERT INTO #당월업적(수수료명,일반_건수,일반_보험료)
        SELECT '환수',건수,보험료 FROM #TMP_환수 WHERE 상품종류 ='일반'
        
        INSERT INTO #당월업적(수수료명,자동차_건수,자동차_보험료)
        SELECT '환수',건수,보험료 FROM #TMP_환수 WHERE 상품종류 ='자동차'
        
        SELECT  수수료명
                ,ISNULL(SUM(장기_건수),0)       AS 장기_건수
                ,ISNULL(SUM(장기_보험료),0)     AS 장기_보험료
                ,ISNULL(SUM(장기_환산보험료),0) AS 장기_환산보험료
                ,ISNULL(SUM(일반_건수),0)       AS 일반_건수
                ,ISNULL(SUM(일반_보험료),0)     AS 일반_보험료
                ,ISNULL(SUM(자동차_건수),0)     AS 자동차_건수
                ,ISNULL(SUM(자동차_보험료),0)   AS 자동차_보험료
        FROM    #당월업적
        GROUP BY 수수료명
    END -- END OF IF : 당월업적

   
    -- 2020-06-09, 레포트 레이아웃 변경
    IF @구분 IN('수수료합계','유지계약')  -- ds_con2
    BEGIN
		----------------------------------------------------------//시작
		--1.현대해상(자동차) 제외 자료
        SELECT  제휴사 AS 보험사코드
                ,B.NM_CODE AS 보험사명
                ,상품종류
                ,수수료명
                ,COUNT(*) 건수 
                ,SUM(ISNULL(납입보험료,0)) 보험료
                ,SUM(ISNULL(환산보험료,0)) 환산보험료
                ,SUM(ISNULL(지급액,0)) 수수료
        INTO     #TMP_유지2
        FROM    수수료상세_사원_메가리치 A (NOLOCK)
		        INNER JOIN SY_HRCODE B (NOLOCK) ON A.제휴사 = B.CD_CODE AND B.CL_CODE = 'IS01'
        WHERE   업적년월 = @업적년월
        AND     사원코드 = @사원코드 
        AND     수수료구분 = 'FC'
        AND   (수수료명 LIKE '초회%' OR 수수료명 LIKE '모집%' OR 수수료명 LIKE '유지%'OR 수수료명 LIKE '계약관리%' OR 수수료명 LIKE '환수%')
        AND     ISNULL(상품종류,'') NOT IN ('시상','시상환수','사무지원','수금수당','생보성과')  --메가리치에서는 시상항목 -> 기타수수료에서 보여줌
        AND     지급액 <> 0
		AND    NOT(제휴사 = 'ISR207' AND ISNULL(상품종류,'') = '자동차')    --※고정 
        GROUP BY A.제휴사,B.NM_CODE,A.상품종류,A.수수료명

		--1.현대해상(자동차) : 자동차인 경우에는 SUM 처리 할것(※MEGA GA 조하나 과장 요청 : 2020.06.11)
		INSERT #TMP_유지2(보험사코드,보험사명,상품종류,수수료명,건수,보험료,환산보험료,수수료)
		SELECT A.제휴사   AS 보험사코드
		      ,A.제휴사명 AS 보험사명
              ,A.상품종류
			  ,A.수수료명
			  ,COUNT(*) AS 건수
              ,SUM(ISNULL(A.납입보험료,0)) AS 보험료
              ,SUM(ISNULL(A.환산보험료,0)) AS 환산보험료
              ,SUM(ISNULL(A.지급액,0))     AS 수수료 
		FROM (
		      SELECT A.제휴사
		            ,MAX(B.NM_CODE) AS 제휴사명
					,A.증권번호, A.회차
			        ,MAX(ISNULL(A.납입보험료,0)) AS 납입보험료
			        ,MAX(ISNULL(A.환산보험료,0)) AS 환산보험료
			        ,SUM(A.지급액) AS 지급액  
			        ,A.지급구분 
					,A.수수료명
					,MAX(A.상품종류) AS 상품종류
               FROM 수수료상세_사원_메가리치 A (NOLOCK)
				    INNER JOIN SY_HRCODE B (NOLOCK) ON A.제휴사 = B.CD_CODE AND B.CL_CODE = 'IS01'
              WHERE A.업적년월 = @업적년월
                AND A.사원코드 = @사원코드 
                AND A.수수료구분 = 'FC'
				AND   (수수료명 LIKE '초회%' OR 수수료명 LIKE '모집%' OR 수수료명 LIKE '유지%'OR 수수료명 LIKE '계약관리%' OR 수수료명 LIKE '환수%')
                AND ISNULL(상품종류,'') NOT IN ('시상','시상환수','사무지원','수금수당','생보성과')  --메가리치에서는 시상항목 -> 기타수수료에서 보여줌
                AND A.지급액 <> 0
				AND A.제휴사 = 'ISR207'      --※고정             
		        AND ISNULL(상품종류,'') = '자동차'    --※고정
		       GROUP BY A.제휴사,A.증권번호,A.회차,A.지급구분,A.수수료명
			  ) A
	      GROUP BY A.제휴사,A.제휴사명,A.상품종류,A.수수료명
		----------------------------------------------------------//끝

        INSERT INTO #당월업적(보험사코드,보험사명,신계약_장기_건수, 신계약_장기_수수료)
        SELECT 보험사코드,보험사명,건수,수수료 FROM #TMP_유지2 WHERE (ISNULL(상품종류,'') NOT IN ('일반','자동차')) AND (수수료명 LIKE '초회%' OR 수수료명 LIKE '모집%')

        INSERT INTO #당월업적(보험사코드,보험사명,유지계약_장기_건수, 유지계약_장기_수수료)
        SELECT 보험사코드,보험사명,건수,수수료 FROM #TMP_유지2 WHERE (ISNULL(상품종류,'') NOT IN ('일반','자동차')) AND (수수료명 LIKE '유지%' OR 수수료명 LIKE '계약관리%'OR 수수료명 LIKE '환수%')

        INSERT INTO #당월업적(보험사코드,보험사명,일반_건수,일반_수수료)
        SELECT 보험사코드,보험사명,건수,수수료 FROM #TMP_유지2 WHERE 상품종류 ='일반'

        INSERT INTO #당월업적(보험사코드,보험사명,자동차_건수,자동차_수수료)
        SELECT 보험사코드,보험사명,건수,수수료 FROM #TMP_유지2 WHERE 상품종류 ='자동차'

        IF @구분 <> '수수료합계'
        BEGIN
            SELECT  보험사코드,보험사명
                    ,SUM(ISNULL(신계약_장기_건수,0))       AS 신계약_장기_건수
                    ,SUM(ISNULL(신계약_장기_수수료,0))       AS 신계약_장기_수수료
                    ,SUM(ISNULL(유지계약_장기_건수,0))       AS 유지계약_장기_건수
                    ,SUM(ISNULL(유지계약_장기_수수료,0))       AS 유지계약_장기_수수료
                    ,SUM(ISNULL(일반_건수,0))       AS 일반_건수
                    ,SUM(ISNULL(일반_수수료,0))     AS 일반_수수료
                    ,SUM(ISNULL(자동차_건수,0))     AS 자동차_건수
                    ,SUM(ISNULL(자동차_수수료,0))   AS 자동차_수수료
                    ,SUM(ISNULL(신계약_장기_수수료,0)+ISNULL(유지계약_장기_수수료,0)+ISNULL(일반_수수료,0)+ISNULL(자동차_수수료,0)) AS 수수료합계
            FROM    #당월업적 
            GROUP BY 보험사코드,보험사명
        END -- END OF IF
    END -- END OF IF : 유지계약

    IF @구분 IN('수수료합계','OV') -- ds_ov
    BEGIN
        ----------------------------------------------------------//시작
		--1.현대해상(자동차) 제외 자료
        INSERT INTO #당월업적(수수료명,건수,수수료)	   
        SELECT 수수료명, COUNT(*) 건수, SUM(ISNULL(지급액,0)) 수수료  
          FROM 수수료상세_사원_메가리치 (NOLOCK) 
        WHERE 업적년월 = @업적년월
        AND 사원코드 = @사원코드 
        AND 수수료구분 NOT IN ('FC','예외처리')		  
        AND ISNULL(상품종류,'') NOT IN ('시상','시상환수','사무지원','수금수당','생보성과')  --메가리치에서는 시상항목 -> 기타수수료에서 보여줌
        AND    NOT(제휴사 = 'ISR207' AND ISNULL(상품종류,'') = '자동차')    --※고정 
		GROUP BY 수수료명 ,수수료구분
        
		--1.현대해상(자동차) : 자동차인 경우에는 SUM 처리 할것(※MEGA GA 조하나 과장 요청 : 2020.06.11)
		INSERT #당월업적(수수료명,건수,수수료)	   
        SELECT 수수료명, COUNT(*) 건수, SUM(ISNULL(지급액,0)) 수수료  
		FROM (
		      SELECT A.제휴사
		            ----,MAX(A.제휴사명) AS 제휴사명
					,A.증권번호, A.회차
			        ,MAX(ISNULL(A.납입보험료,0)) AS 납입보험료
			        ,MAX(ISNULL(A.환산보험료,0)) AS 환산보험료
			        ,SUM(A.지급액) AS 지급액  
			        ,A.지급구분 
					,A.수수료명
					,A.수수료구분
               FROM 수수료상세_사원_메가리치 A (NOLOCK)
              WHERE A.업적년월 = @업적년월
                AND A.사원코드 = @사원코드 
                AND 수수료구분 NOT IN ('FC','예외처리')		  
                AND ISNULL(상품종류,'') NOT IN ('시상','시상환수','사무지원','수금수당','생보성과')  --메가리치에서는 시상항목 -> 기타수수료에서 보여줌
                AND A.지급액 <> 0
				AND A.제휴사 = 'ISR207'      --※고정             
		        AND ISNULL(상품종류,'') = '자동차'    --※고정
		       GROUP BY A.제휴사,A.증권번호,A.회차,A.지급구분,A.수수료명,A.수수료구분
			  ) A
	      GROUP BY 수수료명 ,수수료구분
		----------------------------------------------------------//끝

        IF @구분 <> '수수료합계'
        BEGIN
            SELECT 수수료명, SUM(건수) AS 건수, SUM(수수료) AS 수수료 FROM #당월업적 GROUP BY 수수료명
        END
    END

    --시상,시상환수,사무지원 --> 기타수수료에서 보여준다.
    -- ※참고사항 : 수수료구분 = 'FC'  해당 조건을 주면 안 됨.. 주의할것.
    IF @구분 IN('수수료합계','기타') -- ds_etc
    BEGIN
        --1.시상/시상환수(※메가리치에서는 시상항목 -> 기타수수료에서 보여줌) -->시상은 모두 하나의 자료로 표시함(시상/시상환수/OV 구분 없음)
        INSERT INTO #당월업적(수수료명,건수,수수료)
        SELECT  '시상', COUNT(*) 건수, SUM(ISNULL(지급액,0)) 수수료  
        FROM    수수료상세_사원_메가리치 (NOLOCK)   
        WHERE   업적년월 = @업적년월
        AND     사원코드 = @사원코드
        AND     ISNULL(상품종류,'') IN ('시상','시상환수')  --메가리치에서는 시상항목 -> 기타수수료에서 보여줌

       --2.사무지원(※메가리치에서는 사무지원 항목 -> 기타수수료에서 보여줌) --> 사무지원은 모두 하나의 자료로 표시함(사무지원/사무지원환수/OV 구분 없음)
        INSERT INTO #당월업적(수수료명,건수,수수료)
        SELECT  상품종류, COUNT(*) 건수, SUM(ISNULL(지급액,0)) 수수료  
        FROM    수수료상세_사원_메가리치 (NOLOCK)   
        WHERE   업적년월 = @업적년월
        AND     사원코드 = @사원코드
        AND     ISNULL(상품종류,'') IN ('사무지원','생보성과')  --메가리치에서는 사무지원,생보성과 항목 -> 기타수수료에서 보여줌
        GROUP BY 상품종류
    
        --3.수금수당
        INSERT INTO #당월업적(수수료명,건수,수수료)
        SELECT  상품종류, COUNT(*) 건수, SUM(ISNULL(지급액,0)) 수수료  
        FROM    수수료상세_사원_메가리치 (NOLOCK)   
        WHERE   업적년월 = @업적년월
        AND     사원코드 = @사원코드
        AND     ISNULL(상품종류,'') IN ('수금수당')  --메가리치에서는 수금수당 항목 -> 기타수수료에서 보여줌
        GROUP BY 상품종류

       --4.기타수수료
       INSERT INTO #당월업적(수수료명,건수,수수료)
       SELECT   수수료명, COUNT(*) 건수, SUM(ISNULL(지급액,0)) 수수료  
        FROM    수수료상세_사원_메가리치  (NOLOCK)  
        WHERE   업적년월 = @업적년월
        AND     사원코드 = @사원코드 
        AND     수수료명 IN ('기타','성과수수료','장기근속수수료','교육수수료','생보성과수수료') -- 2021-08-23 생보성과수수료 추가
        AND     ISNULL(상품종류,'') NOT IN ('시상','시상환수','사무지원','생보성과','수금수당')  --메가리치에서는 시상항목 -> 기타수수료에서 보여줌
        GROUP BY 수수료명 
    
        --4.결과
        IF @구분 <> '수수료합계'
        BEGIN
            SELECT 수수료명,건수, ISNULL(수수료,0) AS 수수료 FROM #당월업적  WHERE ISNULL(수수료,0) <> 0
        END
      -- =======================================================================================
    END -- END OF IF : 기타

    IF @구분 ='수수료합계' -- ds_paySum
    BEGIN
        -- SELECT @N수수료총계 = @N수수료총계 + SUM(ISNULL(장기_수수료,0)+ISNULL(일반_수수료,0)+ISNULL(자동차_수수료,0)) FROM #당월업적
        SELECT @N수수료총계 = @N수수료총계 + SUM(ISNULL(신계약_장기_수수료,0)+ISNULL(유지계약_장기_수수료,0)+ISNULL(일반_수수료,0)+ISNULL(자동차_수수료,0)) FROM #당월업적
        SELECT @N수수료총계 = @N수수료총계 + SUM(수수료) FROM #당월업적

        SELECT  @업적년월 AS 업적년월
                ,@사원코드 AS 사원코드
                , '' AS 본부코드
                ,@N수수료총계 AS 수수료합계
    END
END -- end of procedure
 
 /*
 상품종류	수수료명	        지급구분	수수료구분
시상	    초회수수료지사장	지급추가	지사장
시상	    초회수수료FC	    지급추가	FC
시상	    초회수수료FC	    환수추가	FC
시상환수	유지수수료지사장	환수추가	지사장
시상환수	유지수수료FC	    환수추가	FC
 */
