

-- =============================================
-- Author: 임준용
-- Create date: 2021-05-17
-- Description: 전자서명 데이터 조회
-- =============================================
CREATE PROCEDURE [dbo].[P_전자서명_동의내역_조회_백업_20210713]
(
    @구분                   VARCHAR(10) = ''
    ,@TX_SEQ_NO             VARCHAR(25) = '' -- KCB본인인증 일련번호
    ,@사원코드              VARCHAR(15) = ''
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @S인증구분        VARCHAR(10) -- 전문구분[SMS]

    IF @구분 = '입력정보'
    BEGIN
        SELECT  A.사원코드,B.사원명
                ,CONVERT(VARCHAR(8),A.등록일자,112) AS 등록일자
                ,B.사업단명,B.본부명,B.지점명
                ,LEFT(B.주민번호,6) AS 주민번호
        FROM    전자서명_동의내역 AS A (NOLOCK)
        INNER JOIN
                사원마스터V AS B (NOLOCK)
        ON      A.사원코드 = B.사원코드
        WHERE   A.사원코드 = @사원코드
        AND     A.TX_SEQ_NO = @TX_SEQ_NO
    END -- END OF IF

    IF @구분 = '문서'
    BEGIN
        SELECT  A.사원코드,B.사원명
                ,LEFT(전자서명_등록일자,4) AS 등록일자_년
                ,RIGHT(LEFT(전자서명_등록일자,6),2) AS 등록일자_월
                ,RIGHT(전자서명_등록일자,2) AS 등록일자_일
                ,C.사원명 AS 지점장사원명
                ,A.전자서명_파일_BASE64
                ,A.전자서명_파일유형
                ,B.사업단명,B.본부명,B.지점명
        FROM    전자서명 AS A (NOLOCK)
        INNER JOIN
                사원마스터V AS B (NOLOCK)
        ON      A.사원코드 = B.사원코드
        LEFT OUTER JOIN
                사원마스터 AS C (NOLOCK)
        ON      A.지점장사번 = C.사원코드
        WHERE   A.사원코드 = @사원코드
        AND     A.TX_SEQ_NO = @TX_SEQ_NO
    END -- END OF IF
END
