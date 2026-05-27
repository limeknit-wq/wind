
 -- 신전산 MegaNet 반영 완료
/* =============================================
-- Author:		<김인철>
-- Create date: <2015.07.22>
-- Description:	<수수료명세서(사원) - 당월업적,신계약수수료,유지수수료 >
-- exec P_수수료명세서_업적 '20150531','130805','유지계약'

-- select 비밀번호,* from 사원마스터 where 사원명 like '%이건%'

-- 수정 : 2020-04-03 임준용
		  2022.02.08 손혜진-성호섭이사 요청: 구분에에 시상(현금)값이 들어가 있는건 기타 수수료로 보여줄 것

-- exec P_수수료명세서_업적_씨제이라이프 N'OV',N'202003',N'M430537',N'0000000010'
-- =============================================*/
CREATE PROCEDURE [dbo].[P_수수료명세서_업적_씨제이라이프]( 
    @조회구분   VARCHAR(20)	= ''
    ,@업적년월  VARCHAR(8)	= ''
    ,@사원코드  VARCHAR(10)	= ''
    ,@본부코드  VARCHAR(10) = ''
)
AS
BEGIN
	SET NOCOUNT ON;
	

    DECLARE
        @N마감일자      VARCHAR(10)
        ,@N마감시작일자 VARCHAR(10)
        ,@N수수료총계   NUMERIC(18, 0)

    SET @N마감시작일자 = LEFT(@업적년월, 6) + '01'
    SET @N마감일자 = CONVERT(VARCHAR(8), DATEADD(DD, -1, DATEADD(MM, 1, @N마감시작일자)), 112)
    SET @N수수료총계 = 0

    -- 결과테이블
    CREATE TABLE #당월업적(
        수수료명    VARCHAR(100) NULL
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

        ,본부코드 VARCHAR(10) NULL
        ,지사코드 VARCHAR(10) NULL
        ,지점코드 VARCHAR(10) NULL
        ,센터코드 VARCHAR(10) NULL
        ,팀코드   VARCHAR(10) NULL
    )

    IF @조회구분 = '당월업적'  -- ds_month
    BEGIN
		----------------------------------------------------------//시작
		--1.현대해상(자동차) 제외 자료
        SELECT  B.NM_CODE AS 보험사명
                ,A.상품종류,COUNT(*) AS 건수
                ,SUM(ISNULL(A.납입보험료,0)) AS 보험료
                ,SUM(ISNULL(A.환산보험료,0)) AS 환산보험료
                ,SUM(ISNULL(A.지급액,0)) AS 수수료 
        INTO    #TMP 
        FROM    수수료상세_사원 A (NOLOCK)
		        INNER JOIN SY_HRCODE B (NOLOCK) ON A.제휴사 = B.CD_CODE AND B.CL_CODE = 'IS01'
        WHERE   A.업적년월 = @업적년월
        AND     A.사원코드 = @사원코드 
        AND     (A.수수료명 LIKE '초회%' OR A.수수료명 LIKE '모집수수료%')
        AND     A.수수료구분 = 'FC'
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
               FROM 수수료상세_사원 A (NOLOCK)
				    INNER JOIN SY_HRCODE B (NOLOCK) ON A.제휴사 = B.CD_CODE AND B.CL_CODE = 'IS01'
              WHERE A.업적년월 = @업적년월
                AND A.사원코드 = @사원코드                 
			    AND (A.수수료명 LIKE '초회%' OR A.수수료명 LIKE '모집수수료%')
				AND A.수수료구분 = 'FC'
				AND A.지급액 <> 0
				AND A.제휴사 = 'ISR207'      --※고정             
		        AND ISNULL(상품종류,'') = '자동차'    --※고정
		       GROUP BY A.제휴사,A.증권번호,A.회차,A.지급구분
			  ) A
	      GROUP BY 제휴사명,상품종류
		----------------------------------------------------------//끝

        insert into #당월업적(수수료명,장기_건수,장기_보험료,장기_환산보험료)
        select '신계약',건수,보험료,환산보험료 from #tmp where (isnull(상품종류,'') not in ('일반','자동차'))
        
        insert into #당월업적(수수료명,일반_건수,일반_보험료)
        select '신계약',건수,보험료 from #tmp where 상품종류 ='일반'
        
        insert into #당월업적(수수료명,자동차_건수,자동차_보험료)
        select '신계약',건수,보험료 from #tmp where 상품종류 ='자동차'
      
        -- 환수...
		----------------------------------------------------------//시작
		--1.현대해상(자동차) 제외 자료
        select  B.NM_CODE AS 보험사명
		       ,A.상품종류,count(*) 건수
                ,sum(isnull(A.납입보험료,0)) AS 보험료
                ,sum(isnull(A.환산보험료,0)) AS 환산보험료
                ,sum(isnull(A.지급액,0))     AS 수수료 
        into    #tmp_환수
        from    수수료상세_사원 A (NOLOCK)
		        INNER JOIN SY_HRCODE B (NOLOCK) ON A.제휴사 = B.CD_CODE AND B.CL_CODE = 'IS01'
        where   업적년월 = @업적년월
        and     사원코드 = @사원코드 
        and     지급구분 like '환수%'
        and     수수료구분 ='FC'
        and     지급액 <> 0
        AND     A.수수료명 = '환수수수료'
		AND    NOT(제휴사 = 'ISR207' AND ISNULL(상품종류,'') = '자동차')    --※고정 
        group by B.NM_CODE,A.상품종류
		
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
               FROM 수수료상세_사원 A (NOLOCK)
				    INNER JOIN SY_HRCODE B (NOLOCK) ON A.제휴사 = B.CD_CODE AND B.CL_CODE = 'IS01'
              WHERE A.업적년월 = @업적년월
                AND A.사원코드 = @사원코드 
                AND A.지급구분 LIKE '환수%'
                AND A.수수료구분 ='FC'				                
			    AND A.수수료명 = '환수수수료'
				AND A.지급액 <> 0
				AND A.제휴사 = 'ISR207'      --※고정            
		        AND ISNULL(상품종류,'') = '자동차'    --※고정
		       GROUP BY A.제휴사,A.증권번호,A.회차,A.지급구분
			  ) A
	      GROUP BY 제휴사명,상품종류
		----------------------------------------------------------//끝

        insert into #당월업적(수수료명,장기_건수,장기_보험료,장기_환산보험료)
        select '환수',건수,보험료,환산보험료 from #tmp_환수 where (isnull(상품종류,'') not in ('일반','자동차'))
        
        insert into #당월업적(수수료명,일반_건수,일반_보험료)
        select '환수',건수,보험료 from #tmp_환수 where 상품종류 ='일반'
        
        insert into #당월업적(수수료명,자동차_건수,자동차_보험료)
        select '환수',건수,보험료 from #tmp_환수 where 상품종류 ='자동차'

        select  수수료명
                ,isnull(sum(장기_건수),0)       as 장기_건수
                ,isnull(sum(장기_보험료),0)     as 장기_보험료
                ,isnull(sum(장기_환산보험료),0) as 장기_환산보험료
                ,isnull(sum(일반_건수),0)       as 일반_건수
                ,isnull(sum(일반_보험료),0)     as 일반_보험료
                ,isnull(sum(자동차_건수),0)     as 자동차_건수
                ,isnull(sum(자동차_보험료),0)   as 자동차_보험료
        from #당월업적  
        group by 수수료명

    END -- END OF IF : 당월업적

    -- 2020-06-09 레이아웃변경
    IF @조회구분 IN('수수료합계','유지계약')  -- ds_con
    BEGIN
		----------------------------------------------------------//시작
		--1.현대해상(자동차) 제외 자료
        SELECT  A.제휴사 AS 보험사코드
                ,B.NM_CODE AS 보험사명
                ,A.상품종류
                ,COUNT(*) 건수 
                ,SUM(ISNULL(A.납입보험료,0)) 보험료
                ,SUM(ISNULL(A.환산보험료,0)) 환산보험료
                ,SUM(ISNULL(A.지급액,0)) 수수료
                ,A.수수료명
				,CASE WHEN @본부코드 = '0000000010' THEN ISNULL(상품보종,'') ELSE '' END AS 구분 -- 2022.02.24 같은 증번에 시상 데이터가 있을수 잇음 max 하면 안됨
        INTO     #TMP_유지2
        FROM    수수료상세_사원 A (NOLOCK)
		        INNER JOIN SY_HRCODE B (NOLOCK) ON A.제휴사 = B.CD_CODE AND B.CL_CODE = 'IS01'
        WHERE   A.업적년월 = @업적년월
        AND     A.사원코드 = @사원코드 
        AND     A.수수료구분 = 'FC'
        AND     (A.수수료명 LIKE '초회%' OR A.수수료명 LIKE '유지%' OR A.수수료명 LIKE '환수%' OR A.수수료명 LIKE '모집수수료%' OR A.수수료명 LIKE '계약관리수수료%')
        AND     A.지급액 <> 0
		AND    NOT(제휴사 = 'ISR207' AND ISNULL(상품종류,'') = '자동차')    --※고정 
        GROUP BY A.제휴사,B.NM_CODE,A.상품종류,A.수수료명,CASE WHEN @본부코드 = '0000000010' THEN ISNULL(상품보종,'') ELSE '' END
		
		--1.현대해상(자동차) : 자동차인 경우에는 SUM 처리 할것(※MEGA GA 조하나 과장 요청 : 2020.06.11)
		INSERT #TMP_유지2(보험사코드,보험사명,상품종류,수수료명,구분,건수,보험료,환산보험료,수수료)
		SELECT A.제휴사   AS 보험사코드
		      ,A.제휴사명 AS 보험사명
              ,A.상품종류
			  ,A.수수료명
			  ,A.구분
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
					,CASE WHEN @본부코드 = '0000000010' THEN ISNULL(상품보종,'') ELSE '' END AS 구분
               FROM 수수료상세_사원 A (NOLOCK)
				    INNER JOIN SY_HRCODE B (NOLOCK) ON A.제휴사 = B.CD_CODE AND B.CL_CODE = 'IS01'
              WHERE A.업적년월 = @업적년월
                AND A.사원코드 = @사원코드 
                AND A.수수료구분 = 'FC'
                AND (A.수수료명 LIKE '초회%' OR A.수수료명 LIKE '유지%' OR A.수수료명 LIKE '환수%' OR A.수수료명 LIKE '모집수수료%' OR A.수수료명 LIKE '계약관리수수료%')
                AND A.지급액 <> 0
				AND A.제휴사 = 'ISR207'      --※고정             
		        AND ISNULL(상품종류,'') = '자동차'    --※고정
		       GROUP BY A.제휴사,A.증권번호,A.회차,A.지급구분,A.수수료명, CASE WHEN @본부코드 = '0000000010' THEN ISNULL(상품보종,'') ELSE '' END
			  ) A
	      GROUP BY A.제휴사,A.제휴사명,A.상품종류,A.수수료명,A.구분
		----------------------------------------------------------//끝

		IF @본부코드 = '0000000010'
		BEGIN
			DELETE FROM  #TMP_유지2 WHERE 구분 <> ''
		END

        INSERT INTO #당월업적(보험사코드,보험사명,신계약_장기_건수, 신계약_장기_수수료)
        SELECT 보험사코드,보험사명,건수,수수료 FROM #TMP_유지2 WHERE (ISNULL(상품종류,'') NOT IN ('일반','자동차')) AND (수수료명 LIKE '초회%' OR 수수료명 LIKE '모집수수료%')

        INSERT INTO #당월업적(보험사코드,보험사명,유지계약_장기_건수, 유지계약_장기_수수료)
        SELECT 보험사코드,보험사명,건수,수수료 FROM #TMP_유지2 WHERE (ISNULL(상품종류,'') NOT IN ('일반','자동차')) AND (수수료명 LIKE '유지%' OR 수수료명 LIKE '환수%' OR 수수료명 LIKE '계약관리수수료%')

        INSERT INTO #당월업적(보험사코드,보험사명,일반_건수,일반_수수료)
        SELECT 보험사코드,보험사명,건수,수수료 FROM #TMP_유지2 WHERE 상품종류 ='일반'

        INSERT INTO #당월업적(보험사코드,보험사명,자동차_건수,자동차_수수료)
        SELECT 보험사코드,보험사명,건수,수수료 FROM #TMP_유지2 WHERE 상품종류 ='자동차'

        IF @조회구분 <> '수수료합계'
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

    IF @조회구분 IN('수수료합계','OV') -- ds_ov
    BEGIN       
        ----------------------------------------------------------//시작
		--1.현대해상(자동차) 제외 자료
        
		IF @본부코드 = '0000000010'
		BEGIN
			INSERT INTO #당월업적(수수료명,건수,수수료,본부코드,지사코드,지점코드,센터코드,팀코드)
			SELECT  수수료명+'('+CASE
									  WHEN ISNULL(팀코드,'') <> '' THEN 팀명
									  WHEN ISNULL(센터코드,'') <> '' THEN 센터명
									  WHEN ISNULL(지점코드,'') <> '' THEN 지점명
									  WHEN ISNULL(지사코드,'') <> '' THEN 지사명
									  ELSE 본부명
								  END+')' AS 수수료명
					,COUNT(*) AS 건수
					,SUM(ISNULL(지급액,0)) AS 수수료
					,본부코드,지사코드,지점코드,센터코드,팀코드
			FROM    수수료상세_사원V (NOLOCK) 
			WHERE   업적년월 = @업적년월
			AND     사원코드 = @사원코드
			AND     수수료구분 NOT IN ('FC','예외처리')        
			AND     지급구분 IN ('지급','환수')
			AND    NOT(제휴사 = 'ISR207' AND ISNULL(상품종류,'') = '자동차')    --※고정 
			AND		ISNULL(상품보종,'') = ''
			GROUP BY 수수료명,수수료구분,본부코드,본부명,지사코드,지사명,지점코드,지점명,센터코드,센터명,팀코드,팀명
		
			--1.현대해상(자동차) : 자동차인 경우에는 SUM 처리 할것(※MEGA GA 조하나 과장 요청 : 2020.06.11)
			INSERT #당월업적(수수료명,건수,수수료,본부코드,지사코드,지점코드,센터코드,팀코드)
			SELECT  수수료명+'('+CASE
									  WHEN ISNULL(팀코드,'') <> ''   THEN 팀명
									  WHEN ISNULL(센터코드,'') <> '' THEN 센터명
									  WHEN ISNULL(지점코드,'') <> '' THEN 지점명
									  WHEN ISNULL(지사코드,'') <> '' THEN 지사명
									  ELSE 본부명
								  END+')' AS 수수료명
					,COUNT(*) AS 건수
					,SUM(ISNULL(지급액,0)) AS 수수료
					,본부코드,지사코드,지점코드,센터코드,팀코드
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
						,A.수수료구분
				   FROM 수수료상세_사원V A (NOLOCK)
				  WHERE A.업적년월 = @업적년월
					AND A.사원코드 = @사원코드 
					AND A.수수료구분 NOT IN ('FC','예외처리')
					AND A.지급구분 IN ('지급','환수')
					AND A.지급액 <> 0
					AND A.제휴사 = 'ISR207'      --※고정             
					AND ISNULL(상품종류,'') = '자동차'    --※고정
					AND	ISNULL(상품보종,'') = ''
				   GROUP BY A.제휴사,A.증권번호,A.회차,A.지급구분,A.수수료명,A.본부코드,A.지사코드,A.지점코드,A.센터코드,A.팀코드,A.수수료구분
				  ) A
			  GROUP BY A.수수료명,A.본부코드,A.지사코드,A.지점코드,A.센터코드,A.팀코드,A.본부명,A.지사명,A.지점명,A.센터명,A.팀명
			----------------------------------------------------------//끝
		END
		ELSE 
		BEGIN
			INSERT INTO #당월업적(수수료명,건수,수수료,본부코드,지사코드,지점코드,센터코드,팀코드)
			SELECT  수수료명+'('+CASE
									  WHEN ISNULL(팀코드,'') <> '' THEN 팀명
									  WHEN ISNULL(센터코드,'') <> '' THEN 센터명
									  WHEN ISNULL(지점코드,'') <> '' THEN 지점명
									  WHEN ISNULL(지사코드,'') <> '' THEN 지사명
									  ELSE 본부명
								  END+')' AS 수수료명
					,COUNT(*) AS 건수
					,SUM(ISNULL(지급액,0)) AS 수수료
					,본부코드,지사코드,지점코드,센터코드,팀코드
			FROM    수수료상세_사원V (NOLOCK) 
			WHERE   업적년월 = @업적년월
			AND     사원코드 = @사원코드
			AND     수수료구분 NOT IN ('FC','예외처리')        
			AND     지급구분 IN ('지급','환수')
			AND    NOT(제휴사 = 'ISR207' AND ISNULL(상품종류,'') = '자동차')    --※고정 
			GROUP BY 수수료명,수수료구분,본부코드,본부명,지사코드,지사명,지점코드,지점명,센터코드,센터명,팀코드,팀명
		
			--1.현대해상(자동차) : 자동차인 경우에는 SUM 처리 할것(※MEGA GA 조하나 과장 요청 : 2020.06.11)
			INSERT #당월업적(수수료명,건수,수수료,본부코드,지사코드,지점코드,센터코드,팀코드)
			SELECT  수수료명+'('+CASE
									  WHEN ISNULL(팀코드,'') <> ''   THEN 팀명
									  WHEN ISNULL(센터코드,'') <> '' THEN 센터명
									  WHEN ISNULL(지점코드,'') <> '' THEN 지점명
									  WHEN ISNULL(지사코드,'') <> '' THEN 지사명
									  ELSE 본부명
								  END+')' AS 수수료명
					,COUNT(*) AS 건수
					,SUM(ISNULL(지급액,0)) AS 수수료
					,본부코드,지사코드,지점코드,센터코드,팀코드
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
						,A.수수료구분
				   FROM 수수료상세_사원V A (NOLOCK)
				  WHERE A.업적년월 = @업적년월
					AND A.사원코드 = @사원코드 
					AND A.수수료구분 NOT IN ('FC','예외처리')
					AND A.지급구분 IN ('지급','환수')
					AND A.지급액 <> 0
					AND A.제휴사 = 'ISR207'      --※고정             
					AND ISNULL(상품종류,'') = '자동차'    --※고정
				   GROUP BY A.제휴사,A.증권번호,A.회차,A.지급구분,A.수수료명,A.본부코드,A.지사코드,A.지점코드,A.센터코드,A.팀코드,A.수수료구분
				  ) A
			  GROUP BY A.수수료명,A.본부코드,A.지사코드,A.지점코드,A.센터코드,A.팀코드,A.본부명,A.지사명,A.지점명,A.센터명,A.팀명
			----------------------------------------------------------//끝
		END

        IF @조회구분 <> '수수료합계'
        BEGIN
            SELECT  수수료명, SUM(건수) AS 건수, SUM(수수료) AS 수수료
                    ,본부코드 AS OV본부코드
                    ,지사코드 AS OV지사코드
                    ,지점코드 AS OV지점코드
                    ,센터코드 AS OV센터코드
                    ,팀코드 AS OV팀코드
            FROM    #당월업적
			GROUP BY 수수료명,본부코드,지사코드,지점코드,센터코드,팀코드
        END -- END OF IF
    END -- END OF IF : OV

    IF @조회구분 IN('수수료합계','기타') -- ds_etc
    BEGIN
		----------------------------------------------------------//시작
		--1.현대해상(자동차) 제외 자료
        INSERT INTO #당월업적(수수료명,건수,수수료)
        SELECT  수수료명,COUNT(*) 건수, SUM(ISNULL(지급액,0)) 수수료  
        FROM    수수료상세_사원 (NOLOCK) 
        WHERE   업적년월 = @업적년월
        AND     사원코드 = @사원코드 
        AND     수수료구분 IN ('FC')  -- IN ('초회수수료','유지수수료') 
        AND     지급구분 IN ('지급','환수')
        AND     수수료명 IN('기타','성과수수료','장기근속수수료','교육수수료')
		AND    NOT(제휴사 = 'ISR207' AND ISNULL(상품종류,'') = '자동차')    --※고정 
        GROUP BY 수수료명 
		
		--1.현대해상(자동차) : 자동차인 경우에는 SUM 처리 할것(※MEGA GA 조하나 과장 요청 : 2020.06.11)
		INSERT #당월업적(수수료명,건수,수수료)
		SELECT A.수수료명
		      ,COUNT(*) AS 건수
              ,SUM(ISNULL(A.지급액,0)) AS 수수료 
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
               FROM 수수료상세_사원 A (NOLOCK)
				    INNER JOIN SY_HRCODE B (NOLOCK) ON A.제휴사 = B.CD_CODE AND B.CL_CODE = 'IS01'
              WHERE A.업적년월 = @업적년월
                AND A.사원코드 = @사원코드 
                AND A.수수료구분 IN ('FC')
                AND A.지급구분 IN ('지급','환수')
                AND A.지급액 <> 0
				AND A.수수료명 IN ('기타','성과수수료','장기근속수수료','교육수수료')
				AND A.제휴사 = 'ISR207'      --※고정             
		        AND ISNULL(상품종류,'') = '자동차'    --※고정
		       GROUP BY A.제휴사,A.증권번호,A.회차,A.지급구분,A.수수료명
			  ) A
	      GROUP BY A.수수료명		

		IF @본부코드 = '0000000010'
		BEGIN
			INSERT INTO #당월업적(수수료명,건수,수수료)
			SELECT  상품보종,COUNT(*) 건수, SUM(ISNULL(지급액,0)) 수수료  
			FROM    수수료상세_사원 (NOLOCK) 
			WHERE   업적년월 = @업적년월
			AND     사원코드 = @사원코드 
			-- AND     수수료구분 IN ('FC') -- 2022-12-23, 변경, 관리자것도 보이게 수정
			AND     지급구분 IN ('지급','환수')
			AND     ISNULL(상품보종,'') = '시상(현금)'
			AND    NOT(제휴사 = 'ISR207' AND ISNULL(상품종류,'') = '자동차')    --※고정 
			GROUP BY 상품보종 
		END
		----------------------------------------------------------//끝

        IF @조회구분 <> '수수료합계'
        BEGIN
            SELECT 수수료명, 건수,수수료 FROM #당월업적
        END -- END OF IF
    END -- END OF IF : 기타

    IF @조회구분 ='수수료합계' -- ds_paySum
    BEGIN
        -- SELECT @N수수료총계 = @N수수료총계 + SUM(ISNULL(장기_수수료,0)+ISNULL(일반_수수료,0)+ISNULL(자동차_수수료,0)) FROM #당월업적
        SELECT @N수수료총계 = @N수수료총계 + SUM(ISNULL(신계약_장기_수수료,0)+ISNULL(유지계약_장기_수수료,0)+ISNULL(일반_수수료,0)+ISNULL(자동차_수수료,0)) FROM #당월업적
        SELECT @N수수료총계 = @N수수료총계 + SUM(수수료) FROM #당월업적

        SELECT  @업적년월 AS 업적년월
                ,@사원코드 AS 사원코드
                , @본부코드 AS 본부코드
                ,@N수수료총계 AS 수수료합계
    END
END
 
