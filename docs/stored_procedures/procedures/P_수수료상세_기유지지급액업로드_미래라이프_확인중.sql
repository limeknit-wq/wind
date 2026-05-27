
-- P_수수료상세_기유지지급액업로드_미래라이프_확인중 '202312','0000000008','M611652'

-- select * from 수수료기유지지급액업로드_미래라이프 where 수수료구분 <> '기본수수료'

CREATE proc [dbo].[P_수수료상세_기유지지급액업로드_미래라이프_확인중]
    @마감일자 varchar(10)='',
    @본부코드 varchar(15)='',
    @등록자	varchar(20)=''
AS
BEGIN
    SET NOCOUNT ON

	--삭제
	-- 2021.04.30 수수료상세_사원 테이블 삭제는 통합 SP에서 처리함
    --DELETE FROM 수수료상세_사원 WHERE 업적년월 = LEFT(@마감일자,6) AND 본부코드 = @본부코드 AND 비고 = 'EXCEL';

    DECLARE
        @S기본수수료명    VARCHAR(30)
        ,@S수수료기준항목 VARCHAR(50)
        ,@S수수료매칭항목 VARCHAR(50)
        ,@S쿼리           VARCHAR(MAX)

    DECLARE C기본수수료명 CURSOR FOR
        SELECT '지사장' AS 수수료명
        UNION ALL SELECT '이사'
        UNION ALL SELECT '본부장'
        UNION ALL SELECT '지점장A'
        UNION ALL SELECT '지점장'
        UNION ALL SELECT '팀장A'
        UNION ALL SELECT '팀장'

    DECLARE C기본수수료명_기타 CURSOR FOR
        SELECT '지사장' AS 수수료명
        UNION ALL SELECT '이사'
        UNION ALL SELECT '본부장'
        UNION ALL SELECT '지점장A'
        UNION ALL SELECT '지점장'
        UNION ALL SELECT '팀장A'
        UNION ALL SELECT '팀장'

    DECLARE C추가수수료명_기본 CURSOR FOR
        SELECT  수수료기준항목,수수료매칭항목
        FROM    수수료기유지지급액업로드_추가수수료항목관리_미래라이프 (NOLOCK)
        WHERE   업적년월 = LEFT(@마감일자,6)
        AND     본부코드 = @본부코드
        AND     사용여부 = 'Y'
        ORDER BY SEQ
    
    DECLARE C추가수수료명_기타 CURSOR FOR
        SELECT  수수료기준항목,수수료매칭항목
        FROM    수수료기유지지급액업로드_추가수수료항목관리_미래라이프 (NOLOCK)
        WHERE   업적년월 = LEFT(@마감일자,6)
        AND     본부코드 = @본부코드
        AND     사용여부 = 'Y'
        ORDER BY SEQ


    CREATE TABLE #TMP_수수료_기본(
        구분            VARCHAR(30)
        ,마감월         VARCHAR(10)
        ,사원코드       VARCHAR(15)
        ,보험사코드     VARCHAR(15)
        ,증권번호       VARCHAR(50)
        ,계약일자       VARCHAR(10)
        ,상품명         VARCHAR(300)
        ,보험료         NUMERIC(18,0)
        ,환산보험료     NUMERIC(18,0)
        ,지급회차       INT
        ,수수료         NUMERIC(18,0)
        ,수령사원코드   VARCHAR(15)
        ,계약자명       VARCHAR(100)
        ,상품종류       VARCHAR(50)
        ,적립구분       VARCHAR(50)
    )

    CREATE TABLE #TMP_수수료_기타(
        구분            VARCHAR(30)
        ,수수료명       VARCHAR(100)
        ,마감월         VARCHAR(10)
        ,사원코드       VARCHAR(15)
        ,보험사코드     VARCHAR(15)
        ,증권번호       VARCHAR(50)
        ,계약일자       VARCHAR(10)
        ,상품명         VARCHAR(300)
        ,보험료         NUMERIC(18,0)
        ,환산보험료     NUMERIC(18,0)
        ,지급회차       INT
        ,수수료         NUMERIC(18,0)
        ,수령사원코드   VARCHAR(15)
        ,계약자명       VARCHAR(100)
        ,상품종류       VARCHAR(50)
        ,적립구분       VARCHAR(50)
    )

    -- 기본수수료 시작 **********************************************************
    -- FC 수수료 기초 시작 -------------------------------------------------------------
    INSERT INTO #TMP_수수료_기본(
        구분
        ,마감월
        ,사원코드
        ,보험사코드,증권번호,계약일자,상품명,보험료,환산보험료,지급회차
        ,수수료
        ,수령사원코드
        ,계약자명
        ,상품종류
        ,적립구분
    )
    SELECT  '수금사원' AS 구분
            ,마감월
            ,수금사원코드 AS 사원코드
            ,보험사코드,증권번호,계약일자,상품명,보험료,환산보험료,지급회차
            ,지급수수료 AS 수수료
            ,수금사원코드 AS 수령사원코드
            ,ISNULL(계약자명,'') AS 계약자명
            ,ISNULL(상품종류,'') AS 상품종류
            ,ISNULL(사업단장코드,'') AS 적립구분
    FROM    수수료기유지지급액업로드_미래라이프 AS A (NOLOCK)
    WHERE   마감월 = LEFT(@마감일자,6)
    AND     ISNULL(A.수금사원코드,'') <> ''
    AND     수수료구분 = '기본수수료'
    AND     EXISTS (SELECT 'X' FROM 사원마스터V B (NOLOCK) WHERE B.사원코드 = A.등록자 AND B.사업단 = @본부코드)
    -- FC 수수료 기초 종료 -------------------------------------------------------------

    -- 관리자별 수수료 기초 시작 -------------------------------------------------------
    SET @S기본수수료명 = ''

    OPEN C기본수수료명
    FETCH NEXT FROM C기본수수료명 INTO @S기본수수료명
    WHILE @@FETCH_STATUS = 0
    BEGIN
        SET @S쿼리 = ''
        SET @S쿼리 = @S쿼리+CHAR(13)+' INSERT INTO #TMP_수수료_기본('
        SET @S쿼리 = @S쿼리+CHAR(13)+'      구분'
        SET @S쿼리 = @S쿼리+CHAR(13)+'      ,마감월'
        SET @S쿼리 = @S쿼리+CHAR(13)+'      ,사원코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'      ,보험사코드,증권번호,계약일자,상품명,보험료,환산보험료,지급회차'
        SET @S쿼리 = @S쿼리+CHAR(13)+'      ,수수료'
        SET @S쿼리 = @S쿼리+CHAR(13)+'      ,수령사원코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'      ,계약자명'
        SET @S쿼리 = @S쿼리+CHAR(13)+'      ,상품종류'
        SET @S쿼리 = @S쿼리+CHAR(13)+'      ,적립구분'
        SET @S쿼리 = @S쿼리+CHAR(13)+' )'
        SET @S쿼리 = @S쿼리+CHAR(13)+' SELECT   '''+@S기본수수료명+''' AS 구분'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,마감월'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,'+@S기본수수료명+'코드 AS 사원코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,보험사코드,증권번호,계약일자,상품명,보험료,환산보험료,지급회차'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,'+@S기본수수료명+'수수료 AS 수수료'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,수금사원코드 AS 수령사원코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,ISNULL(계약자명,'''') AS 계약자명'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,ISNULL(상품종류,'''') AS 상품종류'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,ISNULL(사업단장코드,'''') AS 적립구분'
        SET @S쿼리 = @S쿼리+CHAR(13)+' FROM    수수료기유지지급액업로드_미래라이프 AS A (NOLOCK)'
        SET @S쿼리 = @S쿼리+CHAR(13)+' WHERE   마감월 = LEFT('''+@마감일자+''',6)'
        SET @S쿼리 = @S쿼리+CHAR(13)+' AND     ISNULL(A.수금사원코드,'''') <> '''''
        SET @S쿼리 = @S쿼리+CHAR(13)+' AND     수수료구분 = ''기본수수료'''
        SET @S쿼리 = @S쿼리+CHAR(13)+' AND     EXISTS (SELECT ''X'' FROM 사원마스터V B (NOLOCK) WHERE B.사원코드 = A.등록자 AND B.사업단 = '+@본부코드+')'
        SET @S쿼리 = @S쿼리+CHAR(13)+' AND     ISNULL(A.'+@S기본수수료명+'코드,'''') <> '''''
        
        -- PRINT '-------------------------' PRINT @S쿼리
        EXEC(@S쿼리)

        FETCH NEXT FROM C기본수수료명 INTO @S기본수수료명
    END
    CLOSE C기본수수료명
    -- DEALLOCATE C기본수수료명
    -- 관리자별 수수료 기초 종료 -------------------------------------------------------

    
    DELETE FROM 수수료상세_사원_테스트 WHERE 업적년월 = LEFT(@마감일자,6)




    -- FC 수수료 반영 시작 -------------------------------------------------------------
    INSERT INTO 수수료상세_사원_테스트(
        업적년월,사원코드,본부코드,지사코드,지점코드,센터코드,팀코드,수수료명,제휴사,증권번호,회차,수수료구분,지급구분,수수료집계구분,상품명,납입보험료,환산보험료
        ,지급율,지급액,마감구분,수금사원코드,수수료구분명,비고,등록자,계약자,상품종류,계약일자,적립구분
    )
    SELECT  LEFT(@마감일자,6) AS 업적년월
            ,B.사원코드
            
            ,@본부코드  --※조직변경한 사람이 존재함으로 본부코드 고정
            ,ISNULL(B.본부,'') AS 지사코드
            ,ISNULL(B.지점,'') AS 지점코드
            ,ISNULL(B.센터,'') AS 센터코드
            ,ISNULL(B.팀,'')	  AS 팀코드

            ,CASE WHEN (A.수수료 > 0) 
                THEN CASE WHEN (A.마감월 = LEFT(A.계약일자,6) AND A.지급회차 <= 1) THEN '모집수수료' ELSE '계약관리수수료' END
                ELSE '환수수수료' 
            END AS 수수료명
            ,A.보험사코드 AS 제휴사
            ,A.증권번호,A.지급회차
            ,'FC' AS 수수료구분
            ,CASE WHEN (A.수수료 > 0) THEN '지급' ELSE '환수' END AS 지급구분
            ,'환산'+CONVERT(VARCHAR(20),ROW_NUMBER() OVER(ORDER BY A.보험사코드)) AS 수수료집계구분
            ,A.상품명,보험료 AS 납입보험료
            ,환산보험료 AS 환산보험료
            ,0 AS 지급율
            ,A.수수료
            ,'Y' AS 마감구분
            ,A.수령사원코드
            ,'' AS 수수료구분
            ,'EXCEL' AS 비고
            ,@등록자 AS 등록자
            ,A.계약자명, A.상품종류, A.계약일자
            --,CASE WHEN @본부코드 = '0000000008' THEN 적립구분 ELSE '' END
            ,CASE WHEN @본부코드 = '0000000008' THEN '적립대상' ELSE '' END -- 2022.02.07 손혜진 수정: 집계에서 적립대상 걸러지므로 일괄 적립대상 처리
    FROM    #TMP_수수료_기본 AS A
    INNER JOIN
            사원마스터V AS B (NOLOCK)
    ON      A.사원코드 = B.사원코드
    AND     B.사업단 = @본부코드
    WHERE   마감월 = LEFT(@마감일자,6)
    AND     A.수수료 <> 0
    AND     A.구분 = '수금사원'
    -- FC 수수료 반영 종료 -------------------------------------------------------------

    -- 관리자별 수수료 반영 시작 -------------------------------------------------------
    SET @S기본수수료명 = ''

    OPEN C기본수수료명
    FETCH NEXT FROM C기본수수료명 INTO @S기본수수료명
    WHILE @@FETCH_STATUS = 0
    BEGIN
        SET @S쿼리 = ''
        SET @S쿼리 = @S쿼리+CHAR(13)+' INSERT INTO 수수료상세_사원_테스트('
        SET @S쿼리 = @S쿼리+CHAR(13)+'      업적년월,사원코드,본부코드,지사코드,지점코드,센터코드,팀코드,수수료명,제휴사,증권번호,회차,수수료구분,지급구분,수수료집계구분,상품명,납입보험료,환산보험료'
        SET @S쿼리 = @S쿼리+CHAR(13)+'      ,지급율,지급액,마감구분,수금사원코드,수수료구분명,비고,등록자, 계약자, 상품종류, 계약일자,적립구분'
        SET @S쿼리 = @S쿼리+CHAR(13)+' )'
        SET @S쿼리 = @S쿼리+CHAR(13)+' SELECT   LEFT('''+@마감일자+''',6) AS 업적년월'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,A.사원코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,'''+@본부코드+''' AS 본부코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,ISNULL(B.본부,'''') AS 지사코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,ISNULL(B.지점,'''') AS 지점코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,ISNULL(B.센터,'''') AS 센터코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,ISNULL(B.팀,'''') AS 팀코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,CASE WHEN (A.수수료 > 0) THEN '''+@S기본수수료명+'수수료'' ELSE '''+@S기본수수료명+'환수수수료'' END AS 수수료명'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,A.보험사코드 AS 제휴사'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,A.증권번호,A.지급회차'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,'''+@S기본수수료명+''' AS 수수료구분'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,CASE WHEN (A.수수료 > 0) THEN ''지급'' ELSE ''환수'' END AS 지급구분'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,''환산''+CONVERT(VARCHAR(20),ROW_NUMBER() OVER(ORDER BY A.보험사코드)) AS 수수료집계구분'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,A.상품명'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,보험료 AS 납입보험료'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,환산보험료 AS 환산보험료'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,0 AS 지급율'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,A.수수료'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,''Y'' AS 마감구분'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,A.수령사원코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,'''' AS 수수료구분'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,''EXCEL'' AS 비고'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,'''+@등록자+''' AS 등록자'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,A.계약자명, A.상품종류, A.계약일자'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,CASE WHEN '''+@본부코드+''' = ''0000000008'' THEN ''적립대상'' ELSE '''' END'
        SET @S쿼리 = @S쿼리+CHAR(13)+' FROM     #TMP_수수료_기본 AS A'
        SET @S쿼리 = @S쿼리+CHAR(13)+' INNER JOIN'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          사원마스터V AS B (NOLOCK)'
        SET @S쿼리 = @S쿼리+CHAR(13)+' ON       A.사원코드 = B.사원코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+' AND      B.사업단 = '''+@본부코드+''''
        SET @S쿼리 = @S쿼리+CHAR(13)+' WHERE    A.마감월 = LEFT('''+@마감일자+''',6)'
        SET @S쿼리 = @S쿼리+CHAR(13)+' AND      ISNULL(A.사원코드,'''') <> '''''
        SET @S쿼리 = @S쿼리+CHAR(13)+' AND      ISNULL(A.수수료,0) <> 0'
        SET @S쿼리 = @S쿼리+CHAR(13)+' AND      A.구분 = '''+@S기본수수료명+''''
        
        -- PRINT '-------------------------' PRINT @S쿼리
        EXEC(@S쿼리)

        FETCH NEXT FROM C기본수수료명 INTO @S기본수수료명
    END
    CLOSE C기본수수료명
    DEALLOCATE C기본수수료명
    -- 관리자별 수수료 반영 종료 -------------------------------------------------------

    -- 추가 수수료 반영 시작 -----------------------------------------------------------
    SET @S수수료기준항목 = ''
    SET @S수수료매칭항목 = ''

    OPEN C추가수수료명_기본
    FETCH NEXT FROM C추가수수료명_기본 INTO @S수수료기준항목,@S수수료매칭항목
    WHILE @@FETCH_STATUS = 0
    BEGIN
        SET @S쿼리 = ''
        SET @S쿼리 = @S쿼리+CHAR(13)+' INSERT INTO #TMP_수수료_기본('
        SET @S쿼리 = @S쿼리+CHAR(13)+'      구분'
        SET @S쿼리 = @S쿼리+CHAR(13)+'      ,마감월'
        SET @S쿼리 = @S쿼리+CHAR(13)+'      ,사원코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'      ,보험사코드,증권번호,계약일자,상품명,보험료,환산보험료,지급회차'
        SET @S쿼리 = @S쿼리+CHAR(13)+'      ,수수료'
        SET @S쿼리 = @S쿼리+CHAR(13)+'      ,수령사원코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'      ,계약자명'
        SET @S쿼리 = @S쿼리+CHAR(13)+'      ,상품종류'
        SET @S쿼리 = @S쿼리+CHAR(13)+'      ,적립구분'
        SET @S쿼리 = @S쿼리+CHAR(13)+' )'
        SET @S쿼리 = @S쿼리+CHAR(13)+' SELECT   '''+@S수수료기준항목+''' AS 구분'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,마감월'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,'+REPLACE(@S수수료기준항목,'추가수수료','추가수수료코드')+' AS 사원코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,보험사코드,증권번호,계약일자,상품명,보험료,환산보험료,지급회차'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,'+@S수수료기준항목+' AS 수수료'
        -- SET @S쿼리 = @S쿼리+CHAR(13)+'          ,'+REPLACE(@S수수료기준항목,'추가수수료','추가수수료코드')+' AS 수령사원코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,수금사원코드 AS 수령사원코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,ISNULL(계약자명,'''') AS 계약자명'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,ISNULL(상품종류,'''') AS 상품종류'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,ISNULL(사업단장코드,'''') AS 적립구분'
        SET @S쿼리 = @S쿼리+CHAR(13)+' FROM    수수료기유지지급액업로드_미래라이프 AS A (NOLOCK)'
        SET @S쿼리 = @S쿼리+CHAR(13)+' WHERE   마감월 = LEFT('''+@마감일자+''',6)'
        SET @S쿼리 = @S쿼리+CHAR(13)+' AND     ISNULL(A.수금사원코드,'''') <> '''''
        SET @S쿼리 = @S쿼리+CHAR(13)+' AND     수수료구분 = ''기본수수료'''
        SET @S쿼리 = @S쿼리+CHAR(13)+' AND     EXISTS (SELECT ''X'' FROM 사원마스터V B (NOLOCK) WHERE B.사원코드 = A.등록자 AND B.사업단 = '+@본부코드+')'
        SET @S쿼리 = @S쿼리+CHAR(13)+' AND     ISNULL(A.'+REPLACE(@S수수료기준항목,'추가수수료','추가수수료코드')+','''') <> '''''
        
        
        -- PRINT '-------------------------' PRINT @S쿼리
        EXEC(@S쿼리)

        FETCH NEXT FROM C추가수수료명_기본 INTO @S수수료기준항목,@S수수료매칭항목
    END
    CLOSE C추가수수료명_기본
    -- DEALLOCATE C추가수수료명_기본

    SET @S수수료기준항목 = ''
    SET @S수수료매칭항목 = ''

    OPEN C추가수수료명_기본
    FETCH NEXT FROM C추가수수료명_기본 INTO @S수수료기준항목,@S수수료매칭항목
    WHILE @@FETCH_STATUS = 0
    BEGIN
        SET @S쿼리 = ''
        SET @S쿼리 = @S쿼리+CHAR(13)+' INSERT INTO 수수료상세_사원_테스트('
        SET @S쿼리 = @S쿼리+CHAR(13)+'      업적년월,사원코드,본부코드,지사코드,지점코드,센터코드,팀코드,수수료명,제휴사,증권번호,회차,수수료구분,지급구분,수수료집계구분,상품명,납입보험료,환산보험료'
        SET @S쿼리 = @S쿼리+CHAR(13)+'      ,지급율,지급액,마감구분,수금사원코드,수수료구분명,비고,등록자, 계약자, 상품종류, 계약일자,적립구분'
        SET @S쿼리 = @S쿼리+CHAR(13)+' )'
        SET @S쿼리 = @S쿼리+CHAR(13)+' SELECT   LEFT('''+@마감일자+''',6) AS 업적년월'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,A.사원코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,'''+@본부코드+''' AS 본부코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,ISNULL(B.본부,'''') AS 지사코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,ISNULL(B.지점,'''') AS 지점코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,ISNULL(B.센터,'''') AS 센터코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,ISNULL(B.팀,'''') AS 팀코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,CASE WHEN (A.수수료 > 0) THEN '''+@S수수료매칭항목+''' ELSE '''+@S수수료매칭항목+'환수'' END AS 수수료명'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,A.보험사코드 AS 제휴사'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,A.증권번호,A.지급회차'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,''기타지급'' AS 수수료구분'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,CASE WHEN (A.수수료 > 0) THEN ''지급'' ELSE ''환수'' END AS 지급구분'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,''환산''+CONVERT(VARCHAR(20),ROW_NUMBER() OVER(ORDER BY A.보험사코드)) AS 수수료집계구분'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,A.상품명'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,보험료 AS 납입보험료'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,환산보험료 AS 환산보험료'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,0 AS 지급율'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,A.수수료'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,''Y'' AS 마감구분'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,A.수령사원코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,'''' AS 수수료구분'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,''EXCEL'' AS 비고'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,'''+@등록자+''' AS 등록자'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,A.계약자명, A.상품종류, A.계약일자'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,CASE WHEN '''+@본부코드+''' = ''0000000008'' THEN ''적립대상'' ELSE '''' END'
        SET @S쿼리 = @S쿼리+CHAR(13)+' FROM     #TMP_수수료_기본 AS A'
        SET @S쿼리 = @S쿼리+CHAR(13)+' INNER JOIN'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          사원마스터V AS B (NOLOCK)'
        SET @S쿼리 = @S쿼리+CHAR(13)+' ON       A.사원코드 = B.사원코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+' AND      B.사업단 = '''+@본부코드+''''
        SET @S쿼리 = @S쿼리+CHAR(13)+' WHERE    A.마감월 = LEFT('''+@마감일자+''',6)'
        SET @S쿼리 = @S쿼리+CHAR(13)+' AND      ISNULL(A.사원코드,'''') <> '''''
        SET @S쿼리 = @S쿼리+CHAR(13)+' AND      ISNULL(A.수수료,0) <> 0'
        SET @S쿼리 = @S쿼리+CHAR(13)+' AND      A.구분 = '''+@S수수료기준항목+''''
        
        -- PRINT '-------------------------' PRINT @S쿼리
        EXEC(@S쿼리)

        FETCH NEXT FROM C추가수수료명_기본 INTO @S수수료기준항목,@S수수료매칭항목
    END
    CLOSE C추가수수료명_기본
    DEALLOCATE C추가수수료명_기본
    -- 추가 수수료 반영 종료 -----------------------------------------------------------
    -- 기본수수료 종료 **********************************************************


    -- 기타수수료 시작 **********************************************************
    OPEN C추가수수료명_기타
    CLOSE C추가수수료명_기타
    DEALLOCATE C추가수수료명_기타

        -- FC 수수료 기초 시작 -------------------------------------------------------------
    INSERT INTO #TMP_수수료_기타(
        구분
        ,수수료명
        ,마감월
        ,사원코드
        ,보험사코드,증권번호,계약일자,상품명,보험료,환산보험료,지급회차
        ,수수료
        ,수령사원코드
        ,계약자명
        ,상품종류
        ,적립구분
    )
    SELECT  '수금사원' AS 구분
            ,수수료명
            ,마감월
            ,수금사원코드 AS 사원코드
            ,보험사코드,증권번호,계약일자,상품명,보험료,환산보험료,지급회차
            ,지급수수료 AS 수수료
            ,수금사원코드 AS 수령사원코드
            ,ISNULL(계약자명,'') AS 계약자명
            ,ISNULL(상품종류,'') AS 상품종류
            ,ISNULL(사업단장코드,'') AS 적립구분
    FROM    수수료기유지지급액업로드_미래라이프 AS A (NOLOCK)
    WHERE   마감월 = LEFT(@마감일자,6)
    AND     ISNULL(A.수금사원코드,'') <> ''
    AND     수수료구분 = '기타수수료'
    AND     EXISTS (SELECT 'X' FROM 사원마스터V B (NOLOCK) WHERE B.사원코드 = A.등록자 AND B.사업단 = @본부코드)
    -- FC 수수료 기초 종료 -------------------------------------------------------------

    -- 관리자별 수수료 기초 시작 -------------------------------------------------------
    SET @S기본수수료명 = ''

    OPEN C기본수수료명_기타
    FETCH NEXT FROM C기본수수료명_기타 INTO @S기본수수료명
    WHILE @@FETCH_STATUS = 0
    BEGIN
        SET @S쿼리 = ''
        SET @S쿼리 = @S쿼리+CHAR(13)+' INSERT INTO #TMP_수수료_기타('
        SET @S쿼리 = @S쿼리+CHAR(13)+'      구분'
        SET @S쿼리 = @S쿼리+CHAR(13)+'      ,마감월'
        SET @S쿼리 = @S쿼리+CHAR(13)+'      ,수수료명'
        SET @S쿼리 = @S쿼리+CHAR(13)+'      ,사원코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'      ,보험사코드,증권번호,계약일자,상품명,보험료,환산보험료,지급회차'
        SET @S쿼리 = @S쿼리+CHAR(13)+'      ,수수료'
        SET @S쿼리 = @S쿼리+CHAR(13)+'      ,수령사원코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'      ,계약자명'
        SET @S쿼리 = @S쿼리+CHAR(13)+'      ,상품종류'
        SET @S쿼리 = @S쿼리+CHAR(13)+'      ,적립구분'
        SET @S쿼리 = @S쿼리+CHAR(13)+' )'
        SET @S쿼리 = @S쿼리+CHAR(13)+' SELECT   '''+@S기본수수료명+''' AS 구분'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,마감월'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,수수료명'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,'+@S기본수수료명+'코드 AS 사원코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,보험사코드,증권번호,계약일자,상품명,보험료,환산보험료,지급회차'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,'+@S기본수수료명+'수수료 AS 수수료'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,수금사원코드 AS 수령사원코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,ISNULL(계약자명,'''') AS 계약자명'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,ISNULL(상품종류,'''') AS 상품종류'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,ISNULL(사업단장코드,'''') AS 적립구분'
        SET @S쿼리 = @S쿼리+CHAR(13)+' FROM    수수료기유지지급액업로드_미래라이프 AS A (NOLOCK)'
        SET @S쿼리 = @S쿼리+CHAR(13)+' WHERE   마감월 = LEFT('''+@마감일자+''',6)'
        SET @S쿼리 = @S쿼리+CHAR(13)+' AND     ISNULL(A.수금사원코드,'''') <> '''''
        SET @S쿼리 = @S쿼리+CHAR(13)+' AND     수수료구분 = ''기타수수료'''
        SET @S쿼리 = @S쿼리+CHAR(13)+' AND     EXISTS (SELECT ''X'' FROM 사원마스터V B (NOLOCK) WHERE B.사원코드 = A.등록자 AND B.사업단 = '+@본부코드+')'
        SET @S쿼리 = @S쿼리+CHAR(13)+' AND     ISNULL(A.'+@S기본수수료명+'코드,'''') <> '''''
        
        -- PRINT '-------------------------' PRINT @S쿼리
        EXEC(@S쿼리)

        FETCH NEXT FROM C기본수수료명_기타 INTO @S기본수수료명
    END
    CLOSE C기본수수료명_기타
    -- DEALLOCATE C기본수수료명_기타
    -- 관리자별 수수료 기초 종료 -------------------------------------------------------
    
    -- FC 수수료 반영 시작 -------------------------------------------------------------
    INSERT INTO 수수료상세_사원_테스트(
        업적년월,사원코드,본부코드,지사코드,지점코드,센터코드,팀코드,수수료명,제휴사,증권번호,회차,수수료구분,지급구분,수수료집계구분,상품명,납입보험료,환산보험료
        ,지급율,지급액,마감구분,수금사원코드,수수료구분명,비고,등록자,계약자,상품종류,계약일자,적립구분
    )
    SELECT  LEFT(@마감일자,6) AS 업적년월
            ,B.사원코드
            
            ,@본부코드  --※조직변경한 사람이 존재함으로 본부코드 고정
            ,ISNULL(B.본부,'') AS 지사코드
            ,ISNULL(B.지점,'') AS 지점코드
            ,ISNULL(B.센터,'') AS 센터코드
            ,ISNULL(B.팀,'')	  AS 팀코드

            ,CASE WHEN (A.수수료 > 0) 
                THEN CASE WHEN (A.마감월 = LEFT(A.계약일자,6) AND A.지급회차 <= 1) THEN 수수료명 ELSE 수수료명 END
                ELSE 수수료명+'환수' 
            END AS 수수료명
            ,A.보험사코드 AS 제휴사
            ,A.증권번호,A.지급회차
            ,'기타지급' AS 수수료구분
            ,CASE WHEN (A.수수료 > 0) THEN '지급' ELSE '환수' END AS 지급구분
            ,'환산'+CONVERT(VARCHAR(20),ROW_NUMBER() OVER(ORDER BY A.보험사코드)) AS 수수료집계구분
            ,A.상품명,보험료 AS 납입보험료
            ,환산보험료 AS 환산보험료
            ,0 AS 지급율
            ,A.수수료
            ,'Y' AS 마감구분
            ,A.수령사원코드
            ,'' AS 수수료구분
            ,'EXCEL' AS 비고
            ,@등록자 AS 등록자
            ,A.계약자명, A.상품종류, A.계약일자
            --,CASE WHEN @본부코드 = '0000000008' THEN 적립구분 ELSE '' END
            ,CASE WHEN @본부코드 = '0000000008' THEN '적립대상' ELSE '' END -- 2022.02.07 손혜진 수정: 집계에서 적립대상 걸러지므로 일괄 적립대상 처리
    FROM    #TMP_수수료_기타 AS A
    INNER JOIN
            사원마스터V AS B (NOLOCK)
    ON      A.사원코드 = B.사원코드
    AND     B.사업단 = @본부코드
    WHERE   마감월 = LEFT(@마감일자,6)
    AND     A.수수료 <> 0
    AND     A.구분 = '수금사원'
    -- FC 수수료 반영 종료 -------------------------------------------------------------

    -- 관리자별 수수료 반영 시작 -------------------------------------------------------
    SET @S기본수수료명 = ''

    OPEN C기본수수료명_기타
    FETCH NEXT FROM C기본수수료명_기타 INTO @S기본수수료명
    WHILE @@FETCH_STATUS = 0
    BEGIN
        SET @S쿼리 = ''
        SET @S쿼리 = @S쿼리+CHAR(13)+' INSERT INTO 수수료상세_사원_테스트('
        SET @S쿼리 = @S쿼리+CHAR(13)+'      업적년월,사원코드,본부코드,지사코드,지점코드,센터코드,팀코드,수수료명,제휴사,증권번호,회차,수수료구분,지급구분,수수료집계구분,상품명,납입보험료,환산보험료'
        SET @S쿼리 = @S쿼리+CHAR(13)+'      ,지급율,지급액,마감구분,수금사원코드,수수료구분명,비고,등록자, 계약자, 상품종류, 계약일자,적립구분'
        SET @S쿼리 = @S쿼리+CHAR(13)+' )'
        SET @S쿼리 = @S쿼리+CHAR(13)+' SELECT   LEFT('''+@마감일자+''',6) AS 업적년월'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,A.사원코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,'''+@본부코드+''' AS 본부코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,ISNULL(B.본부,'''') AS 지사코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,ISNULL(B.지점,'''') AS 지점코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,ISNULL(B.센터,'''') AS 센터코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,ISNULL(B.팀,'''') AS 팀코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,CASE WHEN (A.수수료 > 0) THEN ISNULL(수수료명,'''') ELSE ISNULL(수수료명,'''')+''환수'' END AS 수수료명'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,A.보험사코드 AS 제휴사'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,A.증권번호,A.지급회차'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,''기타지급'' AS 수수료구분'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,CASE WHEN (A.수수료 > 0) THEN ''지급'' ELSE ''환수'' END AS 지급구분'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,''환산''+CONVERT(VARCHAR(20),ROW_NUMBER() OVER(ORDER BY A.보험사코드)) AS 수수료집계구분'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,A.상품명'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,보험료 AS 납입보험료'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,환산보험료 AS 환산보험료'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,0 AS 지급율'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,A.수수료'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,''Y'' AS 마감구분'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,A.수령사원코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,'''' AS 수수료구분'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,''EXCEL'' AS 비고'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,'''+@등록자+''' AS 등록자'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,A.계약자명, A.상품종류, A.계약일자'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,CASE WHEN '''+@본부코드+''' = ''0000000008'' THEN ''적립대상'' ELSE '''' END'
        SET @S쿼리 = @S쿼리+CHAR(13)+' FROM     #TMP_수수료_기타 AS A'
        SET @S쿼리 = @S쿼리+CHAR(13)+' INNER JOIN'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          사원마스터V AS B (NOLOCK)'
        SET @S쿼리 = @S쿼리+CHAR(13)+' ON       A.사원코드 = B.사원코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+' AND      B.사업단 = '''+@본부코드+''''
        SET @S쿼리 = @S쿼리+CHAR(13)+' WHERE    A.마감월 = LEFT('''+@마감일자+''',6)'
        SET @S쿼리 = @S쿼리+CHAR(13)+' AND      ISNULL(A.사원코드,'''') <> '''''
        SET @S쿼리 = @S쿼리+CHAR(13)+' AND      ISNULL(A.수수료,0) <> 0'
        SET @S쿼리 = @S쿼리+CHAR(13)+' AND      A.구분 = '''+@S기본수수료명+''''
        
        -- PRINT '-------------------------' PRINT @S쿼리
        EXEC(@S쿼리)

        FETCH NEXT FROM C기본수수료명_기타 INTO @S기본수수료명
    END
    CLOSE C기본수수료명_기타
    DEALLOCATE C기본수수료명_기타
    -- 관리자별 수수료 반영 종료 -------------------------------------------------------






    /*
    -- 추가 수수료 반영 시작 -----------------------------------------------------------
    SET @S수수료기준항목 = ''
    SET @S수수료매칭항목 = ''

    OPEN C추가수수료명_기타
    FETCH NEXT FROM C추가수수료명_기타 INTO @S수수료기준항목,@S수수료매칭항목
    WHILE @@FETCH_STATUS = 0
    BEGIN
        SET @S쿼리 = ''
        SET @S쿼리 = @S쿼리+CHAR(13)+' INSERT INTO #TMP_수수료_추가('
        SET @S쿼리 = @S쿼리+CHAR(13)+'      구분'
        SET @S쿼리 = @S쿼리+CHAR(13)+'      ,마감월'
        SET @S쿼리 = @S쿼리+CHAR(13)+'      ,사원코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'      ,보험사코드,증권번호,계약일자,상품명,보험료,환산보험료,지급회차'
        SET @S쿼리 = @S쿼리+CHAR(13)+'      ,수수료'
        SET @S쿼리 = @S쿼리+CHAR(13)+'      ,수령사원코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'      ,계약자명'
        SET @S쿼리 = @S쿼리+CHAR(13)+'      ,상품종류'
        SET @S쿼리 = @S쿼리+CHAR(13)+'      ,적립구분'
        SET @S쿼리 = @S쿼리+CHAR(13)+' )'
        SET @S쿼리 = @S쿼리+CHAR(13)+' SELECT   '''+@S수수료기준항목+''' AS 구분'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,마감월'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,'+REPLACE(@S수수료기준항목,'추가수수료','추가수수료코드')+' AS 사원코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,보험사코드,증권번호,계약일자,상품명,보험료,환산보험료,지급회차'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,'+@S수수료기준항목+' AS 수수료'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,'+REPLACE(@S수수료기준항목,'추가수수료','추가수수료코드')+' AS 수령사원코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,ISNULL(계약자명,'''') AS 계약자명'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,ISNULL(상품종류,'''') AS 상품종류'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,ISNULL(사업단장코드,'''') AS 적립구분'
        SET @S쿼리 = @S쿼리+CHAR(13)+' FROM    수수료기유지지급액업로드_미래라이프 AS A (NOLOCK)'
        SET @S쿼리 = @S쿼리+CHAR(13)+' WHERE   마감월 = LEFT('''+@마감일자+''',6)'
        SET @S쿼리 = @S쿼리+CHAR(13)+' AND     ISNULL(A.수금사원코드,'''') <> '''''
        SET @S쿼리 = @S쿼리+CHAR(13)+' AND     수수료구분 = ''기타수수료'''
        SET @S쿼리 = @S쿼리+CHAR(13)+' AND     EXISTS (SELECT ''X'' FROM 사원마스터V B (NOLOCK) WHERE B.사원코드 = A.등록자 AND B.사업단 = '+@본부코드+')'
        SET @S쿼리 = @S쿼리+CHAR(13)+' AND     ISNULL(A.'+REPLACE(@S수수료기준항목,'추가수수료','추가수수료코드')+','''') <> '''''
        
        
        -- PRINT '-------------------------' PRINT @S쿼리
        EXEC(@S쿼리)

        FETCH NEXT FROM C추가수수료명_기타 INTO @S수수료기준항목,@S수수료매칭항목
    END
    CLOSE C추가수수료명_기타
    -- DEALLOCATE C추가수수료명_기타

    SET @S수수료기준항목 = ''
    SET @S수수료매칭항목 = ''

    OPEN C추가수수료명_기타
    FETCH NEXT FROM C추가수수료명_기타 INTO @S수수료기준항목,@S수수료매칭항목
    WHILE @@FETCH_STATUS = 0
    BEGIN
        SET @S쿼리 = ''
        SET @S쿼리 = @S쿼리+CHAR(13)+' INSERT INTO 수수료상세_사원_테스트('
        SET @S쿼리 = @S쿼리+CHAR(13)+'      업적년월,사원코드,본부코드,지사코드,지점코드,센터코드,팀코드,수수료명,제휴사,증권번호,회차,수수료구분,지급구분,수수료집계구분,상품명,납입보험료,환산보험료'
        SET @S쿼리 = @S쿼리+CHAR(13)+'      ,지급율,지급액,마감구분,수금사원코드,수수료구분명,비고,등록자, 계약자, 상품종류, 계약일자,적립구분'
        SET @S쿼리 = @S쿼리+CHAR(13)+' )'
        SET @S쿼리 = @S쿼리+CHAR(13)+' SELECT   LEFT('''+@마감일자+''',6) AS 업적년월'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,A.사원코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,'''+@본부코드+''' AS 본부코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,ISNULL(B.본부,'''') AS 지사코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,ISNULL(B.지점,'''') AS 지점코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,ISNULL(B.센터,'''') AS 센터코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,ISNULL(B.팀,'''') AS 팀코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,CASE WHEN (A.수수료 > 0) THEN '''+@S수수료매칭항목+'수수료'' ELSE '''+@S수수료매칭항목+'환수수수료'' END AS 수수료명'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,A.보험사코드 AS 제휴사'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,A.증권번호,A.지급회차'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,''기타지급'' AS 수수료구분'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,CASE WHEN (A.수수료 > 0) THEN ''지급'' ELSE ''환수'' END AS 지급구분'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,''환산''+CONVERT(VARCHAR(20),ROW_NUMBER() OVER(ORDER BY A.보험사코드)) AS 수수료집계구분'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,A.상품명'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,보험료 AS 납입보험료'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,환산보험료 AS 환산보험료'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,0 AS 지급율'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,A.수수료'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,''Y'' AS 마감구분'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,A.수령사원코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,'''' AS 수수료구분'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,''EXCEL'' AS 비고'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,'''+@등록자+''' AS 등록자'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,A.계약자명, A.상품종류, A.계약일자'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          ,CASE WHEN '''+@본부코드+''' = ''0000000008'' THEN ''적립대상'' ELSE '''' END'
        SET @S쿼리 = @S쿼리+CHAR(13)+' FROM     #TMP_수수료_추가 AS A'
        SET @S쿼리 = @S쿼리+CHAR(13)+' INNER JOIN'
        SET @S쿼리 = @S쿼리+CHAR(13)+'          사원마스터V AS B (NOLOCK)'
        SET @S쿼리 = @S쿼리+CHAR(13)+' ON       A.사원코드 = B.사원코드'
        SET @S쿼리 = @S쿼리+CHAR(13)+' AND      B.사업단 = '''+@본부코드+''''
        SET @S쿼리 = @S쿼리+CHAR(13)+' WHERE    A.마감월 = LEFT('''+@마감일자+''',6)'
        SET @S쿼리 = @S쿼리+CHAR(13)+' AND      ISNULL(A.사원코드,'''') <> '''''
        SET @S쿼리 = @S쿼리+CHAR(13)+' AND      ISNULL(A.수수료,0) <> 0'
        SET @S쿼리 = @S쿼리+CHAR(13)+' AND      A.구분 = '''+@S수수료기준항목+''''
        
        -- PRINT '-------------------------' PRINT @S쿼리
        EXEC(@S쿼리)

        FETCH NEXT FROM C추가수수료명_기타 INTO @S수수료기준항목,@S수수료매칭항목
    END
    CLOSE C추가수수료명_기타
    DEALLOCATE C추가수수료명_기타
    -- 추가 수수료 반영 종료 -----------------------------------------------------------
    */
    -- 기타수수료 종료 **********************************************************


    select  a.업적년월,a.사원코드
            ,a.본부코드, ORG_01.점포명 as 본부명
            ,a.지사코드, ORG_02.점포명 as 지사명
            ,a.지점코드, ORG_03.점포명 as 지점명
            ,a.센터코드, ORG_04.점포명 as 센터명
            ,a.팀코드, ORG_05.점포명 as 팀명
            ,a.수수료명
            ,a.제휴사, IS01.NM_CODE as 제휴사명
            ,a.증권번호,a.회차,a.수수료구분,a.지급구분,a.수수료집계구분,a.수금사원코드,a.상품종류,a.납입방법,a.상품명,a.납입보험료,a.환산보험료,a.지급율,a.지급액,a.기지급일,a.마감구분,a.수수료구분명,a.계약자,a.계약일자,a.상품보종,a.정산월초,a.적립구분,a.등록자
            -- ,a.비고,a.시스템일자,a.계약상태,a.기본지급율,a.엑셀비고
    from    수수료상세_사원_테스트 as a (nolock)
    left outer join
            SY_HRCODE as IS01 (nolock)
    on      a.제휴사 = IS01.cd_code
    and     IS01.cl_code = 'IS01'
    left outer join 점포마스터 as ORG_01 (nolock) on a.본부코드 = ORG_01.점포코드
    left outer join 점포마스터 as ORG_02 (nolock) on a.지사코드 = ORG_02.점포코드
    left outer join 점포마스터 as ORG_03 (nolock) on a.지점코드 = ORG_03.점포코드
    left outer join 점포마스터 as ORG_04 (nolock) on a.센터코드 = ORG_04.점포코드
    left outer join 점포마스터 as ORG_05 (nolock) on a.팀코드 = ORG_05.점포코드

    
    -- 기본수수료 종료 **********************************************************
end --end of procedure