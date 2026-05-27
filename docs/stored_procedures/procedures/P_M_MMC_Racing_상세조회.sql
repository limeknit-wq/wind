
-- ==================================================
-- Author: 임준용
-- Create date: 2019-06-21
-- Description: MMC 조회 - 모바일

-- exec P_M_MMC_Racing_상세조회 1,20,'000074','201906'
-- ==================================================
CREATE PROCEDURE [dbo].[P_M_MMC_Racing_상세조회]
    @페이지번호  AS INT -- 현재 페이지번호
    ,@레코드수   AS INT -- 페이지당 출력할 레코드 갯수
    ,@사원코드   AS VARCHAR(10) = ''
    ,@업적년월   AS VARCHAR(6) = ''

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
        ,본부 VARCHAR(500)
        ,본부명 VARCHAR(500)
        ,지점 VARCHAR(500)
        ,지점명 VARCHAR(500)
        ,사원코드 VARCHAR(500)
        ,사원명 VARCHAR(500)
        ,위촉일자 VARCHAR(500)
        ,모집MC_MET VARCHAR(500)
        ,NMC_MET VARCHAR(500)
        ,NMC_PB VARCHAR(500)
        ,NMC_타생보 VARCHAR(500)
        ,환수예정MC_MET VARCHAR(500)
        ,환수예정MC_타생보 VARCHAR(500)
        ,Point VARCHAR(500)
        ,통산유지율_정산마감 VARCHAR(500)
        ,통산유지율_월마감 VARCHAR(500)
    )

    INSERT INTO #TMP_기초
    EXEC DBO.P_Promotion_MMC_상세조회 @사원코드,@업적년월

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
    from    #TMP_결과
    where   번호 between @n시작번호 and @n끝번호

    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END


