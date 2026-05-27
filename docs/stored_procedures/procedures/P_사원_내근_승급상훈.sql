
-- ==================================================
-- Author:      임준용
-- Create date: 2018-06-19
-- Description: 내근사원 승급 및 상훈 내역

-- SELECT * FROM 사원_내근_승급상훈
-- ==================================================
CREATE PROCEDURE [dbo].[P_사원_내근_승급상훈]
    @구분          VARCHAR(10) = '' -- I:등록,U:수정,D:삭제
    ,@사원코드     VARCHAR(10) = ''
    ,@인사발령일자 VARCHAR(8) = ''
    ,@내용         VARCHAR(100) = ''
    ,@발령전       VARCHAR(50) = ''
    ,@발령후       VARCHAR(50) = ''
    ,@비고         VARCHAR(300) = ''
    ,@등록자       VARCHAR(10) = ''
AS
BEGIN
    SET NOCOUNT ON;

    IF @구분 = 'I'
    BEGIN
        INSERT INTO 사원_내근_승급상훈(
            사원코드 ,인사발령일자 ,내용 ,발령전 ,발령후
            ,비고 ,등록사원코드 ,등록일자
        )VALUES(
            @사원코드 ,@인사발령일자 ,@내용 ,@발령전 ,@발령후
            ,@비고 ,@등록자 ,GETDATE()
        )
    END -- END OF IF : I

    IF @구분 = 'U'
    BEGIN
        UPDATE  A
        SET     내용 = @내용
                ,A.발령전 = @발령전
                ,A.발령후 = @발령후
                ,A.비고 = @비고
                ,A.수정사원코드 = @등록자
                ,수정일자 = GETDATE()
        FROM    사원_내근_승급상훈 AS A
        WHERE   A.사원코드 = @사원코드
        AND     A.인사발령일자 = @인사발령일자
    END -- END OF IF : U

    IF @구분 = 'D'
    BEGIN
        DELETE  A
        FROM    사원_내근_승급상훈 AS A
        WHERE   A.사원코드 = @사원코드
        AND     A.인사발령일자 = @인사발령일자
    END -- END OF IF : U
END
