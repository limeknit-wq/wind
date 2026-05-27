
-- =============================================
-- Author:	임준용
-- Create date: 2018-04-10
-- Description:	모바일 - 자동차 비교견적 신청

-- select * from 자동차_비교견적_신청
-- =============================================
CREATE PROCEDURE [dbo].[P_M자동차_비교견적_신청]
(
    @구분             VARCHAR(15) = '' -- I:등록,U:수정,PNO:피보험자번호변경,SUC:상태변경,D:삭제,END_REQ:만기-갱신설계신청
    ,@신청번호        VARCHAR(20) = ''
    ,@신청사원코드    VARCHAR(10) = ''
    ,@보험종목        VARCHAR(20) = ''
    ,@피보험자명      VARCHAR(80) = ''
    ,@피보험자번호    VARCHAR(30) = ''
    ,@보험시작일자    VARCHAR(10) = ''
    ,@보험종료일자    VARCHAR(10) = ''
    ,@차량번호        VARCHAR(30) = ''
    ,@비교견적일자    VARCHAR(10) = ''
    ,@비교견적번호    VARCHAR(5) = ''
    ,@계약구분        VARCHAR(30) = ''
    ,@계약코드        VARCHAR(20) = ''
    ,@등록사원코드    VARCHAR(10) = ''
)   
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @N신청번호 NUMERIC(18,0)

    SET @보험시작일자 = REPLACE(@보험시작일자,'-','')
    SET @보험종료일자 = REPLACE(@보험종료일자,'-','')
    SET @피보험자번호 = REPLACE(@피보험자번호,'-','')

    IF @구분 NOT IN('I','END_REQ')
    BEGIN
        SET @N신청번호 = CASE WHEN @신청번호 = '' THEN 0 ELSE CONVERT(NUMERIC(18,0),@신청번호) END
    END

    IF @구분 NOT IN('I','END_REQ') AND EXISTS(SELECT  'X' FROM 자동차_비교견적_신청 (NOLOCK) WHERE 신청번호 = @N신청번호 AND 상태 = '완료')
    BEGIN
        RAISERROR('이미 처리된 신청내역입니다.',16,1,'','','')
        RETURN
    END

    IF @구분 = 'I' -- 등록
    BEGIN
        INSERT INTO 자동차_비교견적_신청(
            신청일자,신청사원코드,상태,보험종목,피보험자명
            ,피보험자번호
            
            -- 2018.06.22 기준 보험시작,종료일자 사용안함
            --,보험시작일자,보험종료일자

            ,차량번호,등록사원코드,등록일자
        )VALUES(
            CONVERT(VARCHAR(8),GETDATE(),112),@신청사원코드,'신청',@보험종목,@피보험자명
            ,@피보험자번호
            ,@차량번호,@등록사원코드,GETDATE()
        )
    END -- END OF IF : 등록

    IF @구분 = 'U' -- 수정
    BEGIN
        UPDATE  A
        SET     A.보험종목 = @보험종목
                ,A.피보험자명 = @피보험자명
                ,A.차량번호 = @차량번호
                ,A.수정사원코드 = @등록사원코드
                ,A.수정일자 = GETDATE()
        FROM    자동차_비교견적_신청 AS A
        WHERE   A.신청번호 = @N신청번호
    END -- END OF IF : 수정

    IF @구분 = 'PNO' -- 수정 - 피보험자번호
    BEGIN
        UPDATE  A
        SET     A.피보험자번호 = @피보험자번호
                ,A.수정사원코드 = @등록사원코드
                ,A.수정일자 = GETDATE()
        FROM    자동차_비교견적_신청 AS A
        WHERE   A.신청번호 = @N신청번호
    END -- END OF IF : 수정 - 피보험자번호

    IF @구분 = 'SUC' -- 상태변경 - 완료처리
    BEGIN
        UPDATE  A
        SET     A.상태 = '완료'
                ,A.처리사원코드 = @등록사원코드
                ,A.처리일자 = CONVERT(VARCHAR(8),GETDATE(),112)
                ,A.비교견적일자 = @비교견적일자
                ,A.비교견적번호 = @비교견적번호
                ,A.수정사원코드 = @등록사원코드
                ,A.수정일자 = GETDATE()
        FROM    자동차_비교견적_신청 AS A
        WHERE   A.신청번호 = @N신청번호
    END -- END OF IF : 상태변경 - 완료처리

    IF @구분 = 'END_REQ' -- 만기-갱신설계요청
    BEGIN
        INSERT INTO 자동차_비교견적_신청(
            신청일자,신청사원코드,상태,보험종목,피보험자명
            ,피보험자번호,차량번호,등록사원코드,등록일자
        )
        SELECT  CONVERT(VARCHAR(8),GETDATE(),112),@신청사원코드,'신청',보험종목,피보험자명
                ,피보험자번호,차량번호,@등록사원코드,GETDATE()
        FROM    자동차_계약마스터_NEW_V (NOLOCK)
        WHERE   구분 = @계약구분
        AND     계약코드 = @계약코드
    END -- END OF IF : 만기-갱신설계요청

    IF @구분 = 'D' -- 삭제
    BEGIN
        DELETE  A
        FROM    자동차_비교견적_신청 AS A
        WHERE   A.신청번호 = @N신청번호
    END -- END OF IF : 삭제
END
