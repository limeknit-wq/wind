

-- =============================================
-- Author:		김진영
-- Create date: <2019-02-19>
-- Description:	<Description,,>
-- SELECT * from 사원_평가관리_독립FP자격
-- select top 100 * from 사원마스터v  
-- exec P_MentorEvaluationTracking_멘토평가tracking_조회 '2019', '7', '0000000001'
-- update 사원_평가관리_독립FP자격 set 상위MGR상이 = 'Y' where 사원코드 = '150930' or 사원코드 = 'admin'
--insert into 사원_평가관리_독립FP자격(대상사원코드, 평가년도, 평가분기, 독립FP위임차월, 본인NMC, 본인신인NC, 결과반영여부,비고 ) 
-- values ('000051', '2019', '1', '4', '1700', '3300',  '01','테스트데이터입니다.')
-- =============================================
CREATE PROCEDURE [dbo].[P_MentorEvaluationTracking_멘토평가tracking_조회]
	@기준년도			varchar(4)='',
	@반기				varchar(1)='',
	@점포코드			varchar(10)=''
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

--	drop table  #tmp_사원별결과
--	drop table #tmp_멘토TRAKING
--	drop table #tmp_멘토자격평가대상자
--	drop table #tmp_대상자


	declare @시작년월 varchar(6),
			@종료년월 varchar(6), 
			@월도     varchar(2),
			@직전평가년도 varchar(4),
			@직전평가반기 varchar(1)

	if @반기 = '1' set @월도 = '01'
	if @반기 = '7' set @월도 = '07'
	
    
	set @시작년월   =  convert(varchar(6),dateadd(m,-6,@기준년도+'01'+'01'),112)
	set @종료년월   =  convert(varchar(6),dateadd(m,+6,@기준년도+'01'+'01'),112)
	set @직전평가년도 = case when @반기 = '7' then @기준년도 else convert(varchar(4),dateadd(d,-1,@기준년도+@월도+'01'),112) end 
	set @직전평가반기 = case when @반기 = '1' then '7' else '1' end

	create table #tmp_멘토TRAKING(
	산출년월           varchar(6) ,
	사원코드           varchar(10) , 
	멘토사원코드       varchar(10) , 
	Met_NMC            numeric(13,0) default 0,
	본인_신인NC        numeric(13,0) default 0,-- 타생보
	본인_NMC           numeric(13,0) default 0, -- Met_nmc + 본인_신인NC
	멘티인정_NMC       numeric(13,0) default 0, -- 하위, 멘티들거
	멘티인정_신인NC    numeric(13,0) default 0,  -- 하위, 멘티들거
	유지율             numeric(13,2) default 0,
	확정25유지         numeric(18,0) default 0,
	확정25모집         numeric(18,0) default 0,
	해촉일자           varchar(8)               
	)
	--select * from 계약_유지율_보험사항목별
	-- Tracking 자료 

	-- 1. 최초로,  대상자 전체가져오기...
	insert into #tmp_멘토TRAKING(산출년월, 사원코드, Met_NMC, 본인_신인NC,본인_NMC,유지율,확정25유지,확정25모집) 
	select 산출년월, a.사원코드, 
	                sum(case when 보험사코드 ='ISR112' then 성적이월NMC else 0 end) Met_NMC, 
					sum(case when 보험사코드 ='ISR112' then 0 else 성적이월NMC end) 타생보_신인NC ,
					sum(성적이월NMC) 본인_NMC,
					-- 0 Mentee_인정업적, 
					--convert(numeric(13,1),
					case when SUM(확정25모집) = 0 then 0 else ROUND(((SUM(확정25유지) / 1000) / (SUM(확정25모집) / 1000)) * 100, 1, 1) end ,
					SUM(확정25유지),
					SUM(확정25모집) 
	from 계약_유지율_보험사별 a
	inner join sy_hrcode c on a.보험사코드 = c.CD_CODE and c.cl_code = 'IS01' and c.yn_use = 'T' and c.STR_RELATION2 = 'L' -- 생보만.
	where  산출년월 between @시작년월 and @종료년월 
	group by 산출년월,a.사원코드
	 
	  

	  -- 2~25IQA  월기준 산출 유지율.

	  -- Total : 7월산출 유지율 표시.. => 7월조회시
	  --           1월산출 유지율 => 1월 조회시...
	

	-- 2. 본인기준,. 월별 집계...
	select 사원코드, 산출년월, convert(varchar(10),'') 멘토사원코드 , convert(varchar(8),'') 해촉일자
	      , sum(isnull(Met_NMC,0)) Met_NMC
		  , sum(isnull(본인_신인NC,0)) 본인_신인NC 
		  , sum(isnull(본인_NMC,0)) 본인_NMC 
		  , case when SUM(확정25모집) = 0 then 0 else ROUND(((SUM(확정25유지) / 1000) / (SUM(확정25모집) / 1000)) * 100, 1, 1) end 유지율
	into #tmp_사원별결과
	from  #tmp_멘토TRAKING a
	group by 사원코드,  산출년월

	
	-- 3. 시점, 멘토사번을 넣어준다...
	update a set 멘토사원코드 = d.사원코드 , 해촉일자 = b.해촉일자  
	  from #tmp_사원별결과 a
	  inner join 사원마스터  b on a.사원코드 = b.사원코드
	  inner join 사원점포변경이력 c on a.사원코드 = c.사원코드 and a.산출년월 between 시작년월 and 종료년월 
	  inner join 점포_수수료지사장이력 d on c.팀 = d.점포코드 and d.구분 = 'MT' and a.산출년월 between d.시작년월 and d.종료년월 
  

   select a.멘토사원코드, a.산출년월, sum(본인_NMC * 0.2) 멘티인정_NMC
      into #TMP_멘티
    from #tmp_사원별결과 a
	   INNER JOIN 사원마스터 M ON A.사원코드 = M.사원코드 
	where a.사원코드 <> a.멘토사원코드 
	  and a.산출년월 < ( case when isnull(M.해촉일자,'') ='' then '999912' else left(M.해촉일자,6) end )  -- 위촉기간중 실적만 반영, 멘티
   group by a.멘토사원코드, a.산출년월 
   
	--select * from #TMP_멘티 where 멘토사원코드 ='000559'

	-- 4. 멘토기준으로, 월별, 멘티인정 NMC 생성..
	/*SELECT 
	       --  M2.사원명   AS 멘토사원명
		     d.사원코드 AS 멘토사원코드
		   , A.산출년월
	       , (SUM(성적이월NMC) * 0.2) AS 멘티인정_NMC
	INTO #TMP_멘티
	FROM 계약_유지율_보험사별 A
	INNER JOIN 사원마스터V M ON A.사원코드 = M.사원코드 
	--INNER JOIN 사원마스터V M2 ON M.MENTOR사번 = M2.사원코드 -- 멘토...
	inner join 사원점포변경이력 c on a.사원코드 = c.사원코드 and a.산출년월 between c.시작년월 and c.종료년월 
    inner join 점포_수수료지사장이력 d on c.팀 = d.점포코드 and d.구분 = 'MT' and a.산출년월 between d.시작년월 and d.종료년월  
	WHERE A.사원코드 <> d.사원코드
	 and A.산출년월 between   @시작년월 and @종료년월  
	 and A.산출년월 < ( case when isnull(M.해촉일자,'') ='' then '999912' else left(M.해촉일자,6) end )  -- 위촉기간중 실적만 반영, 멘티
	GROUP BY d.사원코드, A.산출년월

	select * from #TMP_멘티 where 멘토사원코드 ='000559'
	*/
	-- 5. 전체들어있는곳에, 멘토기준 하위거...셋팅..
	update a
	set 멘티인정_NMC = b.멘티인정_NMC
	from #tmp_멘토TRAKING a
	inner join #TMP_멘티 b on b.멘토사원코드 = a.사원코드 and b.산출년월 = a.산출년월
	
	
   
   -- 6. 멘토자격대상자 추출...시작..
	create table #tmp_멘토자격평가대상자(  
	사원코드           varchar(10) ,  
	멘토위임차월       int default 0,
	위촉차월           int default 0,
	Met_NMC            numeric(13,0),
	본인_신인NC        numeric(13,0),-- 타생보
	본인_NMC           numeric(13,0), -- Met_nmc + 본인_신인NC
	멘티인정_NMC       numeric(13,0), -- 하위, 멘티들거
	멘티인정_신인NC    numeric(13,0),  -- 하위, 멘티들거
	유지율             numeric(13,2),          
	당기평가결과       varchar(1) default 'N',
	직전평가결과       varchar(1)
	)
 

	-- 6-1. 멘토 대상자 추출....
	select a.사원코드,a.권한코드, 위촉일자, b.시작년월 as 시작일자
	      ,dbo.UFN_GET_위촉차월수(a.사원코드, @기준년도+@월도+'01') AS 시점_위촉차월
		  ,dbo.UFN_GET_직책차월수(a.사원코드,a.권한코드,@기준년도+@월도+'01') AS 멘토위임차월수
	into #tmp_대상자  
	from 사원마스터v  a
		left outer join 사원점포변경이력 b (NOLOCK) on a.사원코드 = b.사원코드 
										         and b.직책코드 = a.직책코드_new 
										         and @기준년도+@월도 BETWEEN b.시작년월 AND b.종료년월
	where a.재직구분 ='001'  -- 위촉...자.. 
	and isnull(위촉일자,'') <> ''
	and a.본부 <> '0000000180'  -- 본사직원 제외...
	and a.직책코드_new = '00023'  -- 직책임,  Mentor : 00023 

	-- 6-2. 대상자만...7차월이상 멘토만...
	insert into #tmp_멘토자격평가대상자(사원코드, 멘토위임차월, 위촉차월)
	select 사원코드, 멘토위임차월수, 시점_위촉차월 from #tmp_대상자 where 멘토위임차월수 >= 7

	-- 멘토 본인거...셋팅.
	/*update a set Met_NMC = b.Met_NMC, 본인_신인NC = b.본인_신인NC, 본인_NMC = b.본인_NMC,
				유지율 = b.유지율  
		from #tmp_멘토자격평가대상자 a
	inner join #tmp_사원별결과 b on a.사원코드 = b.사원코드  -- b.멘토사원코드 
	*/
	/*
	update a set 멘티인정_NMC    = (b.멘티인정_NMC * 0.2),     -- 멘티인정 => 20% 반영 
				멘티인정_신인NC = (b.멘티인정_신인C * 0.2) 
	from #tmp_멘토자격평가대상자 a
	inner join ( select 멘토사원코드, sum(본인_NMC) 멘티인정_NMC, sum(본인_신인NC) 멘티인정_신인C from #tmp_사원별결과
					group by 멘토사원코드 ) b on a.사원코드 = b.멘토사원코드 
*/
	--select * from #tmp_멘토TRAKING where 멘티인정_NMC != null
	--select * from #tmp_사원별결과 
	--select * from #tmp_멘토자격평가대상자
	-- select * from #tmp_대상자

	CREATE TABLE #tmp_멘토평가tracking
	(
		사원코드						varchar(10) not null

		, 전년7월_METNMC				numeric(13,0)
		, 전년7월_타생보신인NC			numeric(13,0)
		, 전년7월_본인NMC				numeric(13,0)
		, 전년7월_Mentee인정업적		numeric(13,0)
		, 전년7월_225th유지율			numeric(13,1)

		, 전년8월_METNMC				numeric(13,0)
		, 전년8월_타생보신인NC			numeric(13,0)
		, 전년8월_본인NMC				numeric(13,0)
		, 전년8월_Mentee인정업적		numeric(13,0)
		, 전년8월_225th유지율			numeric(13,1)

		, 전년9월_METNMC				numeric(13,0)
		, 전년9월_타생보신인NC			numeric(13,0)
		, 전년9월_본인NMC				numeric(13,0)
		, 전년9월_Mentee인정업적		numeric(13,0)
		, 전년9월_225th유지율			numeric(13,1)

		, 전년10월_METNMC				numeric(13,0)
		, 전년10월_타생보신인NC			numeric(13,0)
		, 전년10월_본인NMC				numeric(13,0)
		, 전년10월_Mentee인정업적		numeric(13,0)
		, 전년10월_225th유지율			numeric(13,1)

		, 전년11월_METNMC				numeric(13,0)
		, 전년11월_타생보신인NC			numeric(13,0)
		, 전년11월_본인NMC				numeric(13,0)
		, 전년11월_Mentee인정업적		numeric(13,0)
		, 전년11월_225th유지율			numeric(13,1)

		, 전년12월_METNMC				numeric(13,0)
		, 전년12월_타생보신인NC			numeric(13,0)
		, 전년12월_본인NMC				numeric(13,0)
		, 전년12월_Mentee인정업적		numeric(13,0)
		, 전년12월_225th유지율			numeric(13,1)

--		, 전년total_METNMC				numeric(13,0)
--		, 전년total_타생보신인NC		numeric(13,0)
--		, 전년total_본인NMC				numeric(13,0)
--		, 전년total_Mentee인정업적		numeric(13,0)
--		, 전년total_225th유지율			numeric(13,1)
--	
--		, 전년미달업적_METNMC			numeric(13,0)
--		, 전년미달업적_타생보신인NC		numeric(13,0)
--		, 전년미달업적_본인NMC			numeric(13,0)
--		, 전년미달업적_Mentee인정업적	numeric(13,0)
--		, 전년미달업적_225th유지율		numeric(13,0)

		, 금년1월_METNMC				numeric(13,0)
		, 금년1월_타생보신인NC			numeric(13,0)
		, 금년1월_본인NMC				numeric(13,0)
		, 금년1월_Mentee인정업적		numeric(13,0)
		, 금년1월_225th유지율			numeric(13,1)

		, 금년2월_METNMC				numeric(13,0)
		, 금년2월_타생보신인NC			numeric(13,0)
		, 금년2월_본인NMC				numeric(13,0)
		, 금년2월_Mentee인정업적		numeric(13,0)
		, 금년2월_225th유지율			numeric(13,1)

		, 금년3월_METNMC				numeric(13,0)
		, 금년3월_타생보신인NC			numeric(13,0)
		, 금년3월_본인NMC				numeric(13,0)
		, 금년3월_Mentee인정업적		numeric(13,0)
		, 금년3월_225th유지율			numeric(13,1)

		, 금년4월_METNMC				numeric(13,0)
		, 금년4월_타생보신인NC			numeric(13,0)
		, 금년4월_본인NMC				numeric(13,0)
		, 금년4월_Mentee인정업적		numeric(13,0)
		, 금년4월_225th유지율			numeric(13,1)

		, 금년5월_METNMC				numeric(13,0)
		, 금년5월_타생보신인NC			numeric(13,0)
		, 금년5월_본인NMC				numeric(13,0)
		, 금년5월_Mentee인정업적		numeric(13,0)
		, 금년5월_225th유지율			numeric(13,1)

		, 금년6월_METNMC				numeric(13,0)
		, 금년6월_타생보신인NC			numeric(13,0)
		, 금년6월_본인NMC				numeric(13,0)
		, 금년6월_Mentee인정업적		numeric(13,0)
		, 금년6월_225th유지율			numeric(13,1)

		, 금년7월_METNMC				numeric(13,0)
		, 금년7월_타생보신인NC			numeric(13,0)
		, 금년7월_본인NMC				numeric(13,0)
		, 금년7월_Mentee인정업적		numeric(13,0)
		, 금년7월_225th유지율			numeric(13,1)

--		, 금년total_METNMC				numeric(13,0)
--		, 금년total_타생보신인NC		numeric(13,0)
--		, 금년total_본인NMC				numeric(13,0)
--		, 금년total_Mentee인정업적		numeric(13,0)
--		, 금년total_225th유지율			numeric(13,1)
--	
--		, 금년미달업적_METNMC			numeric(13,0)
--		, 금년미달업적_타생보신인NC		numeric(13,0)
--		, 금년미달업적_본인NMC			numeric(13,0)
--		, 금년미달업적_Mentee인정업적	numeric(13,0)
--		, 금년미달업적_225th유지율		numeric(13,0)

	)
	INSERT INTO #tmp_멘토평가tracking


    SELECT a.사원코드
	
	,		CASE WHEN RIGHT(a.산출년월,2)			= '07'	 AND LEFT(a.산출년월, 4) <> @기준년도
			THEN a.Met_NMC									
			END AS 전년7월_METNMC							
	,		CASE WHEN RIGHT(a.산출년월,2)			= '07'	 AND LEFT(a.산출년월, 4) <> @기준년도
			THEN a.본인_신인NC								 
			END AS 전년7월_타생보신인NC						 
	,		CASE WHEN RIGHT(a.산출년월,2)			= '07'	 AND LEFT(a.산출년월, 4) <> @기준년도
			THEN a.본인_NMC									 
			END AS 전년7월_본인NMC							 
	,		CASE WHEN RIGHT(a.산출년월,2)			= '07'	 AND LEFT(a.산출년월, 4) <> @기준년도
			THEN a.멘티인정_NMC								
			END AS 전년7월_Mentee인정업적					
	,		CASE WHEN RIGHT(a.산출년월,2)			= '07'	 AND LEFT(a.산출년월, 4) <> @기준년도
			THEN a.유지율									
			END AS 전년7월_225th유지율						
	
	,		CASE WHEN RIGHT(a.산출년월,2)			= '08'
			THEN a.Met_NMC
			END AS 전년8월_METNMC			
	,		CASE WHEN RIGHT(a.산출년월,2)			= '08'
			THEN a.본인_신인NC
			END AS 전년8월_타생보신인NC			
	,		CASE WHEN RIGHT(a.산출년월,2)			= '08'
			THEN a.본인_NMC
			END AS 전년8월_본인NMC				
	,		CASE WHEN RIGHT(a.산출년월,2)			= '08'
			THEN a.멘티인정_NMC
			END AS 전년8월_Mentee인정업적		
	,		CASE WHEN  RIGHT(a.산출년월,2)			= '08'
			THEN a.유지율
			END AS 전년8월_225th유지율
			
	,		CASE WHEN RIGHT(a.산출년월,2)	= '09'
			THEN a.Met_NMC
			END AS 전년9월_METNMC			
	,		CASE WHEN RIGHT(a.산출년월,2)			= '09'
			THEN a.본인_신인NC
			END AS 전년9월_타생보신인NC			
	,		CASE WHEN RIGHT(a.산출년월,2)			= '09'
			THEN a.본인_NMC
			END AS 전년9월_본인NMC				
	,		CASE WHEN RIGHT(a.산출년월,2)	= '09'
			THEN a.멘티인정_NMC
			END AS 전년9월_Mentee인정업적		
	,		CASE WHEN RIGHT(a.산출년월,2)	= '09'
			THEN a.유지율
			END AS 전년9월_225th유지율
			
	,		CASE WHEN RIGHT(a.산출년월,2)	= '10'
			THEN a.Met_NMC
			END AS 전년10월_METNMC			
	,		CASE WHEN RIGHT(a.산출년월,2)	= '10'
			THEN a.본인_신인NC
			END AS 전년10월_타생보신인NC			
	,		CASE WHEN RIGHT(a.산출년월,2)	= '10'
			THEN a.본인_NMC
			END AS 전년10월_본인NMC				
	,		CASE WHEN RIGHT(a.산출년월,2)	= '10'
			THEN a.멘티인정_NMC
			END AS 전년10월_Mentee인정업적		
	,		CASE WHEN RIGHT(a.산출년월,2)	= '10'
			THEN a.유지율
			END AS 전년10월_225th유지율
			
	,		CASE WHEN RIGHT(a.산출년월,2)	= '11'
			THEN a.Met_NMC
			END AS 전년11월_METNMC			
	,		CASE WHEN RIGHT(a.산출년월,2)	= '11'
			THEN a.본인_신인NC
			END AS 전년11월_타생보신인NC			
	,		CASE WHEN RIGHT(a.산출년월,2)	= '11'
			THEN a.본인_NMC
			END AS 전년11월_본인NMC				
	,		CASE WHEN RIGHT(a.산출년월,2)	= '11'
			THEN a.멘티인정_NMC
			END AS 전년11월_Mentee인정업적		
	,		CASE WHEN RIGHT(a.산출년월,2)	= '11'
			THEN a.유지율
			END AS 전년11월_225th유지율
			
	,		CASE WHEN RIGHT(a.산출년월,2)	= '12'
			THEN a.Met_NMC
			END AS 전년12월_METNMC			
	,		CASE WHEN RIGHT(a.산출년월,2)	= '12'
			THEN a.본인_신인NC
			END AS 전년12월_타생보신인NC			
	,		CASE WHEN RIGHT(a.산출년월,2)	= '12'
			THEN a.본인_NMC
			END AS 전년12월_본인NMC				
	,		CASE WHEN RIGHT(a.산출년월,2)	= '12'
			THEN a.멘티인정_NMC
			END AS 전년12월_Mentee인정업적		
	,		CASE WHEN RIGHT(a.산출년월,2)	= '12'
			THEN a.유지율
			END AS 전년12월_225th유지율
			
	,		CASE WHEN RIGHT(a.산출년월,2)	= '01'
			THEN a.Met_NMC
			END AS 금년1월_METNMC			
	,		CASE WHEN RIGHT(a.산출년월,2)	= '01'
			THEN a.본인_신인NC
			END AS 금년1월_타생보신인NC			
	,		CASE WHEN RIGHT(a.산출년월,2)	= '01'
			THEN a.본인_NMC
			END AS 금년1월_본인NMC				
	,		CASE WHEN RIGHT(a.산출년월,2)	= '01'
			THEN a.멘티인정_NMC
			END AS 금년1월_Mentee인정업적		
	,		CASE WHEN RIGHT(a.산출년월,2)	= '01'
			THEN a.유지율
			END AS 금년1월_225th유지율

	,		CASE WHEN RIGHT(a.산출년월,2)	= '02'
			THEN a.Met_NMC
			END AS 금년2월_METNMC			
	,		CASE WHEN RIGHT(a.산출년월,2)	= '02'
			THEN a.본인_신인NC
			END AS 금년2월_타생보신인NC			
	,		CASE WHEN RIGHT(a.산출년월,2)	= '02'
			THEN a.본인_NMC
			END AS 금년2월_본인NMC				
	,		CASE WHEN RIGHT(a.산출년월,2)	= '02'
			THEN a.멘티인정_NMC
			END AS 금년2월_Mentee인정업적		
	,		CASE WHEN RIGHT(a.산출년월,2)	= '02'
			THEN a.유지율
			END AS 금년2월_225th유지율

	,		CASE WHEN RIGHT(a.산출년월,2)	= '03'
			THEN a.Met_NMC
			END AS 금년3월_METNMC			
	,		CASE WHEN RIGHT(a.산출년월,2)	= '03'
			THEN a.본인_신인NC
			END AS 금년3월_타생보신인NC			
	,		CASE WHEN RIGHT(a.산출년월,2)	= '03'
			THEN a.본인_NMC
			END AS 금년3월_본인NMC				
	,		CASE WHEN RIGHT(a.산출년월,2)	= '03'
			THEN a.멘티인정_NMC
			END AS 금년3월_Mentee인정업적		
	,		CASE WHEN RIGHT(a.산출년월,2)	= '03'
			THEN a.유지율
			END AS 금년3월_225th유지율

	,		CASE WHEN RIGHT(a.산출년월,2)	= '04'
			THEN a.Met_NMC
			END AS 금년4월_METNMC			
	,		CASE WHEN RIGHT(a.산출년월,2)	= '04'
			THEN a.본인_신인NC
			END AS 금년4월_타생보신인NC			
	,		CASE WHEN RIGHT(a.산출년월,2)	= '04'
			THEN a.본인_NMC
			END AS 금년4월_본인NMC				
	,		CASE WHEN RIGHT(a.산출년월,2)	= '04'
			THEN a.멘티인정_NMC
			END AS 금년4월_Mentee인정업적		
	,		CASE WHEN RIGHT(a.산출년월,2)	= '04'
			THEN a.유지율
			END AS 금년4월_225th유지율

	,		CASE WHEN RIGHT(a.산출년월,2)	= '05'
			THEN a.Met_NMC
			END AS 금년5월_METNMC			
	,		CASE WHEN RIGHT(a.산출년월,2)	= '05'
			THEN a.본인_신인NC
			END AS 금년5월_타생보신인NC			
	,		CASE WHEN RIGHT(a.산출년월,2)	= '05'
			THEN a.본인_NMC
			END AS 금년5월_본인NMC				
	,		CASE WHEN RIGHT(a.산출년월,2)	= '05'
			THEN a.멘티인정_NMC
			END AS 금년5월_Mentee인정업적		
	,		CASE WHEN RIGHT(a.산출년월,2)	= '05'
			THEN a.유지율
			END AS 금년5월_225th유지율

	,		CASE WHEN RIGHT(a.산출년월,2)	= '06'
			THEN a.Met_NMC
			END AS 금년6월_METNMC			
	,		CASE WHEN RIGHT(a.산출년월,2)	= '06'
			THEN a.본인_신인NC
			END AS 금년6월_타생보신인NC			
	,		CASE WHEN RIGHT(a.산출년월,2)	= '06'
			THEN a.본인_NMC
			END AS 금년6월_본인NMC				
	,		CASE WHEN RIGHT(a.산출년월,2)	= '06'
			THEN a.멘티인정_NMC
			END AS 금년6월_Mentee인정업적		
	,		CASE WHEN RIGHT(a.산출년월,2)	= '06'
			THEN a.유지율
			END AS 금년6월_225th유지율

	,		CASE WHEN RIGHT(a.산출년월,2)	= '07' AND LEFT(a.산출년월, 4) = @기준년도
			THEN a.Met_NMC					
			END AS 금년7월_METNMC			
	,		CASE WHEN RIGHT(a.산출년월,2)	= '07' AND LEFT(a.산출년월, 4) = @기준년도
			THEN a.본인_신인NC				
			END AS 금년7월_타생보신인NC		
	,		CASE WHEN RIGHT(a.산출년월,2)	= '07' AND LEFT(a.산출년월, 4) = @기준년도
			THEN a.본인_NMC				
			END AS 금년7월_본인NMC		
	,		CASE WHEN RIGHT(a.산출년월,2)	= '07' AND LEFT(a.산출년월, 4) = @기준년도
			THEN a.멘티인정_NMC				
			END AS 금년7월_Mentee인정업적	
	,		CASE WHEN RIGHT(a.산출년월,2)	= '07' AND LEFT(a.산출년월, 4) = @기준년도
			THEN a.유지율
			END AS 금년7월_225th유지율
		   
	FROM #tmp_멘토TRAKING a


	SELECT	a.사원코드	
	,		m.사원명 +'('+a.사원코드+')' as 사원명	
	,		m.본부명	
	,		m.지점명	
	,		m2.사원명 AS 멘토명
	,		m.Mentor사번 AS 멘토코드

	, CASE WHEN @반기 = '7' THEN NULL ELSE ISNULL(MAX(a.전년7월_METNMC),0)				END AS 전년7월_METNMC		
	, CASE WHEN @반기 = '7' THEN NULL ELSE ISNULL(MAX(a.전년7월_타생보신인NC	),0)	END AS 전년7월_타생보신인NC	
	, CASE WHEN @반기 = '7' THEN NULL ELSE ISNULL(MAX(a.전년7월_본인NMC),0)				END AS 전년7월_본인NMC
	, CASE WHEN @반기 = '7' THEN NULL ELSE ISNULL(MAX(a.전년7월_Mentee인정업적),0)		END AS 전년7월_Mentee인정업적
	, CASE WHEN @반기 = '7' THEN NULL ELSE ISNULL(MAX(a.전년7월_본인NMC),0) + ISNULL(MAX(a.전년7월_Mentee인정업적),0)	END AS 전년7월_NMCTotal
	, CASE WHEN @반기 = '7' THEN NULL ELSE ISNULL(MAX(a.전년7월_225th유지율),0)			END AS 전년7월_225th유지율	

	, CASE WHEN @반기 = '7' THEN NULL ELSE ISNULL(MAX(a.전년8월_METNMC			),0)	END	AS	전년8월_METNMC		
	, CASE WHEN @반기 = '7' THEN NULL ELSE ISNULL(MAX(a.전년8월_타생보신인NC	),0)	END	AS	전년8월_타생보신인NC	
	, CASE WHEN @반기 = '7' THEN NULL ELSE ISNULL(MAX(a.전년8월_본인NMC		),0)		END	AS	전년8월_본인NMC	
	, CASE WHEN @반기 = '7' THEN NULL ELSE ISNULL(MAX(a.전년8월_Mentee인정업적	),0)	END	AS	전년8월_Mentee인정업적
	, CASE WHEN @반기 = '7' THEN NULL ELSE ISNULL(MAX(a.전년8월_본인NMC),0) + ISNULL(MAX(a.전년8월_Mentee인정업적),0)	END AS 전년8월_NMCTotal
	, CASE WHEN @반기 = '7' THEN NULL ELSE ISNULL(MAX(a.전년8월_225th유지율	),0)		END AS	전년8월_225th유지율	
		 
	, CASE WHEN @반기 = '7' THEN NULL ELSE ISNULL(MAX(a.전년9월_METNMC			),0)	END	AS	전년9월_METNMC		
	, CASE WHEN @반기 = '7' THEN NULL ELSE ISNULL(MAX(a.전년9월_타생보신인NC	),0)	END	AS	전년9월_타생보신인NC	
	, CASE WHEN @반기 = '7' THEN NULL ELSE ISNULL(MAX(a.전년9월_본인NMC		),0)		END	AS	전년9월_본인NMC	
	, CASE WHEN @반기 = '7' THEN NULL ELSE ISNULL(MAX(a.전년9월_Mentee인정업적	),0)	END	AS	전년9월_Mentee인정업적
	, CASE WHEN @반기 = '7' THEN NULL ELSE ISNULL(MAX(a.전년9월_본인NMC),0) + ISNULL(MAX(a.전년9월_Mentee인정업적),0)	END AS 전년9월_NMCTotal
	, CASE WHEN @반기 = '7' THEN NULL ELSE ISNULL(MAX(a.전년9월_225th유지율	),0)		END AS	전년9월_225th유지율	
		 
	, CASE WHEN @반기 = '7' THEN NULL ELSE ISNULL(MAX(a.전년10월_METNMC		),0)		END AS	전년10월_METNMC		
	, CASE WHEN @반기 = '7' THEN NULL ELSE ISNULL(MAX(a.전년10월_타생보신인NC	),0)	END AS	전년10월_타생보신인NC	
	, CASE WHEN @반기 = '7' THEN NULL ELSE ISNULL(MAX(a.전년10월_본인NMC		),0)	END AS	전년10월_본인NMC		
	, CASE WHEN @반기 = '7' THEN NULL ELSE ISNULL(MAX(a.전년10월_Mentee인정업적),0)		END AS	전년10월_Mentee인정업적
	, CASE WHEN @반기 = '7' THEN NULL ELSE ISNULL(MAX(a.전년10월_본인NMC),0) + ISNULL(MAX(a.전년10월_Mentee인정업적),0)	END AS 전년10월_NMCTotal
	, CASE WHEN @반기 = '7' THEN NULL ELSE ISNULL(MAX(a.전년10월_225th유지율	),0)	END AS	전년10월_225th유지율	
		  
	, CASE WHEN @반기 = '7' THEN NULL ELSE ISNULL(MAX(a.전년11월_METNMC		),0)		END AS	전년11월_METNMC		
	, CASE WHEN @반기 = '7' THEN NULL ELSE ISNULL(MAX(a.전년11월_타생보신인NC	),0)	END AS	전년11월_타생보신인NC	
	, CASE WHEN @반기 = '7' THEN NULL ELSE ISNULL(MAX(a.전년11월_본인NMC		),0)	END AS	전년11월_본인NMC		
	, CASE WHEN @반기 = '7' THEN NULL ELSE ISNULL(MAX(a.전년11월_Mentee인정업적),0)		END AS	전년11월_Mentee인정업적
	, CASE WHEN @반기 = '7' THEN NULL ELSE ISNULL(MAX(a.전년11월_본인NMC),0) + ISNULL(MAX(a.전년11월_Mentee인정업적),0)	END AS 전년11월_NMCTotal
	, CASE WHEN @반기 = '7' THEN NULL ELSE ISNULL(MAX(a.전년11월_225th유지율	),0)	END AS	전년11월_225th유지율	
	 
	, CASE WHEN @반기 = '7' THEN NULL ELSE ISNULL(MAX(a.전년12월_METNMC		),0)		END AS	전년12월_METNMC		
	, CASE WHEN @반기 = '7' THEN NULL ELSE ISNULL(MAX(a.전년12월_타생보신인NC	),0)	END AS	전년12월_타생보신인NC	
	, CASE WHEN @반기 = '7' THEN NULL ELSE ISNULL(MAX(a.전년12월_본인NMC		),0)	END AS	전년12월_본인NMC		
	, CASE WHEN @반기 = '7' THEN NULL ELSE ISNULL(MAX(a.전년12월_Mentee인정업적),0)		END AS	전년12월_Mentee인정업적
	, CASE WHEN @반기 = '7' THEN NULL ELSE ISNULL(MAX(a.전년12월_본인NMC),0) + ISNULL(MAX(a.전년12월_Mentee인정업적),0) END	AS 전년12월_NMCTotal
	, CASE WHEN @반기 = '7' THEN NULL ELSE ISNULL(MAX(a.전년12월_225th유지율	),0)	END AS	전년12월_225th유지율	
	 
	, CASE WHEN @반기 = '7' THEN NULL ELSE ISNULL(MAX(a.전년7월_METNMC),0) + ISNULL(MAX(a.전년8월_METNMC),0) + ISNULL(MAX(a.전년9월_METNMC),0) + ISNULL(MAX(a.전년10월_METNMC),0) + ISNULL(MAX(a.전년11월_METNMC),0) + ISNULL(MAX(a.전년12월_METNMC),0)													END AS	전년total_METNMC		
	, CASE WHEN @반기 = '7' THEN NULL ELSE ISNULL(MAX(a.전년7월_타생보신인NC),0) + ISNULL(MAX(a.전년8월_타생보신인NC),0) + ISNULL(MAX(a.전년9월_타생보신인NC),0) + ISNULL(MAX(a.전년10월_타생보신인NC),0) + ISNULL(MAX(a.전년11월_타생보신인NC),0) + ISNULL(MAX(a.전년12월_타생보신인NC),0)				END AS	전년total_타생보신인NC	
	, CASE WHEN @반기 = '7' THEN NULL ELSE ISNULL(MAX(a.전년7월_본인NMC),0) + ISNULL(MAX(a.전년8월_본인NMC),0) + ISNULL(MAX(a.전년9월_본인NMC),0) + ISNULL(MAX(a.전년10월_본인NMC),0) + ISNULL(MAX(a.전년11월_본인NMC),0) + ISNULL(MAX(a.전년12월_본인NMC),0)											END AS	전년total_본인NMC
	, CASE WHEN @반기 = '7' THEN NULL ELSE ISNULL(MAX(a.전년7월_Mentee인정업적),0) + ISNULL(MAX(a.전년8월_Mentee인정업적),0) + ISNULL(MAX(a.전년9월_Mentee인정업적),0) + ISNULL(MAX(a.전년10월_Mentee인정업적),0) + ISNULL(MAX(a.전년11월_Mentee인정업적),0) + ISNULL(MAX(a.전년12월_Mentee인정업적),0)	END AS	전년total_Mentee인정업적
	
	, CASE WHEN @반기 = '7' THEN NULL ELSE ISNULL(MAX(a.전년7월_본인NMC),0) + ISNULL(MAX(a.전년7월_Mentee인정업적),0)
		+ ISNULL(MAX(a.전년8월_본인NMC),0) + ISNULL(MAX(a.전년8월_Mentee인정업적),0)
		+ ISNULL(MAX(a.전년9월_본인NMC),0) + ISNULL(MAX(a.전년9월_Mentee인정업적),0)
		+ ISNULL(MAX(a.전년10월_본인NMC),0) + ISNULL(MAX(a.전년10월_Mentee인정업적),0)
		+ ISNULL(MAX(a.전년11월_본인NMC),0) + ISNULL(MAX(a.전년11월_Mentee인정업적),0)
		+ ISNULL(MAX(a.전년12월_본인NMC),0) + ISNULL(MAX(a.전년12월_Mentee인정업적),0) END AS 전년total_NMCTotal
--	, CASE WHEN @반기 = '7' THEN NULL ELSE ISNULL(MAX(a.금년1월_본인NMC),0) + ISNULL(MAX(a.금년1월_Mentee인정업적),0) END AS 전년total_NMCTotal
	, CASE WHEN 
		ISNULL(MAX(a.전년7월_본인NMC),0) + ISNULL(MAX(a.전년7월_Mentee인정업적),0)
		+ ISNULL(MAX(a.전년8월_본인NMC),0) + ISNULL(MAX(a.전년8월_Mentee인정업적),0)
		+ ISNULL(MAX(a.전년9월_본인NMC),0) + ISNULL(MAX(a.전년9월_Mentee인정업적),0)
		+ ISNULL(MAX(a.전년10월_본인NMC),0) + ISNULL(MAX(a.전년10월_Mentee인정업적),0)
		+ ISNULL(MAX(a.전년11월_본인NMC),0) + ISNULL(MAX(a.전년11월_Mentee인정업적),0)
		+ ISNULL(MAX(a.전년12월_본인NMC),0) + ISNULL(MAX(a.전년12월_Mentee인정업적),0) >= 15000000
		THEN 0
		WHEN @반기 = '7' THEN NULL
		ELSE (ISNULL(MAX(a.전년7월_본인NMC),0) + ISNULL(MAX(a.전년7월_Mentee인정업적),0)
		+ ISNULL(MAX(a.전년8월_본인NMC),0) + ISNULL(MAX(a.전년8월_Mentee인정업적),0)
		+ ISNULL(MAX(a.전년9월_본인NMC),0) + ISNULL(MAX(a.전년9월_Mentee인정업적),0)
		+ ISNULL(MAX(a.전년10월_본인NMC),0) + ISNULL(MAX(a.전년10월_Mentee인정업적),0)
		+ ISNULL(MAX(a.전년11월_본인NMC),0) + ISNULL(MAX(a.전년11월_Mentee인정업적),0)
		+ ISNULL(MAX(a.전년12월_본인NMC),0) + ISNULL(MAX(a.전년12월_Mentee인정업적),0))
		- 15000000
		END AS 전년미달업적_NMCTotal
	, CASE WHEN @반기 = '7' THEN NULL 
--		ELSE (ISNULL(MAX(a.전년7월_225th유지율),0) + ISNULL(MAX(a.전년8월_225th유지율),0) + ISNULL(MAX(a.전년9월_225th유지율),0) + ISNULL(MAX(a.전년10월_225th유지율),0) + ISNULL(MAX(a.전년11월_225th유지율),0) + ISNULL(MAX(a.전년12월_225th유지율),0))/6		END AS	전년total_225th유지율	
		ELSE ISNULL(MAX(a.금년1월_225th유지율	),0) END AS	전년total_225th유지율	
	--, CASE WHEN 
	--	(ISNULL(MAX(a.전년7월_225th유지율),0) + ISNULL(MAX(a.전년8월_225th유지율),0) 
	--	+ ISNULL(MAX(a.전년9월_225th유지율),0) + ISNULL(MAX(a.전년10월_225th유지율),0)
	--	+ ISNULL(MAX(a.전년11월_225th유지율),0) + ISNULL(MAX(a.전년12월_225th유지율),0))/6 >= 75
	--	THEN 0
	--	WHEN @반기 = '7' THEN NULL
	--	ELSE ((ISNULL(MAX(a.전년7월_225th유지율),0) + ISNULL(MAX(a.전년8월_225th유지율),0) 
	--		+ ISNULL(MAX(a.전년9월_225th유지율),0) + ISNULL(MAX(a.전년10월_225th유지율),0)
	--		+ ISNULL(MAX(a.전년11월_225th유지율),0) + ISNULL(MAX(a.전년12월_225th유지율),0))/6) - 75
	--	END AS 전년미달업적_225th유지율
		
-- 
--	, ISNULL(MAX(a.전년미달업적_METNMC		),0)	AS	전년미달업적_METNMC			
--	, ISNULL(MAX(a.전년미달업적_타생보신인NC	),0)	AS	전년미달업적_타생보신인NC	
--	, ISNULL(MAX(a.전년미달업적_본인NMC		),0)	AS	전년미달업적_본인NMC			
--	, ISNULL(MAX(a.전년미달업적_Mentee인정업적),0)	AS	전년미달업적_Mentee인정업적	
--	, ISNULL(MAX(a.전년미달업적_225th유지율	),0)	AS	전년미달업적_225th유지율
		 
	, CASE WHEN @반기 = '1' THEN NULL ELSE ISNULL(MAX(a.금년1월_METNMC		),0)			END AS	금년1월_METNMC		
	, CASE WHEN @반기 = '1' THEN NULL ELSE ISNULL(MAX(a.금년1월_타생보신인NC	),0)		END AS	금년1월_타생보신인NC	
	, CASE WHEN @반기 = '1' THEN NULL ELSE ISNULL(MAX(a.금년1월_본인NMC		),0)			END AS	금년1월_본인NMC		
	, CASE WHEN @반기 = '1' THEN NULL ELSE ISNULL(MAX(a.금년1월_Mentee인정업적),0)			END AS	금년1월_Mentee인정업적
	, CASE WHEN @반기 = '1' THEN NULL ELSE ISNULL(MAX(a.금년1월_본인NMC),0) + ISNULL(MAX(a.금년1월_Mentee인정업적),0)	END AS 금년1월_NMCTotal
	, CASE WHEN @반기 = '1' THEN NULL ELSE ISNULL(MAX(a.금년1월_225th유지율	),0)			END	AS	금년1월_225th유지율	
			 
	, CASE WHEN @반기 = '1' THEN NULL ELSE ISNULL(MAX(a.금년2월_METNMC			),0)		END AS	금년2월_METNMC		
	, CASE WHEN @반기 = '1' THEN NULL ELSE ISNULL(MAX(a.금년2월_타생보신인NC	),0)		END AS	금년2월_타생보신인NC	
	, CASE WHEN @반기 = '1' THEN NULL ELSE ISNULL(MAX(a.금년2월_본인NMC		),0)			END AS	금년2월_본인NMC		
	, CASE WHEN @반기 = '1' THEN NULL ELSE ISNULL(MAX(a.금년2월_Mentee인정업적),0)			END AS	금년2월_Mentee인정업적
	, CASE WHEN @반기 = '1' THEN NULL ELSE ISNULL(MAX(a.금년2월_본인NMC),0) + ISNULL(MAX(a.금년2월_Mentee인정업적),0)	END AS 금년2월_NMCTotal
	, CASE WHEN @반기 = '1' THEN NULL ELSE ISNULL(MAX(a.금년2월_225th유지율	),0)			END AS	금년2월_225th유지율	
		 
	, CASE WHEN @반기 = '1' THEN NULL ELSE ISNULL(MAX(a.금년3월_METNMC			),0)		END AS	금년3월_METNMC		
	, CASE WHEN @반기 = '1' THEN NULL ELSE ISNULL(MAX(a.금년3월_타생보신인NC	),0)		END AS	금년3월_타생보신인NC	
	, CASE WHEN @반기 = '1' THEN NULL ELSE ISNULL(MAX(a.금년3월_본인NMC		),0)			END AS	금년3월_본인NMC		
	, CASE WHEN @반기 = '1' THEN NULL ELSE ISNULL(MAX(a.금년3월_Mentee인정업적),0)			END AS	금년3월_Mentee인정업적
	, CASE WHEN @반기 = '1' THEN NULL ELSE ISNULL(MAX(a.금년3월_본인NMC),0) + ISNULL(MAX(a.금년3월_Mentee인정업적),0)	END AS 금년3월_NMCTotal
	, CASE WHEN @반기 = '1' THEN NULL ELSE ISNULL(MAX(a.금년3월_225th유지율	),0)			END AS	금년3월_225th유지율	
			 	 
	, CASE WHEN @반기 = '1' THEN NULL ELSE ISNULL(MAX(a.금년4월_METNMC			),0)		END AS	금년4월_METNMC		
	, CASE WHEN @반기 = '1' THEN NULL ELSE ISNULL(MAX(a.금년4월_타생보신인NC	),0)		END AS	금년4월_타생보신인NC	
	, CASE WHEN @반기 = '1' THEN NULL ELSE ISNULL(MAX(a.금년4월_본인NMC		),0)			END AS	금년4월_본인NMC		
	, CASE WHEN @반기 = '1' THEN NULL ELSE ISNULL(MAX(a.금년4월_Mentee인정업적),0)			END AS	금년4월_Mentee인정업적
	, CASE WHEN @반기 = '1' THEN NULL ELSE ISNULL(MAX(a.금년4월_본인NMC),0) + ISNULL(MAX(a.금년4월_Mentee인정업적),0)	END AS 금년4월_NMCTotal
	, CASE WHEN @반기 = '1' THEN NULL ELSE ISNULL(MAX(a.금년4월_225th유지율	),0)			END AS	금년4월_225th유지율	
				 
	, CASE WHEN @반기 = '1' THEN NULL ELSE ISNULL(MAX(a.금년5월_METNMC			),0)		END AS	금년5월_METNMC		
	, CASE WHEN @반기 = '1' THEN NULL ELSE ISNULL(MAX(a.금년5월_타생보신인NC	),0)		END AS	금년5월_타생보신인NC	
	, CASE WHEN @반기 = '1' THEN NULL ELSE ISNULL(MAX(a.금년5월_본인NMC		),0)			END AS	금년5월_본인NMC		
	, CASE WHEN @반기 = '1' THEN NULL ELSE ISNULL(MAX(a.금년5월_Mentee인정업적),0)			END AS	금년5월_Mentee인정업적
	, CASE WHEN @반기 = '1' THEN NULL ELSE ISNULL(MAX(a.금년5월_본인NMC),0) + ISNULL(MAX(a.금년5월_Mentee인정업적),0)	END AS 금년5월_NMCTotal
	, CASE WHEN @반기 = '1' THEN NULL ELSE ISNULL(MAX(a.금년5월_225th유지율	),0)			END AS	금년5월_225th유지율	
			 	 		
	, CASE WHEN @반기 = '1' THEN NULL ELSE ISNULL(MAX(a.금년6월_METNMC			),0)		END AS	금년6월_METNMC		
	, CASE WHEN @반기 = '1' THEN NULL ELSE ISNULL(MAX(a.금년6월_타생보신인NC	),0)		END AS	금년6월_타생보신인NC	
	, CASE WHEN @반기 = '1' THEN NULL ELSE ISNULL(MAX(a.금년6월_본인NMC		),0)			END AS	금년6월_본인NMC		
	, CASE WHEN @반기 = '1' THEN NULL ELSE ISNULL(MAX(a.금년6월_Mentee인정업적),0)			END AS	금년6월_Mentee인정업적
	, CASE WHEN @반기 = '1' THEN NULL ELSE ISNULL(MAX(a.금년6월_본인NMC),0) + ISNULL(MAX(a.금년6월_Mentee인정업적),0)	END AS 금년6월_NMCTotal
	, CASE WHEN @반기 = '1' THEN NULL ELSE ISNULL(MAX(a.금년6월_225th유지율	),0)			END AS	금년6월_225th유지율		
			 
	, CASE WHEN @반기 = '1' THEN NULL ELSE ISNULL(MAX(a.금년1월_METNMC),0) + ISNULL(MAX(a.금년2월_METNMC),0) + ISNULL(MAX(a.금년3월_METNMC),0) + ISNULL(MAX(a.금년4월_METNMC),0) + ISNULL(MAX(a.금년5월_METNMC),0) + ISNULL(MAX(a.금년6월_METNMC),0)														END AS	금년total_METNMC		
	, CASE WHEN @반기 = '1' THEN NULL ELSE ISNULL(MAX(a.금년1월_타생보신인NC),0) + ISNULL(MAX(a.금년2월_타생보신인NC),0) + ISNULL(MAX(a.금년3월_타생보신인NC),0) + ISNULL(MAX(a.금년4월_타생보신인NC),0) + ISNULL(MAX(a.금년5월_타생보신인NC),0) + ISNULL(MAX(a.금년6월_타생보신인NC),0)					END AS	금년total_타생보신인NC	
	, CASE WHEN @반기 = '1' THEN NULL ELSE ISNULL(MAX(a.금년1월_본인NMC),0) + ISNULL(MAX(a.금년2월_본인NMC),0) + ISNULL(MAX(a.금년3월_본인NMC),0) + ISNULL(MAX(a.금년4월_본인NMC),0) + ISNULL(MAX(a.금년5월_본인NMC),0) + ISNULL(MAX(a.금년6월_본인NMC),0)													END AS	금년total_본인NMC
	, CASE WHEN @반기 = '1' THEN NULL ELSE ISNULL(MAX(a.금년1월_Mentee인정업적),0) + ISNULL(MAX(a.금년2월_Mentee인정업적),0) + ISNULL(MAX(a.금년3월_Mentee인정업적),0) + ISNULL(MAX(a.금년4월_Mentee인정업적),0) + ISNULL(MAX(a.금년5월_Mentee인정업적),0) + ISNULL(MAX(a.금년6월_Mentee인정업적),0)		END AS	금년total_Mentee인정업적

	, CASE WHEN @반기 = '1' THEN NULL ELSE ISNULL(MAX(a.금년7월_225th유지율	),0)			END AS	금년total_225th유지율		
	, CASE WHEN @반기 = '1' THEN NULL ELSE ISNULL(MAX(a.금년1월_본인NMC),0) + ISNULL(MAX(a.금년1월_Mentee인정업적),0)
		+ ISNULL(MAX(a.금년2월_본인NMC),0) + ISNULL(MAX(a.금년2월_Mentee인정업적),0)
		+ ISNULL(MAX(a.금년3월_본인NMC),0) + ISNULL(MAX(a.금년3월_Mentee인정업적),0)
		+ ISNULL(MAX(a.금년4월_본인NMC),0) +ISNULL(MAX(a.금년4월_Mentee인정업적),0)
		+ ISNULL(MAX(a.금년5월_본인NMC),0) +ISNULL(MAX(a.금년5월_Mentee인정업적),0)
		+ ISNULL(MAX(a.금년6월_본인NMC),0) +ISNULL(MAX(a.금년6월_Mentee인정업적),0) END AS 금년total_NMCTotal
	
	, CASE WHEN 
		ISNULL(MAX(a.금년1월_본인NMC),0) + ISNULL(MAX(a.금년1월_Mentee인정업적),0)
		+ ISNULL(MAX(a.금년2월_본인NMC),0) + ISNULL(MAX(a.금년2월_Mentee인정업적),0)
		+ ISNULL(MAX(a.금년3월_본인NMC),0) + ISNULL(MAX(a.금년3월_Mentee인정업적),0)
		+ ISNULL(MAX(a.금년4월_본인NMC),0) +ISNULL(MAX(a.금년4월_Mentee인정업적),0)
		+ ISNULL(MAX(a.금년5월_본인NMC),0) +ISNULL(MAX(a.금년5월_Mentee인정업적),0)
		+ ISNULL(MAX(a.금년6월_본인NMC),0) +ISNULL(MAX(a.금년6월_Mentee인정업적),0) >= 15000000
		THEN 0
		WHEN @반기 = '1' THEN NULL
		ELSE (ISNULL(MAX(a.금년1월_본인NMC),0) + ISNULL(MAX(a.금년1월_Mentee인정업적),0)
		+ ISNULL(MAX(a.금년2월_본인NMC),0) + ISNULL(MAX(a.금년2월_Mentee인정업적),0)
		+ ISNULL(MAX(a.금년3월_본인NMC),0) + ISNULL(MAX(a.금년3월_Mentee인정업적),0)
		+ ISNULL(MAX(a.금년4월_본인NMC),0) +ISNULL(MAX(a.금년4월_Mentee인정업적),0)
		+ ISNULL(MAX(a.금년5월_본인NMC),0) +ISNULL(MAX(a.금년5월_Mentee인정업적),0)
		+ ISNULL(MAX(a.금년6월_본인NMC),0) +ISNULL(MAX(a.금년6월_Mentee인정업적),0))
		- 15000000
		END AS 금년미달업적_NMCTotal
	--, CASE WHEN 
	--	(ISNULL(MAX(a.금년1월_225th유지율),0) + ISNULL(MAX(a.금년2월_225th유지율),0) 
	--	+ ISNULL(MAX(a.금년3월_225th유지율),0) + ISNULL(MAX(a.금년4월_225th유지율),0)
	--	+ ISNULL(MAX(a.금년5월_225th유지율),0) + ISNULL(MAX(a.금년6월_225th유지율),0))/6 >= 75
	--	THEN 0
	--	WHEN @반기 = '1' THEN NULL
	--	ELSE ((ISNULL(MAX(a.금년1월_225th유지율),0) + ISNULL(MAX(a.금년2월_225th유지율),0) 
	--		+ ISNULL(MAX(a.금년3월_225th유지율),0) + ISNULL(MAX(a.금년4월_225th유지율),0)
	--		+ ISNULL(MAX(a.금년5월_225th유지율),0) + ISNULL(MAX(a.금년6월_225th유지율),0))/6) - 75
	--		END AS 금년미달업적_225th유지율
--	, ISNULL(MAX(a.금년미달업적_METNMC			),0)	AS	금년미달업적_METNMC		
--	, ISNULL(MAX(a.금년미달업적_타생보신인NC	),0)		AS	금년미달업적_타생보신인NC	
--	, ISNULL(MAX(a.금년미달업적_본인NMC		),0)		AS	금년미달업적_본인NMC		
--	, ISNULL(MAX(a.금년미달업적_Mentee인정업적),0)		AS	금년미달업적_Mentee인정업적
--	, ISNULL(MAX(a.금년미달업적_225th유지율	),0)		AS	금년미달업적_225th유지율
--
	FROM	#tmp_멘토평가tracking a
	inner join 사원마스터V m on a.사원코드 = m.사원코드
	inner join 사원마스터V m2 on m2.사원코드 = m.Mentor사번
	inner join F_ORG_TopDown(@점포코드) d on d.점포코드 = m.직상점포코드
	inner join  #tmp_멘토자격평가대상자 c on c.사원코드 = a.사원코드
	--left outer join 사원_사용인코드 e on a.사원코드 = e.사원코드 
	--                and 보험사코드 = 'ISR112' and convert(varchar(8),getdate(),112) between e.위촉일자 and e.해촉일자  

	GROUP BY a.사원코드	
	,		 m.사원명	
	,		 m.본부명	
	,		 m.지점명	
	,		 m2.사원명
	,		 m.Mentor사번
	--WHERE a.대상사원코드 LIke @사원코드 + '%'
--	AND a.평가분기 LIke @평가분기 + '%'
	--AND a.평가년도 = @평가기준년
	
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
	
END
