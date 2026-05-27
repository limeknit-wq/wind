
-- ==================================================
-- Author:      임준용
-- Create date: 2018-06-19
-- Description: 내근사원 인사이동

-- ==================================================
CREATE PROCEDURE [dbo].[P_사원_내근_인사이동]
    @구분          VARCHAR(10) = '' -- I:등록,U:수정,D:삭제
    ,@사원코드     VARCHAR(10) = ''
    ,@인사발령일자 VARCHAR(8) = ''
    ,@내용         VARCHAR(100) = ''
    ,@발령전       VARCHAR(50) = ''
    ,@발령후       VARCHAR(50) = ''   -- 변경된 점포코드들어옴..
    ,@비고         VARCHAR(300) = ''
    ,@등록자       VARCHAR(10) = ''
AS
BEGIN
    SET NOCOUNT ON;
	declare @직책 varchar(10),
	        @발령년월 varchar(6) = left(@인사발령일자,6)

	select @직책 = 직책코드_new from 사원마스터v where 사원코드 = @사원코드 

    IF @구분 = 'I'
    BEGIN
        INSERT INTO 사원_내근_인사이동(
            사원코드 ,인사발령일자 ,내용 ,발령전 ,발령후
            ,비고 ,등록사원코드 ,등록일자
        )VALUES(
            @사원코드 ,@인사발령일자 ,@내용 ,@발령전 ,@발령후
            ,@비고 ,@등록자 ,GETDATE()
        )
		---- 내근사원 부서이동...
		--EXEC  P_사원_점포직책변경이력  @사원코드, @직책, @발령후, @발령년월, '내근사원관리','부서이동', @등록자 

    END -- END OF IF : I

    IF @구분 = 'U'
    BEGIN
        UPDATE  A
        SET     내용 = @내용
				, 발령전 = @발령전
				, 발령후 = @발령후
				, 비고 = @비고
                ,A.수정사원코드 = @등록자
                ,수정일자 = GETDATE()
        FROM    사원_내근_인사이동 AS A
        WHERE   A.사원코드 = @사원코드
        AND     A.인사발령일자 = @인사발령일자
    END -- END OF IF : U

    IF @구분 = 'D'
    BEGIN
        DELETE  A
        FROM    사원_내근_인사이동 AS A
        WHERE   A.사원코드 = @사원코드
        AND     A.인사발령일자 = @인사발령일자
    END -- END OF IF : U
END
