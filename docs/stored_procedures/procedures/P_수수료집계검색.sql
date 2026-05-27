-- =============================================
-- Author:		손혜진
-- Create date: 2021.05.24
-- Description:	
-- P_수수료집계검색 '202207',N'202207',N'0000000003',N'',N'',N'',N'',N''
-- 2021.04.29 메가리치 테이블 분리

-- 2023-02-23 수수료명 변경으로 인한 쿼리수정작업, 초회수수료=>모집수수료, 유지수수료=>계약관리수수료, 2023-01업적부터 변경되어 집계됨
-- =============================================
CREATE PROCEDURE [dbo].[P_수수료집계검색]
@시작일자		varchar(10)='',
@종료일자		varchar(10)='',
@사업단코드		varchar(50)='',
@본부코드		varchar(50)='',
@지점코드		varchar(50)='',
@센터코드		varchar(50)='',
@팀코드		    varchar(50)='',
@사원코드  		varchar(10)=''	
AS
BEGIN
	
	SET NOCOUNT ON;
	-------------------------------------------------------------------//시작
	DECLARE
        @N마감일자      VARCHAR(10)
        ,@N마감시작일자 VARCHAR(10)
        ,@N수수료총계   NUMERIC(18, 0)

    SET @N마감시작일자 = @시작일자 + '01'
    SET @N마감일자 = CONVERT(VARCHAR(8), DATEADD(DD, -1, DATEADD(MM, 1, @종료일자 + '01')), 112)
    SET @N수수료총계 = 0

	CREATE TABLE #당월업적(
        수수료명    VARCHAR(100) NULL
        ,보험사코드 VARCHAR(10) NULL
        ,보험사명   VARCHAR(30) NULL
        ,사원코드   VARCHAR(15) NULL
		,업적년월	VARCHAR(10) NULL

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
	
	CREATE TABLE #TMP(
	  보험사명    VARCHAR(100) 
	 ,상품종류    VARCHAR(50)
	 ,건수        INT DEFAULT 0
	 ,보험료      NUMERIC(18,0) DEFAULT 0
	 ,환산보험료  NUMERIC(18,0) DEFAULT 0
	 ,수수료      NUMERIC(18,0) DEFAULT 0
	)
	
	CREATE TABLE #임시_수수료상세_사원(
	   업적년월    VARCHAR(6) 
	  ,사원코드    VARCHAR(15) 
	  ,제휴사      VARCHAR(30) 
	  ,증권번호    VARCHAR(50) 
	  ,회차        INT DEFAULT 0
	  ,상품종류    VARCHAR(50) 
	  ,지급구분    VARCHAR(50) 
	  ,수수료명    VARCHAR(100) 
	  ,수수료구분  VARCHAR(50) 
	  ,납입보험료  NUMERIC(18,0) DEFAULT 0
	  ,환산보험료  NUMERIC(18,0) DEFAULT 0
	  ,지급액      NUMERIC(18,0) DEFAULT 0
	 )
	 
    create table #수수료집계검색(
		업적일자			varchar(10)
		,지급일자			varchar(10)
		,사원코드			varchar(15)
		,사원명				varchar(50)
		,사업단코드			varchar(15)
		,사업단명			varchar(100)
		,본부코드			varchar(15)	
		,본부명				varchar(100)
		,지점코드			varchar(15)
		,지점명				varchar(100)
		,센터코드			varchar(15)
		,센터명				varchar(100)
		,팀코드				varchar(15)
		,팀명				varchar(100)
		,지급구분			varchar(20)
		,신계약건수			int
		,신계약보험료		numeric(18, 0)
		,유지계약건수		int
		,유지계약보험료		numeric(18, 0)
		,해약건수			int
		,지급수수료			numeric(18, 0)
		,기타지급세전		numeric(18, 0)
		,기타지급세전물품	numeric(18, 0)
		,기타공제세전		numeric(18, 0)
		,세전지급액			numeric(18, 0)
		,소득세				numeric(18, 0)
		,주민세				numeric(18, 0)
		,부가세				numeric(18, 0)
		,세후지급액			numeric(18, 0)
		,기타공제세후		numeric(18, 0)
		,기타지급세후		numeric(18, 0)
		,지급보류액			numeric(18, 0)
		,보류지급액			numeric(18, 0)
		,실지급액			numeric(18, 0)
        ,전월미환수잔액		numeric(18, 0)
		,당월환수금액		numeric(18, 0)
		,당월미환수잔액		numeric(18, 0)
		,모집고				numeric(18, 0)
		,OV					numeric(18, 0)
		,기타수수료			numeric(18, 0)
		,수수료총계1		numeric(18, 0)
		,당월적립액			numeric(18, 0)
		,당월예치액			numeric(18, 0)
		
		,등록자				varchar(15)
		,시스템일자			datetime
	)
	-------------------------------------------------------------------//끝
	--0.수수료상세_사원 임시 저장
	----------------------------------------------------------//시작
    IF @사업단코드 = '0000000003'  --메가리치
    BEGIN
		INSERT #임시_수수료상세_사원(업적년월,사원코드,제휴사,증권번호,회차,상품종류,지급구분,수수료명,수수료구분,납입보험료,환산보험료,지급액)
		SELECT 업적년월,사원코드,제휴사,증권번호,회차,상품종류,지급구분,수수료명,수수료구분,납입보험료,환산보험료,지급액
		FROM 수수료상세_사원_메가리치 A (NOLOCK)
		WHERE A.업적년월  BETWEEN @시작일자 AND @종료일자
		AND A.사원코드 LIKE @사원코드+'%' 
    END
    IF @사업단코드 = '0000004683'  --메가에프
    BEGIN
		INSERT #임시_수수료상세_사원(업적년월,사원코드,제휴사,증권번호,회차,상품종류,지급구분,수수료명,수수료구분,납입보험료,환산보험료,지급액)
		SELECT 업적년월,사원코드,제휴사,증권번호,회차,상품종류,지급구분,수수료명,수수료구분,납입보험료,환산보험료,지급액
		FROM 수수료상세_사원_메가에프 A (NOLOCK)
		WHERE A.업적년월 BETWEEN @시작일자 AND @종료일자
		AND A.사원코드 LIKE @사원코드+'%' 
    END
    ELSE  --나머지 사업단
    BEGIN
		INSERT #임시_수수료상세_사원(업적년월,사원코드,제휴사,증권번호,회차,상품종류,지급구분,수수료명,수수료구분,납입보험료,환산보험료,지급액)
		SELECT 업적년월,사원코드,제휴사,증권번호,회차,상품종류,지급구분,수수료명,수수료구분,납입보험료,환산보험료,지급액
		FROM 수수료상세_사원 A (NOLOCK)
		WHERE A.업적년월 BETWEEN @시작일자 AND @종료일자
		AND A.사원코드 LIKE @사원코드+'%'
	END

	-------------------------------------------------------------------//끝
	-- 유지계약(모집고)
	----------------------------------------------------------//시작

	IF @사업단코드 = '0000000003'  --메가리치
    BEGIN
		SELECT A.제휴사 AS 보험사코드
			,B.NM_CODE AS 보험사명
			,A.상품종류
			,convert(varchar(50),A.수수료명) as 수수료명
			,COUNT(*) 건수 
			,SUM(ISNULL(A.납입보험료,0)) 보험료
			,SUM(ISNULL(A.환산보험료,0)) 환산보험료
			,SUM(ISNULL(A.지급액,0)) 수수료
			,A.사원코드
			,A.업적년월
		INTO    #TMP_유지2_메가리치
		FROM    #임시_수수료상세_사원 A
			INNER JOIN SY_HRCODE B (NOLOCK) ON A.제휴사 = B.CD_CODE AND B.CL_CODE = 'IS01'
		WHERE   A.업적년월 BETWEEN @시작일자 AND @종료일자
		AND     A.사원코드 LIKE @사원코드+'%' 
		AND     A.수수료구분 = 'FC'
	--	AND     A.수수료명 IN ('초회수수료','선지급수수료','유지수수료','환수수수료')
		AND     (A.수수료명 LIKE '%초회수수료%' OR A.수수료명 LIKE '%선지급수수료%' OR A.수수료명 LIKE '%유지수수료%' OR A.수수료명 LIKE '%환수수수료%' OR A.수수료명 LIKE '모집수수료%' OR A.수수료명 LIKE '계약관리수수료%')
		AND     A.지급액 <> 0
		and		isnull(A.상품종류,'') not in ('시상','시상환수','사무지원','수금수당','생보성과') 
		AND    NOT(제휴사 = 'ISR207' AND ISNULL(상품종류,'') = '자동차')    --※고정 
		GROUP BY A.제휴사,B.NM_CODE,A.상품종류,A.수수료명,A.사원코드,A.업적년월

		--1.현대해상(자동차) : 자동차인 경우에는 SUM 처리 할것(※MEGA GA 조하나 과장 요청 : 2020.06.11)
		INSERT #TMP_유지2_메가리치(보험사코드,보험사명,상품종류,수수료명,건수,보험료,환산보험료,수수료,사원코드,업적년월)
		SELECT A.제휴사   AS 보험사코드
			,A.제휴사명 AS 보험사명
			,A.상품종류
			,A.수수료명
			,COUNT(*) AS 건수
			,SUM(ISNULL(A.납입보험료,0)) AS 보험료
			,SUM(ISNULL(A.환산보험료,0)) AS 환산보험료
			,SUM(ISNULL(A.지급액,0))     AS 수수료 
			,사원코드
			,A.업적년월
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
				,사원코드
				,A.업적년월
			FROM #임시_수수료상세_사원 A
				INNER JOIN SY_HRCODE B (NOLOCK) ON A.제휴사 = B.CD_CODE AND B.CL_CODE = 'IS01'
			WHERE A.업적년월 BETWEEN @시작일자 AND @종료일자
			AND A.사원코드 LIKE @사원코드+'%'  
			AND A.수수료구분 = 'FC'
	--		AND A.수수료명 IN ('초회수수료','선지급수수료','유지수수료','환수수수료')
			AND (A.수수료명 LIKE '%초회수수료%' OR A.수수료명 LIKE '%선지급수수료%' OR A.수수료명 LIKE '%유지수수료%' OR A.수수료명 LIKE '%환수수수료%'  OR A.수수료명 LIKE '모집수수료%' OR A.수수료명 LIKE '계약관리수수료%')
			AND A.지급액 <> 0
			AND A.제휴사 = 'ISR207'      --※고정             
			AND ISNULL(상품종류,'') = '자동차'    --※고정
			GROUP BY A.제휴사,A.증권번호,A.회차,A.지급구분,A.수수료명,A.사원코드,A.업적년월
			) A
		GROUP BY A.제휴사,A.제휴사명,A.상품종류,A.수수료명,A.사원코드,A.업적년월

		INSERT INTO #당월업적(보험사코드,보험사명,신계약_장기_건수, 신계약_장기_수수료,사원코드,업적년월)
		SELECT 보험사코드,보험사명,건수,수수료,사원코드,업적년월 FROM #TMP_유지2_메가리치 
		WHERE (ISNULL(상품종류,'') NOT IN ('일반','자동차')) 
		AND (수수료명 LIKE '%초회수수료%' OR 수수료명 LIKE '%선지급수수료%' OR 수수료명 LIKE '모집수수료%')

		INSERT INTO #당월업적(보험사코드,보험사명,유지계약_장기_건수, 유지계약_장기_수수료,사원코드,업적년월)
		SELECT 보험사코드,보험사명,건수,수수료,사원코드,업적년월 FROM #TMP_유지2_메가리치 
		WHERE (ISNULL(상품종류,'') NOT IN ('일반','자동차')) 
		AND (수수료명 LIKE '%유지수수료%' OR 수수료명 LIKE '%환수수수료%' OR 수수료명 LIKE '계약관리수수료%')

		INSERT INTO #당월업적(보험사코드,보험사명,일반_건수,일반_수수료,사원코드,업적년월)
		SELECT 보험사코드,보험사명,건수,수수료,사원코드,업적년월 FROM #TMP_유지2_메가리치 WHERE 상품종류 ='일반'

		INSERT INTO #당월업적(보험사코드,보험사명,자동차_건수,자동차_수수료,사원코드,업적년월)
		SELECT 보험사코드,보험사명,건수,수수료,사원코드,업적년월 FROM #TMP_유지2_메가리치 WHERE 상품종류 ='자동차'	
    END
	ELSE BEGIN
		--1.현대해상(자동차) 제외 자료
		SELECT A.제휴사 AS 보험사코드
			,B.NM_CODE AS 보험사명
			,A.상품종류
			,convert(varchar(50),A.수수료명) as 수수료명
			,COUNT(*) 건수 
			,SUM(ISNULL(A.납입보험료,0)) 보험료
			,SUM(ISNULL(A.환산보험료,0)) 환산보험료
			,SUM(ISNULL(A.지급액,0)) 수수료
			,A.사원코드
			,A.업적년월
		INTO    #TMP_유지2
		FROM    #임시_수수료상세_사원 A
			INNER JOIN SY_HRCODE B (NOLOCK) ON A.제휴사 = B.CD_CODE AND B.CL_CODE = 'IS01'
		WHERE   A.업적년월 BETWEEN @시작일자 AND @종료일자
		AND     A.사원코드 LIKE @사원코드+'%' 
		AND     A.수수료구분 = 'FC'
	--	AND     A.수수료명 IN ('초회수수료','선지급수수료','유지수수료','환수수수료')
		AND     (A.수수료명 LIKE '%초회수수료%' OR A.수수료명 LIKE '%선지급수수료%' OR A.수수료명 LIKE '%유지수수료%' OR A.수수료명 LIKE '%환수수수료%' OR A.수수료명 LIKE '모집수수료%' OR A.수수료명 LIKE '계약관리수수료%')
		AND     A.지급액 <> 0
		AND    NOT(제휴사 = 'ISR207' AND ISNULL(상품종류,'') = '자동차')    --※고정 
		GROUP BY A.제휴사,B.NM_CODE,A.상품종류,A.수수료명,A.사원코드,A.업적년월

		--1.현대해상(자동차) : 자동차인 경우에는 SUM 처리 할것(※MEGA GA 조하나 과장 요청 : 2020.06.11)
		INSERT #TMP_유지2(보험사코드,보험사명,상품종류,수수료명,건수,보험료,환산보험료,수수료,사원코드,업적년월)
		SELECT A.제휴사   AS 보험사코드
			,A.제휴사명 AS 보험사명
			,A.상품종류
			,A.수수료명
			,COUNT(*) AS 건수
			,SUM(ISNULL(A.납입보험료,0)) AS 보험료
			,SUM(ISNULL(A.환산보험료,0)) AS 환산보험료
			,SUM(ISNULL(A.지급액,0))     AS 수수료 
			,사원코드
			,A.업적년월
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
				,사원코드
				,A.업적년월
			FROM #임시_수수료상세_사원 A
				INNER JOIN SY_HRCODE B (NOLOCK) ON A.제휴사 = B.CD_CODE AND B.CL_CODE = 'IS01'
			WHERE A.업적년월 BETWEEN @시작일자 AND @종료일자
			AND A.사원코드 LIKE @사원코드+'%'  
			AND A.수수료구분 = 'FC'
	--		AND A.수수료명 IN ('초회수수료','선지급수수료','유지수수료','환수수수료')
			AND (A.수수료명 LIKE '%초회수수료%' OR A.수수료명 LIKE '%선지급수수료%' OR A.수수료명 LIKE '%유지수수료%' OR A.수수료명 LIKE '%환수수수료%'  OR A.수수료명 LIKE '모집수수료%' OR A.수수료명 LIKE '계약관리수수료%')
			AND A.지급액 <> 0
			AND A.제휴사 = 'ISR207'      --※고정             
			AND ISNULL(상품종류,'') = '자동차'    --※고정
			GROUP BY A.제휴사,A.증권번호,A.회차,A.지급구분,A.수수료명,A.사원코드,A.업적년월
			) A
		GROUP BY A.제휴사,A.제휴사명,A.상품종류,A.수수료명,A.사원코드,A.업적년월

		INSERT INTO #당월업적(보험사코드,보험사명,신계약_장기_건수, 신계약_장기_수수료,사원코드,업적년월)
		SELECT 보험사코드,보험사명,건수,수수료,사원코드,업적년월 FROM #TMP_유지2 
		WHERE (ISNULL(상품종류,'') NOT IN ('일반','자동차')) 
		AND (수수료명 LIKE '%초회수수료%' OR 수수료명 LIKE '%선지급수수료%' OR 수수료명 LIKE '모집수수료%')

		INSERT INTO #당월업적(보험사코드,보험사명,유지계약_장기_건수, 유지계약_장기_수수료,사원코드,업적년월)
		SELECT 보험사코드,보험사명,건수,수수료,사원코드,업적년월 FROM #TMP_유지2 
		WHERE (ISNULL(상품종류,'') NOT IN ('일반','자동차')) 
		AND (수수료명 LIKE '%유지수수료%' OR 수수료명 LIKE '%환수수수료%' OR 수수료명 LIKE '계약관리수수료%')

		INSERT INTO #당월업적(보험사코드,보험사명,일반_건수,일반_수수료,사원코드,업적년월)
		SELECT 보험사코드,보험사명,건수,수수료,사원코드,업적년월 FROM #TMP_유지2 WHERE 상품종류 ='일반'

		INSERT INTO #당월업적(보험사코드,보험사명,자동차_건수,자동차_수수료,사원코드,업적년월)
		SELECT 보험사코드,보험사명,건수,수수료,사원코드,업적년월 FROM #TMP_유지2 WHERE 상품종류 ='자동차'	
	END
	
	

--	INSERT INTO #당월업적(보험사코드,보험사명,신계약_장기_건수, 신계약_장기_수수료,사원코드,업적년월)
--    SELECT 보험사코드,보험사명,건수,수수료,사원코드,업적년월 FROM #TMP_유지2 WHERE (ISNULL(상품종류,'') NOT IN ('일반','자동차')) AND 수수료명 IN ('초회수수료','선지급수수료')
--
--    INSERT INTO #당월업적(보험사코드,보험사명,유지계약_장기_건수, 유지계약_장기_수수료,사원코드,업적년월)
--    SELECT 보험사코드,보험사명,건수,수수료,사원코드,업적년월 FROM #TMP_유지2 WHERE (ISNULL(상품종류,'') NOT IN ('일반','자동차')) AND 수수료명 IN ('유지수수료','환수수수료')

	
	----------------------------------------------------------//끝
    SELECT '모집고' AS 수수료명,SUM(건수) AS 건수, SUM(ISNULL(신계약_장기_수수료,0)+ISNULL(유지계약_장기_수수료,0)+ISNULL(일반_수수료,0)+ISNULL(자동차_수수료,0)) AS 수수료, 사원코드,업적년월
	INTO #당월업적_그룹 FROM #당월업적 GROUP BY 사원코드,업적년월

	SELECT * INTO #당월업적_계 FROM #당월업적
	DELETE FROM #당월업적

	-- OV계산
	----------------------------------------------------------//시작
	--1.현대해상(자동차) 제외 자료
    INSERT INTO #당월업적(수수료명,건수,수수료, 사원코드,업적년월)        
    SELECT  수수료명, COUNT(*) 건수, SUM(ISNULL(지급액,0)) 수수료, 사원코드 ,업적년월 
    FROM    #임시_수수료상세_사원
    WHERE   업적년월 BETWEEN @시작일자 AND @종료일자
    AND     사원코드 LIKE @사원코드+'%' 
    AND     수수료구분 NOT IN ('FC','예외처리')
    -- AND     지급구분 IN ('지급','환수')
    AND     지급구분 NOT IN ('세전공제','세전지급','세후공제','세후지급','과표','비과표')
	AND    NOT(제휴사 = 'ISR207' AND ISNULL(상품종류,'') = '자동차')    --※고정 
    GROUP BY 수수료명,사원코드,업적년월
	
	--1.현대해상(자동차) : 자동차인 경우에는 SUM 처리 할것(※MEGA GA 조하나 과장 요청 : 2020.06.11)
	INSERT #당월업적(수수료명,건수,수수료, 사원코드 ,업적년월 )
	SELECT A.수수료명
		    ,COUNT(*) AS 건수
            ,SUM(ISNULL(A.지급액,0)) AS 수수료 
			,사원코드
			,업적년월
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
				, 사원코드 
				, 업적년월
			FROM #임시_수수료상세_사원 A
				INNER JOIN SY_HRCODE B (NOLOCK) ON A.제휴사 = B.CD_CODE AND B.CL_CODE = 'IS01'
			WHERE A.업적년월 BETWEEN @시작일자 AND @종료일자
			AND A.사원코드 LIKE @사원코드+'%' 
			AND A.수수료구분 NOT IN ('FC','예외처리')
			-- AND A.지급구분 IN ('지급','환수')
			AND A.지급구분 NOT IN ('세전공제','세전지급','세후공제','세후지급','과표','비과표')
			AND A.지급액 <> 0
			AND A.제휴사 = 'ISR207'      --※고정             
			AND ISNULL(상품종류,'') = '자동차'    --※고정
			GROUP BY A.제휴사,A.증권번호,A.회차,A.지급구분,A.수수료명, 사원코드,업적년월
			) A
	GROUP BY  A.사원코드, A.수수료명,A.업적년월	
	----------------------------------------------------------//끝
	INSERT INTO #당월업적_그룹 (수수료명,건수,수수료,사원코드,업적년월)
    SELECT 'OV' AS 수수료명,SUM(건수) AS 건수, SUM(수수료) AS 수수료, 사원코드,업적년월 FROM #당월업적 GROUP BY 사원코드,업적년월
	INSERT INTO #당월업적_계 SELECT * FROM #당월업적
	DELETE FROM #당월업적
	
	-- 기타수수료
	----------------------------------------------------------//시작
	--1.현대해상(자동차) 제외 자료
    INSERT INTO #당월업적(수수료명,건수,수수료,업적년월,사원코드)
    SELECT  수수료명,COUNT(*) 건수, SUM(ISNULL(지급액,0)) 수수료 ,업적년월,사원코드
    FROM    #임시_수수료상세_사원
    WHERE   업적년월 BETWEEN @시작일자 AND @종료일자
	AND		사원코드 LIKE @사원코드+'%' 
    AND     수수료구분 IN ('FC')  -- IN ('초회수수료','유지수수료') 
    AND     지급구분 IN ('지급','환수')
	AND		(수수료명 LIKE '%기타%' OR 수수료명 LIKE '%성과수수료%' OR 수수료명 LIKE '%장기근속수수료%' OR 수수료명 LIKE '%교육수수료%' OR 수수료명 LIKE '%DC지원금%'
			OR 수수료명 LIKE '%증원수수료%' OR 수수료명 LIKE '%증원유치자%' OR 수수료명 LIKE '%우수FC지원수수료%' OR 수수료명 LIKE '%장기근속수당%' OR 수수료명 LIKE '%피유치증원수당%'
			OR 수수료명 LIKE '%기초활동수당%' OR 수수료명 LIKE '%유지율패널티%' OR 수수료명 LIKE '%성과수수료II%'  OR 상품종류 LIKE '%시상%' 
	) OR 상품종류 LIKE '%시상%'
--   AND     수수료명 IN(
--       '기타','성과수수료','장기근속수수료','교육수수료','DC지원금'
--       ,'증원수수료','증원유치자','우수FC지원수수료','장기근속수당','피유치증원수당','기초활동수당','유지율패널티'
--		-- 2021.08.10 미래라이프 성과수수료II 추가
--		,'성과수수료II'
--   )
	AND    NOT(제휴사 = 'ISR207' AND ISNULL(상품종류,'') = '자동차')    --※고정 
    GROUP BY 수수료명,사원코드,업적년월
	
	--1.현대해상(자동차) : 자동차인 경우에는 SUM 처리 할것(※MEGA GA 조하나 과장 요청 : 2020.06.11)
	INSERT #당월업적(수수료명,건수,수수료,사원코드,업적년월)
	SELECT A.수수료명
		    ,COUNT(*) AS 건수
            ,SUM(ISNULL(A.지급액,0)) AS 수수료 
			,사원코드
			,업적년월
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
				,A.사원코드
				,업적년월
            FROM #임시_수수료상세_사원 A
				INNER JOIN SY_HRCODE B (NOLOCK) ON A.제휴사 = B.CD_CODE AND B.CL_CODE = 'IS01'
			WHERE A.업적년월 BETWEEN @시작일자 AND @종료일자
			AND	A.사원코드 LIKE @사원코드+'%' 
            AND A.수수료구분 IN ('FC')
            AND A.지급구분 IN ('지급','환수')
            AND A.지급액 <> 0
			AND		(수수료명 LIKE '%기타%' OR 수수료명 LIKE '%성과수수료%' OR 수수료명 LIKE '%장기근속수수료%' OR 수수료명 LIKE '%교육수수료%' OR 수수료명 LIKE '%DC지원금%'
					OR 수수료명 LIKE '%증원수수료%' OR 수수료명 LIKE '%증원유치자%' OR 수수료명 LIKE '%우수FC지원수수료%' OR 수수료명 LIKE '%장기근속수당%' OR 수수료명 LIKE '%피유치증원수당%'
					OR 수수료명 LIKE '%기초활동수당%' OR 수수료명 LIKE '%유지율패널티%' OR 수수료명 LIKE '%성과수수료II%'  
			)
		--	AND A.수수료명 IN ('기타','성과수수료','장기근속수수료','교육수수료','DC지원금'
        --            ,'증원수수료','증원유치자','우수FC지원수수료','장기근속수당','피유치증원수당','기초활동수당','유지율패널티'
		--			-- 2021.08.10 미래라이프 성과수수료II 추가
		--			,'성과수수료II')
			AND A.제휴사 = 'ISR207'      --※고정             
		    AND ISNULL(상품종류,'') = '자동차'    --※고정
		    GROUP BY A.제휴사,A.증권번호,A.회차,A.지급구분,A.수수료명,A.사원코드,A.업적년월
			) A
		GROUP BY A.수수료명,A.사원코드,업적년월
	----------------------------------------------------------//끝

	INSERT INTO #당월업적_그룹 (수수료명,건수,수수료,사원코드,업적년월)
    SELECT '기타' AS 수수료명,SUM(건수) AS 건수, SUM(수수료) AS 수수료, 사원코드,업적년월 FROM #당월업적 GROUP BY 사원코드,업적년월
	INSERT INTO #당월업적_계 SELECT * FROM #당월업적
	DELETE FROM #당월업적

	-- 수수료총계
	----------------------------------------------------------//시작
	-- SELECT @N수수료총계 = @N수수료총계 + SUM(ISNULL(신계약_장기_수수료,0)+ISNULL(유지계약_장기_수수료,0)+ISNULL(일반_수수료,0)+ISNULL(자동차_수수료,0)) FROM #당월업적_계 GROUP BY 사원코드
	-- SELECT @N수수료총계 = @N수수료총계 + SUM(수수료) FROM #당월업적_계 GROUP BY 사원코드

	INSERT INTO #당월업적_그룹 (수수료명,건수,수수료,사원코드,업적년월)
    SELECT  '계' AS 수수료명
            ,SUM(건수) AS 건수
            ,SUM(ISNULL(신계약_장기_수수료,0)+ISNULL(유지계약_장기_수수료,0)+ISNULL(일반_수수료,0)+ISNULL(자동차_수수료,0))+SUM(수수료) AS 수수료
			,사원코드
			,업적년월
	FROM	#당월업적_계 a
	GROUP BY a.사원코드,A.업적년월

	if @사업단코드 = '0000000003'
	begin  
		insert into #수수료집계검색(
			업적일자,지급일자,사원코드,사원명,사업단코드,사업단명,본부코드,본부명,지점코드,지점명,센터코드,센터명,팀코드,팀명		
			,지급구분,신계약건수,신계약보험료,유지계약건수,유지계약보험료,해약건수,지급수수료,기타지급세전,기타지급세전물품
			,기타공제세전,세전지급액,소득세,주민세,부가세,세후지급액,기타공제세후,기타지급세후,지급보류액,보류지급액
			,실지급액,전월미환수잔액,당월환수금액,당월미환수잔액,당월적립액,당월예치액
			,모집고,OV,기타수수료,수수료총계1
			,등록자,시스템일자
		)
		select  A.업적년월 as 업적일자,left(convert(varchar(10),dateadd(month,1,A.업적년월+'01'),112),6) as 지급일자,A.사원코드,사원명
				,본부코드 as 사업단코드,본부명 as 사업단명
				,지사코드 as 본부코드,지사명 as 본부명
				,지점코드,지점명
				,센터코드,센터명
				,팀코드,팀명
				,지급구분,신계약건수,신계약보험료,유지계약건수,유지계약보험료,해약건수,
			   지급수수료, 기타지급세전, 기타지급세전물품, 기타공제세전, 세전지급액, 소득세, 주민세, 부가세, 세후지급액
				, 기타공제세후,기타지급세후, 지급보류액,보류지급액,실지급액,
			   전월미환수잔액,당월환수금액, 당월미환수잔액
				,ISNULL((SELECT SUM(금액) FROM 수수료적립 (NOLOCK) WHERE 사원코드 = A.사원코드 AND 적립일자 BETWEEN A.업적년월+'01' AND CONVERT(VARCHAR(8), DATEADD(DD, -1, DATEADD(MM, 1, A.업적년월+'01')), 112)), 0) AS 당월적립
                ,ISNULL((SELECT 당월적립액 FROM 위험예치준비금 (NOLOCK) WHERE 사원코드 = A.사원코드 AND 업적년월 = A.업적년월),0) AS 당월예치액
				,ISNULL(B.수수료,0) AS 모집고,ISNULL(B2.수수료,0) AS OV,ISNULL(B3.수수료,0) AS 기타,ISNULL(B4.수수료,0) AS 수수료계
				,등록자,시스템일자
		from 수수료집계_사원_메가리치V  a (nolock)
		LEFT OUTER JOIN
			#당월업적_그룹 B
		ON	A.사원코드 = B.사원코드
		AND B.업적년월 = A.업적년월
		AND	B.수수료명 = '모집고'
		LEFT OUTER JOIN
			#당월업적_그룹 B2
		ON	A.사원코드 = B2.사원코드
		AND B2.업적년월 = A.업적년월
		AND	B2.수수료명 = 'OV'
		LEFT OUTER JOIN
			#당월업적_그룹 B3
		ON	A.사원코드 = B3.사원코드
		AND B3.업적년월 = A.업적년월
		AND	B3.수수료명 = '기타'
		LEFT OUTER JOIN
			#당월업적_그룹 B4
		ON	A.사원코드 = B4.사원코드
		AND B4.업적년월 = A.업적년월
		AND	B4.수수료명 = '계'
		where A.업적년월 between @시작일자 and @종료일자
		  and A.사원코드 like @사원코드+'%'
		  and A.본부코드   like @사업단코드+'%'
		  and A.지사코드   like @본부코드+'%'
		  and A.지점코드   like @지점코드+'%'
		  and A.센터코드   like @센터코드+'%'
		  and A.팀코드     like @팀코드+'%'
		  and A.사원코드 <> '000000'
    end
	else if @사업단코드 = '0000004683' --메가에프,2021-09-13 추가
	begin
		insert into #수수료집계검색(
			업적일자,지급일자,사원코드,사원명,사업단코드,사업단명,본부코드,본부명,지점코드,지점명,센터코드,센터명,팀코드,팀명		
			,지급구분,신계약건수,신계약보험료,유지계약건수,유지계약보험료,해약건수,지급수수료,기타지급세전,기타지급세전물품
			,기타공제세전,세전지급액,소득세,주민세,부가세,세후지급액,기타공제세후,기타지급세후,지급보류액,보류지급액
			,실지급액,전월미환수잔액,당월환수금액,당월미환수잔액,당월적립액
			,모집고,OV,기타수수료,수수료총계1
			,등록자,시스템일자
		)
		select A.업적년월 as 업적일자,left(convert(varchar(10),dateadd(month,1,A.업적년월+'01'),112),6) as 지급일자,A.사원코드,사원명
				,본부코드 as 사업단코드,본부명 as 사업단명
				,지사코드 as 본부코드,지사명 as 본부명
				,지점코드,지점명
				,센터코드,센터명
				,팀코드,팀명
				,지급구분,신계약건수,신계약보험료,유지계약건수,유지계약보험료,해약건수,
			   지급수수료, 기타지급세전, 기타지급세전물품, 기타공제세전, 세전지급액, 소득세, 주민세, 부가세, 세후지급액
				, 기타공제세후,기타지급세후, 지급보류액,보류지급액,실지급액,
			   전월미환수잔액,당월환수금액, 당월미환수잔액
				,ISNULL((SELECT SUM(금액) FROM 수수료적립 (NOLOCK) WHERE 사원코드 = A.사원코드 AND 적립일자 BETWEEN A.업적년월+'01' AND CONVERT(VARCHAR(8), DATEADD(DD, -1, DATEADD(MM, 1, A.업적년월+'01')), 112)), 0) AS 당월적립
				,ISNULL(B.수수료,0) AS 모집고,ISNULL(B2.수수료,0) AS OV,ISNULL(B3.수수료,0) AS 기타,ISNULL(B4.수수료,0) AS 수수료계
				,등록자,시스템일자
		from 수수료집계_사원_메가에프V  a (nolock)
		LEFT OUTER JOIN
			#당월업적_그룹 B
		ON	A.사원코드 = B.사원코드
		AND B.업적년월 = A.업적년월
		AND	B.수수료명 = '모집고'
		LEFT OUTER JOIN
			#당월업적_그룹 B2
		ON	A.사원코드 = B2.사원코드
		AND B2.업적년월 = A.업적년월
		AND	B2.수수료명 = 'OV'
		LEFT OUTER JOIN
			#당월업적_그룹 B3
		ON	A.사원코드 = B3.사원코드
		AND B3.업적년월 = A.업적년월
		AND	B3.수수료명 = '기타'
		LEFT OUTER JOIN
			#당월업적_그룹 B4
		ON	A.사원코드 = B4.사원코드
		AND B4.업적년월 = A.업적년월
		AND	B4.수수료명 = '계'
		where A.업적년월 between @시작일자 and @종료일자
		  and A.사원코드 like @사원코드+'%'
		  and A.본부코드   like @사업단코드+'%'
		  and A.지사코드   like @본부코드+'%'
		  and A.지점코드   like @지점코드+'%'
		  and A.센터코드   like @센터코드+'%'
		  and A.팀코드     like @팀코드+'%'
		  and A.사원코드 <> '000000'
    end
	else
	begin -- 7월 4429  / 78월 7662
		INSERT INTO #수수료집계검색(
			업적일자,지급일자,사원코드,사원명,사업단코드,사업단명,본부코드,본부명,지점코드,지점명,센터코드,센터명,팀코드,팀명		
			,지급구분,신계약건수,신계약보험료,유지계약건수,유지계약보험료,해약건수,지급수수료,기타지급세전,기타지급세전물품
			,기타공제세전,세전지급액,소득세,주민세,부가세,세후지급액
			,기타공제세후,기타지급세후,지급보류액,보류지급액
			,실지급액,전월미환수잔액,당월환수금액,당월미환수잔액,당월적립액
			,모집고,OV,기타수수료,수수료총계1
			,등록자,시스템일자
		)
		select	A.업적년월 as 업적일자,left(convert(varchar(10),dateadd(month,1,A.업적년월+'01'),112),6) as 지급일자,A.사원코드,사원명
				,본부코드 as 사업단코드,본부명 as 사업단명
				,지사코드 as 본부코드,지사명 as 본부명
				,지점코드,지점명
				,센터코드,센터명
				,팀코드,팀명
				,지급구분,신계약건수,신계약보험료,유지계약건수,유지계약보험료,해약건수
				,지급수수료, 기타지급세전, 기타지급세전물품, 기타공제세전, 세전지급액, 소득세, 주민세, 부가세, 세후지급액
				,기타공제세후,기타지급세후, 지급보류액,보류지급액
				,실지급액, 전월미환수잔액,당월환수금액, 당월미환수잔액
				,ISNULL((SELECT SUM(금액) FROM 수수료적립 (NOLOCK) WHERE 사원코드 = A.사원코드 AND 적립일자 BETWEEN A.업적년월+'01' AND CONVERT(VARCHAR(8), DATEADD(DD, -1, DATEADD(MM, 1, A.업적년월+'01')), 112)), 0) AS 당월적립
				,ISNULL(B.수수료,0) AS 모집고,ISNULL(B2.수수료,0) AS OV,ISNULL(B3.수수료,0) AS 기타,ISNULL(B4.수수료,0) AS 수수료계
				,등록자,시스템일자
		from 수수료집계_사원V A (nolock)
		LEFT OUTER JOIN
			#당월업적_그룹 B
		ON	A.사원코드 = B.사원코드
		AND B.업적년월 = A.업적년월
		AND	B.수수료명 = '모집고'
		LEFT OUTER JOIN
			#당월업적_그룹 B2
		ON	A.사원코드 = B2.사원코드
		AND B2.업적년월 = A.업적년월
		AND	B2.수수료명 = 'OV'
		LEFT OUTER JOIN
			#당월업적_그룹 B3
		ON	A.사원코드 = B3.사원코드
		AND B3.업적년월 = A.업적년월
		AND	B3.수수료명 = '기타'
		LEFT OUTER JOIN
			#당월업적_그룹 B4
		ON	A.사원코드 = B4.사원코드
		AND B4.업적년월 = A.업적년월
		AND	B4.수수료명 = '계'
		where A.업적년월 between @시작일자 and @종료일자
		  and A.사원코드 like @사원코드+'%'
		  and A.본부코드   like @사업단코드+'%'
		  and A.지사코드   like @본부코드+'%'
		  and A.지점코드   like @지점코드+'%'
		  and A.센터코드   like @센터코드+'%'
		  and A.팀코드     like @팀코드+'%'
		  and A.사원코드 <> '000000'
	end

	SELECT * FROM #수수료집계검색
	ORDER BY 사업단코드,사원코드,업적일자

	DROP TABLE #당월업적
	DROP TABLE #TMP
	DROP TABLE #TMP_유지2
	DROP TABLE #임시_수수료상세_사원
	DROP TABLE #수수료집계검색
	DROP TABLE #당월업적_계
	DROP TABLE #당월업적_그룹
END
