
-- =============================================
-- Author:	임준용
-- Create date: 2018-05-16
-- Description:	모바일 - 증명서신발급신청

-- EXEC P_M증명서발급신청 'I','','ADMIN','C105','테스트','내부','테스트중','ADMIN'
-- EXEC P_M증명서발급신청 'U','1912','ADMIN','C105','테스트2','내부2','테스트중ㅌㅌ','ADMIN'
-- EXEC P_M증명서발급신청 'D','1912'
-- =============================================
CREATE PROCEDURE [dbo].[P_M증명서발급신청]
(
    @구분          AS VARCHAR(1) = '' -- I:등록,U:수정,D:삭제
    ,@일련번호     AS VARCHAR(20) = ''
    ,@신청사원코드 AS VARCHAR(10) = ''
    ,@증명서종류   AS VARCHAR(10) = ''
    ,@발급용도     AS VARCHAR(50) = ''
    ,@발급수신처   AS VARCHAR(50) = ''
    ,@비고         AS VARCHAR(50) = ''
    ,@등록자       AS VARCHAR(10) = ''
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @S구분               AS VARCHAR(1)
        ,@N일련번호          AS BIGINT
        ,@S증명서종류        AS VARCHAR(10)
        ,@S문서번호          AS VARCHAR(12)
        ,@S신청일자          AS VARCHAR(8)
        ,@S신청자사번        AS VARCHAR(10)
        ,@S발급대상사번      AS VARCHAR(10)
        ,@S발급대상성명      AS VARCHAR(30)
        ,@S발급대상주민번호  AS VARCHAR(13)
        ,@S발급대상직책      AS VARCHAR(10)
        ,@S발급대상입사일자  AS VARCHAR(8)
        ,@S발급대상주소      AS VARCHAR(100)
        ,@S발급대상퇴사일자  AS VARCHAR(8)
        ,@S발급용도          AS VARCHAR(50)
        ,@S발급수신처        AS VARCHAR(50)
        ,@S신청및승인상태    AS VARCHAR(10)
        ,@S승인_담당사번	  AS VARCHAR(10) 
        ,@S승인일자          AS VARCHAR(8)
        ,@S발행여부          AS VARCHAR(1)
        ,@S발행일자          AS VARCHAR(8)
        ,@S비고              AS VARCHAR(50)
        ,@S삭제여부          AS VARCHAR(1)
        ,@S삭제자사번        AS VARCHAR(10)
        ,@S결재라인          AS VARCHAR(10)
        ,@S원결재사번        AS VARCHAR(10)
        ,@S원결재자직책      AS VARCHAR(10)
        ,@S실결재자직책      AS VARCHAR(10)
        ,@S확인여부          AS VARCHAR(1)
        ,@S확인값            AS VARCHAR(2)
        ,@S재발행여부        AS VARCHAR(1)
        ,@S등록수정사번      AS VARCHAR(10)

    IF @구분 IN('U','D')
    BEGIN
        SET @N일련번호 = CASE WHEN @일련번호 = '' THEN -1 ELSE CONVERT(BIGINT,@일련번호) END 
    END

    CREATE TABLE #TMP_SP_ARGS(
        -- 구분               AS VARCHAR(1)
        일련번호           BIGINT
        ,증명서종류        VARCHAR(10)
        ,문서번호          VARCHAR(12)
        ,신청일자          VARCHAR(8)
        ,신청자사번        VARCHAR(10)
        ,발급대상사번      VARCHAR(10)
        ,발급대상성명      VARCHAR(30)
        ,발급대상주민번호  VARCHAR(13)
        ,발급대상직책      VARCHAR(10)
        ,발급대상입사일자  VARCHAR(8)
        ,발급대상주소      VARCHAR(100)
        ,발급대상퇴사일자  VARCHAR(8)
        ,발급용도          VARCHAR(50)
        ,발급수신처        VARCHAR(50)
        ,신청및승인상태    VARCHAR(10)
        ,승인_담당사번	   VARCHAR(10)
        ,승인일자          VARCHAR(8)
        ,발행여부          VARCHAR(1)
        ,발행일자          VARCHAR(8)
        ,비고              VARCHAR(50)
        ,삭제여부          VARCHAR(1)
        ,삭제자사번        VARCHAR(10)
        ,결재라인          VARCHAR(10) 
        ,원결재사번        VARCHAR(10) 
        ,원결재자직책      VARCHAR(10)
        ,실결재자직책      VARCHAR(10)
        ,확인여부          VARCHAR(1)
        ,확인값            VARCHAR(2)
        ,재발행여부        VARCHAR(1)
        ,등록수정사번      VARCHAR(10)
    )

    IF @구분 = 'I' -- 등록
    BEGIN
        INSERT INTO #TMP_SP_ARGS(
            일련번호
            ,증명서종류
            ,문서번호
            ,신청일자
            ,신청자사번
            ,발급대상사번
            ,발급대상성명
            ,발급대상주민번호
            ,발급대상직책
            ,발급대상입사일자
            ,발급대상주소
            ,발급대상퇴사일자
            ,발급용도
            ,발급수신처
            ,신청및승인상태
            ,승인_담당사번
            ,승인일자
            ,발행여부
            ,발행일자
            ,비고
            ,삭제여부
            ,삭제자사번
            ,결재라인
            ,원결재사번
            ,원결재자직책
            ,실결재자직책
            ,확인여부
            ,확인값
            ,재발행여부
            ,등록수정사번
        )
        SELECT  -1 AS 일련번호
                ,@증명서종류 AS 증명서종류
                ,'' AS 문서번호
                ,CONVERT(VARCHAR(8),GETDATE(),112) AS 신청일자
                ,사원코드 AS 신청사번
                ,사원코드 AS 발급대상사원
                ,사원명 AS 발급대상성명
                ,주민번호 AS 발급대상주민번호
                ,직책코드 AS 발급대상직책
                ,입사일자 AS 발급대상입사일자
                ,현주소1 AS 발급대상주소
                ,퇴직일자 AS 발급대상퇴사일자
                ,@발급용도 AS 발급용도
                ,@발급수신처 AS 발급수신처
                ,'00' AS 신청및승인상태 -- 신청
                ,'' AS 승인_담당사번
                ,'' AS 승인일자
                ,'F' AS 발행여부
                ,NULL AS 발행일자
                ,@비고 AS 비고
                ,'F' AS 삭제여부
                ,'' AS 삭제자사번
                ,'' AS 결재라인
                ,'' AS 원결재사번
                ,'' AS 원결재자직책
                ,'' AS 실결재자직책
                ,'' AS 확인여부
                ,'' AS 확인값
                ,'' AS 재발행여부
                ,@등록자 AS 등록수정사번
        FROM    사원마스터V (NOLOCK)
        WHERE   사원코드 = @신청사원코드
    END

    IF @구분 = 'U' -- 수정
    BEGIN
        INSERT INTO #TMP_SP_ARGS(
            일련번호
            ,증명서종류
            ,문서번호
            ,신청일자
            ,신청자사번
            ,발급대상사번
            ,발급대상성명
            ,발급대상주민번호
            ,발급대상직책
            ,발급대상입사일자
            ,발급대상주소
            ,발급대상퇴사일자
            ,발급용도
            ,발급수신처
            ,신청및승인상태
            ,승인_담당사번
            ,승인일자
            ,발행여부
            ,발행일자
            ,비고
            ,삭제여부
            ,삭제자사번
            ,등록수정사번
        )
        SELECT  일련번호
                ,증명서종류
                ,문서번호
                ,신청일자
                ,신청자사번 AS 신청사번
                ,발급대상사번 AS 발급대상사원
                ,발급대상성명
                ,발급대상주민번호
                ,발급대상직책
                ,발급대상입사일자
                ,발급대상주소
                ,발급대상퇴사일자
                ,@발급용도 AS 발급용도
                ,@발급수신처 AS 발급수신처
                ,신청및승인상태
                ,승인_담당사번
                ,승인일자
                ,발행여부
                ,발행일자
                ,@비고 AS 비고
                ,삭제여부
                ,삭제자사번
                ,@등록자 AS 등록수정사번
        FROM    사원_증명서발급신청 (NOLOCK)
        WHERE   일련번호 = @N일련번호
    END

    -- 파라미터 설정
    SELECT  @N일련번호          = 일련번호
            ,@S증명서종류       = 증명서종류
            ,@S문서번호         = 문서번호
            ,@S신청일자         = 신청일자
            ,@S신청자사번       = 신청자사번
            ,@S발급대상사번     = 발급대상사번
            ,@S발급대상성명     = 발급대상성명
            ,@S발급대상주민번호 = 발급대상주민번호
            ,@S발급대상직책     = 발급대상직책
            ,@S발급대상입사일자 = 발급대상입사일자
            ,@S발급대상주소     = 발급대상주소
            ,@S발급대상퇴사일자 = 발급대상퇴사일자
            ,@S발급용도         = 발급용도
            ,@S발급수신처       = 발급수신처
            ,@S신청및승인상태   = 신청및승인상태
            ,@S승인_담당사번    = 승인_담당사번
            ,@S승인일자         = 승인일자
            ,@S발행여부         = 발행여부
            ,@S발행일자         = 발행일자
            ,@S비고             = 비고
            ,@S삭제여부         = 삭제여부
            ,@S삭제자사번       = 삭제자사번
            ,@S결재라인         = 결재라인
            ,@S원결재사번       = 원결재사번
            ,@S원결재자직책     = 원결재자직책
            ,@S실결재자직책     = 실결재자직책
            ,@S확인여부         = 확인여부
            ,@S확인값           = 확인값
            ,@S재발행여부       = 재발행여부
            ,@S등록수정사번     = 등록수정사번
    FROM    #TMP_SP_ARGS

    IF @구분 IN('U','D')
    BEGIN
        IF NOT EXISTS(
                SELECT 'X'
                FROM    사원_증명서발급신청
                WHERE   일련번호 = @N일련번호
        ) BEGIN
            RAISERROR('잘못된 신청입니다.',16, 1, '', '', '')
            RETURN
        END

        IF NOT EXISTS(
                SELECT 'X'
                FROM    사원_증명서발급신청
                WHERE   일련번호 = @N일련번호
                AND     신청및승인상태 IN('00','05') -- 신청,반려가 아닌것
        ) BEGIN
            RAISERROR('승인진행 중 또는 이미 승인된 신청사항입니다.',16, 1, '', '', '')
            RETURN
        END
    END

    IF @구분 IN('I','U') AND EXISTS(SELECT 'X' #TMP_SP_ARGS) -- 등록,수정
    BEGIN
        PRINT(@N일련번호)

        /*
        EXEC P_CertificateIssuePgm_증명서발급및신청_저장
                @구분 -- 구분
                ,@N일련번호
                ,@S증명서종류
                ,@S문서번호
                ,@S신청일자
                ,@S신청자사번
                ,@S발급대상사번
                ,@S발급대상성명
                ,@S발급대상주민번호
                ,@S발급대상직책
                ,@S발급대상입사일자
                ,@S발급대상주소
                ,@S발급대상퇴사일자
                ,@S발급용도
                ,@S발급수신처
                ,@S신청및승인상태
                ,@S승인_담당사번
                ,@S승인일자
                ,@S발행여부
                ,@S발행일자
                ,@S비고
                ,@S삭제여부
                ,@S삭제자사번
                ,@S결재라인
                ,@S원결재사번
                ,@S원결재자직책
                ,@S실결재자직책
                ,@S확인여부
                ,@S확인값
                ,@S재발행여부
                ,@S등록수정사번
        */

        EXEC P_CertificateIssuePgm_NEW_증명서발급및신청_저장
                @구분 -- 구분
                ,@N일련번호
                ,@S증명서종류
                ,@S문서번호
                ,@S신청일자
                ,@S신청자사번
                ,@S발급대상사번
                ,@S발급대상성명
                ,@S발급대상주민번호
                ,@S발급대상직책
                ,@S발급대상입사일자
                ,@S발급대상주소
                ,@S발급대상퇴사일자
                ,@S발급용도
                ,@S발급수신처
                ,@S신청및승인상태
                ,@S승인_담당사번
                ,@S승인일자
                ,@S발행여부
                ,@S발행일자
                ,@S비고
                ,@S삭제여부
                ,@S삭제자사번
    END

    IF @구분 = 'D' -- 삭제
    BEGIN
        DELETE A
        from 사원_증명서발급신청 AS A
        WHERE 일련번호 = @N일련번호
    END
END