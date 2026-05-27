
-- ==================================================
-- Author: 임준용
-- Create date: 2019-06-21
-- Description: MMC 조회 - 모바일

-- exec P_M_MMC_Racing_조회 1,20,'0000000001','201906','','정산마감'
-- ==================================================
CREATE PROCEDURE [dbo].[P_M_MMC_Racing_조회]
    @페이지번호  AS INT -- 현재 페이지번호
    ,@레코드수   AS INT -- 페이지당 출력할 레코드 갯수
    ,@점포코드   AS VARCHAR(10) = ''
    ,@업적년월   AS VARCHAR(6) = ''
    ,@사원코드   AS VARCHAR(10) = ''
    ,@마감구분   AS VARCHAR(8) = '' --정산마감:정산마감, 월마감:월마감

AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    DECLARE
        @n시작번호  int
        ,@n끝번호   int
        ,@n전체건수 int

    -- 페이징용 변수설정
    SET @n시작번호 = ((@페이지번호 - 1) * @레코드수) + 1
    SET @n끝번호 = @레코드수 * (@페이지번호)

    CREATE TABLE #TMP_기초(
        업적년월 VARCHAR(500)
        ,기준년도 VARCHAR(500)
        ,본부 VARCHAR(500)
        ,본부명 VARCHAR(500)
        ,지점 VARCHAR(500)
        ,지점명 VARCHAR(500)
        ,사원코드 VARCHAR(500)
        ,사원명 VARCHAR(500)
        ,위촉일자 VARCHAR(500)
        ,직책 VARCHAR(500)
        ,Point VARCHAR(500)
        ,MMC_Point VARCHAR(500)
        ,통산유지율 VARCHAR(500)
        ,영업개시월시작 VARCHAR(500)
        ,영업개시월종료 VARCHAR(500)
        ,Grade VARCHAR(500)
        ,남은점수_MMC VARCHAR(500)
        ,남은점수_DMMC VARCHAR(500)
        ,남은점수_COT VARCHAR(500)
        ,남은점수_TOT VARCHAR(500)
        ,남은점수_235MDRT  VARCHAR(500)
    )

    INSERT INTO #TMP_기초
    EXEC DBO.P_Promotion_MMC_조회_임시
            @점포코드
            ,@업적년월
            ,@사원코드
            ,'' -- 사원명
            ,@마감구분

    -- 결과생성
    select  row_number() over(order by 업적년월 desc) as 번호
            ,*
    into    #TMP_결과
    from    #TMP_기초

    set @n전체건수 = @@ROWCOUNT

    create index Idx2 ON #TMP_결과(번호)

    -- 결과조회
    select  *
            ,@n전체건수 as 전체건수
    from	#TMP_결과
    where   번호 between @n시작번호 and @n끝번호

    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END


