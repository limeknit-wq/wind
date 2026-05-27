
/*************************************************************************************************************
* 변경사항
* 2024.09.12 유정목 수정 : 강현미 팀장 요청
*                           1. '경영인정기' 항목 추가
*                           2. '연금저축', 'CI', '정기', '변액종신' 항목 반영 요청
* ------------------------------------------------------------------------------------------------------------
* exec P_통계_영업일보_총괄_BAK_20260402  '20221001','20221016', '0000000000', '','','', 'M613334','','','사업단'
* exec P_통계_영업일보_총괄_BAK_20260402  '20260301','20260331', '0000000000', '','','', 'M230153','','','사업단'
* exec P_통계_영업일보_총괄_BAK_20260402  '20260301','20260331', '0000000000', '','','', '','','','사업단'
* select distinct 점포레벨 from 점포마스터 order by 점포레벨
* select * from 점포마스터 order by 점포레벨
*
* 0 회사
* 1 사업단
* 2 본부
* 4 지점
* 5 센터(팀)
* 6 팀
* select distinct 상품종류 from 계약마스터_GA_2V
*************************************************************************************************************/

CREATE PROCEDURE [dbo].[P_통계_영업일보_총괄_BAK_20260402]
     @시작일자		VARCHAR(8) = ''			
	,@종료일자		VARCHAR(10) = '' 
	,@점포코드	    VARCHAR(10) = '' 

	,@보험사구분	VARCHAR(20) = ''
	,@보험사코드	VARCHAR(20) = '' 
	,@상품구분		VARCHAR(20) = ''
	,@사원코드      VARCHAR(15) = ''

	,@계약상태		VARCHAR(50) = ''
	,@재직구분		VARCHAR(50) = ''
	,@본사구분		VARCHAR(50) = '' --  사업단 / 본사   
	,@납입방법		VARCHAR(10) = '' -- 월납
AS
BEGIN
    SET NOCOUNT ON;  

    -- [1] 재적 인원 정보 추출 (인덱스 효과를 위해 사업단코드에 PK 생성 권장)
    IF OBJECT_ID('tempdb..#TMP_재적') IS NOT NULL DROP TABLE #TMP_재적;
    SELECT 
        B.사업단 AS 사업단코드,
        COUNT(*) AS 당월재적
    INTO #TMP_재적
    FROM F_재적기준('0000000000', LEFT(@종료일자, 6)) AS A
    INNER JOIN 점포마스터V AS B (NOLOCK) ON A.직상점포코드 = B.점포코드 
    WHERE A.집계대상 = 'Y' AND A.재적대상여부 = 'Y'
    GROUP BY B.사업단;

    CREATE CLUSTERED INDEX IX_TMP_재적 ON #TMP_재적(사업단코드);

    -- [2] 기초 실적 데이터 추출 (필요한 데이터만 미리 최소화)
    IF OBJECT_ID('tempdb..#TMP_실적') IS NOT NULL DROP TABLE #TMP_실적;
    CREATE TABLE #TMP_실적(
        사업단코드 NVARCHAR(15), 사원코드 NVARCHAR(20), 
        보험사구분 NVARCHAR(20), 보험사코드 NVARCHAR(20), 보험사명 NVARCHAR(100),
        보종상세 NVARCHAR(50), 초회보험료 NUMERIC(18,0) DEFAULT 0, 월납화보험료 NUMERIC(18,0) DEFAULT 0,
        계약구분 VARCHAR(10)
    );

    INSERT INTO #TMP_실적
    SELECT 
        A.사업단코드, A.수금사원코드, A.보험사구분, A.보험사코드,
        ISNULL(A.보험사명,'') AS 보험사명,
        A.상품종류 AS 보종상세, 
        A.납입보험료, A.월납화보험료, A.계약구분
    FROM 계약마스터_GA_2V AS A (NOLOCK) 
    INNER JOIN F_ORG_TOPDOWN(@점포코드) AS B ON A.수금_직상점포 = B.점포코드
    WHERE A.계약일자 BETWEEN @시작일자 AND @종료일자
      AND A.보험사구분 LIKE ISNULL(@보험사구분, '') + '%'
      AND A.수금사원코드 LIKE ISNULL(@사원코드, '') + '%'
      AND A.계약상태 LIKE ISNULL(@계약상태, '') + '%';

    CREATE INDEX IX_TMP_실적_BUSI ON #TMP_실적(사업단코드);

    -- [3] 동적 보험사 컬럼 생성 (T1 하나만 사용하도록 수정)
    DECLARE @DynamicPivotQuery NVARCHAR(MAX) = '';
    SELECT @DynamicPivotQuery = @DynamicPivotQuery + 
        ', SUM(CASE WHEN T1.보험사명 = ''' + 보험사명 + ''' AND T1.보종상세 = ''종신'' THEN T1.초회보험료 ELSE 0 END) AS [' + 보험사명 + '_종신]' +
        ', SUM(CASE WHEN T1.보험사명 = ''' + 보험사명 + ''' AND T1.보종상세 = ''보장'' THEN T1.초회보험료 ELSE 0 END) AS [' + 보험사명 + '_보장]' +
        ', SUM(CASE WHEN T1.보험사명 = ''' + 보험사명 + ''' AND T1.보종상세 = ''CI'' THEN T1.초회보험료 ELSE 0 END) AS [' + 보험사명 + '_CI]' +
        ', SUM(CASE WHEN T1.보험사명 = ''' + 보험사명 + ''' AND T1.보종상세 = ''경영인정기'' THEN T1.초회보험료 ELSE 0 END) AS [' + 보험사명 + '_경영인정기]' +
        ', SUM(CASE WHEN T1.보험사명 = ''' + 보험사명 + ''' AND T1.보종상세 = ''정기'' THEN T1.초회보험료 ELSE 0 END) AS [' + 보험사명 + '_정기]' +
        ', SUM(CASE WHEN T1.보험사명 = ''' + 보험사명 + ''' AND T1.보종상세 = ''연금'' THEN T1.초회보험료 ELSE 0 END) AS [' + 보험사명 + '_연금]' +
        ', SUM(CASE WHEN T1.보험사명 = ''' + 보험사명 + ''' AND T1.보종상세 = ''연금저축'' THEN T1.초회보험료 ELSE 0 END) AS [' + 보험사명 + '_연금저축]' +
        ', SUM(CASE WHEN T1.보험사명 = ''' + 보험사명 + ''' AND T1.보종상세 = ''변액종신'' THEN T1.초회보험료 ELSE 0 END) AS [' + 보험사명 + '_변액종신]' +
        ', SUM(CASE WHEN T1.보험사명 = ''' + 보험사명 + ''' AND T1.보종상세 = ''VUL'' THEN T1.초회보험료 ELSE 0 END) AS [' + 보험사명 + '_VUL]' +
        ', SUM(CASE WHEN T1.보험사명 = ''' + 보험사명 + ''' AND T1.보종상세 = ''VA'' THEN T1.초회보험료 ELSE 0 END) AS [' + 보험사명 + '_VA]'
    FROM (SELECT DISTINCT 보험사명, MIN(보험사코드) AS 보험사코드 FROM #TMP_실적 WHERE 보험사명 <> '' AND 보험사코드 LIKE 'ISR1%' GROUP BY 보험사명) AS T
    ORDER BY T.보험사코드 ASC;

    -- [4] 최종 SQL 조립 (Self-Join 제거 및 집계 최적화)
    DECLARE @FinalSQL NVARCHAR(MAX) = '';
    SET @FinalSQL = '
        SELECT 
            T1.사업단코드,
            MAX(P.점포명) AS 사업단명,
            -- [1. 인원 및 가동 로직]
            ISNULL(MAX(T3.당월재적), 0) AS 인원,
            COUNT(DISTINCT T1.사원코드) AS 가동,
            CASE WHEN ISNULL(MAX(T3.당월재적), 0) > 0 
                 THEN ROUND(CAST(COUNT(DISTINCT T1.사원코드) AS FLOAT) / MAX(T3.당월재적) * 100, 1) 
                 ELSE 0 END AS 가동율,

            -- [2. 생보계]
            SUM(CASE WHEN T1.보험사코드 LIKE ''ISR1%'' THEN 1 ELSE 0 END) AS 건수,
            SUM(CASE WHEN T1.보험사코드 LIKE ''ISR1%'' THEN T1.월납화보험료 ELSE 0 END) AS 월납화보험료,
            SUM(CASE WHEN T1.보험사코드 LIKE ''ISR1%'' THEN T1.초회보험료 ELSE 0 END) AS 초회보험료,
            SUM(CASE WHEN T1.보험사코드 LIKE ''ISR1%'' AND T1.계약구분 = ''월납'' THEN T1.초회보험료 ELSE 0 END) AS 월납보험료,

            -- [3. 생보 TOTAL 보종 상세]
            SUM(CASE WHEN T1.보험사코드 LIKE ''ISR1%'' AND T1.보종상세 = ''종신'' THEN T1.초회보험료 ELSE 0 END) AS 종신,
            SUM(CASE WHEN T1.보험사코드 LIKE ''ISR1%'' AND T1.보종상세 = ''보장'' THEN T1.초회보험료 ELSE 0 END) AS 보장,
            SUM(CASE WHEN T1.보험사코드 LIKE ''ISR1%'' AND T1.보종상세 = ''CI'' THEN T1.초회보험료 ELSE 0 END) AS CI,
            SUM(CASE WHEN T1.보험사코드 LIKE ''ISR1%'' AND T1.보종상세 = ''경영인정기'' THEN T1.초회보험료 ELSE 0 END) AS 경영인정기,
            SUM(CASE WHEN T1.보험사코드 LIKE ''ISR1%'' AND T1.보종상세 = ''정기'' THEN T1.초회보험료 ELSE 0 END) AS 정기,
            SUM(CASE WHEN T1.보험사코드 LIKE ''ISR1%'' AND T1.보종상세 = ''연금'' THEN T1.초회보험료 ELSE 0 END) AS 연금,
            SUM(CASE WHEN T1.보험사코드 LIKE ''ISR1%'' AND T1.보종상세 = ''연금저축'' THEN T1.초회보험료 ELSE 0 END) AS 연금저축,
            SUM(CASE WHEN T1.보험사코드 LIKE ''ISR1%'' AND T1.보종상세 = ''변액종신'' THEN T1.초회보험료 ELSE 0 END) AS 변액종신,
            SUM(CASE WHEN T1.보험사코드 LIKE ''ISR1%'' AND T1.보종상세 = ''VUL'' THEN T1.초회보험료 ELSE 0 END) AS VUL,
            SUM(CASE WHEN T1.보험사코드 LIKE ''ISR1%'' AND T1.보종상세 = ''VA'' THEN T1.초회보험료 ELSE 0 END) AS VA
            ' + @DynamicPivotQuery + '
        FROM #TMP_실적 T1
        INNER JOIN 점포마스터 P ON T1.사업단코드 = P.점포코드
        LEFT JOIN #TMP_재적 T3 ON T1.사업단코드 = T3.사업단코드
        GROUP BY T1.사업단코드
        ORDER BY T1.사업단코드;
    ';

    EXEC sp_executesql @FinalSQL;

    IF OBJECT_ID('tempdb..#TMP_실적') IS NOT NULL DROP TABLE #TMP_실적;
    IF OBJECT_ID('tempdb..#TMP_재적') IS NOT NULL DROP TABLE #TMP_재적;
END
