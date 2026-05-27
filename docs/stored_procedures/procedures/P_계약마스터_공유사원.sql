-- =============================================
-- Author:		유정목
-- Create date: 2025.12.24
-- Description:	계약관리 > 계약현황(본사) > 계약현황(본사) - 공유사원 등록/수정/삭제
-- SELECT TOP 10 * FROM 수수료공유자 (NOLOCK)
-- SELECT TOP 10 * FROM 계약마스터   (NOLOCK)
-- =============================================
CREATE PROCEDURE [dbo].[P_계약마스터_공유사원](
	@구분           VARCHAR(2)    = ''
	, @계약코드		INT           = 0
	, @보험사코드	VARCHAR(20)   = ''
	, @증권번호		VARCHAR(50)   = ''
	, @사원코드		VARCHAR(9)    = ''
	, @공유구분		VARCHAR(20)   = ''
	, @공유율		NUMERIC(5, 2) = 0
	, @비고			VARCHAR(100)  = ''
	, @마감년월		VARCHAR(8)    = ''
    , @등록자		VARCHAR(15)   = ''
)
AS
BEGIN
	SET NOCOUNT ON;

    DECLARE @N공유율    NUMERIC(5,2)
            ,@S등록구분 VARCHAR(20)

    IF @구분 NOT IN('U','D','AD')
    BEGIN
        RETURN
    END -- END OF IF

    -- 건별삭제
    IF @구분 = 'D'
    BEGIN
        DELETE  A
        FROM    수수료공유자 AS A
        WHERE   계약코드   = @계약코드
		AND		보험사코드 = @보험사코드
		AND		증권번호   = @증권번호
		AND		사원코드   = @사원코드

        RETURN
    END -- END OF IF

    -- 전체삭제
    -- IF @구분 = 'AD'
    -- BEGIN
    --     DELETE  A
    --     FROM    수수료공유자 AS A
    --     WHERE   A.보험사코드 = @보험사코드
    --     AND     A.증권번호 = @증권번호
    -- 
    --     RETURN
    -- END -- END OF IF

    -- 공유율 확인
    IF @공유율 IS NULL
    BEGIN
        RAISERROR('공유율이 필요합니다.',16, 1, '', '', '')
        RETURN
    END

    -- 총 공유율 확인
    SELECT  @N공유율 = (ISNULL(SUM(공유율),0) + @공유율)
    FROM    수수료공유자 (NOLOCK)
    WHERE   증권번호   = @증권번호
    AND     보험사코드 = @보험사코드
    AND     계약코드  <> @계약코드

    IF @N공유율 > 100
    BEGIN
        RAISERROR('총 공유율이 100을 초과하였습니다.',16, 1, '', '', '')
        RETURN
    END

    -- 수정
    UPDATE  A
    SET       공유구분 = @공유구분
			, 공유율   = @공유율
			, 비고     = @비고
			, 마감년월 = @마감년월
	        , 수정자   =  @등록자
	        , 수정일자 =  GETDATE()
    FROM    수수료공유자 AS A
    WHERE   계약코드   = @계약코드
	AND		보험사코드 = @보험사코드
	AND		증권번호   = @증권번호
	AND		사원코드   = @사원코드

    -- 등록
    IF @@ROWCOUNT = 0
    BEGIN
        -- SET @S등록구분 = '수기입력_지사'
	    SET @증권번호 = REPLACE(RTRIM(LTRIM(@증권번호)),' ','');

        INSERT INTO 수수료공유자(
			계약코드, 보험사코드, 증권번호, 사원코드, 공유구분, 공유율, 비고, 마감년월, 등록자, 시스템일자
        ) VALUES (
            @계약코드, @보험사코드, @증권번호, @사원코드, @공유구분, @공유율, @비고, '', @등록자, getdate()
        )
    END -- END OF IF



END
