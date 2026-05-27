
-- =============================================
-- Author:	임준용
-- Create date: 2017-10-15
-- Description:	모바일 - 계약정보 조회

-- exec P_M계약조회_V2 1,20,'장기','20190101','99991231','0000000000','','','','','','admin'
-- exec P_M계약조회_V2 1,20,'일반','20180315','99991231','0000000000','','','','','','admin'

-- exec P_M계약조회_V2 1,20,N'장기',N'2021-12-01',N'2021-02-28',N'0000003279',N'',N'',N'',N'',N'',N'm210645'
-- =============================================
CREATE PROCEDURE [dbo].[P_M계약조회_V2]
(
    @페이지번호    int -- 현재 페이지번호
    ,@레코드수     int -- 페이지당 출력할 레코드 갯수
    ,@계약구분     varchar(20) = '' -- 장기,일반
    ,@시작일자     varchar(10) = ''
    ,@종료일자     varchar(10) = ''
    ,@점포코드     varchar(15) = ''
    ,@수금사원코드 varchar(20) = ''
    ,@계약자명     varchar(100) = ''
    ,@증권번호     varchar(15) = ''
    ,@보험사코드   varchar(15) = ''
    ,@수납상태     varchar(50) = ''
    ,@로그인사원   varchar(20) = ''
)   
AS
BEGIN
    SET NOCOUNT ON;

    IF @계약구분 = '일반'
    BEGIN
        EXEC P_M계약조회_V2_일반
            @페이지번호
            ,@레코드수
            ,'일반' -- @계약구분
            ,@시작일자
            ,@종료일자
            ,@점포코드
            ,@수금사원코드
            ,@계약자명
            ,@증권번호
            ,@보험사코드
            ,@수납상태
            ,@로그인사원

        RETURN
    END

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
    SET @계약자명 = ISNULL(@계약자명,'')
    SET @증권번호 = ISNULL(@증권번호,'')
    
    SET @보험사코드 = (CASE WHEN @보험사코드 IN ('ISR100','ISR200') THEN LEFT(@보험사코드,4)  ELSE @보험사코드 END)

    -- 권한체크
    IF (SELECT DBO.F_M사원_조직권한체크(@로그인사원)) = 'N'
    BEGIN
        SET @수금사원코드 = @로그인사원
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
    SELECT  A.보험사코드,A.증권번호,A.보종코드,A.계약일자
    INTO    #TMP_계약
    FROM    계약마스터2V AS A (NOLOCK)
    INNER JOIN
            #TMP_대상사원 AS B
    ON      A.수금사원코드 = B.사원코드
    WHERE   A.계약일자 BETWEEN @시작일자 AND @종료일자
    AND     A.보험사코드 LIKE @보험사코드 + '%'
    AND     ISNULL(A.계약자명,'')   LIKE CASE WHEN @계약자명 = '' THEN '%' ELSE '%'+@계약자명+'%' END 
    AND     A.증권번호   LIKE CASE WHEN @증권번호 = '' THEN '%' ELSE @증권번호+'%' END 
    AND     ISNULL(A.수납상태,'')   LIKE CASE WHEN @수납상태 = '' THEN '%' ELSE @수납상태+'%' END 

    -- 계약구분처리
    IF @계약구분 = '일반'
    BEGIN
        DELETE  A
        FROM    #TMP_계약 AS A
        WHERE   ISNULL(A.보종코드, '없음') <> '일반'
    END
    ELSE
    BEGIN
        DELETE  A
        FROM    #TMP_계약 AS A
        WHERE   ISNULL(A.보종코드, '없음') = '일반'
    END -- END OF IF

    -- 결과대상생성
    SELECT  ROW_NUMBER() OVER(ORDER BY 계약일자 DESC) AS 번호
            ,보험사코드,증권번호,보종코드,계약일자
    INTO    #TMP_결과
    FROM    #TMP_계약

    SET @N전체건수 = @@ROWCOUNT

    CREATE INDEX IDX2 ON #TMP_결과(번호)

    -- 페이징적용
    DELETE  A
    FROM    #TMP_결과 AS A
    WHERE   NOT(번호 BETWEEN @N시작번호 AND @N끝번호)

    -- 최종결과
    SELECT  A.보험사코드,A.증권번호,B.보험사명,A.보종코드,B.수금사원코드
            ,B.수금_사원명 AS 수금사원명
            ,LEFT(A.계약일자,4)+'-'+SUBSTRING(A.계약일자,5,2)+'-'+RIGHT(A.계약일자,2) AS 계약일자
            ,B.계약자명
            ,B.계약상태명 AS 계약상태
            ,B.상품명,B.원보험료,B.수납상태
            ,(B.수금_사업단명
                +CASE WHEN ISNULL(B.수금_본부명,'') = '' THEN '' ELSE '>'+B.수금_본부명 END
                +CASE WHEN ISNULL(B.수금_지점명,'') = '' THEN '' ELSE '>'+B.수금_지점명 END
                +CASE WHEN ISNULL(B.수금_센터명,'') = '' THEN '' ELSE '>'+B.수금_센터명 END
                +CASE WHEN ISNULL(B.수금_팀명,'') = '' THEN '' ELSE '>'+B.수금_팀명 END
            ) AS 영업조직
            ,@N전체건수 AS 전체건수
    FROM    #TMP_결과 AS A
    INNER JOIN
            계약마스터2V AS B (NOLOCK)
    ON      A.보험사코드 = B.보험사코드
    AND     A.증권번호 = B.증권번호
END