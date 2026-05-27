

	 /*
	   DESC : 월별 보험사별매출 현황...

	 */
	-- P_MonthlyAchievementStatus_보험사월별매출 '2019'
	CREATE proc [dbo].[P_MonthlyAchievementStatus_보험사월별매출]
	@업적년도  varchar(4) = ''
	as

	 set nocount on;
	 SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	
	 BEGIN

	--보험사년별 매출현황
	select 
		left(계약일자,4) 업적년도, 보험사코드, 보험사명, b.STR_RELATION2 생손보구분
		, CONVERT(BIGINT,0) AS 건수_1월	, CONVERT(BIGINT,0) AS 월초_1월	, CONVERT(BIGINT,0) AS MC_1월
		, CONVERT(BIGINT,0) AS 건수_2월	, CONVERT(BIGINT,0) AS 월초_2월	, CONVERT(BIGINT,0) AS MC_2월
		, CONVERT(BIGINT,0) AS 건수_3월	, CONVERT(BIGINT,0) AS 월초_3월	, CONVERT(BIGINT,0) AS MC_3월
		, CONVERT(BIGINT,0) AS 건수_1Q	, CONVERT(BIGINT,0) AS 월초_1Q	, CONVERT(BIGINT,0) AS MC_1Q
		, CONVERT(BIGINT,0) AS 건수_4월	, CONVERT(BIGINT,0) AS 월초_4월	, CONVERT(BIGINT,0) AS MC_4월
		, CONVERT(BIGINT,0) AS 건수_5월	, CONVERT(BIGINT,0) AS 월초_5월	, CONVERT(BIGINT,0) AS MC_5월
		, CONVERT(BIGINT,0) AS 건수_6월	, CONVERT(BIGINT,0) AS 월초_6월	, CONVERT(BIGINT,0) AS MC_6월
		, CONVERT(BIGINT,0) AS 건수_2Q	, CONVERT(BIGINT,0) AS 월초_2Q	, CONVERT(BIGINT,0) AS MC_2Q
		, CONVERT(BIGINT,0) AS 건수_7월	, CONVERT(BIGINT,0) AS 월초_7월	, CONVERT(BIGINT,0) AS MC_7월
		, CONVERT(BIGINT,0) AS 건수_8월	, CONVERT(BIGINT,0) AS 월초_8월	, CONVERT(BIGINT,0) AS MC_8월
		, CONVERT(BIGINT,0) AS 건수_9월	, CONVERT(BIGINT,0) AS 월초_9월	, CONVERT(BIGINT,0) AS MC_9월
		, CONVERT(BIGINT,0) AS 건수_3Q	, CONVERT(BIGINT,0) AS 월초_3Q	, CONVERT(BIGINT,0) AS MC_3Q
		, CONVERT(BIGINT,0) AS 건수_10월, CONVERT(BIGINT,0) AS 월초_10월, CONVERT(BIGINT,0) AS MC_10월
		, CONVERT(BIGINT,0) AS 건수_11월, CONVERT(BIGINT,0) AS 월초_11월, CONVERT(BIGINT,0) AS MC_11월
		, CONVERT(BIGINT,0) AS 건수_12월, CONVERT(BIGINT,0) AS 월초_12월, CONVERT(BIGINT,0) AS MC_12월
		, CONVERT(BIGINT,0) AS 건수_4Q	, CONVERT(BIGINT,0) AS 월초_4Q	, CONVERT(BIGINT,0) AS MC_4Q
		, CONVERT(BIGINT,0) AS 건수_tot	, CONVERT(BIGINT,0) AS 월초_tot	, CONVERT(BIGINT,0) AS MC_tot
	into #보험사월별매출현황_년별
	from 신계약마스터v a
	inner join sy_hrcode b(nolock) on a.보험사코드 = b.CD_CODE and b.CL_CODE = 'IS01'  -- and b.STR_RELATION2 => L:생보, N:손보
	where 접수상태 = '정산'
	and left(계약일자,4) = @업적년도
	group by left(계약일자,4), 보험사코드, 보험사명, b.STR_RELATION2
	order by 생손보구분, 보험사코드


	--보험사월별 매출현황
	begin
		select 
			left(계약일자,6) 업적년월		, 보험사코드					, 보험사명							, b.STR_RELATION2 생손보구분
			, 월납P							, MC_1차년도
		into #보험사월별매출현황_월별
		from 신계약마스터v a
		inner join sy_hrcode b(nolock) on a.보험사코드 = b.CD_CODE and b.CL_CODE = 'IS01'  -- and b.STR_RELATION2 => L:생보, N:손보
		where left(계약일자,4) = @업적년도
		  and 접수상태 = '정산'

		--1월
		select 
			보험사코드		,  count(*) as 건수_1월			, sum(월납P) as 월초_1월		, sum(MC_1차년도) as MC_1월
		into #보험사월별매출현황_1월
		from #보험사월별매출현황_월별 a
		where 업적년월 = @업적년도+'01'
		group by 업적년월, 보험사코드, 보험사명, 생손보구분

		--2월
		select 
			보험사코드		,  count(*) as 건수_2월			, sum(월납P) as 월초_2월		, sum(MC_1차년도) as MC_2월
		into #보험사월별매출현황_2월
		from #보험사월별매출현황_월별 a
		where 업적년월 = @업적년도+'02'
		group by 업적년월, 보험사코드, 보험사명, 생손보구분
		
		--3월
		select 
			보험사코드		,  count(*) as 건수_3월			, sum(월납P) as 월초_3월		, sum(MC_1차년도) as MC_3월
		into #보험사월별매출현황_3월
		from #보험사월별매출현황_월별 a
		where 업적년월 = @업적년도+'03'
		group by 업적년월, 보험사코드, 보험사명, 생손보구분

		--4월
		select 
			보험사코드		,  count(*) as 건수_4월			, sum(월납P) as 월초_4월		, sum(MC_1차년도) as MC_4월
		into #보험사월별매출현황_4월
		from #보험사월별매출현황_월별 a
		where 업적년월 = @업적년도+'04'
		group by 업적년월, 보험사코드, 보험사명, 생손보구분
		
		--5월
		select 
			보험사코드		,  count(*) as 건수_5월			, sum(월납P) as 월초_5월		, sum(MC_1차년도) as MC_5월
		into #보험사월별매출현황_5월
		from #보험사월별매출현황_월별 a
		where 업적년월 = @업적년도+'05'
		group by 업적년월, 보험사코드, 보험사명, 생손보구분
		
		--6월
		select 
			보험사코드		,  count(*) as 건수_6월			, sum(월납P) as 월초_6월		, sum(MC_1차년도) as MC_6월
		into #보험사월별매출현황_6월
		from #보험사월별매출현황_월별 a
		where 업적년월 = @업적년도+'06'
		group by 업적년월, 보험사코드, 보험사명, 생손보구분

		--7월
		select 
			보험사코드		,  count(*) as 건수_7월			, sum(월납P) as 월초_7월		, sum(MC_1차년도) as MC_7월
		into #보험사월별매출현황_7월
		from #보험사월별매출현황_월별 a
		where 업적년월 = @업적년도+'07'
		group by 업적년월, 보험사코드, 보험사명, 생손보구분
		
		--8월
		select 
			보험사코드		,  count(*) as 건수_8월			, sum(월납P) as 월초_8월		, sum(MC_1차년도) as MC_8월
		into #보험사월별매출현황_8월
		from #보험사월별매출현황_월별 a
		where 업적년월 = @업적년도+'08'
		group by 업적년월, 보험사코드, 보험사명, 생손보구분
		
		--9월
		select 
			보험사코드		,  count(*) as 건수_9월			, sum(월납P) as 월초_9월		, sum(MC_1차년도) as MC_9월
		into #보험사월별매출현황_9월
		from #보험사월별매출현황_월별 a
		where 업적년월 = @업적년도+'09'
		group by 업적년월, 보험사코드, 보험사명, 생손보구분

		--10월
		select 
			보험사코드		,  count(*) as 건수_10월			, sum(월납P) as 월초_10월		, sum(MC_1차년도) as MC_10월
		into #보험사월별매출현황_10월
		from #보험사월별매출현황_월별 a
		where 업적년월 = @업적년도+'10'
		group by 업적년월, 보험사코드, 보험사명, 생손보구분
		
		--11월
		select 
			보험사코드		,  count(*) as 건수_11월			, sum(월납P) as 월초_11월		, sum(MC_1차년도) as MC_11월
		into #보험사월별매출현황_11월
		from #보험사월별매출현황_월별 a
		where 업적년월 = @업적년도+'11'
		group by 업적년월, 보험사코드, 보험사명, 생손보구분
		
		--12월
		select 
			보험사코드		,  count(*) as 건수_12월			, sum(월납P) as 월초_12월		, sum(MC_1차년도) as MC_12월
		into #보험사월별매출현황_12월
		from #보험사월별매출현황_월별 a
		where 업적년월 = @업적년도+'12'
		group by 업적년월, 보험사코드, 보험사명, 생손보구분


		--년별에 월별데이터 update
		--1월
		update a
			set 
				a.건수_1월   = b.건수_1월				,a.월초_1월  = b.월초_1월				,a.MC_1월  = b.MC_1월
		from #보험사월별매출현황_년별 a
		inner join #보험사월별매출현황_1월 b
		on a.보험사코드 = b.보험사코드
		
		--2월
		update a
			set 
				a.건수_2월   = b.건수_2월				,a.월초_2월  = b.월초_2월				,a.MC_2월  = b.MC_2월
		from #보험사월별매출현황_년별 a
		inner join #보험사월별매출현황_2월 b
		on a.보험사코드 = b.보험사코드

		--3월
		update a
			set 
				a.건수_3월   = b.건수_3월				,a.월초_3월  = b.월초_3월				,a.MC_3월  = b.MC_3월
		from #보험사월별매출현황_년별 a
		inner join #보험사월별매출현황_3월 b
		on a.보험사코드 = b.보험사코드

		--1Q
		update a
			set 
				a.건수_1Q   = b.건수_1Q				,a.월초_1Q  = b.월초_1Q				,a.MC_1Q  = b.MC_1Q
		from #보험사월별매출현황_년별 a
		inner join (
			--1Q
			SELECT 
				보험사코드, ROUND(AVG(건수_1Q),2,0) AS 건수_1Q, ROUND(AVG(월초_1Q),2,0) AS 월초_1Q, ROUND(AVG(MC_1Q),2,0) AS MC_1Q
			FROM
			(
			SELECT 
				보험사코드, 건수_1월 AS 건수_1Q, 월초_1월 AS 월초_1Q, MC_1월 AS MC_1Q
			FROM #보험사월별매출현황_1월
			UNION ALL
			SELECT 
				보험사코드, 건수_2월, 월초_2월, MC_2월
			FROM #보험사월별매출현황_2월
			UNION ALL
			SELECT 
				보험사코드, 건수_3월, 월초_3월, MC_3월
			FROM #보험사월별매출현황_3월
			) TMP
			GROUP BY 보험사코드
		) b
		on a.보험사코드 = b.보험사코드

		--4월
		update a
			set 
				a.건수_4월   = b.건수_4월				,a.월초_4월  = b.월초_4월				,a.MC_4월  = b.MC_4월
		from #보험사월별매출현황_년별 a
		inner join #보험사월별매출현황_4월 b
		on a.보험사코드 = b.보험사코드

		--5월
		update a
			set 
				a.건수_5월   = b.건수_5월				,a.월초_5월  = b.월초_5월				,a.MC_5월  = b.MC_5월
		from #보험사월별매출현황_년별 a
		inner join #보험사월별매출현황_5월 b
		on a.보험사코드 = b.보험사코드

		--6월
		update a
			set 
				a.건수_6월   = b.건수_6월				,a.월초_6월  = b.월초_6월				,a.MC_6월  = b.MC_6월
		from #보험사월별매출현황_년별 a
		inner join #보험사월별매출현황_6월 b
		on a.보험사코드 = b.보험사코드

		--2Q
		update a
			set 
				a.건수_2Q   = b.건수_2Q				,a.월초_2Q  = b.월초_2Q				,a.MC_2Q  = b.MC_2Q
		from #보험사월별매출현황_년별 a
		inner join (
			--1Q
			SELECT 
				보험사코드, ROUND(AVG(건수_2Q),2,0) AS 건수_2Q, ROUND(AVG(월초_2Q),2,0) AS 월초_2Q, ROUND(AVG(MC_2Q),2,0) AS MC_2Q
			FROM
			(
			SELECT 
				보험사코드, 건수_4월 AS 건수_2Q, 월초_4월 AS 월초_2Q, MC_4월 AS MC_2Q
			FROM #보험사월별매출현황_4월
			UNION ALL
			SELECT 
				보험사코드, 건수_5월, 월초_5월, MC_5월
			FROM #보험사월별매출현황_5월
			UNION ALL
			SELECT 
				보험사코드, 건수_6월, 월초_6월, MC_6월
			FROM #보험사월별매출현황_6월
			) TMP
			GROUP BY 보험사코드
		) b
		on a.보험사코드 = b.보험사코드

		--7월
		update a
			set 
				a.건수_7월   = b.건수_7월				,a.월초_7월  = b.월초_7월				,a.MC_7월  = b.MC_7월
		from #보험사월별매출현황_년별 a
		inner join #보험사월별매출현황_7월 b
		on a.보험사코드 = b.보험사코드

		--8월
		update a
			set 
				a.건수_8월   = b.건수_8월				,a.월초_8월  = b.월초_8월				,a.MC_8월  = b.MC_8월
		from #보험사월별매출현황_년별 a
		inner join #보험사월별매출현황_8월 b
		on a.보험사코드 = b.보험사코드

		--9월
		update a
			set 
				a.건수_9월   = b.건수_9월				,a.월초_9월  = b.월초_9월				,a.MC_9월  = b.MC_9월
		from #보험사월별매출현황_년별 a
		inner join #보험사월별매출현황_9월 b
		on a.보험사코드 = b.보험사코드

		--3Q
		update a
			set 
				a.건수_3Q   = b.건수_3Q				,a.월초_3Q  = b.월초_3Q				,a.MC_3Q  = b.MC_3Q
		from #보험사월별매출현황_년별 a
		inner join (
			--1Q
			SELECT 
				보험사코드, ROUND(AVG(건수_3Q),2,0) AS 건수_3Q, ROUND(AVG(월초_3Q),2,0) AS 월초_3Q, ROUND(AVG(MC_3Q),2,0) AS MC_3Q
			FROM
			(
			SELECT 
				보험사코드, 건수_7월 AS 건수_3Q, 월초_7월 AS 월초_3Q, MC_7월 AS MC_3Q
			FROM #보험사월별매출현황_7월
			UNION ALL
			SELECT 
				보험사코드, 건수_8월, 월초_8월, MC_8월
			FROM #보험사월별매출현황_8월
			UNION ALL
			SELECT 
				보험사코드, 건수_9월, 월초_9월, MC_9월
			FROM #보험사월별매출현황_9월
			) TMP
			GROUP BY 보험사코드
		) b
		on a.보험사코드 = b.보험사코드

		--10월
		update a
			set 
				a.건수_10월   = b.건수_10월				,a.월초_10월  = b.월초_10월				,a.MC_10월  = b.MC_10월
		from #보험사월별매출현황_년별 a
		inner join #보험사월별매출현황_10월 b
		on a.보험사코드 = b.보험사코드

		--11월
		update a
			set 
				a.건수_11월   = b.건수_11월				,a.월초_11월  = b.월초_11월				,a.MC_11월  = b.MC_11월
		from #보험사월별매출현황_년별 a
		inner join #보험사월별매출현황_11월 b
		on a.보험사코드 = b.보험사코드

		--12월
		update a
			set 
				a.건수_12월   = b.건수_12월				,a.월초_12월  = b.월초_12월				,a.MC_12월  = b.MC_12월
		from #보험사월별매출현황_년별 a
		inner join #보험사월별매출현황_12월 b
		on a.보험사코드 = b.보험사코드

		--4Q
		update a
			set 
				a.건수_4Q   = b.건수_4Q				,a.월초_4Q  = b.월초_4Q				,a.MC_4Q  = b.MC_4Q
		from #보험사월별매출현황_년별 a
		inner join (
			--1Q
			SELECT 
				보험사코드, ROUND(AVG(건수_4Q),2,0) AS 건수_4Q, ROUND(AVG(월초_4Q),2,0) AS 월초_4Q, ROUND(AVG(MC_4Q),2,0) AS MC_4Q
			FROM
			(
			SELECT 
				보험사코드, 건수_10월 AS 건수_4Q, 월초_10월 AS 월초_4Q, MC_10월 AS MC_4Q
			FROM #보험사월별매출현황_10월
			UNION ALL
			SELECT 
				보험사코드, 건수_11월, 월초_11월, MC_11월
			FROM #보험사월별매출현황_11월
			UNION ALL
			SELECT 
				보험사코드, 건수_12월, 월초_12월, MC_12월
			FROM #보험사월별매출현황_12월
			) TMP
			GROUP BY 보험사코드
		) b
		on a.보험사코드 = b.보험사코드

		--Total
		update a
			set 
				a.건수_tot   = b.건수_tot				,a.월초_tot  = b.월초_tot				,a.MC_tot  = b.MC_tot
		from #보험사월별매출현황_년별 a
		inner join (
			--1Q
			SELECT 
				보험사코드
				, SUM(건수_tot) AS 건수_tot
				, SUM(월초_tot) AS 월초_tot
				, SUM(MC_tot) AS MC_tot
			FROM
			(
				SELECT 
					보험사코드, 건수_1월 AS 건수_tot, 월초_1월 AS 월초_tot, MC_1월 AS MC_tot
				FROM #보험사월별매출현황_1월
				UNION ALL
				SELECT 
					보험사코드, 건수_2월, 월초_2월, MC_2월
				FROM #보험사월별매출현황_2월
				UNION ALL
				SELECT 
					보험사코드, 건수_3월, 월초_3월, MC_3월
				FROM #보험사월별매출현황_3월
				UNION ALL
				SELECT 
					보험사코드, 건수_4월, 월초_4월, MC_4월
				FROM #보험사월별매출현황_4월
				UNION ALL
				SELECT 
					보험사코드, 건수_5월, 월초_5월, MC_5월
				FROM #보험사월별매출현황_5월
				UNION ALL
				SELECT 
					보험사코드, 건수_6월, 월초_6월, MC_6월
				FROM #보험사월별매출현황_6월
				UNION ALL
				SELECT 
					보험사코드, 건수_7월, 월초_7월, MC_7월
				FROM #보험사월별매출현황_7월
				UNION ALL
				SELECT 
					보험사코드, 건수_8월, 월초_8월, MC_8월
				FROM #보험사월별매출현황_8월
				UNION ALL
				SELECT 
					보험사코드, 건수_9월, 월초_9월, MC_9월
				FROM #보험사월별매출현황_9월
				UNION ALL
				SELECT 
					보험사코드, 건수_10월, 월초_10월, MC_10월
				FROM #보험사월별매출현황_10월
				UNION ALL
				SELECT 
					보험사코드, 건수_11월, 월초_11월, MC_11월
				FROM #보험사월별매출현황_11월
				UNION ALL
				SELECT 
					보험사코드, 건수_12월, 월초_12월, MC_12월
				FROM #보험사월별매출현황_12월
			) TMP
			GROUP BY 보험사코드
		) b
		on a.보험사코드 = b.보험사코드
	end

	--최종
	select 업적년도, 보험사코드, 보험사명, 생손보구분
		,건수_1월	, 월초_1월	, MC_1월  AS 환산_1월
		,건수_2월	, 월초_2월	, MC_2월  AS 환산_2월
		,건수_3월	, 월초_3월	, MC_3월  AS 환산_3월
		,건수_1Q	, 월초_1Q	, MC_1Q   AS 환산_1Q
		,건수_4월	, 월초_4월	, MC_4월  AS 환산_4월
		,건수_5월	, 월초_5월	, MC_5월  AS 환산_5월
		,건수_6월	, 월초_6월	, MC_6월  AS 환산_6월
		,건수_2Q	, 월초_2Q	, MC_2Q   AS 환산_2Q
		,건수_7월	, 월초_7월	, MC_7월  AS 환산_7월
		,건수_8월	, 월초_8월	, MC_8월  AS 환산_8월
		,건수_9월	, 월초_9월	, MC_9월  AS 환산_9월
		,건수_3Q	, 월초_3Q	, MC_3Q   AS 환산_3Q
		,건수_10월  , 월초_10월 , MC_10월 AS 환산_10월
		,건수_11월  , 월초_11월 , MC_11월 AS 환산_11월
		,건수_12월  , 월초_12월 , MC_12월 AS 환산_12월
		,건수_4Q	, 월초_4Q	, MC_4Q   AS 환산_4Q
		,건수_tot	, 월초_tot	, MC_tot  AS 환산_tot
	  from #보험사월별매출현황_년별

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
	END