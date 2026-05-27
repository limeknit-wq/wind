
 -- 신전산 MegaNet 반영 완료
-- =============================================
-- Author:		<김인철>
-- Create date: <2015.07.22>
-- Description:	<수수료명세서(사원) - 당월업적,신계약수수료,유지수수료 >
-- exec P_수수료명세서_업적 '20150531','130805','유지계약'

-- select 비밀번호,* from 사원마스터 where 사원명 like '%이건%'

-- 수정 : 2020-04-03 임준용

-- exec P_수수료명세서_업적_씨제이라이프 N'OV',N'202003',N'M430537',N'0000000010'
-- =============================================
CREATE PROCEDURE [dbo].[P_수수료명세서_업적_씨제이라이프_백업_20200618]( 
    @조회구분   VARCHAR(20)	= ''
    ,@업적년월  VARCHAR(8)	= ''
    ,@사원코드  VARCHAR(10)	= ''
    ,@본부코드  VARCHAR(10) = ''
)
AS
BEGIN
	SET NOCOUNT ON;
	
    /* 이관전 소스 백업
	 -- 결과테이브 
	 create table #당월업적(
		 수수료명         varchar(30) null,
		 보험사명         varchar(30) null,
		 장기_건수        int default 0,
		 장기_보험료      numeric(13,0) default 0,
		 장기_환산보험료  numeric(13,0) default 0, 
		 장기_수수료      numeric(13,0) default 0,
		 일반_건수        int default 0,
		 일반_보험료      numeric(13,0) default 0,
		 일반_수수료      numeric(13,0) default 0,
		 자동차_건수      int default 0,
		 자동차_보험료    numeric(13,0) default 0,
		 자동차_수수료    numeric(13,0) default 0,
		 건수             int default 0,
		 수수료           numeric(13,0) default 0
	)

	-- 초회수수료
	-- 유지수수료   구분자 필요. 


	if @구분 = '당월업적' 
	begin
		-- 당월업적
		select  제휴사명 as 보험사명,상품종류,count(*) as 건수
			   ,sum(isnull(납입보험료,0)) as 보험료
			   ,sum(isnull(환산보험료,0)) as 환산보험료
			   ,sum(isnull(지급액,0)) as 수수료 
		into	#tmp 
		from	수수료상세_사원v (nolock)
		where	업적년월 = LEFT(@마감일자,6)
		and		사원코드 = @사원코드 
		and		수수료명 like '초회%'
		and		수수료구분 = 'FC'
		group by 제휴사명,상품종류

		insert into #당월업적(수수료명,장기_건수,장기_보험료,장기_환산보험료)
		select '신계약',건수,보험료,환산보험료 from #tmp where (isnull(상품종류,'') not in ('일반','자동차'))

		insert into #당월업적(수수료명,일반_건수,일반_보험료)
		select '신계약',건수,보험료 from #tmp where 상품종류 ='일반'

		insert into #당월업적(수수료명,자동차_건수,자동차_보험료)
		select '신계약',건수,보험료 from #tmp where 상품종류 ='자동차'
      
		-- 환수...
		select 제휴사명 as 보험사명,상품종류,count(*) 건수
			   ,sum(isnull(납입보험료,0)) 보험료
			   ,sum(isnull(환산보험료,0)) 환산보험료
			   ,sum(isnull(지급액,0)) 수수료 
		into	#tmp_환수
		from	수수료상세_사원v (nolock)
		where	업적년월 = LEFT(@마감일자,6)
		and		사원코드 = @사원코드 
		and		지급구분 like '환수%'
		and		수수료구분 ='FC'
		and		지급액 <> 0
		group by 제휴사명,상품종류

		insert into #당월업적(수수료명,장기_건수,장기_보험료,장기_환산보험료)
		select '환수',건수,보험료,환산보험료 from #tmp_환수 where (isnull(상품종류,'') not in ('일반','자동차'))

		insert into #당월업적(수수료명,일반_건수,일반_보험료)
		select '환수',건수,보험료 from #tmp_환수 where 상품종류 ='일반'

		insert into #당월업적(수수료명,자동차_건수,자동차_보험료)
		select '환수',건수,보험료 from #tmp_환수 where 상품종류 ='자동차'

		select	수수료명
				,isnull(sum(장기_건수),0)       as 장기_건수
				,isnull(sum(장기_보험료),0)     as 장기_보험료
				,isnull(sum(장기_환산보험료),0) as 장기_환산보험료
				,isnull(sum(일반_건수),0)       as 일반_건수
				,isnull(sum(일반_보험료),0)     as 일반_보험료
				,isnull(sum(자동차_건수),0)     as 자동차_건수
				,isnull(sum(자동차_보험료),0)   as 자동차_보험료
		from #당월업적  
		group by 수수료명

	end -- end of if

	if @구분 ='신계약' 
	begin
		select	제휴사명 as 보험사명,상품종류,count(*) 건수 
				,sum(isnull(납입보험료,0)) 보험료
				,sum(isnull(환산보험료,0)) 환산보험료 
				,sum(isnull(지급액,0)) 수수료 
		into #tmp2
		from 수수료상세_사원v (nolock)
		where 업적년월 = LEFT(@마감일자,6)
		and 사원코드 = @사원코드 
		and 수수료구분 = 'FC'
		and 수수료명 like '초회%'
		group by 제휴사명,상품종류

		insert into #당월업적(보험사명,장기_건수,장기_수수료)
		select 보험사명,건수,수수료 from #tmp2 where (isnull(상품종류,'') not in ('일반','자동차'))

		insert into #당월업적(보험사명,일반_건수,일반_수수료)
		select 보험사명,건수,수수료 from #tmp2 where 상품종류 ='일반'

		insert into #당월업적(보험사명,자동차_건수,자동차_수수료)
		select 보험사명,건수,수수료 from #tmp2 where 상품종류 ='자동차'
   
		select	보험사명
				,sum(isnull(장기_건수,0))       as 장기_건수
				,sum(isnull(장기_수수료,0))     as 장기_수수료
				,sum(isnull(일반_건수,0))       as 일반_건수
				,sum(isnull(일반_수수료,0))     as 일반_수수료
				,sum(isnull(자동차_건수,0))     as 자동차_건수
				,sum(isnull(자동차_수수료,0))   as 자동차_수수료
				,sum(isnull(장기_수수료,0)+isnull(일반_수수료,0)+isnull(자동차_수수료,0)) as 수수료합계
		from #당월업적 
		group by 보험사명
		union all
	    select	'합 계'
				,isnull(sum(장기_건수),0)       as 장기_건수
				,isnull(sum(장기_수수료),0)     as 장기_수수료
				,isnull(sum(일반_건수),0)       as 일반_건수
				,isnull(sum(일반_수수료),0)     as 일반_수수료
				,isnull(sum(자동차_건수),0)     as 자동차_건수
				,isnull(sum(자동차_수수료),0)   as 자동차_수수료
				,(isnull(sum(장기_수수료),0)+isnull(sum(일반_수수료),0)+isnull(sum(자동차_수수료),0)) as 수수료합계
		from #당월업적   

	 end -- end of if

	if @구분 ='유지계약' 
	begin
		select	 제휴사명 as 보험사명,상품종류
				,count(*) 건수 
				,sum(isnull(납입보험료,0)) 보험료
				,sum(isnull(환산보험료,0)) 환산보험료
				,sum(isnull(지급액,0)) 수수료 
		into #tmp3
		from 수수료상세_사원v (nolock)
		where 업적년월 = LEFT(@마감일자,6)
		and 사원코드 = @사원코드 
		and 수수료구분 = 'FC'
		and (수수료명 like '유지%' or 수수료명 like '환수%')
		and	지급액 <> 0
		group by 제휴사명,상품종류

		insert into #당월업적(보험사명,장기_건수,장기_수수료)
		select 보험사명,건수,수수료 from #tmp3 where (isnull(상품종류,'') not in ('일반','자동차'))

		insert into #당월업적(보험사명,일반_건수,일반_수수료)
		select 보험사명,건수,수수료 from #tmp3 where 상품종류 ='일반'

		insert into #당월업적(보험사명,자동차_건수,자동차_수수료)
		select 보험사명,건수,수수료 from #tmp3 where 상품종류 ='자동차'
  
		select	보험사명
				,sum(isnull(장기_건수,0))       as 장기_건수
				,sum(isnull(장기_수수료,0))     as 장기_수수료
				,sum(isnull(일반_건수,0))       as 일반_건수
				,sum(isnull(일반_수수료,0))     as 일반_수수료
				,sum(isnull(자동차_건수,0))     as 자동차_건수
				,sum(isnull(자동차_수수료,0))   as 자동차_수수료
				,sum(isnull(장기_수수료,0)+isnull(일반_수수료,0)+isnull(자동차_수수료,0)) as 수수료합계
		from #당월업적 
		group by 보험사명 
		union all
		select	'합 계'
				,isnull(sum(장기_건수),0)       as 장기_건수
				,isnull(sum(장기_수수료),0)     as 장기_수수료
				,isnull(sum(일반_건수),0)       as 일반_건수
				,isnull(sum(일반_수수료),0)     as 일반_수수료
				,isnull(sum(자동차_건수),0)     as 자동차_건수
				,isnull(sum(자동차_수수료),0)   as 자동차_수수료
				,(isnull(sum(장기_수수료),0)+isnull(sum(일반_수수료),0)+isnull(sum(자동차_수수료),0)) as 수수료합계
	   from #당월업적   
	  
	end -- end of if

	if @구분 ='OV' 
	begin
	   insert into #당월업적(수수료명,건수,수수료)
	   -- select 수수료명+'('+수수료구분+')',count(*) 건수, sum(isnull(지급액,0)) 수수료  
	   select 수수료명,count(*) 건수, sum(isnull(지급액,0)) 수수료  
	   from 수수료상세_사원v   (nolock)
		where 업적년월 = LEFT(@마감일자,6)
		and 사원코드	= @사원코드 
		and 수수료구분	not in ('FC','예외처리')
		and 지급구분 in ('지급','환수')
		group by 수수료명 ,수수료구분
	   
		select 수수료명, 건수, 수수료 from #당월업적  
		union all
		select '합 계', isnull(sum(건수),0),isnull(sum(수수료),0) from #당월업적  

	end


	if @구분 ='기타' 
	begin
	   insert into #당월업적(수수료명,건수,수수료)
	   select 수수료명,count(*) 건수, sum(isnull(지급액,0)) 수수료  
	   from 수수료상세_사원v   (nolock)
		where 업적년월 = LEFT(@마감일자,6)
		and 사원코드 = @사원코드 
		and 수수료구분 in ('FC')  -- in ('초회수수료','유지수수료') 
		and 지급구분 in ('지급','환수')
		and 수수료명 in('기타','성과수수료','장기근속수수료','교육수수료')
		group by 수수료명 
	   
		select 수수료명, 건수,수수료 from #당월업적  
		union all
		select '합 계', isnull(sum(건수),0),isnull(sum(수수료),0) from #당월업적  
	  -- =======================================================================================
  end
  */

    DECLARE
        @N마감일자      VARCHAR(10)
        ,@N마감시작일자 VARCHAR(10)
        ,@N수수료총계   NUMERIC(18, 0)

    SET @N마감시작일자 = LEFT(@업적년월, 6) + '01'
    SET @N마감일자 = CONVERT(VARCHAR(8), DATEADD(DD, -1, DATEADD(MM, 1, @N마감시작일자)), 112)
    SET @N수수료총계 = 0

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

        ,본부코드 VARCHAR(10) NULL
        ,지사코드 VARCHAR(10) NULL
        ,지점코드 VARCHAR(10) NULL
        ,센터코드 VARCHAR(10) NULL
        ,팀코드   VARCHAR(10) NULL
    )

    IF @조회구분 = '당월업적'  -- ds_month
    BEGIN
        SELECT  제휴사명 AS 보험사명
                ,상품종류,COUNT(*) AS 건수
                ,SUM(ISNULL(납입보험료,0)) AS 보험료
                ,SUM(ISNULL(환산보험료,0)) AS 환산보험료
                ,SUM(ISNULL(지급액,0)) AS 수수료 
        INTO    #TMP 
        FROM    수수료상세_사원V (NOLOCK)
        WHERE   업적년월 = @업적년월
        AND     사원코드 = @사원코드 
        AND     수수료명 LIKE '초회%'
        AND     수수료구분 = 'FC'
        GROUP BY 제휴사명,상품종류

        insert into #당월업적(수수료명,장기_건수,장기_보험료,장기_환산보험료)
        select '신계약',건수,보험료,환산보험료 from #tmp where (isnull(상품종류,'') not in ('일반','자동차'))
        
        insert into #당월업적(수수료명,일반_건수,일반_보험료)
        select '신계약',건수,보험료 from #tmp where 상품종류 ='일반'
        
        insert into #당월업적(수수료명,자동차_건수,자동차_보험료)
        select '신계약',건수,보험료 from #tmp where 상품종류 ='자동차'
      
        -- 환수...
        select  제휴사명 as 보험사명,상품종류,count(*) 건수
                ,sum(isnull(납입보험료,0)) 보험료
                ,sum(isnull(환산보험료,0)) 환산보험료
                ,sum(isnull(지급액,0)) 수수료 
        into    #tmp_환수
        from    수수료상세_사원v (nolock)
        where   업적년월 = @업적년월
        and     사원코드 = @사원코드 
        and     지급구분 like '환수%'
        and     수수료구분 ='FC'
        and     지급액 <> 0
        group by 제휴사명,상품종류

        insert into #당월업적(수수료명,장기_건수,장기_보험료,장기_환산보험료)
        select '환수',건수,보험료,환산보험료 from #tmp_환수 where (isnull(상품종류,'') not in ('일반','자동차'))
        
        insert into #당월업적(수수료명,일반_건수,일반_보험료)
        select '환수',건수,보험료 from #tmp_환수 where 상품종류 ='일반'
        
        insert into #당월업적(수수료명,자동차_건수,자동차_보험료)
        select '환수',건수,보험료 from #tmp_환수 where 상품종류 ='자동차'

        select  수수료명
                ,isnull(sum(장기_건수),0)       as 장기_건수
                ,isnull(sum(장기_보험료),0)     as 장기_보험료
                ,isnull(sum(장기_환산보험료),0) as 장기_환산보험료
                ,isnull(sum(일반_건수),0)       as 일반_건수
                ,isnull(sum(일반_보험료),0)     as 일반_보험료
                ,isnull(sum(자동차_건수),0)     as 자동차_건수
                ,isnull(sum(자동차_보험료),0)   as 자동차_보험료
        from #당월업적  
        group by 수수료명

    END -- END OF IF : 당월업적

    /*
    IF @조회구분 IN('수수료합계','신계약')  -- ds_newCon
    BEGIN
        SELECT  제휴사 AS 보험사코드
                ,제휴사명 AS 보험사명
                ,상품종류
                ,COUNT(*) 건수 
                ,SUM(ISNULL(납입보험료,0)) 보험료
                ,SUM(ISNULL(환산보험료,0)) 환산보험료 
                ,SUM(ISNULL(지급액,0)) 수수료 
        INTO    #TMP2
        FROM    수수료상세_사원V  (NOLOCK)
        WHERE   업적년월 = @업적년월
        AND     사원코드 = @사원코드 
        AND     수수료구분 = 'FC'
        AND     수수료명 LIKE '초회%'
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
        END -- END OF IF
    END -- END OF IF : 신계약

    IF @조회구분 IN('수수료합계','유지계약')  -- ds_con
    BEGIN
        SELECT  제휴사 AS 보험사코드
                ,제휴사명 AS 보험사명
                ,상품종류
                ,COUNT(*) 건수 
                ,SUM(ISNULL(납입보험료,0)) 보험료
                ,SUM(ISNULL(환산보험료,0)) 환산보험료
                ,SUM(ISNULL(지급액,0)) 수수료 
        INTO     #TMP3
        FROM    수수료상세_사원V (NOLOCK)
        WHERE   업적년월 = @업적년월
        AND     사원코드 = @사원코드 
        AND     수수료구분 = 'FC'
        AND     (수수료명 LIKE '유지%' OR 수수료명 LIKE '환수%')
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
        END -- END OF IF
    END -- END OF IF : 유지계약
    */
    -- 2020-06-09 레이아웃변경
    IF @조회구분 IN('수수료합계','유지계약')  -- ds_con
    BEGIN
        SELECT  제휴사 AS 보험사코드
                ,제휴사명 AS 보험사명
                ,상품종류
                ,COUNT(*) 건수 
                ,SUM(ISNULL(납입보험료,0)) 보험료
                ,SUM(ISNULL(환산보험료,0)) 환산보험료
                ,SUM(ISNULL(지급액,0)) 수수료
                ,수수료명
        INTO     #TMP_유지2
        FROM    수수료상세_사원V (NOLOCK)
        WHERE   업적년월 = @업적년월
        AND     사원코드 = @사원코드 
        AND     수수료구분 = 'FC'
        AND     (수수료명 LIKE '초회%' OR 수수료명 LIKE '유지%' OR 수수료명 LIKE '환수%')
        AND     지급액 <> 0
        GROUP BY 제휴사,제휴사명,상품종류,수수료명

        INSERT INTO #당월업적(보험사코드,보험사명,신계약_장기_건수, 신계약_장기_수수료)
        SELECT 보험사코드,보험사명,건수,수수료 FROM #TMP_유지2 WHERE (ISNULL(상품종류,'') NOT IN ('일반','자동차')) AND 수수료명 LIKE '초회%'

        INSERT INTO #당월업적(보험사코드,보험사명,유지계약_장기_건수, 유지계약_장기_수수료)
        SELECT 보험사코드,보험사명,건수,수수료 FROM #TMP_유지2 WHERE (ISNULL(상품종류,'') NOT IN ('일반','자동차')) AND (수수료명 LIKE '유지%' OR 수수료명 LIKE '환수%')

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
        /*
        INSERT INTO #당월업적(수수료명,건수,수수료)
        -- SELECT 수수료명+'('+수수료구분+')',COUNT(*) 건수, SUM(ISNULL(지급액,0)) 수수료  
        SELECT  수수료명,COUNT(*) 건수, SUM(ISNULL(지급액,0)) 수수료  
        FROM    수수료상세_사원V (NOLOCK) 
        WHERE   업적년월 = @업적년월
        AND     사원코드 = @사원코드
        AND     수수료구분 NOT IN ('FC','예외처리')
        AND     지급구분 IN ('지급','환수')
        GROUP BY 수수료명 ,수수료구분
        */
        
        INSERT INTO #당월업적(수수료명,건수,수수료,본부코드,지사코드,지점코드,센터코드,팀코드)
        SELECT  수수료명+'('+CASE
                    WHEN ISNULL(팀코드,'') <> '' THEN 팀명
                    WHEN ISNULL(센터코드,'') <> '' THEN 센터명
                    WHEN ISNULL(지점코드,'') <> '' THEN 지점명
                    WHEN ISNULL(지사코드,'') <> '' THEN 지사명
                    ELSE 본부명
                END+')' AS 수수료명
                ,COUNT(*) AS 건수
                , SUM(ISNULL(지급액,0)) AS 수수료
                ,본부코드,지사코드,지점코드,센터코드,팀코드
        FROM    수수료상세_사원V (NOLOCK) 
        WHERE   업적년월 = @업적년월
        AND     사원코드 = @사원코드
        AND     수수료구분 NOT IN ('FC','예외처리')
        -- AND 수수료명 IN ('팀장수수료','지점장수수료','본부장수수료')
        AND     지급구분 IN ('지급','환수')
        GROUP BY 수수료명,수수료구분,본부코드,본부명,지사코드,지사명
                 ,지점코드,지점명,센터코드,센터명,팀코드,팀명

        IF @조회구분 <> '수수료합계'
        BEGIN
            SELECT  수수료명,건수,수수료
                    ,본부코드 AS OV본부코드
                    ,지사코드 AS OV지사코드
                    ,지점코드 AS OV지점코드
                    ,센터코드 AS OV센터코드
                    ,팀코드 AS OV팀코드
            FROM    #당월업적
        END -- END OF IF
    END -- END OF IF : OV

    IF @조회구분 IN('수수료합계','기타') -- ds_etc
    BEGIN
        INSERT INTO #당월업적(수수료명,건수,수수료)
        SELECT  수수료명,COUNT(*) 건수, SUM(ISNULL(지급액,0)) 수수료  
        FROM    수수료상세_사원V (NOLOCK) 
        WHERE   업적년월 = @업적년월
        AND     사원코드 = @사원코드 
        AND     수수료구분 IN ('FC')  -- IN ('초회수수료','유지수수료') 
        AND     지급구분 IN ('지급','환수')
        AND     수수료명 IN('기타','성과수수료','장기근속수수료','교육수수료')
        GROUP BY 수수료명 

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
 
