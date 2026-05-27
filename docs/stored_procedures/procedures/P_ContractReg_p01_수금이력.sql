
-- =============================================
-- Author: 임준용
-- Create date: 2019.04.29
-- Description: 수금이력 - 수기

-- select * from 계약_수금마스터
-- select TOP 10 * from 계약마스터 (NOLOCK) ORDER BY 등록일자 DESC

-- exec P_ContractReg_p01_수금이력 'ISR102','9451001122',2,50000,'20190301','20190320','2','ADMIN'

-- =============================================
CREATE PROCEDURE [dbo].[P_ContractReg_p01_수금이력](
    @구분          VARCHAR(10) = '' -- I:등록,U:수정,D:삭제
    ,@업적년월     VARCHAR(10) = ''
    ,@수금반영일자 VARCHAR(10) = ''
    ,@보험사코드   VARCHAR(15) = ''
    ,@증권번호     VARCHAR(50) = ''
    ,@일련번호     BIGINT = 0
    ,@납입회차     INT = 0
    ,@입금보험료   NUMERIC(18,0) = 0
    ,@최종월도     VARCHAR(10) = ''
    ,@최종입금일   VARCHAR(10) = ''
    ,@수금방법     VARCHAR(10) = '' -- 공통코드 = IS62
    ,@등록사원코드 VARCHAR(15) = ''
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @S업적년월      VARCHAR(6)
        ,@S수금반영일자 VARCHAR(8)
        ,@S입력구분     INT			-- 1: 보유계약관리화면에서 수정한 이력

    SET @S입력구분 = 1
    SET @최종월도 = LEFT(@최종월도,6)
    SET @S업적년월 = LEFT(@업적년월,6)

    /*
    SELECT  @S업적년월,보험사코드,증권번호,@납입회차,@S수금반영일자,수금인사용인코드
            ,계약일자,계약자명,보험료
    FROM    계약마스터 (NOLOCK)
    WHERE   보험사코드 = @보험사코드
    AND     증권번호 = @증권번호
    */

    IF @구분 = 'I' -- 등록
    BEGIN
        SET @S업적년월 = CONVERT(VARCHAR(6),GETDATE(),112)
        SET @S수금반영일자 = CONVERT(VARCHAR(8),GETDATE(),112)

--        INSERT INTO 계약_수금마스터(
--            업적년월,보험사코드,증권번호,납입회차,수금반영일자,입금보험료
--            ,최종월도,최종입금일,수금방법,입력구분,등록사원코드
--        )VALUES(
--            @S업적년월,@보험사코드,@증권번호,@납입회차,@s수금반영일자,@입금보험료
--            ,@최종월도,@최종입금일,@수금방법,@S입력구분,@등록사원코드
--        )
        INSERT INTO 계약_수금마스터(
            수금반영일자,보험사코드,증권번호,납입회차,입금보험료
            ,최종월도,최종입금일,수금방법,수기등록,등록사원코드
        )VALUES(
            @S업적년월,@보험사코드,@증권번호,@납입회차,@입금보험료
            ,@최종월도,@최종입금일,@수금방법,@S입력구분,@등록사원코드
        )
    END -- END OF IF

    IF @구분 = 'U' -- 수정
    BEGIN
        UPDATE  A
        SET     --A.업적년월 = @S업적년월
                A.수금반영일자	= @수금반영일자
                ,A.납입회차		= @납입회차
                ,A.입금보험료	= @입금보험료
                ,A.최종월도		= @최종월도
                ,A.최종입금일	= @최종입금일
                ,A.수금방법		= @수금방법
                ,A.수기등록		= @S입력구분
                ,A.수정사원코드	= @등록사원코드
                ,A.수정일자		= GETDATE()
        FROM    계약_수금마스터 AS A
        WHERE   수금반영일자	= @수금반영일자
		AND		보험사코드		= @보험사코드
		AND		증권번호		= @증권번호
		AND		납입회차		= @납입회차
    END -- END OF IF

    IF @구분 = 'D' -- 삭제
    BEGIN
        DELETE  A
        FROM    계약_수금마스터 AS A
        WHERE   수금반영일자	= @수금반영일자
		AND		보험사코드		= @보험사코드
		AND		증권번호		= @증권번호
		AND		납입회차		= @납입회차
    END -- END OF IF

    IF @구분 IN('I','U','D') -- 계약- 수금최종이력 수정
    BEGIN
        -- 수금이력이 없으면 업데이트 않함
        IF NOT EXISTS(
            SELECT  'X'
            FROM    계약_수금마스터 (NOLOCK)
            WHERE   수금반영일자	= @수금반영일자
			AND		보험사코드		= @보험사코드
			AND		증권번호		= @증권번호
			AND		납입회차		= @납입회차
        )
        BEGIN
            RETURN
        END

        UPDATE  A
        SET     A.최종납입회차	= B.납입회차
                ,A.최종납입월도	= B.최종월도
                ,A.최종납입일	= B.최종입금일
                ,A.수정사원코드 = @등록사원코드
                ,A.수정일자		= GETDATE()
        FROM    계약마스터 AS A
        INNER JOIN (
            SELECT  보험사코드,증권번호
                    ,MAX(납입회차) AS 납입회차
                    ,MAX(최종월도) AS 최종월도
                    ,MAX(최종입금일) AS 최종입금일
            FROM    계약_수금마스터 (NOLOCK)
            WHERE   보험사코드 = @보험사코드
            AND     증권번호 = @증권번호
            GROUP BY 보험사코드,증권번호
        ) AS B
        ON      A.보험사코드 = B.보험사코드
        AND     A.증권번호 = B.증권번호
    END -- END OF IF
END


