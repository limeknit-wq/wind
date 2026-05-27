
-- =============================================
-- Author:	임준용
-- Create date: 2018-05-03
-- Description:	모바일 - 계약정보 조회

-- exec P_M신계약조회 1,20,'생보','20180101','99991231','0000000001','','','','','admin'

-- exec P_M신계약조회 1,20,N'생보',N'2020-08-01',N'2020-08-31',N'0000001371',N'M430957',N'',N'',N'',N'M430957'
-- =============================================
CREATE PROCEDURE [dbo].[P_M신계약조회]
(
    @페이지번호    int -- 현재 페이지번호
    ,@레코드수     int -- 페이지당 출력할 레코드 갯수
    ,@보험사구분   varchar(15) = '' -- 생보,손보
    ,@시작일자     varchar(10) = ''
    ,@종료일자     varchar(10) = ''
    ,@점포코드     varchar(15) = ''
    ,@모집사원코드 varchar(20) = ''
    ,@계약자명     varchar(100) = ''
    ,@증권번호     varchar(15) = ''
    ,@보험사코드   varchar(15) = ''
    ,@로그인사원   varchar(20) = ''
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
    SET @보험사코드 = ISNULL(@보험사코드,'')
    SET @계약자명 = ISNULL(@계약자명,'')
    SET @증권번호 = ISNULL(@증권번호,'')
    
    SET @보험사코드 = (CASE WHEN @보험사코드 IN ('ISR100','ISR200') THEN LEFT(@보험사코드,4)  ELSE @보험사코드 END)

    -- 권한체크
    IF (SELECT DBO.F_M사원_조직권한체크(@로그인사원)) = 'N'
    BEGIN
        SET @모집사원코드 = @로그인사원
        SET @점포코드 = (SELECT 직상점포코드 FROM 사원마스터V (NOLOCK) WHERE 사원코드 = @모집사원코드)
    END

    -- 1. 대상사원조회
    SELECT  사원코드
    INTO    #TMP_대상사원
    FROM    사원마스터V AS A (NOLOCK)
    INNER JOIN
            F_ORG_TOPDOWN(@점포코드) AS B
    ON      A.직상점포코드 = B.점포코드
    WHERE   A.사원코드 LIKE CASE WHEN @모집사원코드 = '' THEN '%' ELSE @모집사원코드 END
    
    -- 2. 대상계약
    SELECT  A.보험사코드,A.증권번호,A.보종코드,A.계약일자
    INTO    #TMP_계약
    FROM    계약마스터2V AS A (NOLOCK)
    INNER JOIN
            #TMP_대상사원 AS B
    ON      A.모집사원코드 = B.사원코드
    WHERE   A.계약일자 BETWEEN @시작일자 AND @종료일자
    AND     A.보험사코드 LIKE (CASE @보험사구분
                                    WHEN '생보' THEN 'ISR1%'
                                    WHEN '손보' THEN 'ISR2%'
                                    ELSE ''
                              END)
    AND     A.보험사코드 LIKE @보험사코드 + '%'
    AND     A.계약자명   LIKE CASE WHEN @계약자명 = '' THEN '%' ELSE '%'+@계약자명+'%' END 
    AND     A.증권번호   LIKE CASE WHEN @증권번호 = '' THEN '%' ELSE @증권번호+'%' END 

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
    SELECT  A.보험사코드,A.증권번호,B.보험사명,A.보종코드,B.모집사원코드
            ,B.모집_사원명 AS 모집사원명
            ,LEFT(A.계약일자,4)+'-'+SUBSTRING(A.계약일자,5,2)+'-'+RIGHT(A.계약일자,2) AS 계약일자
            ,B.계약자명
            ,B.계약상태명 AS 계약상태
            ,B.상품명,B.원보험료,B.수납상태
            ,(B.모집_사업단명
                +CASE WHEN ISNULL(B.모집_본부명,'') = '' THEN '' ELSE '>'+B.모집_본부명 END
                +CASE WHEN ISNULL(B.모집_지점명,'') = '' THEN '' ELSE '>'+B.모집_지점명 END
                +CASE WHEN ISNULL(B.모집_센터명,'') = '' THEN '' ELSE '>'+B.모집_센터명 END
                +CASE WHEN ISNULL(B.모집_팀명,'') = '' THEN '' ELSE '>'+B.모집_팀명 END
            ) AS 영업조직
            ,@N전체건수 AS 전체건수
    FROM    #TMP_결과 AS A
    INNER JOIN
            계약마스터2V AS B (NOLOCK)
    ON      A.보험사코드 = B.보험사코드
    AND     A.증권번호 = B.증권번호
END