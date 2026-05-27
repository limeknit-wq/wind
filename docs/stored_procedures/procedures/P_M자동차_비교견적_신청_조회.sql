
-- =============================================
-- Author:	임준용
-- Create date: 2018-04-10
-- Description:	모바일 - 자동차 비교견적 신청

-- select * from 자동차_비교견적_신청

-- exec P_M자동차_비교견적_신청_조회 1,20,'1803127','20180101','99991231','','',''
-- =============================================
CREATE PROCEDURE [dbo].[P_M자동차_비교견적_신청_조회]
(
    @페이지번호    INT -- 현재 페이지번호
    ,@레코드수     INT -- 페이지당 출력할 레코드 갯수
    ,@신청사원코드 VARCHAR(15) = ''
    ,@시작일자     VARCHAR(10) = ''
    ,@종료일자     VARCHAR(10) = ''
    ,@차량번호     VARCHAR(30) = ''
    ,@피보험자명   VARCHAR(80) = ''
    ,@보험종목     VARCHAR(20) = ''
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

    create table #TMP_신청(
        신청번호      NUMERIC(18,0)
        ,신청일자     VARCHAR(8)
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
    INSERT INTO #TMP_신청(
        신청번호,신청일자,상태,보험종목,피보험자명
        ,피보험자번호,차량번호,비교견적일자,비교견적번호,등록일자
    )
    SELECT  신청번호,신청일자,상태,보험종목,피보험자명
            ,피보험자번호,차량번호,비교견적일자,비교견적번호,등록일자
    FROM    자동차_비교견적_신청 (NOLOCK)
    WHERE   신청일자 BETWEEN @시작일자 AND @종료일자
    AND     신청사원코드 = @신청사원코드

    -- 추가조회조건에 따른 데이터 처리 ----------------------------------
    IF @차량번호 <> ''
    BEGIN
        DELETE  A
        FROM    #TMP_신청 AS A
        WHERE   A.차량번호 NOT LIKE '%' + @차량번호 + '%'
    END

    IF @피보험자명 <> ''
    BEGIN
        DELETE  A
        FROM    #TMP_신청 AS A
        WHERE   A.피보험자명 NOT LIKE '%' + @피보험자명 + '%'
    END

    IF @보험종목 <> ''
    BEGIN
        DELETE  A
        FROM    #TMP_신청 AS A
        WHERE   A.보험종목 <> @보험종목
    END

     -- 결과생성 --------------------------------------------------
     SELECT  ROW_NUMBER() OVER(ORDER BY 등록일자 DESC) as 번호
            ,신청번호,신청일자,상태,보험종목,피보험자명
            ,피보험자번호,차량번호,비교견적일자,비교견적번호
    INTO    #TMP_결과
    FROM    #TMP_신청

    SET @n전체건수 = @@ROWCOUNT

    CREATE INDEX Idx2 ON #TMP_결과(번호)

    -- 결과조회 -----------------------------------------------
    select  번호
            ,신청번호
            ,LEFT(신청일자,4)+'-'+SUBSTRING(신청일자,5,2)+'-'+RIGHT(신청일자,2) AS 신청일자
            ,상태
            ,보험종목
            ,(SELECT 상세명칭 FROM GASYS.DBO.자동차_공용코드 WHERE 대표코드 = '00019' AND 상세코드 = 보험종목) AS 보험종목명
            ,피보험자명
            ,차량번호
            ,ISNULL(비교견적일자,'') AS 비교견적일자
            ,비교견적번호 As 비교견적번호
            ,@n전체건수 as 전체건수
    from	#TMP_결과
    where   번호 between @n시작번호 and @n끝번호
END
