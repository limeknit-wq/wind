

-- =============================================
-- Author:	임준용
-- Create date: 2018-04-19
-- Description:	모바일 - 자동차 비교견적 조회

-- EXEC P_M자동차_비교견적_조회 1,20,'견적일자','20000101','99991231','0000000000'
-- =============================================
CREATE PROCEDURE [dbo].[P_M자동차_비교견적_조회]
(
    @페이지번호    INT -- 현재 페이지번호
    ,@레코드수     INT -- 페이지당 출력할 레코드 갯수
    ,@기준일자     VARCHAR(15) = '' -- 견적일자:비교견적을 등록한 일자를 기준으로 조회, 보험기간:보험시작일자를 기준으로 조회
    ,@시작일자     VARCHAR(10) = ''
    ,@종료일자     VARCHAR(10) = ''
    ,@점포코드     VARCHAR(10) = ''
    ,@수금사원코드 VARCHAR(15) = ''
    ,@차량번호     VARCHAR(50) = ''
    ,@피보험자명   VARCHAR(100) = ''
    ,@보험종목     VARCHAR(20) = ''
    ,@로그인사원   VARCHAR(20) = ''
)   
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @N시작번호  INT
        ,@N끝번호   INT
        ,@N전체건수 INT

    -- 페이징용 변수설정
    SET @N시작번호 = ((@페이지번호 - 1) * @레코드수) + 1
    SET @N끝번호 = @레코드수 * (@페이지번호)

    SET @시작일자 = REPLACE(@시작일자,'-','')
    SET @종료일자 = REPLACE(@종료일자,'-','')
    SET @수금사원코드 = @로그인사원


    if @로그인사원 = 'admin' set @수금사원코드 = ''


    -- 권한체크
    IF (SELECT DBO.F_M사원_조직권한체크(@로그인사원)) = 'N'
    BEGIN
        SET @수금사원코드 = @로그인사원
        -- SET @점포코드 = ''
    END

    CREATE TABLE #TMP_비교견적(
        차량번호        VARCHAR(20)
        ,비교견적일자   VARCHAR(10)
        ,비교견적번호   VARCHAR(5)
        ,보험종목       VARCHAR(50)
        ,보험시작일자   VARCHAR(10)
        ,보험종료일자   VARCHAR(10)
        ,피보험자번호   VARCHAR(50)
        ,피보험자명     VARCHAR(50)
        ,수금사원코드   VARCHAR(20)
        ,수금사원명     VARCHAR(50)
        ,사업단명       VARCHAR(100)
        ,본부명         VARCHAR(100)
        ,지점명         VARCHAR(100)
        ,센터명         VARCHAR(100)
        ,팀명           VARCHAR(100)
        ,시스템일자     DATETIME
    )

    -- 1. 대상사원 생성 ---------------------------------------------------------
    SELECT  사원코드,사원명
    INTO    #TMP_대상사원
    FROM    사원마스터V AS A (NOLOCK)
    INNER JOIN
            F_ORG_TopDown(@점포코드) AS B 
    ON      A.직상점포코드 = B.점포코드

    -- 특정사원 산출
    IF @수금사원코드 <> ''
    BEGIN
        DELETE  A
        FROM    #TMP_대상사원 AS A
        WHERE   사원코드 <> @수금사원코드
    END

    -- 2. 기초데이터 생성 ---------------------------------------------------------
    IF @기준일자 = '견적일자'
    BEGIN
        INSERT INTO #TMP_비교견적(
            차량번호,비교견적일자,비교견적번호
        )
        SELECT  차량번호,비교견적일자,비교견적번호
        FROM    자동차비교견적 AS A (NOLOCK)
        INNER JOIN
                #TMP_대상사원 AS B
        ON      A.수금사원코드 = B.사원코드
        WHERE   A.비교견적일자 BETWEEN @시작일자 AND @종료일자
        AND     A.차량번호 LIKE CASE WHEN @차량번호 = '' THEN '%' ELSE '%'+@차량번호+'%' END
        AND     A.피보험자명 LIKE CASE WHEN @피보험자명 = '' THEN '%' ELSE '%'+@피보험자명+'%' END
        AND     A.보험종목 LIKE CASE WHEN @보험종목 IN('','전체','00000') THEN '%' ELSE @보험종목 END
    END
    ELSE -- 보험시작일자
    BEGIN
        INSERT INTO #TMP_비교견적(
            차량번호,비교견적일자,비교견적번호
        )
        SELECT  차량번호,비교견적일자,비교견적번호
        FROM    자동차비교견적 AS A (NOLOCK)
        INNER JOIN
                #TMP_대상사원 AS B
        ON      A.수금사원코드 = B.사원코드
        WHERE   A.보험시작일자 BETWEEN @시작일자 AND @종료일자
        AND     A.차량번호 LIKE CASE WHEN @차량번호 = '' THEN '%' ELSE '%'+@차량번호+'%' END
        AND     A.피보험자명 LIKE CASE WHEN @피보험자명 = '' THEN '%' ELSE '%'+@피보험자명+'%' END
        AND     A.보험종목 LIKE CASE WHEN @보험종목 IN('','전체','00000') THEN '%' ELSE @보험종목 END
    END

    -- 3. 항목 업데이트 ---------------------------------------------------------
    UPDATE  A
    SET     A.보험종목 = B.보험종목명
            ,A.보험시작일자 = B.보험시작일자
            ,A.보험종료일자 = B.보험종료일자
            ,A.피보험자번호 = B.피보험자번호
            ,A.피보험자명 = B.피보험자명
            ,A.수금사원코드 = B.수금사원코드
            ,A.수금사원명 = B.수금사원명
            ,A.사업단명 = B.수금사원사업단명
            ,A.본부명 = B.수금사원본부명
            ,A.지점명 = B.수금사원지점명
            ,A.센터명 = B.수금사원센터명
            ,A.팀명 = B.수금사원팀명
            ,A.시스템일자 = B.시스템일자
    FROM    #TMP_비교견적 AS A
    INNER JOIN
            자동차_비교견적_V AS B (NOLOCK)
    ON      A.차량번호 = B.차량번호
    AND     A.비교견적일자 = B.비교견적일자
    AND     A.비교견적번호 = B.비교견적번호


    -- 결과생성
    SELECT  ROW_NUMBER() OVER(ORDER BY 시스템일자 DESC) as 번호
            ,차량번호,비교견적일자,비교견적번호,보험종목,보험시작일자
            ,보험종료일자,피보험자번호,피보험자명,수금사원코드,수금사원명
            ,사업단명,본부명,지점명,센터명,팀명,시스템일자
    INTO    #TMP_결과
    FROM    #TMP_비교견적

    SET @n전체건수 = @@ROWCOUNT

    CREATE INDEX Idx2 ON #TMP_결과(번호)

    -- 결과조회
    SELECT  번호
            ,차량번호
            ,ISNULL(비교견적일자,'') AS 비교견적일자
            ,비교견적번호
            ,보험종목
            ,LEFT(보험시작일자,4)+'-'+SUBSTRING(보험시작일자,5,2)+'-'+RIGHT(보험시작일자,2) AS 보험시작일자
            ,LEFT(보험종료일자,4)+'-'+SUBSTRING(보험종료일자,5,2)+'-'+RIGHT(보험종료일자,2) AS 보험종료일자
            -- ,피보험자번호
            ,피보험자명
            ,수금사원코드
            ,수금사원명
            ,사업단명 AS 수금사원사업단명
            ,본부명 AS 수금사원본부명
            ,지점명 AS 수금사원지점명
            ,센터명 AS 수금사원센터명
            ,팀명 AS 수금사원팀명
            ,사업단명
                +CASE WHEN 본부명 = '' THEN '' ELSE ' > '+본부명 END
                +CASE WHEN 지점명 = '' THEN '' ELSE ' > '+지점명 END
                +CASE WHEN 센터명 = '' THEN '' ELSE ' > '+센터명 END
                +CASE WHEN 팀명 = '' THEN '' ELSE ' > '+팀명 END
            AS 영업조직
            ,@N전체건수 AS 전체건수
    FROM	#TMP_결과
    WHERE   번호 BETWEEN @N시작번호 AND @N끝번호
END

