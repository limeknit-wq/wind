

-- =============================================
-- Author:	임준용
-- Create date: 2018-06-05
-- Description:	모바일 - 자동차 비교견적 신청 조회, ERP화면용

-- select * from 자동차_비교견적_신청

-- exec P_M자동차_비교견적_신청_조회_ERP '0000000001','','20180101','99991231','','',''
-- =============================================
CREATE PROCEDURE [dbo].[P_M자동차_비교견적_신청_조회_ERP]
(
    @점포코드      VARCHAR(10) = ''
    ,@신청사원코드 VARCHAR(15) = ''
    ,@시작일자     VARCHAR(10) = ''
    ,@종료일자     VARCHAR(10) = ''
    ,@보험종목     VARCHAR(20) = ''
    ,@검색구분     VARCHAR(30) = ''
    ,@검색조건     VARCHAR(100) = ''
)
AS
BEGIN
    SET NOCOUNT ON;

    SET @시작일자 = REPLACE(@시작일자,'-','')
    SET @종료일자 = REPLACE(@종료일자,'-','')

    create table #TMP_신청(
        신청번호      NUMERIC(18,0)
        ,신청일자     VARCHAR(8)
        ,신청사원코드 VARCHAR(15)
        ,처리사원코드 VARCHAR(15)
        ,상태         VARCHAR(20)
        ,보험종목     VARCHAR(20)
        ,피보험자명   VARCHAR(80)
        ,피보험자번호 VARCHAR(30)
        ,보험시작일자 VARCHAR(8)
        ,보험종료일자 VARCHAR(8)
        ,차량번호     VARCHAR(30)
        ,비교견적일자 VARCHAR(8)
        ,비교견적번호 NUMERIC(18,0)
        ,등록일자     DATETIME
    )

    -- 기초데이터 생성 ------------------------------------------
    IF @신청사원코드 <> ''
    BEGIN
        INSERT INTO #TMP_신청(
            신청번호,신청일자,상태,보험종목,피보험자명
            ,피보험자번호,보험시작일자,보험종료일자,차량번호,비교견적일자
            ,비교견적번호,등록일자,신청사원코드,처리사원코드
        )
        SELECT  신청번호,신청일자,상태,보험종목,피보험자명
                ,피보험자번호,보험시작일자,보험종료일자,차량번호,비교견적일자
                ,비교견적번호,등록일자,신청사원코드,처리사원코드
        FROM    자동차_비교견적_신청 (NOLOCK)
        WHERE   신청일자 BETWEEN @시작일자 AND @종료일자
        AND     신청사원코드 = @신청사원코드
    END
    ELSE
    BEGIN
        -- 대상사원조회
        SELECT  사원코드
        INTO    #TMP_대상사원
        FROM    사원마스터V AS A (NOLOCK)
        INNER JOIN
                F_ORG_TopDown(@점포코드) AS B
        ON      A.직상점포코드 = B.점포코드

        INSERT INTO #TMP_신청(
            신청번호,신청일자,상태,보험종목,피보험자명
            ,피보험자번호,보험시작일자,보험종료일자,차량번호,비교견적일자
            ,비교견적번호,등록일자,신청사원코드,처리사원코드
        )
        SELECT  A.신청번호,A.신청일자,A.상태,A.보험종목,A.피보험자명
                ,A.피보험자번호,A.보험시작일자,A.보험종료일자,A.차량번호,A.비교견적일자
                ,A.비교견적번호,A.등록일자,A.신청사원코드,A.처리사원코드
        FROM    자동차_비교견적_신청 AS A (NOLOCK)
        INNER JOIN
                #TMP_대상사원 AS B
        ON      A.신청사원코드 = B.사원코드
        WHERE   신청일자 BETWEEN @시작일자 AND @종료일자
    END

    -- 추가조회조건에 따른 데이터 처리 ----------------------------------
    IF @검색구분 = '차량번호'
    BEGIN
        DELETE  A
        FROM    #TMP_신청 AS A
        WHERE   A.차량번호 NOT LIKE '%' + @검색조건+ '%'
    END

    IF @검색구분 = '피보험자명'
    BEGIN
        DELETE  A
        FROM    #TMP_신청 AS A
        WHERE   A.피보험자명 NOT LIKE '%' + @검색조건+ '%'
    END

    IF @검색구분 = '피보험자번호'
    BEGIN
        DELETE  A
        FROM    #TMP_신청 AS A
        WHERE   A.피보험자번호 <> @검색조건
    END

    IF @보험종목 <> ''
    BEGIN
        DELETE  A
        FROM    #TMP_신청 AS A
        WHERE   A.보험종목 <> @보험종목
    END

     -- 결과생성 --------------------------------------------------
     SELECT  A.신청번호,A.신청일자,A.상태,A.신청사원코드
            ,B.사원명 AS 신청사원명
            ,B.본부명,B.지사명,B.지점명,B.팀명
            ,보험종목
            ,isnull((select 상세명칭 from gasys.dbo.자동차_공용코드 where 대표코드 = '00019' and 상세코드 = 보험종목), '') as 보험종목명
            ,A.피보험자명
            ,피보험자번호
            ,CASE A.보험종목 WHEN '3'
                THEN LEFT(A.피보험자번호, 3)+'-**-*****'
                ELSE LEFT(A.피보험자번호, 6)+'-'+SUBSTRING(A.피보험자번호, 7 ,1)+'******'
            END AS 피보험자번호_B
            ,A.보험시작일자,A.보험종료일자,A.차량번호,A.비교견적일자,A.비교견적번호
            ,A.처리사원코드
            ,C.사원명 AS 처리사원명
    FROM    #TMP_신청 AS A
    LEFT OUTER JOIN
            사원마스터V AS B (NOLOCK)
    ON      A.신청사원코드 = B.사원코드
    LEFT OUTER JOIN
            사원마스터 AS C (NOLOCK)
    ON      A.처리사원코드 = C.사원코드
    ORDER BY A.등록일자 DESC

END

