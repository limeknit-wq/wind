
-- ==================================================
-- Author:      임준용
-- Create date: 2018-06-19
-- Description: 내근사원 급여관리 내역

-- SELECT * FROM 사원_내근_급여관리
-- ==================================================
CREATE PROCEDURE [dbo].[P_사원_내근_급여관리]
    @구분              VARCHAR(10) = '' -- I:등록,U:수정,D:삭제
    ,@급여일련번호	   INT = 0
	,@사원코드         VARCHAR(10) = ''
    ,@입사일자         VARCHAR(8) = ''
    ,@근속년수         VARCHAR(20) = ''
    ,@근로계약시작일자 VARCHAR(8) = ''
    ,@근로계약종료일자 VARCHAR(8) = ''
    ,@급여             VARCHAR(20) = ''
    ,@갱신일자         VARCHAR(8) = ''
    ,@비고             VARCHAR(300) = ''
    ,@등록자           VARCHAR(10) = ''
	
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @N근속년수  INT
        ,@N급여     NUMERIC(18,0)

    SET @N근속년수 = CASE WHEN @근속년수 = '' THEN 1 ELSE CONVERT(INT,@근속년수) END
    SET @N급여 = CASE WHEN @급여 = '' THEN 0 ELSE CONVERT(NUMERIC(18,0),@급여) END

    IF @구분 = 'I'
    BEGIN
        INSERT INTO 사원_내근_급여관리(
            사원코드,입사일자,근속년수,근로계약시작일자,근로계약종료일자
            ,급여,갱신일자,비고,등록사원코드,등록일자
        )VALUES(
            @사원코드,@입사일자,@N근속년수,@근로계약시작일자,@근로계약종료일자
            ,@N급여,@갱신일자,@비고,@등록자 ,GETDATE()
        )
    END -- END OF IF : I

    IF @구분 = 'U'
    BEGIN
        UPDATE  A
        SET     A.근속년수 = @N근속년수
                ,A.근로계약시작일자 = @근로계약시작일자
                ,A.근로계약종료일자 = @근로계약종료일자
                ,A.급여 = @N급여
                ,A.갱신일자 = @갱신일자
                ,A.비고 = @비고
                ,A.수정사원코드 = @등록자
                ,수정일자 = GETDATE()
        FROM    사원_내근_급여관리 AS A
        WHERE   A.급여일련번호 = @급여일련번호
        AND     A.사원코드 = @사원코드
    END -- END OF IF : U

    IF @구분 = 'D'
    BEGIN
        DELETE  A
        FROM    사원_내근_급여관리 AS A
        WHERE   A.급여일련번호 = @급여일련번호
        AND     A.사원코드 = @사원코드
    END -- END OF IF : U
END
