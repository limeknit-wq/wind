


-- EXEC P_PAY_증권번호별수수료_표준_기간_감사자료용 '202305','202305','','','','전체','전체'
-- EXEC P_PAY_증권번호별수수료_표준_기간_감사자료용 '202305','202305','','','','전체','전체'
CREATE PROC [dbo].[P_Pay_증권번호별수수료_표준_기간_감사자료용]
    @시작년월      VARCHAR(10)  =''
    ,@종료년월     VARCHAR(10)  =''
    ,@증권번호     VARCHAR(30) =''
    ,@사원코드     VARCHAR(15) =''
    ,@보험사코드   VARCHAR(15) =''
    ,@제휴사구분   VARCHAR(10) =''    --전체,생보/손보
    ,@구분         VARCHAR(10) =''
AS 
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @S_2018이전포함 VARCHAR(1)

    SET @제휴사구분 = CASE WHEN @제휴사구분 = 'L' THEN '생보'
                        WHEN @제휴사구분 = 'N' THEN '손보'
                        ELSE @제휴사구분
                      END

    SET @시작년월 = LEFT(ISNULL(@시작년월,''),6)
    SET @종료년월 = LEFT(ISNULL(@종료년월,''),6)
    SET @사원코드 = ISNULL(@사원코드,'')
    SET @증권번호 = ISNULL(@증권번호,'')
    SET @보험사코드 = ISNULL(@보험사코드,'')
    SET @제휴사구분 = ISNULL(@제휴사구분,'')

    SET @보험사코드 = (CASE WHEN @보험사코드 = '00000' THEN '' ELSE @보험사코드 END)
    SET @제휴사구분 = (CASE WHEN @제휴사구분 IN('','전체') THEN '' ELSE @제휴사구분 END)

    /* 감사용은 기간별 전체데이터 필요함
    IF @사원코드 = '' AND @증권번호 = '' AND @보험사코드 = ''
    BEGIN
        RETURN
    END
    */
    
    CREATE TABLE #결과(
        업적년월         VARCHAR(10) NULL,
        수령사원코드     VARCHAR(20) NULL,
        수령사원명       VARCHAR(50) NULL,
        모집사원         VARCHAR(1)  NULL,
        사업단           VARCHAR(50) NULL,
        본부             VARCHAR(50) NULL,
        지점             VARCHAR(50) NULL,
        센터             VARCHAR(50) NULL,
        팀               VARCHAR(50) NULL,
        사업단명         VARCHAR(100) NULL,
        본부명           VARCHAR(100) NULL,
        지점명           VARCHAR(100) NULL,
        센터명           VARCHAR(100) NULL,
        팀명             VARCHAR(100) NULL,
        증권번호         VARCHAR(50) NULL,
        상품구분         VARCHAR(50) NULL,
        상품명           VARCHAR(200) NULL,
        계약일자         VARCHAR(10)  NULL,
        제휴사명         VARCHAR(30) NULL,
        계약자명         VARCHAR(100) NULL,
        납입방법         VARCHAR(20)  NULL,
        납입회차         INT DEFAULT 0,
        최종납입일       VARCHAR(10) NULL,
        구분             VARCHAR(50) NULL,
        상세구분         VARCHAR(50) NULL,
        상태             VARCHAR(50) NULL,
        차량번호         VARCHAR(50) NULL,
        보험료           NUMERIC(18, 0) DEFAULT 0,
        환산보험료       NUMERIC(18, 0) DEFAULT 0,
        OA환산           NUMERIC(18, 0) DEFAULT 0,
        초회수수료       NUMERIC(18, 0) DEFAULT 0,
        유지수수료       NUMERIC(18, 0) DEFAULT 0,
        환수수수료       NUMERIC(18, 0) DEFAULT 0,
        OA수수료	     NUMERIC(18, 0) DEFAULT 0,
        기타수수료	     NUMERIC(18, 0) DEFAULT 0,
        수수료총액	     NUMERIC(18, 0) DEFAULT 0,
        지급수수료	     NUMERIC(18, 0) DEFAULT 0,
        자동차비례수수료 NUMERIC(18,0) DEFAULT 0,
        자동차성과수수료 NUMERIC(18,0) DEFAULT 0,
        수금수수료       NUMERIC(18,0) DEFAULT 0,
        제휴사구분       VARCHAR(50) NULL,
        보종             VARCHAR(50) NULL
    )
   -- if @구분 = '전체'   select @구분 = ''
    -- MEGA GA : 보험료/환산보험료 각각 계산할 것 (SUM 처리 하지 말것) (※2016.12.15 백성흠 추가)
    -- Pay_증권번호별수수료 테이블  PK 없어짐.

    IF @구분 = '예외'
    BEGIN
        GOTO EXC;
    END -- END OF IF

    -- 1. 기초자료생성 시작 -------------------------------------------
    -- PAY_증권번호별수수료V
    SELECT  A.업적년월, A.제휴사
            , G.NM_CODE AS 제휴사명
            ,(CASE WHEN A.제휴사 LIKE 'ISR1%' THEN '생보' ELSE '손보' END) AS 제휴사구분
            ,A.증권번호, A.계약코드, A.모집사원, A.수금사원, A.구분, A.상세구분
            , A.상태,A.상품구분
            ,(CASE
                WHEN A.상품명 IN ('','장기','자동차','일반') THEN (SELECT TOP 1 상품명 FROM 계약마스터 (NOLOCK) WHERE 증권번호 = A.증권번호 AND 제휴사 = A.제휴사)
                ELSE A.상품명 END
            ) AS 상품명
            ,A.납입회차, A.조직명, A.계약일자, A.계약자명, A.납입방법, A.차량번호
            ,A.보험료, A.환산보험료, A.최종납입일,A.초회수수료, A.유지수수료, A.환수수수료
            ,0 AS OA수수료
            ,A.기타수수료
            ,A.설계사수수료, A.관리자수수료, A.유치자수수료
            ,A.사원코드, A.수령사원코드,A.본부코드,A.지사코드,A.지점코드,A.센터코드
            ,A.팀코드,A.비고, A.등록자, A.시스템일자,A.분담금반영
            ,ISNULL(A.자동차비례수수료,0) AS 자동차비례수수료, ISNULL(A.자동차성과수수료,0) AS 자동차성과수수료
            ,ISNULL(A.수금수수료,0) AS 수금수수료
            ,ISNULL(A.보종,'') AS 보종
            ,ISNULL(A.OA환산,0) AS OA환산
    INTO    #TMP_수입기초
    FROM    PAY_증권번호별수수료 AS A (NOLOCK) 
    LEFT OUTER JOIN
            SY_HRCODE  AS G (NOLOCK)
    ON      A.제휴사 = G.CD_CODE
    AND     G.CL_CODE = 'IS01' AND G.CD_CODE <> '*'
    WHERE   A.업적년월 BETWEEN @시작년월 AND @종료년월
    AND     A.제휴사 LIKE @보험사코드+'%'
    AND     ISNULL(구분,'') = '정상'
    AND     A.수령사원코드 LIKE @사원코드+'%'
    AND     ISNULL(증권번호,'') LIKE @증권번호+'%'
    UNION ALL -- 2019-01 이전업적, Pay_증권번호별수수료_2018_v
    SELECT  A.업적년월, A.제휴사
            , G.NM_CODE AS 제휴사명
            ,(CASE WHEN A.제휴사 LIKE 'ISR1%' THEN '생보' ELSE '손보' END) AS 제휴사구분
            ,A.증권번호, A.계약코드, A.모집사원, A.수금사원, A.구분, A.상세구분
            , A.상태,A.상품구분
            ,(CASE
                WHEN A.상품명 IN ('','장기','자동차','일반') THEN (SELECT TOP 1 상품명 FROM 계약마스터 (NOLOCK) WHERE 증권번호 = A.증권번호 AND 제휴사 = A.제휴사)
                ELSE A.상품명 END
            ) AS 상품명
            ,A.납입회차, A.조직명, A.계약일자, A.계약자명, A.납입방법, A.차량번호
            ,A.보험료, A.환산보험료, A.최종납입일,A.초회수수료, A.유지수수료, A.환수수수료
            ,0 OA수수료
            ,A.기타수수료
            ,A.설계사수수료, A.관리자수수료, A.유치자수수료
            ,A.사원코드, A.수령사원코드,A.본부코드,A.지사코드,A.지점코드,A.센터코드
            ,A.팀코드,A.비고, A.등록자, A.시스템일자,A.분담금반영
            ,ISNULL(A.자동차비례수수료,0) AS 자동차비례수수료, ISNULL(A.자동차성과수수료,0) AS 자동차성과수수료
            ,ISNULL(A.수금수수료,0) AS 수금수수료
            ,ISNULL(A.보종,'') AS 보종
            ,ISNULL(A.OA환산,0) AS OA환산
    FROM    Pay_증권번호별수수료_2018 AS A (NOLOCK) 
    LEFT OUTER JOIN
            SY_HRCODE  AS G (NOLOCK)
    ON      A.제휴사 = G.CD_CODE
    AND     G.CL_CODE = 'IS01' AND G.CD_CODE <> '*'
    WHERE   A.업적년월 BETWEEN @시작년월 AND @종료년월
    AND     A.제휴사 LIKE @보험사코드+'%'
    AND     ISNULL(구분,'') = '정상'
    AND     A.수령사원코드 LIKE @사원코드+'%'
    AND     ISNULL(증권번호,'') LIKE @증권번호+'%'
    -- 1. 기초자료생성 종료 -------------------------------------------

    -- 2. 결과데이터 생성 시작 ----------------------------------------
    IF @구분 IN ('정상','전체','시책제외')
    BEGIN
        --1. 생보 + 손보[일반/자동차] : 기존 로직처럼 GROUP 처리
        INSERT #결과(
            업적년월, 수령사원코드, 수령사원명, 모집사원, 사업단, 본부, 지점, 센터, 팀, 사업단명,본부명,지점명,센터명,팀명, 증권번호, 상품구분, 상품명, 계약일자, 
            제휴사명, 계약자명, 납입방법, 납입회차, 최종납입일, 구분, 상세구분, 상태, 차량번호, 보험료, 환산보험료, OA환산, 
            초회수수료, 유지수수료, 환수수수료, OA수수료, 기타수수료, 수수료총액, 지급수수료, 자동차비례수수료, 자동차성과수수료, 수금수수료,
            제휴사구분, 보종
        )
        SELECT  업적년월
                ,수령사원코드
                ,'' AS 수령사원명
                ,'' AS 모집사원
                ,MAX(본부코드) AS 사업단
                ,MAX(지사코드) AS 본부
                ,MAX(지점코드) AS 지점
                ,MAX(센터코드)   AS 센터
                ,'' AS 팀
                ,'' AS 사업단명
                ,'' AS 본부명
                ,'' AS 지점명
                ,'' AS 센터명
                ,'' AS 팀명
                ,증권번호
                ,상품구분
                ,MAX(상품명)   AS 상품명
                ,MAX(계약일자) AS 계약일자
                ,MAX(제휴사명) AS 제휴사명
                ,MAX(계약자명) AS 계약자명
                ,납입방법
                ,납입회차
                ,MAX(최종납입일) AS 최종납입일
                ,구분
                ,상세구분
                ,상태
                ,MAX(차량번호) AS 차량번호
                
                ,MAX(ISNULL(보험료,0))   AS 보험료
                ,환산보험료      AS 환산보험료
                
                ,SUM(OA환산)     AS OA환산
                ,SUM(초회수수료) AS 초회수수료
                ,SUM(유지수수료) AS 유지수수료
                ,SUM(환수수수료) AS 환수수수료
                ,SUM(ISNULL(OA수수료,0))   AS OA수수료
                ,SUM(ISNULL(기타수수료,0)) AS 기타수수료
                ,SUM(ISNULL(초회수수료,0)+ISNULL(유지수수료,0)+ISNULL(환수수수료,0) + ISNULL(기타수수료,0)) AS 수수료총액
                  
                ,0 AS 지급수수료
                
                ,SUM(ISNULL(자동차비례수수료,0)) AS 자동차비례수수료
                ,SUM(ISNULL(자동차성과수수료,0)) AS 자동차성과수수료
                ,SUM(ISNULL(수금수수료,0)) AS 수금수수료
                ,MAX(제휴사구분) AS 제휴사구분
                ,MAX(보종) AS 보종
        FROM    #TMP_수입기초 A
        WHERE   제휴사구분 LIKE @제휴사구분+'%'
        AND     ( (제휴사구분 = '생보') OR (제휴사구분 = '손보' AND 상품구분 <> '장기') )
        GROUP BY 업적년월,수령사원코드,증권번호,상품구분,납입방법,납입회차,구분,상세구분,상태,환산보험료

        --2. 손보[장기] : 원장 그대로 저장
        INSERT #결과(
            업적년월, 수령사원코드, 수령사원명, 모집사원, 사업단, 본부, 지점, 센터, 팀, 사업단명,본부명,지점명,센터명,팀명, 증권번호, 상품구분, 상품명, 계약일자, 
            제휴사명, 계약자명, 납입방법, 납입회차, 최종납입일, 구분, 상세구분, 상태, 차량번호, 보험료, 환산보험료, OA환산, 
            초회수수료, 유지수수료, 환수수수료, OA수수료, 기타수수료, 수수료총액, 지급수수료, 자동차비례수수료, 자동차성과수수료, 수금수수료,
            제휴사구분, 보종
        )
        SELECT  업적년월,수령사원코드
                ,'' AS 수령사원명
                , '' AS 모집사원
                ,본부코드 AS 사업단
                ,지사코드 AS 본부
                ,지점코드 AS 지점
                ,센터코드 AS 센터
                ,'' AS 팀
                ,'' AS 사업단명
                ,'' AS 본부명
                ,'' AS 지점명
                ,'' AS 센터명
                ,'' AS 팀명
                ,증권번호,상품구분,상품명,계약일자,제휴사명,계약자명,납입방법,납입회차,최종납입일,구분,상세구분,
                상태,차량번호,

                보험료,
                환산보험료, 

                0 AS OA환산, 
                초회수수료, 
                유지수수료, 
                환수수수료, 
                ISNULL(OA수수료,0)   AS OA수수료, 
                ISNULL(기타수수료,0) AS 기타수수료,
                ISNULL(초회수수료,0)+ISNULL(유지수수료,0)+ISNULL(환수수수료,0)+ISNULL(기타수수료,0) AS 수수료총액,

                0 AS 지급수수료,

                ISNULL(자동차비례수수료,0) AS 자동차비례수수료, 
                ISNULL(자동차성과수수료,0) AS 자동차성과수수료,
                ISNULL(수금수수료,0)       AS 수금수수료,
                제휴사구분, 보종
        FROM    #TMP_수입기초 A
        WHERE   제휴사구분 LIKE @제휴사구분+'%'
        AND     (제휴사구분 = '손보' AND 상품구분 = '장기' )
    END -- END OF IF

    /*
    IF @구분 IN ('시책제외')
    BEGIN
        INSERT #결과(
            업적년월, 수령사원코드, 수령사원명,  사업단명, 본부명, 지점명,센터명, 팀명, 증권번호, 
            제휴사명,  구분, 상세구분, 상태, 기타수수료, 수수료총액, 지급수수료, 
            제휴사구분, 보종
        )
        SELECT  업적년월, 수금사원, 수금사원명, 본부명,지사명,지점명,센터명,팀명
                , ISNULL(증권번호,'')	AS 증권번호
                , ISNULL(A.보험사명,'') AS 보험사명

                , ISNULL(CASE WHEN 과표여부 ='Y' THEN '과표' ELSE '비과표' END,'') AS 구분
                , 지급_공제항목	AS 상세구분
                , CASE WHEN 시책여부='Y' THEN '시책' ELSE '예외처리' END AS 상태

                , SUM(ISNULL(지급액,0)-ISNULL(공제액,0))	기타수수료
                , SUM(ISNULL(지급액,0)-ISNULL(공제액,0))	수수료총액
                , 0 AS 지급수수료

                , 보험사구분
                , '' 보종

        FROM    PAY_수수료_예외처리2V A(NOLOCK)
        WHERE   업적년월 BETWEEN @시작년월 AND @종료년월
        AND     보험사코드 LIKE @보험사코드+'%'
        AND     예외처리구분 = '수입'
        AND     시책여부<>'Y' 
        AND     보험사구분 LIKE @제휴사구분
        GROUP BY 업적년월,수금사원,수금사원명,본부명,지사명,지점명,센터명,팀명,
                 증권번호,보험사명,과표여부,지급_공제항목,시책여부,보험사구분
    END
    */

    EXC: -- 예외
    IF @구분 IN ('전체','예외')
    BEGIN
        INSERT #결과(
            업적년월, 수령사원코드, 수령사원명,  사업단명, 본부명, 지점명, 센터명, 팀명, 증권번호, 
            제휴사명,  구분, 상세구분, 상태, 기타수수료, 수수료총액, 지급수수료, 
            제휴사구분, 보종
        )
        SELECT  업적년월, 수금사원, 수금사원명, 본부명,지사명,지점명,센터명,팀명
                , ISNULL(증권번호,'')	AS 증권번호
                , ISNULL(A.보험사명,'') AS 보험사명

                , ISNULL(CASE WHEN 과표여부 ='Y' THEN '과표' ELSE '비과표' END,'') AS 구분
                , 지급_공제항목	AS 상세구분
                , CASE WHEN 시책여부='Y' THEN '시책' ELSE '예외처리' END AS 상태

                , SUM(ISNULL(지급액,0)-ISNULL(공제액,0))	기타수수료
                , SUM(ISNULL(지급액,0)-ISNULL(공제액,0))	수수료총액
                , 0 AS 지급수수료

                , 보험사구분
                , '' 보종
        FROM    PAY_수수료_예외처리2V A(NOLOCK)
        WHERE   업적년월 BETWEEN @시작년월 AND @종료년월
        AND     보험사코드   LIKE @보험사코드+'%'
        AND     예외처리구분 = '수입' 
        AND     수금사원 LIKE @사원코드+'%'
        AND     보험사구분 LIKE @제휴사구분+'%'
        AND     증권번호 LIKE @증권번호+'%'
        AND     증권번호 <> ''
        GROUP BY 업적년월,수금사원,수금사원명,본부명,지사명,지점명,센터명,팀명,
                 증권번호,보험사명,과표여부,지급_공제항목,시책여부,보험사구분
    END
    -- 2. 결과데이터 생성 종료 ----------------------------------------

    -- 3.명칭설정 시작 ---------------------------------------------
    UPDATE  A
    SET     A.수령사원명 = B.사원명
    FROM    #결과 AS A
    INNER JOIN
            사원마스터 AS B (NOLOCK)
    ON      A.수령사원코드 = B.사원코드

    UPDATE  A
    SET     A.사업단명 = B.점포명
    FROM    #결과 AS A
    INNER JOIN
            점포마스터 AS B (NOLOCK)
    ON      A.사업단 = B.점포코드

    UPDATE  A
    SET     A.본부명 = B.점포명
    FROM    #결과 AS A
    INNER JOIN
            점포마스터 AS B (NOLOCK)
    ON      ISNULL(A.본부,'') = B.점포코드

    UPDATE  A
    SET     A.지점명 = B.점포명
    FROM    #결과 AS A
    INNER JOIN
            점포마스터 AS B (NOLOCK)
    ON      ISNULL(A.지점,'') = B.점포코드

    UPDATE  A
    SET     A.센터명 = B.점포명
    FROM    #결과 AS A
    INNER JOIN
            점포마스터 AS B (NOLOCK)
    ON      ISNULL(A.센터,'') = B.점포코드

    UPDATE  A
    SET     A.팀명 = B.점포명
    FROM    #결과 AS A
    INNER JOIN
            점포마스터 AS B (NOLOCK)
    ON      ISNULL(A.팀,'') = B.점포코드
    -- 3.명칭설정 종료 ---------------------------------------------

    /*
    -- 99.결과 조회 (※생보인경우 상품구분은 DEFAULT VALUE = 장기)
    SELECT 업적년월, 수령사원코드, 수령사원명, 모집사원, 사업단명, 본부명, 지점명,센터명, 팀명, 증권번호, 
           (CASE WHEN 제휴사구분 = '생보' AND 상품구분 = '' THEN '장기' ELSE 상품구분 END) AS 상품구분, 
	       상품명, 계약일자, 
           제휴사명, 계약자명, 납입방법, 납입회차, 최종납입일, 구분, 상세구분, 상태, 차량번호, 
	       보험료, 환산보험료, OA환산, 
           초회수수료, 유지수수료, 환수수수료, OA수수료, 기타수수료, 


	       (수수료총액) AS 수수료총액, 
	       (수수료총액 - OA수수료) AS 총액OA제외, 


	       지급수수료, --지급수수료는 여기 로직에서는 구하지 않는다.
	       자동차비례수수료, 자동차성과수수료, 수금수수료, 제휴사구분, 보종
     FROM #결과 A
     ORDER BY 업적년월,제휴사구분,제휴사명,수령사원코드 DESC
     */




     
    -- 99.결과 조회 (※생보인경우 상품구분은 DEFAULT VALUE = 장기)
    SELECT  업적년월,
            수령사원코드 AS 사원코드,
            수령사원명 AS 사원명,
            -- 모집사원,
            사업단명, 본부명, 지점명,센터명, 팀명,
            증권번호, 
           (CASE WHEN 제휴사구분 = '생보' AND 상품구분 = '' THEN '장기' ELSE 상품구분 END) AS 상품구분, 
	       상품명, 계약일자, 
           제휴사명, 계약자명, 납입방법, 납입회차,구분,차량번호,상세구분,최종납입일,
           상태,
	       보험료,
           -- 환산보험료,
           OA환산,
           초회수수료,OA수수료,유지수수료,환수수수료,기타수수료,
	       (수수료총액) AS 수수료총액, 
	       (수수료총액 - OA수수료) AS 총액OA제외, 
           -- 수금수수료,자동차비례수수료,자동차성과수수료,제휴사구분,
           보종
	       -- 지급수수료, --지급수수료는 여기 로직에서는 구하지 않는다.
     FROM #결과 A
     ORDER BY 업적년월,제휴사구분,제휴사명,수령사원코드 DESC


     


     DROP TABLE #결과
END
