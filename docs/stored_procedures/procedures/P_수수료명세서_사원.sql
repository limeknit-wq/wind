
-- =============================================
-- Author:		오종민
-- Create date: 2017.09.11
-- Description:	수수료 명세서
-- 수정 : 신메가넷 이관에 의한 전체적 변경, 임준용, 2020-04-02

-- 이관적업
-- exec P_수수료명세서_사원 '수수료결과','202007','M630149','0000000006'
-- exec P_수수료명세서_사원 '당월업적','202007','M630149','0000000006'
-- exec P_수수료명세서_사원 '유지계약','202007','M630149','0000000006'
-- exec P_수수료명세서_사원 'OV','202007','M630149','0000000006'
-- exec P_수수료명세서_사원 '기타','202007','M630149','0000000006'
-- exec P_수수료명세서_사원 '수수료합계','202007','M630149','0000000006'


-- exec P_수수료명세서_사원 N'OV',N'202003',N'M430537',N'0000000010'
-- =============================================
CREATE PROCEDURE [dbo].[P_수수료명세서_사원](
    @조회구분   VARCHAR(20)	= ''
    ,@업적년월  VARCHAR(8)	= ''
    ,@사원코드  VARCHAR(10)	= ''
    ,@본부코드  VARCHAR(10) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

    DECLARE
        @N마감일자      VARCHAR(10)
        ,@N마감시작일자 VARCHAR(10)
        ,@N수수료총계   NUMERIC(18, 0)

    SET @N마감시작일자 = LEFT(@업적년월, 6) + '01'
    SET @N마감일자 = CONVERT(VARCHAR(8), DATEADD(DD, -1, DATEADD(MM, 1, @N마감시작일자)), 112)
    SET @N수수료총계 = 0

    -- 결과테이블
	-------------------------------------------------------------------//시작
    CREATE TABLE #당월업적(
        수수료명    VARCHAR(100) NULL
        ,보험사코드 VARCHAR(10) NULL
        ,보험사명   VARCHAR(30) NULL

        ,장기_건수            INT DEFAULT 0
        ,장기_보험료          NUMERIC(13,0) DEFAULT 0
        ,장기_환산보험료      NUMERIC(13,0) DEFAULT 0
        ,장기_수수료          NUMERIC(13,0) DEFAULT 0
        ,일반_건수            INT DEFAULT 0
        ,일반_보험료          NUMERIC(13,0) DEFAULT 0
        ,일반_수수료          NUMERIC(13,0) DEFAULT 0
        ,자동차_건수          INT DEFAULT 0
        ,자동차_보험료        NUMERIC(13,0) DEFAULT 0
        ,자동차_수수료        NUMERIC(13,0) DEFAULT 0
        ,신계약_장기_건수     INT DEFAULT 0
        ,신계약_장기_수수료   NUMERIC(13,0) DEFAULT 0
        ,유지계약_장기_건수   INT DEFAULT 0
        ,유지계약_장기_수수료 NUMERIC(13,0) DEFAULT 0
        ,건수                 INT DEFAULT 0
        ,수수료               NUMERIC(13,0) DEFAULT 0

        ,본부코드 VARCHAR(10) NULL
        ,지사코드 VARCHAR(10) NULL
        ,지점코드 VARCHAR(10) NULL
        ,센터코드 VARCHAR(10) NULL
        ,팀코드   VARCHAR(10) NULL
    )

	CREATE TABLE #TMP(
	  보험사명    VARCHAR(100) 
	 ,상품종류    VARCHAR(50)
	 ,건수        INT DEFAULT 0
	 ,보험료      NUMERIC(18,0) DEFAULT 0
	 ,환산보험료  NUMERIC(18,0) DEFAULT 0
	 ,수수료      NUMERIC(18,0) DEFAULT 0
	)

	CREATE TABLE #임시_수수료상세_사원(
	   업적년월    VARCHAR(6) 
	  ,사원코드    VARCHAR(10) 
	  ,제휴사      VARCHAR(10) 
	  ,증권번호    VARCHAR(50) 
	  ,회차        INT DEFAULT 0
	  ,상품종류    VARCHAR(50) 
	  ,지급구분    VARCHAR(50) 
	  ,수수료명    VARCHAR(100) 
	  ,수수료구분  VARCHAR(50) 
	  ,납입보험료  NUMERIC(18,0) DEFAULT 0
	  ,환산보험료  NUMERIC(18,0) DEFAULT 0
	  ,지급액      NUMERIC(18,0) DEFAULT 0
	 )
	-------------------------------------------------------------------//끝

    IF @조회구분 = '수수료결과' -- ds_result
    BEGIN
        SELECT  사원코드
                ,사원명 + ' (' + 직책 + ')' AS 사원직책
                , '소속 : ' + 사업단명
                    + (CASE WHEN ISNULL(본부명, '') <> '' THEN ' / ' + 본부명 ELSE '' END)
                    + (CASE WHEN ISNULL(지점명, '') <> '' THEN ' / ' + 지점명 ELSE '' END)
                    + (CASE WHEN ISNULL(센터명, '') <> '' THEN ' / ' + 센터명 ELSE '' END)
                    + (CASE WHEN ISNULL(팀명, '') <> '' THEN ' / ' + 팀명 ELSE '' END) AS 사원조직
                , LEFT(@업적년월, 4) + '년 ' + RIGHT(@업적년월, 2) + '월' AS 업적월
                , 사업단
                ,@N수수료총계 AS 수수료합계
				,convert(varchar(50),'') as 수수료직급
				,convert(numeric(18,0),0) as 고용보험
				,convert(numeric(18,0),0) as 산재보험
        INTO    #TMP_사원정보
        FROM    사원마스터V (NOLOCK)
        WHERE   사원코드 = @사원코드

		SELECT	사원코드
				,ABS(SUM(CASE WHEN RTRIM(LTRIM(수수료명)) = '산재보험' THEN 지급액 ELSE 0 END)) AS 산재보험
				,ABS(SUM(CASE WHEN RTRIM(LTRIM(수수료명)) = '고용보험' THEN 지급액 ELSE 0 END)) AS 고용보험
		INTO	#고용산재보험
		FROM	수수료상세_사원 (NOLOCK)
		WHERE	업적년월 = @업적년월
		AND		사원코드 = @사원코드
		AND		RTRIM(LTRIM(수수료명)) IN ('산재보험','고용보험')
		group by 사원코드


		--UPDATE	A
		--SET		A.산재보험 = B.산재보험
		--		,A.고용보험 = B.고용보험
		--FROM	#TMP_사원정보 A
		--INNER JOIN
		--		#고용산재보험 B (NOLOCK)
		--ON		A.사원코드 = B.사원코드

		--※매월 자료 백업함 : 수수료계약업로드_메가리치  + 수수료계약업로드_메가리치_백업(※2021.04.29 백성흠)
		IF @본부코드 = '0000000003'  --메가리치
        BEGIN
		     IF EXISTS(SELECT 'X'
		     		     FROM 수수료계약업로드_메가리치 (NOLOCK)
		     		    WHERE 적용월 = @업적년월 
		     		      AND 수금사원 = @사원코드
					    )
             BEGIN
		          update a
		             set a.수수료직급 = isnull(( select top 1 LTRIM(RTRIM(수수료직급))
		          						           from 수수료계약업로드_메가리치 (nolock)
		          						          where 적용월 = @업적년월 
		          						            and 수금사원 = @사원코드
		          						            and 계약일자 = @업적년월 -- 계약일자 6자리로 들어감
		          						       ),'')
		            from #TMP_사원정보 a
             END
			 ELSE
             BEGIN  --백업자료 사용
		          update a
		             set a.수수료직급 = isnull(( select top 1 LTRIM(RTRIM(수수료직급))
		          						           from 수수료계약업로드_메가리치_백업 (nolock)
		          						          where 적용월 = @업적년월 
		          						            and 수금사원 = @사원코드
		          						            and 계약일자 = @업적년월 -- 계약일자 6자리로 들어감
		          						       ),'')
		            from #TMP_사원정보 a
             END
        END

        -- 2021-09-13 추가, 메가에프
		IF @본부코드 = '0000004683'
        BEGIN
		     UPDATE A
		     SET A.수수료직급 = ISNULL(( SELECT TOP 1 LTRIM(RTRIM(수수료직급))
		          						    FROM 수수료계약업로드_메가에프 (NOLOCK)
		          						    WHERE 적용월 = @업적년월 
		          						    AND 수금사원 = @사원코드
		          						    AND 계약일자 = @업적년월 -- 계약일자 6자리로 들어감
		          						),'')
		    FROM #TMP_사원정보 A
        END -- END OF IF

        IF @업적년월 < '201710'
        BEGIN
		    IF @본부코드 = '0000000003'  --메가리치
            BEGIN
                  SELECT  LEFT(A.업적년월,4)+'-'+RIGHT(A.업적년월,2)
				     + (case when b.사업단 = '0000000003' and b.수수료직급 <> '' then ' ('+b.수수료직급+')' else '' end) AS 업적년월
                        ,A.사원코드,B.사원직책,B.사원조직,B.사업단
                        ,ISNULL(A.기타지급공제세전건수,0)+ISNULL(A.기타지급세전,0) AS 예외과표, A.세전지급액 AS 과표합계, (A.소득세 + A.주민세) AS 원천세, A.기타공제세전 AS 원천세기공제
                        , A.세후지급액 as 세후지급액 , A.기타지급세전 AS 기지급공제
                        , (A.세후지급액 - isnull(A.기타지급세전,0)) AS 최종세후지급액
                        , (A.기타지급세후 + A.기타공제세후) AS 세후지급공제
                        , A.전월미환수잔액 AS 전월금액, A.당월환수금액 AS 당월환수액, A.당월미환수잔액 AS 잔액
                        , ISNULL((SELECT SUM(금액) FROM 수수료적립 (NOLOCK) WHERE 사원코드 = A.사원코드 AND 적립일자 < @N마감시작일자 ), 0) AS 전월잔액
                        , ISNULL((SELECT SUM(금액) FROM 수수료적립 (NOLOCK) WHERE 사원코드 = A.사원코드 AND 적립일자 BETWEEN @N마감시작일자 AND @N마감일자), 0) AS 당월적립
                        , ISNULL((SELECT SUM(금액) FROM 수수료적립 (NOLOCK) WHERE 사원코드 = A.사원코드 AND 적립일자 <= @N마감일자 ), 0) AS 적립누계
                        , A.실지급액 as 실지급액
						, B.산재보험
						, B.고용보험
                   FROM 수수료집계_사원_메가리치 AS A (NOLOCK)
                        INNER JOIN #TMP_사원정보 AS B ON A.사원코드 = B.사원코드
                  WHERE A.업적년월 = @업적년월
                    AND A.사원코드 = @사원코드
            END
            ELSE IF @본부코드 = '0000004683'  --메가에프,2021-09-13 추가
            BEGIN
                  SELECT  LEFT(A.업적년월,4)+'-'+RIGHT(A.업적년월,2)
				     + (case when b.사업단 = '0000004683' and b.수수료직급 <> '' then ' ('+b.수수료직급+')' else '' end) AS 업적년월
                        ,A.사원코드,B.사원직책,B.사원조직,B.사업단
                        ,ISNULL(A.기타지급공제세전건수,0)+ISNULL(A.기타지급세전,0) AS 예외과표, A.세전지급액 AS 과표합계, (A.소득세 + A.주민세) AS 원천세, A.기타공제세전 AS 원천세기공제
                        , A.세후지급액 as 세후지급액 , A.기타지급세전 AS 기지급공제
                        , (A.세후지급액 - isnull(A.기타지급세전,0)) AS 최종세후지급액
                        , (A.기타지급세후 + A.기타공제세후) AS 세후지급공제
                        , A.전월미환수잔액 AS 전월금액, A.당월환수금액 AS 당월환수액, A.당월미환수잔액 AS 잔액
                        , ISNULL((SELECT SUM(금액) FROM 수수료적립_메가에프 (NOLOCK) WHERE 사원코드 = A.사원코드 AND 적립일자 < @N마감시작일자 ), 0) AS 전월잔액
                        , ISNULL((SELECT SUM(금액) FROM 수수료적립_메가에프 (NOLOCK) WHERE 사원코드 = A.사원코드 AND 적립일자 BETWEEN @N마감시작일자 AND @N마감일자), 0) AS 당월적립
                        , ISNULL((SELECT SUM(금액) FROM 수수료적립_메가에프 (NOLOCK) WHERE 사원코드 = A.사원코드 AND 적립일자 <= @N마감일자 ), 0) AS 적립누계
                        , A.실지급액 as 실지급액
						, B.산재보험
						, B.고용보험
                   FROM 수수료집계_사원_메가에프 AS A (NOLOCK)
                        INNER JOIN #TMP_사원정보 AS B ON A.사원코드 = B.사원코드
                  WHERE A.업적년월 = @업적년월
                    AND A.사원코드 = @사원코드
            END
			ELSE  --나머지 사업단
            BEGIN
                   SELECT  LEFT(A.업적년월,4)+'-'+RIGHT(A.업적년월,2)
					     + (case when b.사업단 = '0000000003' and b.수수료직급 <> '' then ' ('+b.수수료직급+')' else '' end) AS 업적년월
                         ,A.사원코드,B.사원직책,B.사원조직,B.사업단
                         ,ISNULL(A.기타지급공제세전건수,0)+ISNULL(A.기타지급세전,0) AS 예외과표, A.세전지급액 AS 과표합계, (A.소득세 + A.주민세) AS 원천세, A.기타공제세전 AS 원천세기공제
                         , A.세후지급액 as 세후지급액, A.기타지급세전 AS 기지급공제
                         , (A.세후지급액 - isnull(A.기타지급세전,0)) AS 최종세후지급액
                         , (CASE WHEN A.본부코드 = '0000000767'  --0000000767	메가솔로몬
					     	 THEN A.기타지급세후
					     	 ELSE (A.기타지급세후 + A.기타공제세후)
					     	 END) AS 세후지급공제 --(A.기타지급세후 + A.기타공제세후) AS 세후지급공제
                         , A.전월미환수잔액 AS 전월금액, A.당월환수금액 AS 당월환수액, A.당월미환수잔액 AS 잔액
                         , ISNULL((SELECT SUM(금액) FROM 수수료적립 (NOLOCK) WHERE 사원코드 = A.사원코드 AND 적립일자 < @N마감시작일자 ), 0) AS 전월잔액
                         , ISNULL((SELECT SUM(금액) FROM 수수료적립 (NOLOCK) WHERE 사원코드 = A.사원코드 AND 적립일자 BETWEEN @N마감시작일자 AND @N마감일자), 0) AS 당월적립
                         , ISNULL((SELECT SUM(금액) FROM 수수료적립 (NOLOCK) WHERE 사원코드 = A.사원코드 AND 적립일자 <= @N마감일자 ), 0) AS 적립누계
                         , A.실지급액 as 실지급액
						 , B.산재보험
						 , B.고용보험
                  FROM    수수료집계_사원 AS A (NOLOCK)
                  INNER JOIN
                          #TMP_사원정보 AS B
                  ON      A.사원코드 = B.사원코드
                  WHERE   A.업적년월 = @업적년월
                  AND     A.사원코드 = @사원코드
             END			 
        END
        ELSE
        BEGIN
            IF @본부코드 = '0000000003'  --메가리치
            BEGIN
                  SELECT  LEFT(A.업적년월,4)+'-'+RIGHT(A.업적년월,2) 
				      + (case when b.사업단 = '0000000003' and b.수수료직급 <> '' then ' ('+b.수수료직급+')' else '' end) AS 업적년월
                         ,A.사원코드,B.사원직책,B.사원조직,B.사업단
                         ,ISNULL(A.기타지급세전,0) AS 예외과표
                         , A.세전지급액 AS 과표합계
                         , (A.소득세 + A.주민세) AS 원천세
                         , 기타공제세전 AS 원천세기공제
                         , A.세후지급액 as 세후지급액	-- 세후지급액
                         , A.기타지급세전물품 AS 기지급공제
                         , (A.세후지급액- isnull(A.기타지급세전물품,0)) AS 최종세후지급액
                         , (A.기타지급세후 + A.기타공제세후) AS 세후지급공제
                         , A.전월미환수잔액 AS 전월금액, A.당월환수금액 AS 당월환수액, A.당월미환수잔액 AS 잔액
                  
                         ,ISNULL((SELECT SUM(금액) FROM 수수료적립 (NOLOCK) WHERE 사원코드 = A.사원코드 AND 적립일자 < @N마감시작일자)
					          ,0) AS 전월잔액
				      
                         ,ISNULL((SELECT SUM(금액) FROM 수수료적립 (NOLOCK) WHERE 사원코드 = A.사원코드 AND 적립일자 BETWEEN @N마감시작일자 AND @N마감일자)
				      		   ,0) AS 당월적립
				      
                         ,ISNULL((SELECT SUM(금액) FROM 수수료적립 (NOLOCK) WHERE 사원코드 = A.사원코드 AND 적립일자 <= @N마감일자 ),0) AS 적립누계

                         -- 위험예치금, 2021-10-22 추가
                        ,ISNULL((SELECT (누적적립액-당월적립액) FROM 위험예치준비금 (NOLOCK) WHERE 사원코드 = A.사원코드 AND 업적년월 = @업적년월 AND 누적적립액 <> 0),0) AS 전월예치계
                        ,ISNULL((SELECT 적립율     FROM 위험예치준비금 (NOLOCK) WHERE 사원코드 = A.사원코드 AND 업적년월 = @업적년월),0) AS 이자세율
                        ,ISNULL((SELECT 당월적립액 FROM 위험예치준비금 (NOLOCK) WHERE 사원코드 = A.사원코드 AND 업적년월 = @업적년월),0) AS 당월예치액
                        ,ISNULL((SELECT 누적적립액 FROM 위험예치준비금 (NOLOCK) WHERE 사원코드 = A.사원코드 AND 업적년월 = @업적년월),0) AS 예치계

                         , A.실지급액 as 실지급액
						 , B.산재보험
						 , B.고용보험
                    FROM 수수료집계_사원_메가리치 AS A (NOLOCK)
                         INNER JOIN #TMP_사원정보 AS B ON A.사원코드 = B.사원코드
                   WHERE A.업적년월 = @업적년월
                     AND A.사원코드 = @사원코드
            END
            ELSE IF @본부코드 = '0000004683'  --메가에프 추가, 2021-09-13
            BEGIN
                  SELECT  LEFT(A.업적년월,4)+'-'+RIGHT(A.업적년월,2) 
				      + (case when b.사업단 = '0000004683' and b.수수료직급 <> '' then ' ('+b.수수료직급+')' else '' end) AS 업적년월
                         ,A.사원코드,B.사원직책,B.사원조직,B.사업단
                         ,ISNULL(A.기타지급세전,0) AS 예외과표
                         , A.세전지급액 AS 과표합계
                         , (A.소득세 + A.주민세) AS 원천세
                         , 기타공제세전 AS 원천세기공제
                         , A.세후지급액 as 세후지급액	-- 세후지급액
                         , A.기타지급세전물품 AS 기지급공제
                         , (A.세후지급액- isnull(A.기타지급세전물품,0)) AS 최종세후지급액
                         , (A.기타지급세후 + A.기타공제세후) AS 세후지급공제
                         , A.전월미환수잔액 AS 전월금액, A.당월환수금액 AS 당월환수액, A.당월미환수잔액 AS 잔액
                  
                         ,ISNULL((SELECT SUM(금액) FROM 수수료적립_메가에프 (NOLOCK) WHERE 사원코드 = A.사원코드 AND 적립일자 < @N마감시작일자)
					          ,0) AS 전월잔액
				      
                         ,ISNULL((SELECT SUM(금액) FROM 수수료적립_메가에프 (NOLOCK) WHERE 사원코드 = A.사원코드 AND 적립일자 BETWEEN @N마감시작일자 AND @N마감일자)
				      		   ,0) AS 당월적립
				      
                         ,ISNULL((SELECT SUM(금액) FROM 수수료적립_메가에프 (NOLOCK) WHERE 사원코드 = A.사원코드 AND 적립일자 <= @N마감일자 ),0) AS 적립누계
                         , A.실지급액 as 실지급액
						 , B.산재보험
						 , B.고용보험
                    FROM 수수료집계_사원_메가에프 AS A (NOLOCK)
                         INNER JOIN #TMP_사원정보 AS B ON A.사원코드 = B.사원코드
                   WHERE A.업적년월 = @업적년월
                     AND A.사원코드 = @사원코드
            END
			ELSE  --나머지 사업단
            BEGIN
                   SELECT  LEFT(A.업적년월,4)+'-'+RIGHT(A.업적년월,2) 
					      + (case when b.사업단 = '0000000003' and b.수수료직급 <> '' then ' ('+b.수수료직급+')' else '' end) AS 업적년월
                          ,A.사원코드,B.사원직책,B.사원조직,B.사업단
                          ,ISNULL(A.기타지급세전,0) AS 예외과표 --ISNULL(기타지급세전,0)+ISNULL(기타지급세전물품,0)
                          , A.세전지급액 AS 과표합계
                          , (A.소득세 + A.주민세) AS 원천세
                          , 기타공제세전 AS 원천세기공제 -- ISNULL(기타지급공제세전건수,0)
                          , A.세후지급액 as 세후지급액
                          , A.기타지급세전물품 AS 기지급공제		--0 AS 기지급공제
                          , (A.세후지급액- isnull(A.기타지급세전물품,0)) AS 최종세후지급액
                          , (CASE WHEN A.본부코드 = '0000000767'  --0000000767	메가솔로몬
					      	 THEN A.기타지급세후
					      	 ELSE (A.기타지급세후 + A.기타공제세후)
					      	 END) AS 세후지급공제 --(A.기타지급세후 + A.기타공제세후) AS 세후지급공제
                          , A.전월미환수잔액 AS 전월금액, A.당월환수금액 AS 당월환수액, A.당월미환수잔액 AS 잔액
                   
                          ,ISNULL(CASE WHEN @본부코드 in ('0000000010','0000000008') 
					      			   THEN (SELECT SUM(금액) FROM 수수료적립 (NOLOCK) WHERE 사원코드 = A.사원코드 AND 적립일자 < @N마감일자) -- 메가라이프, 미래라이프
					      			   ELSE (SELECT SUM(금액) FROM 수수료적립 (NOLOCK) WHERE 사원코드 = A.사원코드 AND 적립일자 < @N마감시작일자)
					      		       END,0) AS 전월잔액
					      
                          ,ISNULL(CASE WHEN @본부코드 in ('0000000010','0000000008') 
					      			   THEN (SELECT SUM(금액) FROM 수수료적립 (NOLOCK) WHERE 사원코드 = A.사원코드 AND 적립일자 = @N마감일자) -- 메가라이프, 미래라이프
					      			   ELSE (SELECT SUM(금액) FROM 수수료적립 (NOLOCK) WHERE 사원코드 = A.사원코드 AND 적립일자 BETWEEN @N마감시작일자 AND @N마감일자)
					      		       END,0) AS 당월적립
					      
                          ,ISNULL((SELECT SUM(금액) FROM 수수료적립 (NOLOCK) WHERE 사원코드 = A.사원코드 AND 적립일자 <= @N마감일자 ),0) AS 적립누계
                          , A.실지급액 as 실지급액
						  , B.산재보험
						  , B.고용보험
                   FROM    수수료집계_사원 AS A (NOLOCK)
                   INNER JOIN
                           #TMP_사원정보 AS B
                   ON      A.사원코드 = B.사원코드
                   WHERE   A.업적년월 = @업적년월
                   AND     A.사원코드 = @사원코드
             END	
        END

        RETURN
    END -- END IF @조회구분 : "사원정보"

    IF @조회구분 <> '수수료결과' AND @본부코드 = '0000000003'   -- 메가리치
    BEGIN
        EXEC P_수수료명세서_업적_메가리치 @업적년월,@사원코드,@조회구분
        
        RETURN
    END -- END OF IF : 메가리치

    IF @조회구분 <> '수수료결과' AND @본부코드 IN ('0000000010','0000000006') -- 씨제이라이프, 메가부산
    BEGIN
        EXEC P_수수료명세서_업적_씨제이라이프 @조회구분,@업적년월,@사원코드,@본부코드

        RETURN
    END -- END OF IF : 씨제이라이프, 메가부산

    IF @조회구분 <> '수수료결과' AND @본부코드 = '0000000012' -- 메가웰스
    BEGIN
        EXEC P_수수료명세서_업적 @조회구분,@업적년월,@사원코드,@본부코드

        RETURN
    END -- END OF IF : 메가웰스

    IF @조회구분 <> '수수료결과' AND @본부코드 IN('0000000002', '0000000767') -- 메가라펫, 메가솔로몬
    BEGIN
        EXEC P_수수료명세서_업적2 @조회구분,@업적년월,@사원코드,@본부코드

        RETURN
    END -- END OF IF : 메가라펫, 메가솔로몬

    IF @조회구분 <> '수수료결과' AND @본부코드 = '0000004683'   -- 메가에프, 2021-09-13 추가
    BEGIN
        EXEC P_수수료명세서_업적_메가에프 @업적년월,@사원코드,@조회구분
        
        RETURN
    END -- END OF IF : 메가에프

    -- 하위쿼리 = 표준 --------------------------


	--0.수수료상세_사원 임시 저장
	----------------------------------------------------------//시작
    IF @본부코드 = '0000000003'  --메가리치
    BEGIN
         INSERT #임시_수수료상세_사원(업적년월,사원코드,제휴사,증권번호,회차,상품종류,지급구분,수수료명,수수료구분,납입보험료,환산보험료,지급액)
         SELECT 업적년월,사원코드,제휴사,증권번호,회차,상품종류,지급구분,수수료명,수수료구분,납입보험료,환산보험료,지급액
           FROM 수수료상세_사원_메가리치 A (NOLOCK)
          WHERE A.업적년월 = @업적년월
            AND A.사원코드 = @사원코드 
    END
    IF @본부코드 = '0000004683'  --메가에프
    BEGIN
         INSERT #임시_수수료상세_사원(업적년월,사원코드,제휴사,증권번호,회차,상품종류,지급구분,수수료명,수수료구분,납입보험료,환산보험료,지급액)
         SELECT 업적년월,사원코드,제휴사,증권번호,회차,상품종류,지급구분,수수료명,수수료구분,납입보험료,환산보험료,지급액
           FROM 수수료상세_사원_메가에프 A (NOLOCK)
          WHERE A.업적년월 = @업적년월
            AND A.사원코드 = @사원코드 
    END
    ELSE  --나머지 사업단
    BEGIN
         INSERT #임시_수수료상세_사원(업적년월,사원코드,제휴사,증권번호,회차,상품종류,지급구분,수수료명,수수료구분,납입보험료,환산보험료,지급액)
         SELECT 업적년월,사원코드,제휴사,증권번호,회차,상품종류,지급구분,수수료명,수수료구분,납입보험료,환산보험료,지급액
           FROM 수수료상세_사원 A (NOLOCK)
          WHERE A.업적년월 = @업적년월
            AND A.사원코드 = @사원코드 
    END
    ----------------------------------------------------------//끝

    IF @조회구분 = '당월업적'  -- ds_month
    BEGIN
        -- 당월업적
		----------------------------------------------------------//시작
	   --1.현대해상(자동차) 제외 자료
       INSERT #TMP(보험사명,상품종류,건수,보험료,환산보험료,수수료)
       SELECT  B.NM_CODE AS 보험사명
               ,A.상품종류,COUNT(*) AS 건수
               ,SUM(ISNULL(A.납입보험료,0)) AS 보험료
               ,SUM(ISNULL(A.환산보험료,0)) AS 환산보험료
               ,SUM(ISNULL(A.지급액,0)) AS 수수료 
       FROM    #임시_수수료상세_사원 A
               INNER JOIN SY_HRCODE B (NOLOCK) ON A.제휴사 = B.CD_CODE AND B.CL_CODE = 'IS01'
       WHERE   A.업적년월 = @업적년월
       AND     A.사원코드 = @사원코드 
       AND     A.수수료명 IN( '초회수수료','모집수수료')
       AND    NOT(제휴사 = 'ISR207' AND ISNULL(상품종류,'') = '자동차')    --※고정 
       GROUP BY B.NM_CODE,A.상품종류

		--2.현대해상(자동차) : 자동차인 경우에는 SUM 처리 할것(※MEGA GA 조하나 과장 요청 : 2020.06.11)
        -- 2024-01-24,미래라이프는 건별반영 그대로 보이게 수정요청
        IF @업적년월 >= '202312' AND @본부코드 = '0000000008'
        BEGIN
            INSERT #TMP(보험사명,상품종류,건수,보험료,환산보험료,수수료)
            SELECT  B.NM_CODE AS 보험사명
                    ,A.상품종류,COUNT(*) AS 건수
                    ,SUM(ISNULL(A.납입보험료,0)) AS 보험료
                    ,SUM(ISNULL(A.환산보험료,0)) AS 환산보험료
                    ,SUM(ISNULL(A.지급액,0)) AS 수수료 
            FROM    #임시_수수료상세_사원 A
                    INNER JOIN SY_HRCODE B (NOLOCK) ON A.제휴사 = B.CD_CODE AND B.CL_CODE = 'IS01'
            WHERE   A.업적년월 = @업적년월
            AND     A.사원코드 = @사원코드 
            AND     A.수수료명 IN( '초회수수료','모집수수료')
            AND     제휴사 = 'ISR207'
            AND     ISNULL(상품종류,'') = '자동차'    --※고정 
            GROUP BY B.NM_CODE,A.상품종류
        END
        ELSE
        BEGIN
            INSERT #TMP(보험사명,상품종류,건수,보험료,환산보험료,수수료)
		    SELECT 제휴사명 AS 보험사명
                  ,상품종류,COUNT(*) AS 건수
                  ,SUM(ISNULL(납입보험료,0)) AS 보험료
                  ,SUM(ISNULL(환산보험료,0)) AS 환산보험료
                  ,SUM(ISNULL(지급액,0)) AS 수수료 
		    FROM (
		          SELECT A.제휴사
		                ,MAX(B.NM_CODE) AS 제휴사명
					    ,A.증권번호, A.회차
			            ,MAX(ISNULL(A.납입보험료,0)) AS 납입보험료
			            ,MAX(ISNULL(A.환산보험료,0)) AS 환산보험료
			            ,SUM(A.지급액) AS 지급액  
			            ,A.지급구분 
					    ,MAX(A.상품종류) AS 상품종류
                   FROM #임시_수수료상세_사원 A
				        INNER JOIN SY_HRCODE B (NOLOCK) ON A.제휴사 = B.CD_CODE AND B.CL_CODE = 'IS01'
                  WHERE A.업적년월 = @업적년월
                    AND A.사원코드 = @사원코드         
				    AND A.수수료명 IN( '초회수수료','모집수수료')
				    AND A.지급액 <> 0
				    AND A.제휴사 = 'ISR207'      --※고정             
		            AND ISNULL(상품종류,'') = '자동차'    --※고정
		           GROUP BY A.제휴사,A.증권번호,A.회차,A.지급구분
			      ) A
	          GROUP BY 제휴사명,상품종류
        END -- END OF IF-ELSE
		----------------------------------------------------------//끝

        INSERT INTO #당월업적(수수료명,장기_건수,장기_보험료,장기_환산보험료)
        SELECT '신계약',건수,보험료,환산보험료 FROM #TMP WHERE (ISNULL(상품종류,'') NOT IN ('일반','자동차'))

        INSERT INTO #당월업적(수수료명,일반_건수,일반_보험료)
        SELECT '신계약',건수,보험료 FROM #TMP WHERE 상품종류 ='일반'

        INSERT INTO #당월업적(수수료명,자동차_건수,자동차_보험료)
        SELECT '신계약',건수,보험료 FROM #TMP WHERE 상품종류 ='자동차'

        -- 환수...
		----------------------------------------------------------//시작
		--1.현대해상(자동차) 제외 자료
        SELECT  B.NM_CODE AS 보험사명
                ,A.상품종류,COUNT(*) 건수
                ,SUM(ISNULL(A.납입보험료,0)) AS 보험료
                ,SUM(ISNULL(A.환산보험료,0)) AS 환산보험료
                ,SUM(ISNULL(A.지급액,0))     AS 수수료 
        INTO    #TMP_환수
        FROM    #임시_수수료상세_사원 A
		        INNER JOIN SY_HRCODE B (NOLOCK) ON A.제휴사 = B.CD_CODE AND B.CL_CODE = 'IS01'
        WHERE   A.업적년월 = @업적년월
        AND     A.사원코드 = @사원코드 
        AND     A.수수료명 = '환수수수료'
		AND    NOT(제휴사 = 'ISR207' AND ISNULL(상품종류,'') = '자동차')    --※고정 
        GROUP BY B.NM_CODE,A.상품종류

		--1.현대해상(자동차) : 자동차인 경우에는 SUM 처리 할것(※MEGA GA 조하나 과장 요청 : 2020.06.11)
        -- 2024-01-24,미래라이프는 건별반영 그대로 보이게 수정요청
        IF @업적년월 >= '202312' AND @본부코드 = '0000000008'
        BEGIN
            INSERT #TMP_환수(보험사명,상품종류,건수,보험료,환산보험료,수수료)
            SELECT  B.NM_CODE AS 보험사명
                    ,A.상품종류,COUNT(*) 건수
                    ,SUM(ISNULL(A.납입보험료,0)) AS 보험료
                    ,SUM(ISNULL(A.환산보험료,0)) AS 환산보험료
                    ,SUM(ISNULL(A.지급액,0))     AS 수수료 
            FROM    #임시_수수료상세_사원 A
		            INNER JOIN SY_HRCODE B (NOLOCK) ON A.제휴사 = B.CD_CODE AND B.CL_CODE = 'IS01'
            WHERE   A.업적년월 = @업적년월
            AND     A.사원코드 = @사원코드 
            AND     A.수수료명 = '환수수수료'
		    AND     제휴사 = 'ISR207'
            AND     ISNULL(상품종류,'') = '자동차'    --※고정 
            GROUP BY B.NM_CODE,A.상품종류
        END
        ELSE
        BEGIN
            INSERT #TMP_환수(보험사명,상품종류,건수,보험료,환산보험료,수수료)
		    SELECT 제휴사명 AS 보험사명
                  ,상품종류,COUNT(*) AS 건수
                  ,SUM(ISNULL(납입보험료,0)) AS 보험료
                  ,SUM(ISNULL(환산보험료,0)) AS 환산보험료
                  ,SUM(ISNULL(지급액,0)) AS 수수료 
		    FROM (
		          SELECT A.제휴사
		                ,MAX(B.NM_CODE) AS 제휴사명
					    ,A.증권번호, A.회차
			            ,MAX(ISNULL(A.납입보험료,0)) AS 납입보험료
			            ,MAX(ISNULL(A.환산보험료,0)) AS 환산보험료
			            ,SUM(A.지급액) AS 지급액  
			            ,A.지급구분 
					    ,MAX(A.상품종류) AS 상품종류
                   FROM #임시_수수료상세_사원 A
				        INNER JOIN SY_HRCODE B (NOLOCK) ON A.제휴사 = B.CD_CODE AND B.CL_CODE = 'IS01'
                  WHERE A.업적년월 = @업적년월
                    AND A.사원코드 = @사원코드                 
			        AND A.수수료명 = '환수수수료'
				    AND A.지급액 <> 0
				    AND A.제휴사 = 'ISR207'      --※고정            
		            AND ISNULL(상품종류,'') = '자동차'    --※고정
		           GROUP BY A.제휴사,A.증권번호,A.회차,A.지급구분
			      ) A
	          GROUP BY 제휴사명,상품종류
        END -- END OF IF-ELSE
		----------------------------------------------------------//끝

        INSERT INTO #당월업적(수수료명,장기_건수,장기_보험료,장기_환산보험료)
        SELECT '환수',건수,보험료,환산보험료 FROM #TMP_환수 WHERE (ISNULL(상품종류,'') NOT IN ('일반','자동차'))

        INSERT INTO #당월업적(수수료명,일반_건수,일반_보험료)
        SELECT '환수',건수,보험료 FROM #TMP_환수 WHERE 상품종류 ='일반'

        INSERT INTO #당월업적(수수료명,자동차_건수,자동차_보험료)
        SELECT '환수',건수,보험료 FROM #TMP_환수 WHERE 상품종류 ='자동차'

        SELECT  수수료명
                ,ISNULL(SUM(장기_건수),0)       AS 장기_건수
                ,ISNULL(SUM(장기_보험료),0)     AS 장기_보험료
                ,ISNULL(SUM(장기_환산보험료),0) AS 장기_환산보험료
                ,ISNULL(SUM(일반_건수),0)       AS 일반_건수
                ,ISNULL(SUM(일반_보험료),0)     AS 일반_보험료
                ,ISNULL(SUM(자동차_건수),0)     AS 자동차_건수
                ,ISNULL(SUM(자동차_보험료),0)   AS 자동차_보험료
        FROM    #당월업적
        GROUP BY 수수료명
    END -- END OF IF : 당월업적

   
    -- 2020-06-09, 레포트 레이아웃 변경
    IF @조회구분 IN('수수료합계','유지계약')  -- ds_con2
    BEGIN
		----------------------------------------------------------//시작
		--1.현대해상(자동차) 제외 자료
        SELECT  A.제휴사 AS 보험사코드
                ,B.NM_CODE AS 보험사명
                ,A.상품종류
                ,convert(varchar(50),A.수수료명) as 수수료명
                ,COUNT(*) 건수 
                ,SUM(ISNULL(A.납입보험료,0)) 보험료
                ,SUM(ISNULL(A.환산보험료,0)) 환산보험료
                ,SUM(ISNULL(A.지급액,0)) 수수료
        INTO     #TMP_유지2
        FROM    #임시_수수료상세_사원 A
		        INNER JOIN SY_HRCODE B (NOLOCK) ON A.제휴사 = B.CD_CODE AND B.CL_CODE = 'IS01'
        WHERE   A.업적년월 = @업적년월
        AND     A.사원코드 = @사원코드 
        AND     A.수수료구분 = 'FC'
        AND     A.수수료명 IN ('초회수수료','선지급수수료','유지수수료','환수수수료','모집수수료','계약관리수수료')
        AND     A.지급액 <> 0
		AND    NOT(제휴사 = 'ISR207' AND ISNULL(상품종류,'') = '자동차')    --※고정 
        GROUP BY A.제휴사,B.NM_CODE,A.상품종류,A.수수료명

		--1.현대해상(자동차) : 자동차인 경우에는 SUM 처리 할것(※MEGA GA 조하나 과장 요청 : 2020.06.11)
        -- 2024-01-24,미래라이프는 건별반영 그대로 보이게 수정요청
        IF @업적년월 >= '202312' AND @본부코드 = '0000000008'
        BEGIN
            INSERT #TMP_유지2(보험사코드,보험사명,상품종류,수수료명,건수,보험료,환산보험료,수수료)
            SELECT  A.제휴사 AS 보험사코드
                    ,B.NM_CODE AS 보험사명
                    ,A.상품종류
                    ,convert(varchar(50),A.수수료명) as 수수료명
                    ,COUNT(*) 건수 
                    ,SUM(ISNULL(A.납입보험료,0)) 보험료
                    ,SUM(ISNULL(A.환산보험료,0)) 환산보험료
                    ,SUM(ISNULL(A.지급액,0)) 수수료
            FROM    #임시_수수료상세_사원 A
		            INNER JOIN SY_HRCODE B (NOLOCK) ON A.제휴사 = B.CD_CODE AND B.CL_CODE = 'IS01'
            WHERE   A.업적년월 = @업적년월
            AND     A.사원코드 = @사원코드 
            AND     A.수수료구분 = 'FC'
            AND     A.수수료명 IN ('초회수수료','선지급수수료','유지수수료','환수수수료','모집수수료','계약관리수수료')
            AND     A.지급액 <> 0
		    AND     제휴사 = 'ISR207'
            AND     ISNULL(상품종류,'') = '자동차'    --※고정 
            GROUP BY A.제휴사,B.NM_CODE,A.상품종류,A.수수료명
        END
        ELSE
        BEGIN
            INSERT #TMP_유지2(보험사코드,보험사명,상품종류,수수료명,건수,보험료,환산보험료,수수료)
		    SELECT A.제휴사   AS 보험사코드
		          ,A.제휴사명 AS 보험사명
                  ,A.상품종류
			      ,A.수수료명
			      ,COUNT(*) AS 건수
                  ,SUM(ISNULL(A.납입보험료,0)) AS 보험료
                  ,SUM(ISNULL(A.환산보험료,0)) AS 환산보험료
                  ,SUM(ISNULL(A.지급액,0))     AS 수수료 
		    FROM (
		          SELECT A.제휴사
		                ,MAX(B.NM_CODE) AS 제휴사명
					    ,A.증권번호, A.회차
			            ,MAX(ISNULL(A.납입보험료,0)) AS 납입보험료
			            ,MAX(ISNULL(A.환산보험료,0)) AS 환산보험료
			            ,SUM(A.지급액) AS 지급액  
			            ,A.지급구분 
					    ,A.수수료명
					    ,MAX(A.상품종류) AS 상품종류
                   FROM #임시_수수료상세_사원 A
				        INNER JOIN SY_HRCODE B (NOLOCK) ON A.제휴사 = B.CD_CODE AND B.CL_CODE = 'IS01'
                  WHERE A.업적년월 = @업적년월
                    AND A.사원코드 = @사원코드 
                    AND A.수수료구분 = 'FC'
                    AND A.수수료명 IN ('초회수수료','선지급수수료','유지수수료','모집수수료','계약관리수수료','환수수수료')
                    AND A.지급액 <> 0
				    AND A.제휴사 = 'ISR207'      --※고정             
		            AND ISNULL(상품종류,'') = '자동차'    --※고정
		           GROUP BY A.제휴사,A.증권번호,A.회차,A.지급구분,A.수수료명
			      ) A
	          GROUP BY A.제휴사,A.제휴사명,A.상품종류,A.수수료명
        END -- END OF IF-ELSE
		----------------------------------------------------------//끝

        INSERT INTO #당월업적(보험사코드,보험사명,신계약_장기_건수, 신계약_장기_수수료)
        SELECT 보험사코드,보험사명,건수,수수료 FROM #TMP_유지2 WHERE (ISNULL(상품종류,'') NOT IN ('일반','자동차')) AND 수수료명 IN ('초회수수료','선지급수수료','모집수수료')

        INSERT INTO #당월업적(보험사코드,보험사명,유지계약_장기_건수, 유지계약_장기_수수료)
        SELECT 보험사코드,보험사명,건수,수수료 FROM #TMP_유지2 WHERE (ISNULL(상품종류,'') NOT IN ('일반','자동차')) AND 수수료명 IN ('유지수수료','환수수수료','계약관리수수료')

        INSERT INTO #당월업적(보험사코드,보험사명,일반_건수,일반_수수료)
        SELECT 보험사코드,보험사명,건수,수수료 FROM #TMP_유지2 WHERE 상품종류 ='일반'

        INSERT INTO #당월업적(보험사코드,보험사명,자동차_건수,자동차_수수료)
        SELECT 보험사코드,보험사명,건수,수수료 FROM #TMP_유지2 WHERE 상품종류 ='자동차'

        IF @조회구분 <> '수수료합계'
        BEGIN
            SELECT  보험사코드,보험사명
                    ,SUM(ISNULL(신계약_장기_건수,0))       AS 신계약_장기_건수
                    ,SUM(ISNULL(신계약_장기_수수료,0))       AS 신계약_장기_수수료
                    ,SUM(ISNULL(유지계약_장기_건수,0))       AS 유지계약_장기_건수
                    ,SUM(ISNULL(유지계약_장기_수수료,0))       AS 유지계약_장기_수수료
                    ,SUM(ISNULL(일반_건수,0))       AS 일반_건수
                    ,SUM(ISNULL(일반_수수료,0))     AS 일반_수수료
                    ,SUM(ISNULL(자동차_건수,0))     AS 자동차_건수
                    ,SUM(ISNULL(자동차_수수료,0))   AS 자동차_수수료
                    ,SUM(ISNULL(신계약_장기_수수료,0)+ISNULL(유지계약_장기_수수료,0)+ISNULL(일반_수수료,0)+ISNULL(자동차_수수료,0)) AS 수수료합계
            FROM    #당월업적 
            GROUP BY 보험사코드,보험사명
        END -- END OF IF
    END -- END OF IF : 유지계약

    IF @조회구분 IN('수수료합계','OV') -- ds_ov
    BEGIN
		----------------------------------------------------------//시작
		--1.현대해상(자동차) 제외 자료
        INSERT INTO #당월업적(수수료명,건수,수수료)        
        SELECT  수수료명, COUNT(*) 건수, SUM(ISNULL(지급액,0)) 수수료  
        FROM    #임시_수수료상세_사원
        WHERE   업적년월 = @업적년월
        AND     사원코드 = @사원코드 
        AND     수수료구분 NOT IN ('FC','예외처리','기타지급') -- AND     수수료구분 NOT IN ('FC','예외처리')
        -- AND     지급구분 IN ('지급','환수')
        AND     지급구분 NOT IN ('세전공제','세전지급','세후공제','세후지급','과표','비과표')
		AND    NOT(제휴사 = 'ISR207' AND ISNULL(상품종류,'') = '자동차')    --※고정 
        GROUP BY 수수료명
				
		--1.현대해상(자동차) : 자동차인 경우에는 SUM 처리 할것(※MEGA GA 조하나 과장 요청 : 2020.06.11)
        -- 2024-01-24,미래라이프는 건별반영 그대로 보이게 수정요청
        IF @업적년월 >= '202312' AND @본부코드 = '0000000008'
        BEGIN
            INSERT INTO #당월업적(수수료명,건수,수수료)        
            SELECT  수수료명, COUNT(*) 건수, SUM(ISNULL(지급액,0)) 수수료  
            FROM    #임시_수수료상세_사원
            WHERE   업적년월 = @업적년월
            AND     사원코드 = @사원코드 
            AND     수수료구분 NOT IN ('FC','예외처리','기타지급') -- AND     수수료구분 NOT IN ('FC','예외처리')
            -- AND     지급구분 IN ('지급','환수')
            AND     지급구분 NOT IN ('세전공제','세전지급','세후공제','세후지급','과표','비과표')
		    AND     제휴사 = 'ISR207'
            AND     ISNULL(상품종류,'') = '자동차'    --※고정 
            GROUP BY 수수료명
        END
        ELSE
        BEGIN
            INSERT #당월업적(수수료명,건수,수수료)
		    SELECT A.수수료명
		          ,COUNT(*) AS 건수
                  ,SUM(ISNULL(A.지급액,0)) AS 수수료 
		    FROM (
		          SELECT A.제휴사
		                ,MAX(B.NM_CODE) AS 제휴사명
					    ,A.증권번호, A.회차
			            ,MAX(ISNULL(A.납입보험료,0)) AS 납입보험료
			            ,MAX(ISNULL(A.환산보험료,0)) AS 환산보험료
			            ,SUM(A.지급액) AS 지급액  
			            ,A.지급구분 
					    ,A.수수료명
					    ,MAX(A.상품종류) AS 상품종류					
                   FROM #임시_수수료상세_사원 A
				        INNER JOIN SY_HRCODE B (NOLOCK) ON A.제휴사 = B.CD_CODE AND B.CL_CODE = 'IS01'
                  WHERE A.업적년월 = @업적년월
                    AND A.사원코드 = @사원코드 
                    AND A.수수료구분 NOT IN ('FC','예외처리','기타지급') -- AND A.수수료구분 NOT IN ('FC','예외처리')
                    -- AND A.지급구분 IN ('지급','환수')
                    AND A.지급구분 NOT IN ('세전공제','세전지급','세후공제','세후지급','과표','비과표')
                    AND A.지급액 <> 0
				    AND A.제휴사 = 'ISR207'      --※고정             
		            AND ISNULL(상품종류,'') = '자동차'    --※고정
		           GROUP BY A.제휴사,A.증권번호,A.회차,A.지급구분,A.수수료명
			      ) A
	          GROUP BY A.수수료명		
        END -- END OF IF-ELSE
		----------------------------------------------------------//끝

        IF @조회구분 <> '수수료합계'
        BEGIN
            SELECT 수수료명, SUM(건수) AS 건수, SUM(수수료) AS 수수료 FROM #당월업적 GROUP BY 수수료명
        END -- END OF IF
    END -- END OF IF : OV

    IF @조회구분 IN('수수료합계','기타') -- ds_etc
    BEGIN
		----------------------------------------------------------//시작
		--1.현대해상(자동차) 제외 자료
        INSERT INTO #당월업적(수수료명,건수,수수료)
        SELECT  수수료명,COUNT(*) 건수, SUM(ISNULL(지급액,0)) 수수료  
        FROM    #임시_수수료상세_사원
        WHERE   업적년월 = @업적년월
        AND     사원코드 = @사원코드 
        AND     수수료구분 IN ('FC','기타지급')-- AND     수수료구분 IN ('FC')  -- IN ('초회수수료','유지수수료') 
        AND     지급구분 IN ('지급','환수')
        /*
        AND     수수료명 IN(
            '기타','성과수수료','장기근속수수료','교육수수료','DC지원금'
            ,'증원수수료','증원유치자','우수FC지원수수료','장기근속수당','피유치증원수당','기초활동수당','유지율패널티'
			-- 2021.08.10 미래라이프 성과수수료II 추가
			,'성과수수료II'
        )
        */
        AND     (수수료명 IN(
            '기타','성과수수료','장기근속수수료','교육수수료','DC지원금'
            ,'증원수수료','증원유치자','우수FC지원수수료','장기근속수당','피유치증원수당','기초활동수당','유지율패널티'
			-- 2021.08.10 미래라이프 성과수수료II 추가
			,'성과수수료II'
        ) OR 수수료구분 = '기타지급')
		AND    NOT(제휴사 = 'ISR207' AND ISNULL(상품종류,'') = '자동차')    --※고정 
        GROUP BY 수수료명 

		--1.현대해상(자동차) : 자동차인 경우에는 SUM 처리 할것(※MEGA GA 조하나 과장 요청 : 2020.06.11)
        -- 2024-01-24,미래라이프는 건별반영 그대로 보이게 수정요청
        IF @업적년월 >= '202312' AND @본부코드 = '0000000008'
        BEGIN
            INSERT INTO #당월업적(수수료명,건수,수수료)
            SELECT  수수료명,COUNT(*) 건수, SUM(ISNULL(지급액,0)) 수수료  
            FROM    #임시_수수료상세_사원
            WHERE   업적년월 = @업적년월
            AND     사원코드 = @사원코드 
            AND     수수료구분 IN ('FC','기타지급')-- AND     수수료구분 IN ('FC')  -- IN ('초회수수료','유지수수료') 
            AND     지급구분 IN ('지급','환수')
            /*
            AND     수수료명 IN(
                '기타','성과수수료','장기근속수수료','교육수수료','DC지원금'
                ,'증원수수료','증원유치자','우수FC지원수수료','장기근속수당','피유치증원수당','기초활동수당','유지율패널티'
			    -- 2021.08.10 미래라이프 성과수수료II 추가
			    ,'성과수수료II'
            )
            */
            AND     (수수료명 IN(
                '기타','성과수수료','장기근속수수료','교육수수료','DC지원금'
                ,'증원수수료','증원유치자','우수FC지원수수료','장기근속수당','피유치증원수당','기초활동수당','유지율패널티'
			    -- 2021.08.10 미래라이프 성과수수료II 추가
			    ,'성과수수료II'
            ) OR 수수료구분 = '기타지급')
		    AND     제휴사 = 'ISR207'
            AND     ISNULL(상품종류,'') = '자동차'    --※고정 
            GROUP BY 수수료명 
        END
        ELSE
        BEGIN
            INSERT #당월업적(수수료명,건수,수수료)
		    SELECT A.수수료명
		          ,COUNT(*) AS 건수
                  ,SUM(ISNULL(A.지급액,0)) AS 수수료 
		    FROM (
		          SELECT A.제휴사
		                ,MAX(B.NM_CODE) AS 제휴사명
					    ,A.증권번호, A.회차
			            ,MAX(ISNULL(A.납입보험료,0)) AS 납입보험료
			            ,MAX(ISNULL(A.환산보험료,0)) AS 환산보험료
			            ,SUM(A.지급액) AS 지급액  
			            ,A.지급구분 
					    ,A.수수료명
					    ,MAX(A.상품종류) AS 상품종류					
                   FROM #임시_수수료상세_사원 A
				        INNER JOIN SY_HRCODE B (NOLOCK) ON A.제휴사 = B.CD_CODE AND B.CL_CODE = 'IS01'
                  WHERE A.업적년월 = @업적년월
                    AND A.사원코드 = @사원코드 
                    AND A.수수료구분 IN ('FC','기타지급') -- AND A.수수료구분 IN ('FC')
                    AND A.지급구분 IN ('지급','환수')
                    AND A.지급액 <> 0
                    /*
				    AND A.수수료명 IN ('기타','성과수수료','장기근속수수료','교육수수료','DC지원금'
                           ,'증원수수료','증원유치자','우수FC지원수수료','장기근속수당','피유치증원수당','기초활동수당','유지율패널티'
					       -- 2021.08.10 미래라이프 성과수수료II 추가
						    ,'성과수수료II')
                    */
                    AND (A.수수료명 IN ('기타','성과수수료','장기근속수수료','교육수수료','DC지원금'
                           ,'증원수수료','증원유치자','우수FC지원수수료','장기근속수당','피유치증원수당','기초활동수당','유지율패널티'
					       -- 2021.08.10 미래라이프 성과수수료II 추가
						    ,'성과수수료II')
                        OR 수수료구분 = '기타지급'
                    )
				    AND A.제휴사 = 'ISR207'      --※고정             
		            AND ISNULL(상품종류,'') = '자동차'    --※고정
		           GROUP BY A.제휴사,A.증권번호,A.회차,A.지급구분,A.수수료명
			      ) A
	          GROUP BY A.수수료명		
        END -- END OF IF-ELSE
		----------------------------------------------------------//끝

        IF @조회구분 <> '수수료합계'
        BEGIN
            SELECT 수수료명, 건수,수수료 FROM #당월업적
        END -- END OF IF
    END -- END OF IF : 기타


    IF @조회구분 ='수수료합계' -- ds_paySum
    BEGIN
        -- SELECT @N수수료총계 = @N수수료총계 + SUM(ISNULL(장기_수수료,0)+ISNULL(일반_수수료,0)+ISNULL(자동차_수수료,0)) FROM #당월업적
        SELECT @N수수료총계 = @N수수료총계 + SUM(ISNULL(신계약_장기_수수료,0)+ISNULL(유지계약_장기_수수료,0)+ISNULL(일반_수수료,0)+ISNULL(자동차_수수료,0)) FROM #당월업적
        SELECT @N수수료총계 = @N수수료총계 + SUM(수수료) FROM #당월업적

        SELECT  @업적년월 AS 업적년월
                ,@사원코드 AS 사원코드
                , @본부코드 AS 본부코드
                ,@N수수료총계 AS 수수료합계
    END
END