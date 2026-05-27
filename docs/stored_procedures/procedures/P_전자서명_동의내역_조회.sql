

-- =============================================
-- Author: 임준용
-- Create date: 2021-05-17
-- Description: 전자서명 데이터 조회

-- exec P_전자서명_동의내역_조회 '입력정보_FC','210806182907KC948913','M218459'
-- exec P_전자서명_동의내역_조회 '문서','210715183320KC690960','M218231'
-- =============================================
CREATE PROCEDURE [dbo].[P_전자서명_동의내역_조회]
(
    @구분                   VARCHAR(20) = ''
    ,@TX_SEQ_NO             VARCHAR(25) = '' -- KCB본인인증 일련번호
    ,@사원코드              VARCHAR(15) = ''
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @S인증구분        VARCHAR(10) -- 전문구분[SMS]

    IF @구분 = '입력정보_FC'
    BEGIN
        -- 유치사원=지점장/사업단장
        -- 실유치사원=해당 사원을 실재 유치한 사원
        SELECT  A.사원코드,B.사원명
                ,CONVERT(VARCHAR(8),A.등록일자,112) AS 등록일자
                ,B.사업단명,B.본부명,B.지점명
                ,LEFT(B.주민번호,6) AS 주민번호
                ,B.현주소우편번호 AS 우편번호
                ,B.현주소1 AS 주소1
                ,B.현주소2 AS 주소2
                ,B.휴대폰
                ,B.이메일
                ,ISNULL(B.유치자코드,'') AS 실유치사원코드
                ,ISNULL(B.유치자명,'') AS 실유치사원명
                ,C.사원명 AS 유치사원명
                ,LEFT(C.주민번호,6) AS 유치사원_주민번호
                ,B.사업단명 AS 유치사원_사업단명
                ,B.본부명 AS 유치사원_본부명
                ,B.지점명 AS 유치사원_지점명
                ,(CASE WHEN B.직급코드_new IN('B00','A00') THEN 'Y' ELSE ISNULL(D.전자서명_완료여부,'N') END) AS 지점장_서명여부 -- 사업단장은 상위가 없음-무조건 Y처리, [사업단장,대표이사] ,공용코드 : IS10
        FROM    전자서명_동의내역 AS A (NOLOCK)
        INNER JOIN
                사원마스터V AS B (NOLOCK)
        ON      A.사원코드 = B.사원코드
        LEFT OUTER JOIN
                사원마스터V AS C (NOLOCK)
        ON      A.지점장사원코드 = C.사원코드
        LEFT OUTER JOIN
                전자서명 AS D (NOLOCK) -- 지점장서명여부 확인
        ON      C.사원코드 = D.사원코드
        WHERE   A.사원코드 = @사원코드
        AND     A.TX_SEQ_NO = @TX_SEQ_NO
    END -- END OF IF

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
        -- 유치사원=지점장/사업단장
        -- 실유치사원=해당 사원을 실재 유치한 사원
        SELECT  A.사원코드,B.사원명
                ,CONVERT(VARCHAR(8),A.등록일자,112) AS 등록일자
                ,B.사업단
                ,B.사업단명,B.본부명,B.지점명
                ,LEFT(B.주민번호,6) AS 주민번호
                ,B.주민번호 AS 주민번호_전체
                ,B.현주소우편번호 AS 우편번호
                ,B.현주소1 AS 주소1
                ,B.현주소2 AS 주소2
                ,B.휴대폰
                ,B.이메일
                ,dbo.UFN_GET_NMCODE('IS10',직급이력.직급코드) AS 직급명
                ,B.입사일자
                ,ISNULL(B.유치자코드,'') AS 실유치사원코드
                ,ISNULL(B.유치자명,'') AS 실유치사원명
                ,계좌.계좌번호
                ,계좌.예금주
                ,dbo.UFN_GET_NMCODE('SY24',계좌.은행코드) AS 은행명
                ,A.전자서명_파일_BASE64
                ,A.전자서명_파일유형
                ,C.사원명 AS 유치사원명
                ,LEFT(C.주민번호,6) AS 유치사원_주민번호
                ,C.주민번호 AS 유치사원_주민번호_전체
                ,C.사업단명 AS 유치사원_사업단명
                ,C.본부명 AS 유치사원_본부명
                ,C.지점명 AS 유치사원_지점명
                ,ISNULL(D.전자서명_완료여부,'N') AS 지점장_서명여부
                ,D.전자서명_파일_BASE64 AS 유치사원_전자서명_파일_BASE64
                ,D.전자서명_파일유형 AS 유치사원_전자서명_파일유형
                ,CONVERT(VARCHAR(20),A.등록일자,120) AS 최종서명일시
                ,CONVERT(VARCHAR(4),A.등록일자,112) AS 서명년도 -- YYYY
                ,RIGHT(CONVERT(VARCHAR(4),A.등록일자,112),2) AS 서명년도2 -- YY
                ,RIGHT(CONVERT(VARCHAR(6),A.등록일자,112),2) AS 서명월 -- MM
                ,RIGHT(CONVERT(VARCHAR(8),A.등록일자,112),2) AS 서명일 -- DD

                -- 2023-11-20, 시점별문서기능추가로 시점구부자추가
                ,(CASE
                    WHEN ISNULL(B.입사일자,'') <= '20231119' THEN '20231119' -- 2023-11-19일까지 사용한 문서
                    WHEN ISNULL(B.입사일자,'') <= '20240312' THEN '20240312' -- 2024-03-12일까지 사용한 문서
                    WHEN ISNULL(B.입사일자,'') <= '20250921' THEN '20250921' -- 2025-09-21일까지 사용한 문서
                    ELSE '99991231' -- 현문서
                END) AS 문서기준일자
        FROM    전자서명_동의내역 AS A (NOLOCK)
        INNER JOIN
                사원마스터V AS B (NOLOCK)
        ON      A.사원코드 = B.사원코드
        LEFT OUTER JOIN
                사원마스터V AS C (NOLOCK)
        ON      A.지점장사원코드 = C.사원코드
        LEFT OUTER JOIN
                전자서명 AS D (NOLOCK) -- 지점장서명여부 확인
        ON      C.사원코드 = D.사원코드
        LEFT OUTER JOIN
                사원_직급변경이력 AS 직급이력 (NOLOCK)
        ON      A.사원코드 = 직급이력.사원코드
        AND     CONVERT(VARCHAR(8),A.등록일자,112) BETWEEN 직급이력.시작일자 AND 직급이력.종료일자
        LEFT OUTER JOIN
                사원_계좌정보 AS 계좌 (NOLOCK)
        ON      A.사원코드 = 계좌.사원코드
        AND     CONVERT(VARCHAR(8),A.등록일자,112) BETWEEN 계좌.시작일자 AND 계좌.종료일자 -- 데이터 안나오더라도 적용, 계좌정보는 사내문서에서만 출력됨으로 담당자가 처리가능, 조하나 팀장
        -- AND     계좌.종료일자 = '99991231'
        WHERE   A.사원코드 = @사원코드
        AND     A.TX_SEQ_NO = @TX_SEQ_NO
    END -- END OF IF
    
END