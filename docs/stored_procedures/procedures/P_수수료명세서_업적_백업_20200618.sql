

 -- 신전산 MegaNet 반영 완료

-- =============================================
-- Author:		<김인철>
-- Create date: <2015.07.22>
-- Description:	<수수료명세서(사원) - 당월업적,신계약수수료,유지수수료 >

-- P_수수료명세서_업적 '수수료합계','202002','M410316'
-- =============================================
CREATE PROCEDURE [dbo].[P_수수료명세서_업적_백업_20200618]( 
    @조회구분   VARCHAR(20)	= ''
    ,@업적년월  VARCHAR(8)	= ''
    ,@사원코드  VARCHAR(10)	= ''
    ,@본부코드  VARCHAR(10) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

    /* 이전소스
	declare
	@n마감일자	varchar(10),
	@n마감시작일자	varchar(10)

	select @n마감시작일자 = left(@업적년월, 6) + '01'
	select @n마감일자 = convert(varchar(8), dateAdd(dd, -1, dateAdd(mm, 1, @n마감시작일자)), 112)

	if @조회구분 = '사원정보'
	begin
		select	사원명 + ' (' + 직책 + ')' as 사원직책
				, '소속 : ' + 사업단명
					+ (case when isnull(본부명, '') <> '' then ' / ' + 본부명 else '' end)
					+ (case when isnull(지점명, '') <> '' then ' / ' + 지점명 else '' end)
					+ (case when isnull(센터명, '') <> '' then ' / ' + 센터명 else '' end) as 사원조직
				, left(@업적년월, 4) + '년 ' + right(@업적년월, 2) + '월' as 업적월, 본부 as 지사코드
		from	사원마스터v (nolock)
		where	사원코드 = @사원코드
	end -- end if @조회구분 : "사원정보"

	if @조회구분 = '최종지급액산출'
	begin
		if @업적년월 < '201710'
		begin
			select	isnull(기타지급공제세전건수,0)+isnull(기타지급세전,0) as 예외과표, 세전지급액 as 과표합계, (소득세 + 주민세) as 원천세, 기타공제세전 as 원천세기공제
					,  세후지급액, 기타지급세전 as 기지급공제
					, (세후지급액 - 기타지급세전) as 최종세후지급액
					, (기타지급세후 + 기타공제세후) as 세후지급공제
					, 전월미환수잔액 as 전월금액, 당월환수금액 as 당월환수액, 당월미환수잔액 as 잔액
					, isnull((select sum(금액) from Pay_수수료적립 (nolock) where 사원코드 = a.사원코드 and 적립일자 < @n마감시작일자 ), 0) as 전월잔액
					, isnull((select sum(금액) from Pay_수수료적립 (nolock) where 사원코드 = a.사원코드 and 적립일자 between @n마감시작일자 and @n마감일자), 0) as 당월적립
					, isnull((select sum(금액) from Pay_수수료적립 (nolock) where 사원코드 = a.사원코드 and 적립일자 <= @n마감일자 ), 0) as 적립누계
					, 실지급액
			from	수수료집계_사원 as a (nolock)
			where	업적년월 = @업적년월
			and		사원코드 = @사원코드
		end
		else
		begin
			select	isnull(기타지급세전,0)+isnull(기타지급세전물품,0) as 예외과표		--isnull(기타지급세전,0)+isnull(기타지급세전물품,0)
					, 세전지급액 as 과표합계
					, (소득세 + 주민세) as 원천세
					, 0 as 원천세기공제		--기타공제세전 as 원천세기공제		-- isnull(기타지급공제세전건수,0)+????
					, 세후지급액	-- 세후지급액
					, 기타지급세전물품 as 기지급공제		--0 as 기지급공제
					, (세후지급액 - 기타지급세전물품) as 최종세후지급액
					, (기타지급세후 + 기타공제세후) as 세후지급공제
					, 전월미환수잔액 as 전월금액, 당월환수금액 as 당월환수액, 당월미환수잔액 as 잔액
					, isnull((select sum(금액) from Pay_수수료적립 (nolock) where 사원코드 = a.사원코드 and 적립일자 < @n마감시작일자 ), 0) as 전월잔액
					, isnull((select sum(금액) from Pay_수수료적립 (nolock) where 사원코드 = a.사원코드 and 적립일자 between @n마감시작일자 and @n마감일자), 0) as 당월적립
					, isnull((select sum(금액) from Pay_수수료적립 (nolock) where 사원코드 = a.사원코드 and 적립일자 <= @n마감일자 ), 0) as 적립누계
					, 실지급액
			from	수수료집계_사원 as a (nolock)
			where	업적년월 = @업적년월
			and		사원코드 = @사원코드
		end
	end -- end if @조회구분 : "최종지급액산출"  select * from 수수료집계_사원 where 업적년월 = '201710' and 사원코드 = '140232'
    */

    DECLARE
        @N마감일자      VARCHAR(10)
        ,@N마감시작일자 VARCHAR(10)
        ,@N수수료총계   NUMERIC(18, 0)

    SET @N마감시작일자 = LEFT(@업적년월, 6) + '01'
    SET @N마감일자 = CONVERT(VARCHAR(8), DATEADD(DD, -1, DATEADD(MM, 1, @N마감시작일자)), 112)

    -- 결과테이블
    CREATE TABLE #당월업적(
        수수료명    VARCHAR(30) NULL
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
    )

    IF @조회구분 = '당월업적'  -- ds_month
    BEGIN
        -- 당월업적
        SELECT  제휴사명 AS 보험사명
                ,상품종류,COUNT(*) AS 건수
                ,SUM(ISNULL(납입보험료,0)) AS 보험료
                ,SUM(ISNULL(환산보험료,0)) AS 환산보험료
                ,SUM(ISNULL(지급액,0)) AS 수수료 
        INTO    #TMP 
        FROM    수수료상세_사원V (NOLOCK)
        WHERE   업적년월 = @업적년월
        AND     사원코드 = @사원코드 
        AND     수수료명 = '초회수수료'
        GROUP BY 제휴사명,상품종류

        INSERT INTO #당월업적(수수료명,장기_건수,장기_보험료,장기_환산보험료)
        SELECT '신계약',건수,보험료,환산보험료 FROM #TMP WHERE (ISNULL(상품종류,'') NOT IN ('일반','자동차'))

        INSERT INTO #당월업적(수수료명,일반_건수,일반_보험료)
        SELECT '신계약',건수,보험료 FROM #TMP WHERE 상품종류 ='일반'

        INSERT INTO #당월업적(수수료명,자동차_건수,자동차_보험료)
        SELECT '신계약',건수,보험료 FROM #TMP WHERE 상품종류 ='자동차'

        -- 환수...
        SELECT  제휴사명 AS 보험사명
                ,상품종류,COUNT(*) 건수
                ,SUM(ISNULL(납입보험료,0)) 보험료
                ,SUM(ISNULL(환산보험료,0)) 환산보험료
                ,SUM(ISNULL(지급액,0)) 수수료 
        INTO    #TMP_환수
        FROM    수수료상세_사원V (NOLOCK)
        WHERE   업적년월 = @업적년월
        AND     사원코드 = @사원코드 
        AND     수수료명 = '환수수수료'
        GROUP BY 제휴사명,상품종류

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

    /*
    IF @조회구분 IN('수수료합계','신계약')  -- ds_newCon
    BEGIN
        SELECT  제휴사 AS 보험사코드
                ,제휴사명 AS 보험사명
                ,상품종류,COUNT(*) 건수 
                ,SUM(ISNULL(납입보험료,0)) 보험료
                ,SUM(ISNULL(환산보험료,0)) 환산보험료 
                ,SUM(ISNULL(지급액,0)) 수수료 
        INTO    #TMP2
        FROM 수수료상세_사원V (NOLOCK)
        WHERE 업적년월 = @업적년월
        AND 사원코드 = @사원코드 
        AND 수수료구분 = 'FC'
        AND 수수료명 = '초회수수료'
        GROUP BY 제휴사,제휴사명,상품종류

        INSERT INTO #당월업적(보험사코드,보험사명,장기_건수,장기_수수료)
        SELECT 보험사코드,보험사명,건수,수수료 FROM #TMP2 WHERE (ISNULL(상품종류,'') NOT IN ('일반','자동차'))
        
        INSERT INTO #당월업적(보험사코드,보험사명,일반_건수,일반_수수료)
        SELECT 보험사코드,보험사명,건수,수수료 FROM #TMP2 WHERE 상품종류 ='일반'
        
        INSERT INTO #당월업적(보험사코드,보험사명,자동차_건수,자동차_수수료)
        SELECT 보험사코드,보험사명,건수,수수료 FROM #TMP2 WHERE 상품종류 ='자동차'

        IF @조회구분 <> '수수료합계'
        BEGIN
            SELECT  보험사코드,보험사명
                    ,SUM(ISNULL(장기_건수,0))       AS 장기_건수
                    ,SUM(ISNULL(장기_수수료,0))     AS 장기_수수료
                    ,SUM(ISNULL(일반_건수,0))       AS 일반_건수
                    ,SUM(ISNULL(일반_수수료,0))     AS 일반_수수료
                    ,SUM(ISNULL(자동차_건수,0))     AS 자동차_건수
                    ,SUM(ISNULL(자동차_수수료,0))   AS 자동차_수수료
                    ,SUM(ISNULL(장기_수수료,0)+ISNULL(일반_수수료,0)+ISNULL(자동차_수수료,0)) AS 수수료합계
            FROM    #당월업적 
            GROUP BY 보험사코드,보험사명
        END
    END -- END OF IF : 신계약

    IF @조회구분 IN('수수료합계','유지계약') -- ds_con
    BEGIN
        SELECT  제휴사 AS 보험사코드
                ,제휴사명 AS 보험사명
                ,상품종류
                ,COUNT(*) 건수 
                ,SUM(ISNULL(납입보험료,0)) 보험료
                ,SUM(ISNULL(환산보험료,0)) 환산보험료
                ,SUM(ISNULL(지급액,0)) 수수료 
        INTO    #TMP3
        FROM    수수료상세_사원V (NOLOCK)
        WHERE   업적년월 = @업적년월
        AND     사원코드 = @사원코드 
        AND     수수료구분 = 'FC'
        AND     수수료명 IN('유지수수료','환수수수료')
        AND     지급액 <> 0
        GROUP BY 제휴사,제휴사명,상품종류
    
        INSERT INTO #당월업적(보험사코드,보험사명,장기_건수,장기_수수료)
        SELECT 보험사코드,보험사명,건수,수수료 FROM #TMP3 WHERE (ISNULL(상품종류,'') NOT IN ('일반','자동차'))
        
        INSERT INTO #당월업적(보험사코드,보험사명,일반_건수,일반_수수료)
        SELECT 보험사코드,보험사명,건수,수수료 FROM #TMP3 WHERE 상품종류 ='일반'
        
        INSERT INTO #당월업적(보험사코드,보험사명,자동차_건수,자동차_수수료)
        SELECT 보험사코드,보험사명,건수,수수료 FROM #TMP3 WHERE 상품종류 ='자동차'

        IF @조회구분 <> '수수료합계'
        BEGIN
            SELECT  보험사코드,보험사명
                    ,SUM(ISNULL(장기_건수,0))       AS 장기_건수
                    ,SUM(ISNULL(장기_수수료,0))     AS 장기_수수료
                    ,SUM(ISNULL(일반_건수,0))       AS 일반_건수
                    ,SUM(ISNULL(일반_수수료,0))     AS 일반_수수료
                    ,SUM(ISNULL(자동차_건수,0))     AS 자동차_건수
                    ,SUM(ISNULL(자동차_수수료,0))   AS 자동차_수수료
                    ,SUM(ISNULL(장기_수수료,0)+ISNULL(일반_수수료,0)+ISNULL(자동차_수수료,0)) AS 수수료합계
            FROM    #당월업적 
            GROUP BY 보험사코드,보험사명 
        END
    END -- END OF IF : 유지계약
    */
    -- 2020-06-09, 레포트 레이아웃 변경
    IF @조회구분 IN('수수료합계','유지계약')  -- ds_con2
    BEGIN
        SELECT  제휴사 AS 보험사코드
                ,제휴사명 AS 보험사명
                ,상품종류
                ,수수료명
                ,COUNT(*) 건수 
                ,SUM(ISNULL(납입보험료,0)) 보험료
                ,SUM(ISNULL(환산보험료,0)) 환산보험료
                ,SUM(ISNULL(지급액,0)) 수수료
        INTO     #TMP_유지2
        FROM    수수료상세_사원V (NOLOCK)
        WHERE   업적년월 = @업적년월
        AND     사원코드 = @사원코드 
        AND     수수료구분 = 'FC'
        AND     수수료명 IN ('초회수수료','유지수수료','환수수수료')
        AND     지급액 <> 0
        GROUP BY 제휴사,제휴사명,상품종류,수수료명

        INSERT INTO #당월업적(보험사코드,보험사명,신계약_장기_건수, 신계약_장기_수수료)
        SELECT 보험사코드,보험사명,건수,수수료 FROM #TMP_유지2 WHERE (ISNULL(상품종류,'') NOT IN ('일반','자동차')) AND 수수료명 = '초회수수료'

        INSERT INTO #당월업적(보험사코드,보험사명,유지계약_장기_건수, 유지계약_장기_수수료)
        SELECT 보험사코드,보험사명,건수,수수료 FROM #TMP_유지2 WHERE (ISNULL(상품종류,'') NOT IN ('일반','자동차')) AND 수수료명 IN ('유지수수료','환수수수료')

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
        INSERT INTO #당월업적(수수료명,건수,수수료)
        -- SELECT 수수료명+'('+수수료구분+')',COUNT(*) 건수, SUM(ISNULL(지급액,0)) 수수료  
        SELECT 수수료명,COUNT(*) 건수, SUM(ISNULL(지급액,0)) 수수료  
        FROM 수수료상세_사원V (NOLOCK)
        WHERE 업적년월 = @업적년월
        AND 사원코드 = @사원코드 
        AND 수수료구분	NOT IN ('FC','예외처리')
        --AND 수수료명 IN ('팀장수수료','지점장수수료','본부장수수료')
        AND 지급구분 IN ('지급','환수')
        GROUP BY 수수료명 ,수수료구분

        IF @조회구분 <> '수수료합계'
        BEGIN
            SELECT 수수료명, 건수, 수수료 FROM #당월업적  
        END
    END -- END OF IF : OV

    IF @조회구분 IN('수수료합계','기타') -- ds_etc
    BEGIN
        INSERT INTO #당월업적(수수료명,건수,수수료)
        SELECT 수수료명,COUNT(*) 건수, SUM(ISNULL(지급액,0)) 수수료  
        FROM 수수료상세_사원V (NOLOCK)
        WHERE 업적년월 = @업적년월
        AND 사원코드 = @사원코드 
        AND 수수료구분 IN ('FC')  -- IN ('초회수수료','유지수수료') 
        AND 지급구분 IN ('지급','환수')
        AND 수수료명 IN(
            '기타','성과수수료','장기근속수수료','교육수수료','DC지원금'
            ,'증원수수료','증원유치자','우수FC지원수수료','장기근속수당','피유치증원수당','기초활동수당','유지율패널티'
        )
        GROUP BY 수수료명 
        
        IF @조회구분 <> '수수료합계'
        BEGIN
            SELECT 수수료명, 건수,수수료 FROM #당월업적  
        END
    END -- END OF IF : 기타

    IF @조회구분 ='수수료합계' -- ds_paySum
    BEGIN
        SET @N수수료총계 = 0

        -- SELECT @N수수료총계 = @N수수료총계 + SUM(ISNULL(장기_수수료,0)+ISNULL(일반_수수료,0)+ISNULL(자동차_수수료,0)) FROM #당월업적
        SELECT @N수수료총계 = @N수수료총계 + SUM(ISNULL(신계약_장기_수수료,0)+ISNULL(유지계약_장기_수수료,0)+ISNULL(일반_수수료,0)+ISNULL(자동차_수수료,0)) FROM #당월업적
        SELECT @N수수료총계 = @N수수료총계 + SUM(ISNULL(수수료,0)) FROM #당월업적

        SELECT  @업적년월 AS 업적년월
                ,@사원코드 AS 사원코드
                , @본부코드 AS 본부코드
                ,@N수수료총계 AS 수수료합계
    END
END -- end of procedure
 
