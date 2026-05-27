
-- =============================================
-- Author: 임준용
-- Create date: 2021-05-17
-- Description:

-- EXEC P_Pay_증권번호별수수료_표준_통계 '','20210601','20210701',''
-- =============================================
CREATE PROCEDURE [dbo].[P_Pay_증권번호별수수료_표준_통계]
(
    @구분       VARCHAR(30) = ''
    ,@시작일자  VARCHAR(10) = ''
    ,@종료일자  VARCHAR(10) = ''
    ,@본부코드  VARCHAR(10) =''
    ,@지사코드  VARCHAR(10) =''
    ,@지점코드  VARCHAR(10) =''
    ,@센터코드  VARCHAR(10) =''
    ,@팀코드    VARCHAR(10) =''
    ,@사원코드  VARCHAR(15) = ''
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
        업적년월        VARCHAR(8)
        ,수령사원코드   VARCHAR(15)
        ,수령사원명     VARCHAR(50)
        ,본부코드       VARCHAR(15)
        ,본부명         VARCHAR(100)
        ,지사코드       VARCHAR(15)
        ,지사명         VARCHAR(100)
        ,지점코드       VARCHAR(15)
        ,지점명         VARCHAR(100)
        ,센터코드       VARCHAR(15)
        ,센터명         VARCHAR(100)
        ,팀코드         VARCHAR(15)
        ,팀명           VARCHAR(100)

        ,수수료_전체_신계약  NUMERIC(18,0)
        ,수수료_전체_유지    NUMERIC(18,0)
        ,수수료_전체_환수    NUMERIC(18,0)
        ,수수료_전체_자동차  NUMERIC(18,0)
        ,수수료_전체_일반    NUMERIC(18,0)
        ,수수료_전체_기타    NUMERIC(18,0)
        ,수수료_전체_합계    NUMERIC(18,0)

        ,수수료_생보_신계약  NUMERIC(18,0)
        ,수수료_생보_유지    NUMERIC(18,0)
        ,수수료_생보_환수    NUMERIC(18,0)
        ,수수료_생보_자동차  NUMERIC(18,0)
        ,수수료_생보_일반    NUMERIC(18,0)
        ,수수료_생보_기타    NUMERIC(18,0)
        ,수수료_생보_합계    NUMERIC(18,0)

        ,수수료_손보_신계약  NUMERIC(18,0)
        ,수수료_손보_유지    NUMERIC(18,0)
        ,수수료_손보_환수    NUMERIC(18,0)
        ,수수료_손보_자동차  NUMERIC(18,0)
        ,수수료_손보_일반    NUMERIC(18,0)
        ,수수료_손보_기타    NUMERIC(18,0)
        ,수수료_손보_합계    NUMERIC(18,0)

        -- 보험사별 칼럼 동적쿼리 생성
    )

    SET @시작일자 = LEFT(@시작일자,6)
    SET @종료일자 = LEFT(@종료일자,6)

    SET @본부코드 = ISNULL(@본부코드,'')
    SET @지사코드 = ISNULL(@지사코드,'')
    SET @지점코드 = ISNULL(@지점코드,'')
    SET @센터코드 = ISNULL(@센터코드,'')
    SET @팀코드   = ISNULL(@팀코드,'')
    SET @사원코드 = ISNULL(@사원코드,'')

    IF @시작일자 <> @종료일자 AND @사원코드 = ''
    BEGIN
        RAISERROR('기간조회는 사원을 입력해주세요.',16, 1, '', '', '')
        RETURN
    END -- END OF IF

    IF @사원코드 <> ''
    BEGIN
        SET @본부코드 = ''
        SET @지사코드 = ''
        SET @지점코드 = ''
        SET @센터코드 = ''
        SET @팀코드   = ''
    END -- END OF IF

    -- 1. 기초데이터 생성 시작 --------------------------------------
    SELECT  업적년월
            ,(CASE WHEN 제휴사 LIKE 'ISR1%' THEN '생보' ELSE '손보' END) AS 보험사구분
            ,제휴사 AS 보험사코드
            ,증권번호
            ,(CASE WHEN 제휴사 LIKE 'ISR1%' AND 상품구분 = '' THEN '장기' ELSE 상품구분 END) AS 상품구분
            ,수령사원코드
            ,본부코드
            ,지사코드
            ,지점코드
            ,센터코드
            ,팀코드
            ,(CASE WHEN ISNULL(계약일자,'') LIKE 업적년월+'%' THEN '초회' ELSE '유지' END) AS 초회유지구분
            ,ISNULL(초회수수료,0)+ISNULL(유지수수료,0) AS 수수료
    INTO    #TMP_기초
    FROM    PAY_증권번호별수수료 (NOLOCK)
    WHERE   업적년월 BETWEEN @시작일자 AND @종료일자
    AND     본부코드 LIKE (CASE WHEN @본부코드 = '' THEN '%' ELSE @본부코드 END)
    AND     ISNULL(지사코드,'') LIKE (CASE WHEN @지사코드 = '' THEN '%' ELSE @지사코드 END)
    AND     ISNULL(지점코드,'') LIKE (CASE WHEN @지점코드 = '' THEN '%' ELSE @지점코드 END)
    AND     ISNULL(센터코드,'') LIKE (CASE WHEN @센터코드 = '' THEN '%' ELSE @센터코드 END)
    AND     ISNULL(팀코드,'')   LIKE (CASE WHEN @팀코드 = '' THEN '%' ELSE @팀코드 END)
    AND     사원코드 LIKE @사원코드+'%'
    UNION ALL -- 수입 과거자료
    SELECT  업적년월
            ,(CASE WHEN 제휴사 LIKE 'ISR1%' THEN '생보' ELSE '손보' END) AS 보험사구분
            ,제휴사 AS 보험사코드
            ,증권번호
            ,(CASE WHEN 제휴사 LIKE 'ISR1%' AND 상품구분 = '' THEN '장기' ELSE 상품구분 END) AS 상품구분
            ,수령사원코드
            ,본부코드
            ,지사코드
            ,지점코드
            ,센터코드
            ,팀코드
            ,(CASE WHEN ISNULL(계약일자,'') LIKE 업적년월+'%' THEN '초회' ELSE '유지' END) AS 초회유지구분
            ,ISNULL(초회수수료,0)+ISNULL(유지수수료,0) AS 수수료
    FROM    PAY_증권번호별수수료_2018 (NOLOCK)
    WHERE   업적년월 BETWEEN @시작일자 AND @종료일자
    AND     본부코드 LIKE (CASE WHEN @본부코드 = '' THEN '%' ELSE @본부코드 END)
    AND     ISNULL(지사코드,'') LIKE (CASE WHEN @지사코드 = '' THEN '%' ELSE @지사코드 END)
    AND     ISNULL(지점코드,'') LIKE (CASE WHEN @지점코드 = '' THEN '%' ELSE @지점코드 END)
    AND     ISNULL(센터코드,'') LIKE (CASE WHEN @센터코드 = '' THEN '%' ELSE @센터코드 END)
    AND     ISNULL(팀코드,'')   LIKE (CASE WHEN @팀코드 = '' THEN '%' ELSE @팀코드 END)
    AND     사원코드 LIKE @사원코드+'%'
    -- 1. 기초데이터 생성 종료 --------------------------------------

    -- 2. 보험사별 데이터 생성 시작 ---------------------------------
    SELECT  업적년월,보험사코드,보험사구분,수령사원코드,본부코드,지사코드,지점코드,센터코드,팀코드
            ,SUM(CASE WHEN 초회유지구분 = '초회' AND 상품구분 NOT IN('','일반','자동차') AND 수수료 >= 0 THEN 수수료 ELSE 0 END) AS 수수료_신계약
            ,SUM(CASE WHEN 초회유지구분 <> '초회' AND 상품구분 NOT IN('','일반','자동차') AND 수수료 >= 0 THEN 수수료 ELSE 0 END) AS 수수료_유지
            ,SUM(CASE WHEN 상품구분 NOT IN('','일반','자동차') AND 수수료 < 0 THEN 수수료 ELSE 0 END) AS 수수료_환수
            ,SUM(CASE WHEN 상품구분 ='자동차' THEN 수수료 ELSE 0 END) AS 수수료_자동차
            ,SUM(CASE WHEN 상품구분 ='일반' THEN 수수료 ELSE 0 END) AS 수수료_일반
            ,SUM(CASE WHEN 상품구분 ='' THEN 수수료 ELSE 0 END) AS 수수료_기타
            ,SUM(수수료) as 수수료_합계
    INTO    #TMP_보험사별
    FROM    #TMP_기초
    GROUP BY 업적년월,보험사코드,보험사구분,수령사원코드,본부코드,지사코드,지점코드,센터코드,팀코드
    -- 2. 보험사별 데이터 생성 종료 ---------------------------------

    -- 3. 집계결과 전체/보험사구분별 데이터 생성 시작 ---------------
    INSERT INTO #TMP_결과(
        업적년월,수령사원코드,본부코드,지사코드,지점코드,센터코드,팀코드
        ,수수료_전체_신계약,수수료_전체_유지,수수료_전체_환수,수수료_전체_자동차,수수료_전체_일반,수수료_전체_기타,수수료_전체_합계
        ,수수료_생보_신계약,수수료_생보_유지,수수료_생보_환수,수수료_생보_자동차,수수료_생보_일반,수수료_생보_기타,수수료_생보_합계
        ,수수료_손보_신계약,수수료_손보_유지,수수료_손보_환수,수수료_손보_자동차,수수료_손보_일반,수수료_손보_기타,수수료_손보_합계
    )
    SELECT  업적년월,수령사원코드,본부코드,지사코드,지점코드,센터코드,팀코드
            ,SUM(수수료_신계약) AS 수수료_전체_신계약
            ,SUM(수수료_유지)   AS 수수료_전체_유지
            ,SUM(수수료_환수)   AS 수수료_전체_환수
            ,SUM(수수료_자동차) AS 수수료_전체_자동차
            ,SUM(수수료_일반)   AS 수수료_전체_일반
            ,SUM(수수료_기타)   AS 수수료_전체_기타
            ,SUM(수수료_합계)   AS 수수료_전체_합계

            ,SUM(CASE WHEN 보험사구분 = '생보' THEN 수수료_신계약 ELSE 0 END) AS 수수료_생보_신계약
            ,SUM(CASE WHEN 보험사구분 = '생보' THEN 수수료_유지 ELSE 0 END)   AS 수수료_생보_유지
            ,SUM(CASE WHEN 보험사구분 = '생보' THEN 수수료_환수 ELSE 0 END)   AS 수수료_생보_환수
            ,SUM(CASE WHEN 보험사구분 = '생보' THEN 수수료_자동차 ELSE 0 END) AS 수수료_생보_자동차
            ,SUM(CASE WHEN 보험사구분 = '생보' THEN 수수료_일반 ELSE 0 END)   AS 수수료_생보_일반
            ,SUM(CASE WHEN 보험사구분 = '생보' THEN 수수료_기타 ELSE 0 END)   AS 수수료_생보_기타
            ,SUM(CASE WHEN 보험사구분 = '생보' THEN 수수료_합계 ELSE 0 END)   AS 수수료_생보_합계

            ,SUM(CASE WHEN 보험사구분 = '손보' THEN 수수료_신계약 ELSE 0 END) AS 수수료_손보_신계약
            ,SUM(CASE WHEN 보험사구분 = '손보' THEN 수수료_유지 ELSE 0 END)   AS 수수료_손보_유지
            ,SUM(CASE WHEN 보험사구분 = '손보' THEN 수수료_환수 ELSE 0 END)   AS 수수료_손보_환수
            ,SUM(CASE WHEN 보험사구분 = '손보' THEN 수수료_자동차 ELSE 0 END) AS 수수료_손보_자동차
            ,SUM(CASE WHEN 보험사구분 = '손보' THEN 수수료_일반 ELSE 0 END)   AS 수수료_손보_일반
            ,SUM(CASE WHEN 보험사구분 = '손보' THEN 수수료_기타 ELSE 0 END)   AS 수수료_손보_기타
            ,SUM(CASE WHEN 보험사구분 = '손보' THEN 수수료_합계 ELSE 0 END)   AS 수수료_손보_합계
    FROM    #TMP_보험사별
    GROUP BY 업적년월,수령사원코드,본부코드,지사코드,지점코드,센터코드,팀코드
    -- 3. 집계결과 전체/보험사구분별 데이터 생성 종료 ---------------

    -- 4. 집계결과 보험사별 데이터 생성 시작 ------------------------
    DECLARE
        C보험사 CURSOR FOR
            SELECT  CD_CODE AS 보험사코드 ,REPLACE(REPLACE(NM_CODE,'(',''),')','') AS 보험사명-- (구)신한생명<코드명 문제 수정 20220622김진영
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
        SET @S쿼리 = @S쿼리+CHAR(13)+'ALTER TABLE #TMP_결과 ADD 수수료_'+@S보험사명+'_신계약 NUMERIC(18, 0) DEFAULT 0;'
        SET @S쿼리 = @S쿼리+CHAR(13)+'ALTER TABLE #TMP_결과 ADD 수수료_'+@S보험사명+'_유지   NUMERIC(18, 0) DEFAULT 0;'
        SET @S쿼리 = @S쿼리+CHAR(13)+'ALTER TABLE #TMP_결과 ADD 수수료_'+@S보험사명+'_환수   NUMERIC(18, 0) DEFAULT 0;'
        SET @S쿼리 = @S쿼리+CHAR(13)+'ALTER TABLE #TMP_결과 ADD 수수료_'+@S보험사명+'_자동차 NUMERIC(18, 0) DEFAULT 0;'
        SET @S쿼리 = @S쿼리+CHAR(13)+'ALTER TABLE #TMP_결과 ADD 수수료_'+@S보험사명+'_일반   NUMERIC(18, 0) DEFAULT 0;'
        SET @S쿼리 = @S쿼리+CHAR(13)+'ALTER TABLE #TMP_결과 ADD 수수료_'+@S보험사명+'_기타   NUMERIC(18, 0) DEFAULT 0;'
        SET @S쿼리 = @S쿼리+CHAR(13)+'ALTER TABLE #TMP_결과 ADD 수수료_'+@S보험사명+'_합계   NUMERIC(18, 0) DEFAULT 0;'
        EXEC(@S쿼리)

        -- 항목 업데이트
        SET @S쿼리 = ''
        SET @S쿼리 = @S쿼리+CHAR(13)+' UPDATE   A'
        SET @S쿼리 = @S쿼리+CHAR(13)+' SET      A.수수료_'+@S보험사명+'_신계약 = ('
        SET @S쿼리 = @S쿼리+CHAR(13)+'               SELECT ISNULL(SUM(수수료_신계약),0)'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               FROM   #TMP_보험사별 AS S1'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               WHERE  S1.보험사코드 = '''+@S보험사코드+''''
        SET @S쿼리 = @S쿼리+CHAR(13)+'               AND    S1.수령사원코드 = A.수령사원코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               AND    S1.본부코드 = A.본부코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               AND    S1.지사코드 = A.지사코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               AND    S1.지점코드 = A.지점코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               AND    S1.센터코드 = A.센터코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               AND    S1.팀코드 = A.팀코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          )'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,A.수수료_'+@S보험사명+'_유지 = ('
        SET @S쿼리 = @S쿼리+CHAR(13)+'               SELECT ISNULL(SUM(수수료_유지),0)'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               FROM   #TMP_보험사별 AS S1'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               WHERE  S1.보험사코드 = '''+@S보험사코드+''''
        SET @S쿼리 = @S쿼리+CHAR(13)+'               AND    S1.수령사원코드 = A.수령사원코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               AND    S1.본부코드 = A.본부코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               AND    S1.지사코드 = A.지사코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               AND    S1.지점코드 = A.지점코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               AND    S1.센터코드 = A.센터코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               AND    S1.팀코드 = A.팀코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          )'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,A.수수료_'+@S보험사명+'_환수 = ('
        SET @S쿼리 = @S쿼리+CHAR(13)+'               SELECT ISNULL(SUM(수수료_환수),0)'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               FROM   #TMP_보험사별 AS S1'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               WHERE  S1.보험사코드 = '''+@S보험사코드+''''
        SET @S쿼리 = @S쿼리+CHAR(13)+'               AND    S1.수령사원코드 = A.수령사원코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               AND    S1.본부코드 = A.본부코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               AND    S1.지사코드 = A.지사코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               AND    S1.지점코드 = A.지점코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               AND    S1.센터코드 = A.센터코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               AND    S1.팀코드 = A.팀코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          )'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,A.수수료_'+@S보험사명+'_자동차 = ('
        SET @S쿼리 = @S쿼리+CHAR(13)+'               SELECT ISNULL(SUM(수수료_자동차),0)'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               FROM   #TMP_보험사별 AS S1'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               WHERE  S1.보험사코드 = '''+@S보험사코드+''''
        SET @S쿼리 = @S쿼리+CHAR(13)+'               AND    S1.수령사원코드 = A.수령사원코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               AND    S1.본부코드 = A.본부코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               AND    S1.지사코드 = A.지사코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               AND    S1.지점코드 = A.지점코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               AND    S1.센터코드 = A.센터코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               AND    S1.팀코드 = A.팀코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          )'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,A.수수료_'+@S보험사명+'_일반 = ('
        SET @S쿼리 = @S쿼리+CHAR(13)+'               SELECT ISNULL(SUM(수수료_일반),0)'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               FROM   #TMP_보험사별 AS S1'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               WHERE  S1.보험사코드 = '''+@S보험사코드+''''
        SET @S쿼리 = @S쿼리+CHAR(13)+'               AND    S1.수령사원코드 = A.수령사원코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               AND    S1.본부코드 = A.본부코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               AND    S1.지사코드 = A.지사코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               AND    S1.지점코드 = A.지점코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               AND    S1.센터코드 = A.센터코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               AND    S1.팀코드 = A.팀코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          )'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,A.수수료_'+@S보험사명+'_기타 = ('
        SET @S쿼리 = @S쿼리+CHAR(13)+'               SELECT ISNULL(SUM(수수료_기타),0)'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               FROM   #TMP_보험사별 AS S1'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               WHERE  S1.보험사코드 = '''+@S보험사코드+''''
        SET @S쿼리 = @S쿼리+CHAR(13)+'               AND    S1.수령사원코드 = A.수령사원코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               AND    S1.본부코드 = A.본부코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               AND    S1.지사코드 = A.지사코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               AND    S1.지점코드 = A.지점코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               AND    S1.센터코드 = A.센터코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               AND    S1.팀코드 = A.팀코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          )'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,A.수수료_'+@S보험사명+'_합계 = ('
        SET @S쿼리 = @S쿼리+CHAR(13)+'               SELECT ISNULL(SUM(수수료_합계),0)'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               FROM   #TMP_보험사별 AS S1'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               WHERE  S1.보험사코드 = '''+@S보험사코드+''''
        SET @S쿼리 = @S쿼리+CHAR(13)+'               AND    S1.수령사원코드 = A.수령사원코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               AND    S1.본부코드 = A.본부코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               AND    S1.지사코드 = A.지사코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               AND    S1.지점코드 = A.지점코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               AND    S1.센터코드 = A.센터코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'               AND    S1.팀코드 = A.팀코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          )'
        SET @S쿼리 = @S쿼리+CHAR(13)+' FROM     #TMP_결과 AS A'
        EXEC(@S쿼리)

        FETCH NEXT FROM C보험사 INTO @S보험사코드,@S보험사명
    END -- END OF WHILE
    CLOSE C보험사
    DEALLOCATE C보험사
    -- 4. 집계결과 보험사별 데이터 생성 종료 ------------------------

    -- 5. 명칭 반영 시작 --------------------------------------------
    UPDATE  A
    SET     A.수령사원명 = B.사원명
    FROM    #TMP_결과 AS A
    INNER JOIN
            사원마스터 AS B (NOLOCK)
    ON      A.수령사원코드 = B.사원코드

    UPDATE  A
    SET     A.본부명 = B.점포명
    FROM    #TMP_결과 AS A
    INNER JOIN
            점포마스터 AS B (NOLOCK)
    ON      A.본부코드 = B.점포코드

    UPDATE  A
    SET     A.지사명 = B.점포명
    FROM    #TMP_결과 AS A
    INNER JOIN
            점포마스터 AS B (NOLOCK)
    ON      A.지사코드 = B.점포코드

    UPDATE  A
    SET     A.지점명 = B.점포명
    FROM    #TMP_결과 AS A
    INNER JOIN
            점포마스터 AS B (NOLOCK)
    ON      A.지점코드 = B.점포코드

     UPDATE  A
    SET     A.센터명 = B.점포명
    FROM    #TMP_결과 AS A
    INNER JOIN
            점포마스터 AS B (NOLOCK)
    ON      A.센터코드 = B.점포코드

    UPDATE  A
    SET     A.팀명 = B.점포명
    FROM    #TMP_결과 AS A
    INNER JOIN
            점포마스터 AS B (NOLOCK)
    ON      A.팀코드 = B.점포코드
    -- 5. 명칭 반영 종료 --------------------------------------------

    -- 99.최종결과 조회 ---------------------------------------------
    SELECT  *
    FROM    #TMP_결과
    ORDER BY 업적년월,본부명,지사명,지점명,센터명,팀명,수령사원코드
END
