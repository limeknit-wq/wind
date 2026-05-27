
-- =============================================
-- Author:	임준용
-- Create date: 2017-11-20
-- Description:	모바일 - 계약정보 자동차 조회

-- exec P_M계약조회_자동차_V2 1,20,'20000101','20190501','0000000000','','','','','','admin'
-- exec P_M계약조회_자동차_V2 1,20,'20170531','20170630','0000000001','','','','','',''

-- exec P_M계약조회_자동차_V2 1,20,'2020-07-01','2021-01-01','0000000000','','','','','','admin'
-- =============================================
CREATE PROCEDURE [dbo].[P_M계약조회_자동차_V2]
(
    @페이지번호    int -- 현재 페이지번호
    ,@레코드수     int -- 페이지당 출력할 레코드 갯수
    ,@시작일자     varchar(10) = ''
    ,@종료일자     varchar(10) = ''
    ,@점포코드     varchar(20) = ''
    ,@수금사원코드 varchar(20) = ''
    ,@피보험자명   varchar(100) = ''
    ,@증권번호     varchar(50) = ''
    ,@차량번호     varchar(50) = ''
    ,@보험사코드   varchar(15) = ''

    ,@로그인사원코드 varchar(20) = ''
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE 
        @N시작번호  INT
        ,@N끝번호   INT
        ,@N전체건수 INT

    -- 페이징용 변수설정
    SET @N시작번호 = ((@페이지번호 - 1) * @레코드수) + 1
    SET @N끝번호 = @레코드수 * (@페이지번호)

    SET @시작일자 = REPLACE(@시작일자,'-','')
    SET @종료일자 = REPLACE(@종료일자,'-','')
    SET @종료일자 = (CASE WHEN @종료일자 < @시작일자 THEN LEFT(@시작일자,6)+'31' ELSE @종료일자 END)
    SET @보험사코드 = ISNULL(@보험사코드,'')
    SET @증권번호 = ISNULL(@증권번호,'')
    SET @피보험자명 = ISNULL(@피보험자명,'')
    SET @차량번호 = ISNULL(@차량번호,'')
    SET @수금사원코드 = ISNULL(@수금사원코드,'')
    
    SET @보험사코드 = (CASE WHEN @보험사코드 IN ('ISR100','ISR200') THEN LEFT(@보험사코드,4)  ELSE @보험사코드 END)

    -- 권한체크
    IF (SELECT DBO.F_M사원_조직권한체크(@로그인사원코드)) = 'N'
    BEGIN
        SET @수금사원코드 = @로그인사원코드
        SET @점포코드 = (SELECT 직상점포코드 FROM 사원마스터V (NOLOCK) WHERE 사원코드 = @수금사원코드)
    END

    -- 1. 대상사원조회
    SELECT  사원코드
    INTO    #TMP_대상사원
    FROM    사원마스터V AS A (NOLOCK)
    INNER JOIN
            F_ORG_TOPDOWN(@점포코드) AS B
    ON      A.직상점포코드 = B.점포코드
    WHERE   A.사원코드 LIKE CASE WHEN @수금사원코드 = '' THEN '%' ELSE @수금사원코드 END

    -- 2. 대상계약
    SELECT  A.계약번호,A.계약일자
    INTO    #TMP_계약
    FROM    자동차_계약마스터 AS A (NOLOCK)
    INNER JOIN
            #TMP_대상사원 AS B
    ON      A.수금사원코드 = B.사원코드
    WHERE   A.계약일자 BETWEEN @시작일자 AND @종료일자
    AND     A.보험사코드 LIKE @보험사코드 + '%'
    AND     ISNULL(A.피보험자명,'') LIKE CASE WHEN @피보험자명 = '' THEN '%' ELSE '%'+@피보험자명+'%' END 
    AND     ISNULL(A.차량번호,'') LIKE CASE WHEN @차량번호 = '' THEN '%' ELSE '%'+@차량번호+'%' END 
    AND     ISNULL(A.증권번호,'') LIKE CASE WHEN @증권번호 = '' THEN '%' ELSE @증권번호+'%' END 

    -- 결과대상생성
    SELECT  ROW_NUMBER() OVER(ORDER BY 계약일자 DESC) AS 번호
            ,계약번호,계약일자
    INTO    #TMP_결과
    FROM    #TMP_계약

    SET @N전체건수 = @@ROWCOUNT

    CREATE INDEX IDX2 ON #TMP_결과(번호)

    -- 페이징적용
    DELETE  A
    FROM    #TMP_결과 AS A
    WHERE   NOT(번호 BETWEEN @N시작번호 AND @N끝번호)

    -- 최종결과
    SELECT  A.계약번호 AS 계약코드
            ,B.구분,B.보험사코드,B.차량번호,B.증권번호,B.보험사명,B.수금사원코드
            ,B.수금사원명
            ,B.보험종목명 AS 보험종목
            ,LEFT(A.계약일자,4)+'-'+SUBSTRING(A.계약일자,5,2)+'-'+RIGHT(A.계약일자,2) AS 계약일자
            ,B.계약자명,B.피보험자번호,B.피보험자명,B.보험시작일자,B.보험종료일자,B.최종보험료
            ,B.계약상태명 AS 계약상태
            ,(B.사업단명
                +CASE WHEN ISNULL(B.본부명,'') = '' THEN '' ELSE '>'+B.본부명 END
                +CASE WHEN ISNULL(B.지점명,'') = '' THEN '' ELSE '>'+B.지점명 END
                +CASE WHEN ISNULL(B.센터명,'') = '' THEN '' ELSE '>'+B.센터명 END
                +CASE WHEN ISNULL(B.팀명,'') = '' THEN '' ELSE '>'+B.팀명 END
            ) AS 영업조직
            ,@N전체건수 AS 전체건수
    FROM    #TMP_결과 AS A
    INNER JOIN
            자동차_계약마스터_NEW_V AS B (NOLOCK)
    ON      A.계약번호 = B.계약코드
END




