

-- =============================================
-- Author: 임준용
-- Create date: 2020-05-11
-- Description: 수입 보험사별 건별 조회

-- 변경 시 P_Pay_증권번호별수수료집계 참조

-- EXEC P_Pay_증권번호별수수료_보험사별 '202003','ISR101','0000000000',''
-- EXEC P_Pay_증권번호별수수료_보험사별 '202003','ISR205','0000000000',''
-- =============================================
CREATE proc [dbo].[P_Pay_증권번호별수수료_보험사별_백업_20200613]
    @업적년월    VARCHAR(8)  =''
    ,@보험사코드 VARCHAR(15) =''
    ,@점포코드   VARCHAR(15) =''
    ,@증권번호   VARCHAR(30) =''
as 
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @S보험사명    VARCHAR(50)
        ,@S테이블명   VARCHAR(50)
        ,@S쿼리       VARCHAR(MAX)
        ,@S조회칼럼   VARCHAR(MAX)
        ,@S칼럼정보1  VARCHAR(MAX)
        ,@S칼럼정보2  VARCHAR(MAX)
        ,@S칼럼정보3  VARCHAR(MAX)
        ,@S칼럼정보4  VARCHAR(MAX)
        ,@S칼럼정보5  VARCHAR(MAX)

    -- 0.테이블/변수처리 시작 *********************************************
    SET @점포코드 = ISNULL(@점포코드,'')
    SET @증권번호 = ISNULL(@증권번호,'')

    SET @S보험사명 = ''
    SET @S보험사명 = ISNULL((SELECT STR_RELATION5 FROM SY_HRCODE WITH(NOLOCK) WHERE CL_CODE = 'IS01' AND YN_USE = 'T' AND CD_CODE = @보험사코드),'')
    
    SET @S테이블명 = 'Pay_'+@S보험사명

    IF @S보험사명 = ''
    BEGIN
        RAISERROR('보험사를 선택해주세요.',16,-1)
        RETURN
    END

    CREATE TABLE #TMP_결과(
        수령사원코드  VARCHAR(15)
        ,수령사원명   VARCHAR(50)
        ,사업단       VARCHAR(15)
        ,사업단명     VARCHAR(50)
        ,본부         VARCHAR(15)
        ,본부명       VARCHAR(50)
        ,지점         VARCHAR(15)
        ,지점명       VARCHAR(50)
        ,센터         VARCHAR(15)
        ,센터명       VARCHAR(50)
        ,팀           VARCHAR(15)
        ,팀명         VARCHAR(50)
        ,직상점포코드 VARCHAR(15)
    )

    -- DROP TABLE #TMP_사원
    SELECT  A.사원코드,A.사원명,A.사업단,A.사업단명,A.본부,A.본부명
            ,A.지점,A.지점명,A.센터,A.센터명,A.팀,A.팀명
            ,A.직상점포코드
    INTO    #TMP_사원
    FROM    사원마스터_시점별V AS A (NOLOCK)
    WHERE   @업적년월 BETWEEN LEFT(시작년월,6) AND LEFT(종료년월,6) -- 형식:YYYYMMDD
    
    -- DROP TABLE #TMP_사용인
    SELECT  보험사코드,사용인코드,사원코드
    INTO    #TMP_사용인
    FROM    사원_사용인코드 (NOLOCK)
    WHERE   보험사코드 = @보험사코드

    CREATE NONCLUSTERED INDEX [IDX_TMP_사용인_사용인코드] ON #TMP_사용인(사용인코드)
    -- 0.테이블/변수처리 종료 *********************************************

    -- 1.조회할칼럼정보 생성 시작 *****************************************
    SELECT  B.[NAME],B.SYSTEM_TYPE_ID,B.MAX_LENGTH,B.[PRECISION],B.SCALE
    INTO    #TMP_칼럼
    FROM    SYSOBJECTS AS A (NOLOCK)
    INNER JOIN
            SYS.COLUMNS AS B (NOLOCK)
    ON      A.ID = B.OBJECT_ID
    WHERE   A.NAME = @S테이블명

    -- 필요없는 칼럼 제거
    DELETE FROM #TMP_칼럼 WHERE [NAME] IN('계약코드','일련번호','등록자','시스템일자')

    SET @S조회칼럼 = ''
    SET @S칼럼정보1 = ''
    SET @S칼럼정보2 = ''
    SET @S칼럼정보3 = ''
    SET @S칼럼정보4 = ''
    SET @S칼럼정보5 = ''

    DECLARE C칼럼 CURSOR FOR
        SELECT [NAME],SYSTEM_TYPE_ID,MAX_LENGTH,[PRECISION],SCALE FROM #TMP_칼럼
    OPEN C칼럼
    FETCH NEXT FROM C칼럼 INTO @S칼럼정보1,@S칼럼정보2,@S칼럼정보3,@S칼럼정보4,@S칼럼정보5
    WHILE @@FETCH_STATUS = 0
    BEGIN
        SET @S조회칼럼 = @S조회칼럼 + (CASE WHEN @S조회칼럼 = '' THEN @S칼럼정보1 ELSE ','+@S칼럼정보1 END)
        
        SET @S쿼리 = ''
        SET @S쿼리 = CASE @S칼럼정보2 -- 칼럼유형
                        WHEN '56' THEN 'ALTER TABLE #TMP_결과 ADD '+@S칼럼정보1+' INT'
                        WHEN '108' THEN 'ALTER TABLE #TMP_결과 ADD '+@S칼럼정보1+' NUMERIC('+@S칼럼정보4+','+@S칼럼정보5+')'
                        ELSE 'ALTER TABLE #TMP_결과 ADD '+@S칼럼정보1+' VARCHAR('+@S칼럼정보3+')'
                     END

        -- PRINT(@S쿼리)
        EXEC(@S쿼리)

        FETCH NEXT FROM C칼럼 INTO @S칼럼정보1,@S칼럼정보2,@S칼럼정보3,@S칼럼정보4,@S칼럼정보5
    END -- END OF WHILE
    CLOSE C칼럼
    DEALLOCATE C칼럼
    -- 1.조회할칼럼정보 생성 종료 *****************************************

    -- 2.데이터조회 시작 **************************************************
    SET @S쿼리 = ''
    /*
    SET @S쿼리 = @S쿼리 + CHAR(13) + ' INSERT INTO #TMP_결과(수령사원코드,'+@S조회칼럼+')'
    SET @S쿼리 = @S쿼리 + CHAR(13) + ' SELECT   B.사원코드 AS 수령사원코드'
    SET @S쿼리 = @S쿼리 + CHAR(13) + '          ,'+@S조회칼럼
    SET @S쿼리 = @S쿼리 + CHAR(13) + ' FROM     '+@S테이블명+' AS A (NOLOCK)'
    SET @S쿼리 = @S쿼리 + CHAR(13) + ' LEFT OUTER JOIN'
    SET @S쿼리 = @S쿼리 + CHAR(13) + '          #TMP_사용인 AS B'
    SET @S쿼리 = @S쿼리 + CHAR(13) + ' ON       A.수금사원 = B.사용인코드'
    SET @S쿼리 = @S쿼리 + CHAR(13) + ' WHERE    A.업적년월 = '''+@업적년월+''''
    SET @S쿼리 = @S쿼리 + CHAR(13) + ' AND      ISNULL(A.증권번호,'''') LIKE CASE WHEN '''+@증권번호+''' = '''' THEN ''%'' ELSE '''+@증권번호+''' END'
    */
    SET @S쿼리 = @S쿼리 + CHAR(13) + ' INSERT INTO #TMP_결과('+@S조회칼럼+')'
    SET @S쿼리 = @S쿼리 + CHAR(13) + ' SELECT   '+@S조회칼럼
    SET @S쿼리 = @S쿼리 + CHAR(13) + ' FROM     '+@S테이블명+' AS A (NOLOCK)'
    SET @S쿼리 = @S쿼리 + CHAR(13) + ' WHERE    A.업적년월 = '''+@업적년월+''''
    SET @S쿼리 = @S쿼리 + CHAR(13) + ' AND      ISNULL(A.증권번호,'''') LIKE CASE WHEN '''+@증권번호+''' = '''' THEN ''%'' ELSE '''+@증권번호+''' END'
    -- PRINT(@S쿼리)
    EXEC(@S쿼리)

    CREATE NONCLUSTERED INDEX [IDX_수수로보험사_수금사원] ON #TMP_결과(수금사원)
    -- 2.데이터조회 종료 **************************************************

    -- 3.사원정보 시작 *****************************************************
    
    -- 사용인코드 앞 0 제거
    WHILE 1=1 
    BEGIN
        UPDATE #TMP_결과 SET 수금사원 = SUBSTRING(수금사원,2,50) WHERE 수금사원 LIKE '0%'
        IF @@ROWCOUNT = 0 BREAK
    END -- END OF WHILE

    WHILE 1=1 
    BEGIN
        --UPDATE #사용인 SET 등록코드 = SUBSTRING(등록코드,2,50) WHERE 등록코드 LIKE '0%'
        UPDATE #TMP_사용인 SET 사용인코드 = SUBSTRING(사용인코드,2,50) WHERE 사용인코드 LIKE '0%';
        IF @@ROWCOUNT = 0 BREAK
    END -- END OF WHILE

    -- 사용인코드로 매칭
    UPDATE A
    SET     A.수령사원코드 = B.사원코드
    FROM    #TMP_결과 AS A
    INNER JOIN
            #TMP_사용인 AS B
    ON      A.수금사원 = B.사용인코드

    -- 수령사원코드가 없는 증권번호 매칭 작업
    UPDATE  A 
    SET     A.수령사원코드 = B.사원코드
    FROM    #TMP_결과 AS A
    INNER JOIN
            증번관리_NEW AS B (NOLOCK)
    ON      A.증권번호 = B.증권번호
    AND     B.보험사코드 = @보험사코드
    WHERE   ISNULL(A.수령사원코드,'') = ''

    -- 코드설정
    UPDATE  A 
    SET     A.사업단 = ISNULL(B.사업단,'') --본부코드
            ,A.본부 = ISNULL(B.본부,'')   --지사코드
            ,A.지점 = ISNULL(B.지점,'')
            ,A.센터 = ISNULL(B.센터,'')
            ,A.팀   = ISNULL(B.팀,'')
            ,A.직상점포코드   = ISNULL(B.직상점포코드,'')
    FROM    #TMP_결과 AS A
    INNER JOIN
            #TMP_사원 AS B (NOLOCK)
    ON      A.수령사원코드 = B.사원코드

    -- 메가본사 설정
    UPDATE  #TMP_결과
    SET     사업단 = '0000000005'
            ,직상점포코드 = '0000000000'
    WHERE   ISNULL(사업단,'') = ''

    -- 명설정,직상점포코드설정
    UPDATE  A 
    SET     A.수령사원명 = ISNULL(B.사원명,'')
            ,A.사업단명 = ISNULL(B.사업단명,'')
            ,A.본부명 = ISNULL(B.본부명,'')
            ,A.지점명 = ISNULL(B.지점명,'')
            ,A.센터명 = ISNULL(B.센터명,'')
            ,A.팀명 = ISNULL(B.팀명,'')
    FROM    #TMP_결과 AS A
    INNER JOIN
            #TMP_사원 AS B (NOLOCK)
    ON      A.수령사원코드 = B.사원코드
    -- 3.사원정보 종료 *****************************************************

    -- 98.최종결과 시작 ****************************************************
    SELECT  A.*
    FROM    #TMP_결과 AS A
    INNER JOIN
            -- DBO.F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) AS B
            DBO.F_ORG_TopDown(@점포코드) AS B
    ON      A.직상점포코드 = B.점포코드
    -- 98.최종결과 종료 ****************************************************

    -- 99.자원정리 시작 ****************************************************
    DROP TABLE #TMP_결과
    DROP TABLE #TMP_사용인
    DROP TABLE #TMP_사원
    DROP TABLE #TMP_칼럼
    -- 99.자원정리 종료 ****************************************************
END
