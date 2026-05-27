


-- =============================================
-- Author: 임준용
-- Create date: 2021-05-17
-- Description:

-- EXEC P_Pay_증권번호별수수료_표준_통계_신계약 '','201801','202111'
-- =============================================
CREATE PROCEDURE [dbo].[P_Pay_증권번호별수수료_표준_통계_신계약]
(
    @구분       VARCHAR(30) = ''
    ,@시작일자  VARCHAR(10) = ''
    ,@종료일자  VARCHAR(10) = ''
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @S인증구분    VARCHAR(10)
        ,@S보험사코드 VARCHAR(15)
        ,@S보험사명   VARCHAR(50)
        ,@S쿼리       VARCHAR(MAX)

    CREATE TABLE #TMP_결과(
        업적년월       VARCHAR(8)

        ,생보_장기_건수     NUMERIC(18,0)
        ,생보_장기_보험료   NUMERIC(18,0)
        ,생보_장기_수수료   NUMERIC(18,0)

        ,손보_장기_건수     NUMERIC(18,0)
        ,손보_장기_보험료   NUMERIC(18,0)
        ,손보_장기_수수료   NUMERIC(18,0)
        ,손보_자동차_건수   NUMERIC(18,0)
        ,손보_자동차_보험료 NUMERIC(18,0)
        ,손보_자동차_수수료 NUMERIC(18,0)
        ,손보_일반_건수     NUMERIC(18,0)
        ,손보_일반_보험료   NUMERIC(18,0)
        ,손보_일반_수수료   NUMERIC(18,0)

        -- 보험사별 칼럼 동적쿼리 생성
    )

    SET @시작일자 = LEFT(@시작일자,6)
    SET @종료일자 = LEFT(@종료일자,6)

    -- 1. 기초데이터 생성 시작 --------------------------------------
    SELECT  업적년월
            ,(CASE WHEN 제휴사 LIKE 'ISR1%' THEN '생보' ELSE '손보' END) AS 보험사구분
            ,제휴사 AS 보험사코드
            ,증권번호
            ,(CASE WHEN 제휴사 LIKE 'ISR1%' AND 상품구분 = '' THEN '장기' ELSE 상품구분 END) AS 상품구분
            ,(CASE WHEN ISNULL(계약일자,'') LIKE 업적년월+'%' THEN '초회' ELSE '유지' END) AS 초회유지구분
            ,(CASE WHEN ISNULL(납입방법,'') LIKE '%일시납%' THEN 0 ELSE ISNULL(보험료,0) END) AS 보험료 -- 일시납은 보험료 포함 안함
            -- ,ISNULL(초회수수료,0)+ISNULL(유지수수료,0) AS 수수료
            ,ISNULL(초회수수료,0) AS 수수료
    INTO    #TMP_기초
    FROM    PAY_증권번호별수수료 (NOLOCK)
    WHERE   업적년월 BETWEEN @시작일자 AND @종료일자
    AND     ISNULL(초회수수료,0) <> 0
	AND		ISNULL(납입방법,'') NOT LIKE '%일시납%'
    UNION ALL -- 수입 과거자료
    SELECT  업적년월
            ,(CASE WHEN 제휴사 LIKE 'ISR1%' THEN '생보' ELSE '손보' END) AS 보험사구분
            ,제휴사 AS 보험사코드
            ,증권번호
            ,(CASE WHEN 제휴사 LIKE 'ISR1%' AND 상품구분 = '' THEN '장기' ELSE 상품구분 END) AS 상품구분
            ,(CASE WHEN ISNULL(계약일자,'') LIKE 업적년월+'%' THEN '초회' ELSE '유지' END) AS 초회유지구분
            ,(CASE WHEN ISNULL(납입방법,'') LIKE '%일시납%' THEN 0 ELSE ISNULL(보험료,0) END) AS 보험료 -- 일시납은 보험료 포함 안함
            -- ,ISNULL(초회수수료,0)+ISNULL(유지수수료,0) AS 수수료
            ,ISNULL(초회수수료,0) AS 수수료
    FROM    PAY_증권번호별수수료_2018 (NOLOCK)
    WHERE   업적년월 BETWEEN @시작일자 AND @종료일자
    AND     ISNULL(초회수수료,0) <> 0

	-- 같은 증번은 합치기
	SELECT	업적년월,보험사구분,보험사코드,증권번호,상품구분,초회유지구분
			,MAX(보험료) AS 보험료
			,SUM(수수료) AS 수수료
	INTO	#TMP_기초2
	FROM	#TMP_기초
	GROUP BY 업적년월,보험사구분,보험사코드,증권번호,상품구분,초회유지구분

	DROP TABLE #TMP_기초
    -- 1. 기초데이터 생성 종료 --------------------------------------

    -- 2. 보험사별 데이터 생성 시작 ---------------------------------
    SELECT  업적년월,보험사코드,보험사구분
            
            -- 건수
            ,SUM(CASE WHEN 상품구분 NOT IN('일반','자동차') THEN 1 ELSE 0 END) AS 장기_건수
            ,SUM(CASE WHEN 상품구분 ='자동차' THEN 1 ELSE 0 END) AS 자동차_건수
            ,SUM(CASE WHEN 상품구분 ='일반' THEN 1 ELSE 0 END) AS 일반_건수
            ,COUNT(*) as 건수_합계

            -- 보험료
            ,SUM(CASE WHEN 상품구분 NOT IN('일반','자동차') THEN 보험료 ELSE 0 END) AS 장기_보험료
            ,SUM(CASE WHEN 상품구분 ='자동차' THEN 보험료 ELSE 0 END) AS 자동차_보험료
            ,SUM(CASE WHEN 상품구분 ='일반' THEN 보험료 ELSE 0 END) AS 일반_보험료
            ,SUM(보험료) as 보험료_합계

            -- 수수료
            ,SUM(CASE WHEN 상품구분 NOT IN('일반','자동차') THEN 수수료 ELSE 0 END) AS 장기_수수료
            ,SUM(CASE WHEN 상품구분 ='자동차' THEN 수수료 ELSE 0 END) AS 자동차_수수료
            ,SUM(CASE WHEN 상품구분 ='일반' THEN 수수료 ELSE 0 END) AS 일반_수수료
            ,SUM(수수료) as 수수료_합계
    INTO    #TMP_보험사별
    FROM    #TMP_기초2
    GROUP BY 업적년월,보험사코드,보험사구분
    -- 2. 보험사별 데이터 생성 종료 ---------------------------------

    -- 3. 집계결과 전체/보험사구분별 데이터 생성 시작 ---------------
    INSERT INTO #TMP_결과(
        업적년월
        ,생보_장기_건수,생보_장기_보험료,생보_장기_수수료

        ,손보_장기_건수,손보_장기_보험료,손보_장기_수수료
        ,손보_자동차_건수,손보_자동차_보험료,손보_자동차_수수료
        ,손보_일반_건수,손보_일반_보험료,손보_일반_수수료
    )
    SELECT  업적년월
            -- 생보
            ,SUM(CASE WHEN 보험사구분 = '생보' THEN 장기_건수   ELSE 0 END) AS 생보_장기_건수
            ,SUM(CASE WHEN 보험사구분 = '생보' THEN 장기_보험료 ELSE 0 END) AS 생보_장기_보험료
            ,SUM(CASE WHEN 보험사구분 = '생보' THEN 장기_수수료 ELSE 0 END) AS 생보_장기_수수료

            -- 손보,장기
            ,SUM(CASE WHEN 보험사구분 = '손보' THEN 장기_건수   ELSE 0 END) AS 손보_장기_건수
            ,SUM(CASE WHEN 보험사구분 = '손보' THEN 장기_보험료 ELSE 0 END) AS 손보_장기_보험료
            ,SUM(CASE WHEN 보험사구분 = '손보' THEN 장기_수수료 ELSE 0 END) AS 손보_장기_수수료

            -- 손보,자동차
            ,SUM(CASE WHEN 보험사구분 = '손보' THEN 자동차_건수   ELSE 0 END) AS 손보_자동자_건수
            ,SUM(CASE WHEN 보험사구분 = '손보' THEN 자동차_보험료 ELSE 0 END) AS 손보_자동차_보험료
            ,SUM(CASE WHEN 보험사구분 = '손보' THEN 자동차_수수료 ELSE 0 END) AS 손보_자동차_수수료

            -- 손보,일반
            ,SUM(CASE WHEN 보험사구분 = '손보' THEN 일반_건수   ELSE 0 END) AS 손보_자동자_건수
            ,SUM(CASE WHEN 보험사구분 = '손보' THEN 일반_보험료 ELSE 0 END) AS 손보_자동차_보험료
            ,SUM(CASE WHEN 보험사구분 = '손보' THEN 일반_수수료 ELSE 0 END) AS 손보_자동차_수수료
    FROM    #TMP_보험사별
    GROUP BY 업적년월
    -- 3. 집계결과 전체/보험사구분별 데이터 생성 종료 ---------------

    -- 4. 집계결과 보험사별 데이터 생성 시작 ------------------------
    DECLARE
        C보험사 CURSOR FOR
            SELECT  CD_CODE AS 보험사코드,REPLACE(REPLACE(NM_CODE,'(',''),')','') AS 보험사명 -- (구)신한생명<코드명 문제 수정 20220622김진영
            FROM    SY_HRCODE (NOLOCK)
            WHERE   CL_CODE = 'IS01'
            AND     YN_USE = 'T'
            AND     CD_CODE <> '*'

    OPEN C보험사
    FETCH NEXT FROM C보험사 INTO @S보험사코드,@S보험사명
    WHILE @@FETCH_STATUS = 0
    BEGIN
        -- 칼럼생성
        SET @S쿼리 = ''
        SET @S쿼리 = @S쿼리+CHAR(13)+'ALTER TABLE #TMP_결과 ADD '+@S보험사명+'_장기_건수   NUMERIC(18, 0) DEFAULT 0;'
        SET @S쿼리 = @S쿼리+CHAR(13)+'ALTER TABLE #TMP_결과 ADD '+@S보험사명+'_장기_보험료 NUMERIC(18, 0) DEFAULT 0;'
        SET @S쿼리 = @S쿼리+CHAR(13)+'ALTER TABLE #TMP_결과 ADD '+@S보험사명+'_장기_수수료 NUMERIC(18, 0) DEFAULT 0;'

        -- 손보 추가항목
        IF @S보험사코드 LIKE 'ISR2%'
        BEGIN
            SET @S쿼리 = @S쿼리+CHAR(13)+'ALTER TABLE #TMP_결과 ADD '+@S보험사명+'_자동차_건수   NUMERIC(18, 0) DEFAULT 0;'
            SET @S쿼리 = @S쿼리+CHAR(13)+'ALTER TABLE #TMP_결과 ADD '+@S보험사명+'_자동차_보험료 NUMERIC(18, 0) DEFAULT 0;'
            SET @S쿼리 = @S쿼리+CHAR(13)+'ALTER TABLE #TMP_결과 ADD '+@S보험사명+'_자동차_수수료 NUMERIC(18, 0) DEFAULT 0;'

            SET @S쿼리 = @S쿼리+CHAR(13)+'ALTER TABLE #TMP_결과 ADD '+@S보험사명+'_일반_건수   NUMERIC(18, 0) DEFAULT 0;'
            SET @S쿼리 = @S쿼리+CHAR(13)+'ALTER TABLE #TMP_결과 ADD '+@S보험사명+'_일반_보험료 NUMERIC(18, 0) DEFAULT 0;'
            SET @S쿼리 = @S쿼리+CHAR(13)+'ALTER TABLE #TMP_결과 ADD '+@S보험사명+'_일반_수수료 NUMERIC(18, 0) DEFAULT 0;'
        END -- END OF IF
        
        EXEC(@S쿼리) -- 칼럼생성

        -- 항목 업데이트
        SET @S쿼리 = ''
        SET @S쿼리 = @S쿼리+CHAR(13)+' UPDATE   A'
        SET @S쿼리 = @S쿼리+CHAR(13)+' SET      A.'+@S보험사명+'_장기_건수 = ('
        SET @S쿼리 = @S쿼리+CHAR(13)+'               SELECT ISNULL(SUM(장기_건수),0)'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               FROM   #TMP_보험사별 AS S1'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               WHERE  S1.업적년월 = A.업적년월'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               AND    S1.보험사코드 = '''+@S보험사코드+''''
        SET @S쿼리 = @S쿼리+CHAR(13)+'          )'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,A.'+@S보험사명+'_장기_보험료 = ('
        SET @S쿼리 = @S쿼리+CHAR(13)+'               SELECT ISNULL(SUM(장기_보험료),0)'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               FROM   #TMP_보험사별 AS S1'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               WHERE  S1.업적년월 = A.업적년월'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               AND    S1.보험사코드 = '''+@S보험사코드+''''
        SET @S쿼리 = @S쿼리+CHAR(13)+'          )'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,A.'+@S보험사명+'_장기_수수료 = ('
        SET @S쿼리 = @S쿼리+CHAR(13)+'               SELECT ISNULL(SUM(장기_수수료),0)'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               FROM   #TMP_보험사별 AS S1'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               WHERE  S1.업적년월 = A.업적년월'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               AND    S1.보험사코드 = '''+@S보험사코드+''''
        SET @S쿼리 = @S쿼리+CHAR(13)+'          )'
        SET @S쿼리 = @S쿼리+CHAR(13)+' FROM     #TMP_결과 AS A'
        EXEC(@S쿼리) -- 항목 업데이트

        -- 항목 업데이트,손보,추가
        IF @S보험사코드 LIKE 'ISR2%'
        BEGIN
            SET @S쿼리 = ''
            SET @S쿼리 = @S쿼리+CHAR(13)+' UPDATE   A'
            SET @S쿼리 = @S쿼리+CHAR(13)+' SET      A.'+@S보험사명+'_자동차_건수 = ('
            SET @S쿼리 = @S쿼리+CHAR(13)+'               SELECT ISNULL(SUM(자동차_건수),0)'
            SET @S쿼리 = @S쿼리+CHAR(13)+'               FROM   #TMP_보험사별 AS S1'
            SET @S쿼리 = @S쿼리+CHAR(13)+'               WHERE  S1.업적년월 = A.업적년월'
            SET @S쿼리 = @S쿼리+CHAR(13)+'               AND    S1.보험사코드 = '''+@S보험사코드+''''
            SET @S쿼리 = @S쿼리+CHAR(13)+'          )'
            SET @S쿼리 = @S쿼리+CHAR(13)+'          ,A.'+@S보험사명+'_자동차_보험료 = ('
            SET @S쿼리 = @S쿼리+CHAR(13)+'               SELECT ISNULL(SUM(자동차_보험료),0)'
            SET @S쿼리 = @S쿼리+CHAR(13)+'               FROM   #TMP_보험사별 AS S1'
            SET @S쿼리 = @S쿼리+CHAR(13)+'               WHERE  S1.업적년월 = A.업적년월'
            SET @S쿼리 = @S쿼리+CHAR(13)+'               AND    S1.보험사코드 = '''+@S보험사코드+''''
            SET @S쿼리 = @S쿼리+CHAR(13)+'          )'
            SET @S쿼리 = @S쿼리+CHAR(13)+'          ,A.'+@S보험사명+'_자동차_수수료 = ('
            SET @S쿼리 = @S쿼리+CHAR(13)+'               SELECT ISNULL(SUM(자동차_수수료),0)'
            SET @S쿼리 = @S쿼리+CHAR(13)+'               FROM   #TMP_보험사별 AS S1'
            SET @S쿼리 = @S쿼리+CHAR(13)+'               WHERE  S1.업적년월 = A.업적년월'
            SET @S쿼리 = @S쿼리+CHAR(13)+'               AND    S1.보험사코드 = '''+@S보험사코드+''''
            SET @S쿼리 = @S쿼리+CHAR(13)+'          )'
            SET @S쿼리 = @S쿼리+CHAR(13)+'          ,A.'+@S보험사명+'_일반_건수 = ('
            SET @S쿼리 = @S쿼리+CHAR(13)+'               SELECT ISNULL(SUM(일반_건수),0)'
            SET @S쿼리 = @S쿼리+CHAR(13)+'               FROM   #TMP_보험사별 AS S1'
            SET @S쿼리 = @S쿼리+CHAR(13)+'               WHERE  S1.업적년월 = A.업적년월'
            SET @S쿼리 = @S쿼리+CHAR(13)+'               AND    S1.보험사코드 = '''+@S보험사코드+''''
            SET @S쿼리 = @S쿼리+CHAR(13)+'          )'
            SET @S쿼리 = @S쿼리+CHAR(13)+'          ,A.'+@S보험사명+'_일반_보험료 = ('
            SET @S쿼리 = @S쿼리+CHAR(13)+'               SELECT ISNULL(SUM(일반_보험료),0)'
            SET @S쿼리 = @S쿼리+CHAR(13)+'               FROM   #TMP_보험사별 AS S1'
            SET @S쿼리 = @S쿼리+CHAR(13)+'               WHERE  S1.업적년월 = A.업적년월'
            SET @S쿼리 = @S쿼리+CHAR(13)+'               AND    S1.보험사코드 = '''+@S보험사코드+''''
            SET @S쿼리 = @S쿼리+CHAR(13)+'          )'
            SET @S쿼리 = @S쿼리+CHAR(13)+'          ,A.'+@S보험사명+'_일반_수수료 = ('
            SET @S쿼리 = @S쿼리+CHAR(13)+'               SELECT ISNULL(SUM(일반_수수료),0)'
            SET @S쿼리 = @S쿼리+CHAR(13)+'               FROM   #TMP_보험사별 AS S1'
            SET @S쿼리 = @S쿼리+CHAR(13)+'               WHERE  S1.업적년월 = A.업적년월'
            SET @S쿼리 = @S쿼리+CHAR(13)+'               AND    S1.보험사코드 = '''+@S보험사코드+''''
            SET @S쿼리 = @S쿼리+CHAR(13)+'          )'
            SET @S쿼리 = @S쿼리+CHAR(13)+' FROM     #TMP_결과 AS A'
            EXEC(@S쿼리) -- 항목 업데이트
        END

        FETCH NEXT FROM C보험사 INTO @S보험사코드,@S보험사명
    END -- END OF WHILE
    CLOSE C보험사
    DEALLOCATE C보험사
    -- 4. 집계결과 보험사별 데이터 생성 종료 ------------------------

    -- 99.최종결과 조회 ---------------------------------------------
    SELECT  *
    FROM    #TMP_결과
    ORDER BY 업적년월 DESC
END
