-- =============================================
-- Author:		임준용
-- Create date: 2018.02.20
-- Description:	공유사원 등록,수정,삭제

-- select * from 수수료공유자
-- =============================================
Create PROCEDURE [dbo].[P_계약마스터_GA_공유사원_20200220_BAK](
	@구분            VARCHAR(2) = 'U'
	,@SEQ            VARCHAR(20) = ''
    ,@보험사코드     VARCHAR(10) = ''
	,@증권번호	     VARCHAR(20) = ''
    ,@사원코드       VARCHAR(15) = ''
    ,@공유구분       VARCHAR(20) = ''
    ,@공유율         NUMERIC(5,2) = 0
    ,@수수료증권번호 VARCHAR(20) = ''
    ,@계약코드       VARCHAR(20) = ''
    ,@비고           VARCHAR(50) = ''
    ,@등록자         VARCHAR(15) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

    DECLARE
        @N공유율    NUMERIC(5,2)
        ,@S등록구분 VARCHAR(20)

    SET @SEQ = ISNULL(@SEQ,-1)

    IF @구분 NOT IN('U','D','AD')
    BEGIN
        RETURN
    END -- END OF IF

    -- 건별삭제
    IF @구분 = 'D'
    BEGIN
        DELETE  A
        FROM    수수료공유자 AS A
        ----WHERE   SEQ = @SEQ
        -- WHERE   A.보험사코드 = @보험사코드
        -- AND     A.증권번호 = @증권번호
        -- AND     A.사원코드 = @사원코드

        RETURN
    END -- END OF IF

    -- 전체삭제
    IF @구분 = 'AD'
    BEGIN
        DELETE  A
        FROM    수수료공유자 AS A
        WHERE   A.보험사코드 = @보험사코드
        AND     A.증권번호 = @증권번호

        RETURN
    END -- END OF IF

    -- 공유율 확인
    IF @공유율 IS NULL
    BEGIN
        RAISERROR('공유율이 필요합니다.',16, 1, '', '', '')
        RETURN
    END

    -- 총 공유율 확인
    SELECT  @N공유율 = (ISNULL(SUM(공유율),0) + @공유율)
    FROM    수수료공유자 (NOLOCK)
    WHERE   증권번호 = @증권번호
    AND     보험사코드 = @보험사코드
  ----  AND     SEQ <> @SEQ

    IF @N공유율 > 100
    BEGIN
        RAISERROR('총 공유율이 100을 초과하였습니다.',16, 1, '', '', '')
        RETURN
    END

    -- 수정
    UPDATE  A
    SET     사원코드  =  @사원코드
	        ,공유구분 = @공유구분
            ,공유율   =  @공유율
	        ,비고     =  @비고
	        ,수정자   =  @등록자
	        ,수정일자 =  getdate()
    FROM    수수료공유자 AS A
  ----  WHERE   SEQ = @SEQ
    -- WHERE   증권번호 = @증권번호
    -- AND     보험사코드 = @보험사코드
    -- AND     사원코드 = @사원코드

    -- 등록
    IF @@ROWCOUNT = 0
    BEGIN
        SET @S등록구분 = '수기입력_지사'

        INSERT INTO 수수료공유자(
            보험사코드,증권번호,사원코드,공유구분,공유율
          ----  ,수수료증권번호,계약코드,비고,등록자,수정자
        )VALUES(
            @보험사코드,@증권번호,@사원코드,@공유구분,@공유율
         ----   ,@수수료증권번호,@계약코드,@비고,@등록자,@등록자
        )
    END -- END OF IF
END
