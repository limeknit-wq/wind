

-- =============================================
-- Author: 임준용
-- Create date: 2021-05-12
-- Description: 

-- EXEC P_전자서명_동의내역_예외사원_저장'I','M217194','','','system'
-- =============================================
CREATE PROCEDURE [dbo].[P_전자서명_동의내역_예외사원_저장]
(
    @구분          VARCHAR(10) = '' -- I:추가,D:삭제
    ,@사원코드     VARCHAR(15) = ''
    ,@사업단코드   VARCHAR(15) = ''
    ,@비고         VARCHAR(300) = ''
    ,@등록자       VARCHAR(15) = ''
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @S사업단코드 VARCHAR(15)
        ,@S메세지    VARCHAR(500)

    SET @사원코드 = ISNULL(@사원코드,'')
    SET @S사업단코드 = ISNULL(CASE
                            WHEN @구분 = 'I' THEN (SELECT 사업단 FROM 사원마스터V (NOLOCK) WHERE 사원코드 = @사원코드)
                            ELSE @사업단코드
                       END,'')

    -- 사원/사업단 없는 경우
    IF @사원코드 = '' OR @S사업단코드 = ''
    BEGIN
        RAISERROR('사원정보가 잘못되었습니다.',16, 1, '', '', '')
        RETURN
    END

    -- 신규등록 시 예외대상으로 이미 등록된 경우
    IF @구분 = 'I' AND EXISTS(SELECT 'X' FROM 전자서명_본인인증예외대상 (NOLOCK) WHERE 사원코드 = @사원코드 AND 사업단코드 = @S사업단코드)
    BEGIN
        SET @S메세지 = '예외대상으로 이미 등록된 사원입니다.['+@사원코드+']'
        RAISERROR(@S메세지,16, 1, '', '', '')
        RETURN
    END

    -- 최종전자서명을 진행한 경우
    IF EXISTS(SELECT 'X' FROM 전자서명 (NOLOCK) WHERE 사원코드 = @사원코드 AND 사업단코드 = @S사업단코드)
    BEGIN
        SET @S메세지 = '전자서명이 이미 완료된 사원입니다, 등록/삭제불가. ['+@사원코드+']'
        RAISERROR(@S메세지,16, 1, '', '', '')
        RETURN
    END
    
    --신규저장
    IF @구분 = 'I'
    BEGIN
        INSERT INTO 전자서명_본인인증예외대상(
            사원코드,사업단코드,비고,등록사원코드
        )
        SELECT  @사원코드 AS 사원코드
                ,@S사업단코드 AS 사업단코드
                ,@비고 AS 비고
                ,@등록자 AS 등록사원코드

        RETURN
    END -- END OF IF

    -- 삭제
    IF @구분 = 'D'
    BEGIN
        DELETE  A
        FROM    전자서명_본인인증예외대상 AS A
        WHERE   사원코드 = @사원코드
        AND     사업단코드 = @S사업단코드

        RETURN
    END -- END OF IF
END
