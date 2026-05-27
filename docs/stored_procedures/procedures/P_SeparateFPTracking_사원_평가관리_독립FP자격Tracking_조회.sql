

-- =============================================
-- Author:		김진영
-- Create date: <2019-02-19>
-- Description:	<Description,,>
-- SELECT * from 사원_평가관리_독립FP자격
-- select top 100 * from 사원마스터v  
-- exec P_SeparateFPTracking_사원_평가관리_독립FP자격Tracking_조회 '2019', '1'
-- update 사원_평가관리_독립FP자격 set 상위MGR상이 = 'Y' where 사원코드 = '150930' or 사원코드 = 'admin'
--insert into 사원_평가관리_독립FP자격(대상사원코드, 평가년도, 평가분기, 독립FP위임차월, 본인NMC, 본인신인NC, 결과반영여부,비고 ) 
-- values ('000051', '2019', '1', '4', '1700', '3300',  '01','테스트데이터입니다.')
-- =============================================
CREATE PROCEDURE [dbo].[P_SeparateFPTracking_사원_평가관리_독립FP자격Tracking_조회]
	@기준년도			varchar(4)='',
	@분기				varchar(1)='',
	@점포코드			varchar(10)=''
AS
BEGIN
		SET NOCOUNT ON;
		SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
--select * from #tmp_독립FP_TRAKING
--select * from #tmp_독립FP_자격평가대상자
--select * from #tmp_대상자
--select * from #tmp_사원별결과

-- drop table #tmp_독립FP_TRAKING
-- drop table #tmp_독립FP_자격평가대상자
-- drop table #tmp_대상자
-- drop table #tmp_사원별결과
-- drop table #tmp_최종트래킹_MetNMC

 declare @시작년월 varchar(6),
         @종료년월 varchar(6), 
		 @월도     varchar(2),
		 @직전평가년도 varchar(4),
		 @직전평가분기 varchar(1)
  
   if @분기 = '1' set @월도 = '03'
   if @분기 = '2' set @월도 = '06'
   if @분기 = '3' set @월도 = '09'
   if @분기 = '4' set @월도 = '12'
   
--set @시작년월 = case	when @분기 = '4' then convert(varchar(4), @기준년도) + '04'
--						WHEN @분기 = '3' then convert(varchar(4), @기준년도) + '01'
--						WHEN @분기 = '2' THEN convert(varchar(4), dateadd(year,-1, @기준년도),112) +'10'
--						WHEN @분기 = '1' THEN convert(varchar(4), dateadd(year,-1, @기준년도),112) +'07' end
--set @종료년월 = case	when @분기 = '4' then convert(varchar(4), @기준년도) + '09'
--						WHEN @분기 = '3' then convert(varchar(4), @기준년도) + '06'
--						WHEN @분기 = '2' THEN convert(varchar(4), @기준년도) +'03'
--						WHEN @분기 = '1' THEN convert(varchar(4), dateadd(year,-1, @기준년도),112) +'12' end
--
--set @직전평가년도 = case when '4' in ('1','2','3') then @기준년도 else convert(varchar(4),dateadd(d,-1,@기준년도+@월도+'01'),112) end 
--set @직전평가분기 = case when '4' = '1'  then '10'
--                        when '4' = '4'  then '1'
--						when '4' = '7'  then '4'
--						when '4' = '10' then '7'
--                    end


	set @시작년월   =	convert(varchar(4), dateadd(year,-1, @기준년도),112) +'07'
						--CASE	WHEN @분기 = '1' THEN convert(varchar(4), dateadd(year,-1, @기준년도),112) +'07'
						--		WHEN @분기 = '2' THEN convert(varchar(4), dateadd(year,-1, @기준년도),112) +'10'
						--		WHEN @분기 = '3' THEN convert(varchar(4), @기준년도) +'01'
						--		WHEN @분기 = '4' THEN convert(varchar(4),  @기준년도) +'03'
						--	--	ELSE convert(varchar(4), @기준년도) +'01' --convert(varchar(6),dateadd(m,-6,'2018'+@월도+'01'),112)
						--END
	set @종료년월 = CASE WHEN @분기 = '1' THEN convert(varchar(4), dateadd(year,-1, @기준년도),112) +@월도
					ELSE convert(varchar(4), @기준년도) + @월도 end

	set @직전평가년도 = case when @분기 in ('3','4') then @기준년도 else convert(varchar(4),dateadd(y,-1,@기준년도),112) end 
	set @직전평가분기 = case	when @분기 = '1'  then '4'
								when @분기 = '2'  then '1'
								when @분기 = '3'  then '2'
								when @분기 = '4' then '3'
						end


 -- drop table #tmp_독립FP_TRAKING
create table #tmp_독립FP_TRAKING(
 산출년월           varchar(6) ,
 사원코드           varchar(10) ,  
 Met_NMC            numeric(13,0), -- Met
 본인_신인NC        numeric(13,0), -- 타생보
 본인_NMC           numeric(13,0), -- Met_nmc + 본인_신인NC  
 유지율             numeric(13,2)                
)
-- Tracking 자료 
 insert into #tmp_독립FP_TRAKING(산출년월, 사원코드, Met_NMC, 본인_신인NC,본인_NMC,유지율) 
 select 산출년월, 사원코드, sum(case when 보험사코드 ='ISR112' then 성적이월NMC else 0 end) Met_NMC, 
                  sum(case when 보험사코드 ='ISR112' then 0 else 성적이월NMC end) 타생보_신인NC ,
				  sum(성적이월NMC) 본인_NMC, 
				  case when SUM(확정25모집) = 0 then 0 else ROUND(((SUM(확정25유지) / 1000) / (SUM(확정25모집) / 1000)) * 100, 1, 1) end 산출유지율
   from 계약_유지율_보험사별 a
   inner join sy_hrcode c on a.보험사코드 = c.CD_CODE and c.cl_code = 'IS01' and c.yn_use = 'T' and c.STR_RELATION2 = 'L' -- 생보만. 
  where  산출년월 between @시작년월 and @종료년월
  group by 산출년월,사원코드 
 
 --select * from  #tmp_멘토TRAKING a

  select 사원코드,  sum(isnull(Met_NMC,0)) Met_NMC, sum(isnull(본인_신인NC,0)) 본인_신인NC,
         sum(isnull(본인_NMC,0)) 본인_NMC , avg(유지율) 유지율
	into #tmp_사원별결과  -- drop table  #tmp_사원별결과
   from  #tmp_독립FP_TRAKING a
   group by 사원코드
   
 --  select * from #tmp_사원별결과

-- 
create table  #tmp_독립FP_자격평가대상자(  
 사원코드           varchar(10) ,  
 독립위임차월       int default 0,
 위촉차월           int default 0,
 Met_NMC            numeric(13,0),
 본인_신인NC        numeric(13,0),-- 타생보
 본인_NMC           numeric(13,0), -- Met_nmc + 본인_신인NC 
 유지율             numeric(13,2),          
 당기평가결과       varchar(1) default 'N',
 직전평가결과       varchar(1)
)

select a.사원코드,a.권한코드, 위촉일자, b.시작일자,dbo.UFN_GET_위촉차월수(a.사원코드, @기준년도+@월도+'01') 시점_위촉차월
			--	, ( case when isnull(b.시작일자,'') = '' then 0
			--	 else 
			--	  datediff(m,b.시작일자+'01', @기준년도+@월도+'01') 
			--	 end)+1 as 독립위임차월수
				 ,dbo.UFN_GET_직책차월수(a.사원코드,a.권한코드,@기준년도+@월도+'01') AS 독립위임차월수
  into #tmp_대상자   -- drop table #tmp_대상자
   from 사원마스터v  a
     left outer join 사원_직급변경이력 b on a.사원코드 = b.사원코드 
	                                    and b.권한코드 = a.권한코드 
										and @기준년도+@월도 BETWEEN LEFT(B.시작일자,6) AND LEFT(B.종료일자,6)
  where a.재직구분 ='001'   -- 위촉중...
	and isnull(위촉일자,'') <> ''
	and 본부 <> '0000000180'  -- 본사직원 제외...
    and a.권한코드 = '00032'  --   독립 : 00032 

  insert into #tmp_독립FP_자격평가대상자(사원코드, 독립위임차월, 위촉차월)
  select 사원코드, 독립위임차월수, 시점_위촉차월 from #tmp_대상자 where 독립위임차월수 >= 7

  update a set Met_NMC = b.Met_NMC, 본인_신인NC = b.본인_신인NC, 본인_NMC = b.본인_NMC, 
               유지율 = b.유지율  
     from #tmp_독립FP_자격평가대상자 a
    inner join #tmp_사원별결과 b on a.사원코드 = b.사원코드 
	 
  -- select 사원코드, 멘토사원코드,count(*) cnt from #tmp_사원별결과 a group by 사원코드, 멘토사원코드 having count(*) > 1
 
 

--select * from #tmp_최종트래킹
--select * from #tmp_독립FP_TRAKING where 사원코드 = '000667'

--select * from #tmp_독립FP_자격평가대상자
--select * from #tmp_대상자
--select * from #tmp_사원별결과

--drop table #tmp_최종트래킹_MetNMC
CREATE TABLE #tmp_최종트래킹_MetNMC(
	 사원코드					VARCHAR(10)
	 ,	전년7월_Met_NMC			numeric(13,0)
	 ,	전년7월_타생보_신인NC	numeric(13,0)
	 ,	전년7월_NMC_Total		numeric(13,0)
	 ,	전년7월_유지율			numeric(13,1)

	 ,	전년8월_Met_NMC			numeric(13,0)
	 ,	전년8월_타생보_신인NC	numeric(13,0)
	 ,	전년8월_NMC_Total		numeric(13,0)
	 ,	전년8월_유지율			numeric(13,1)
	
	 ,	전년9월_Met_NMC			numeric(13,0)
	 ,	전년9월_타생보_신인NC	numeric(13,0)
	 ,	전년9월_NMC_Total		numeric(13,0)
	 ,	전년9월_유지율			numeric(13,1)
	
	 ,	전년10월_Met_NMC		numeric(13,0)
	 ,	전년10월_타생보_신인NC	numeric(13,0)
	 ,	전년10월_NMC_Total		numeric(13,0)
	 ,	전년10월_유지율			numeric(13,1)
	
	 ,	전년11월_Met_NMC		numeric(13,0)
	 ,	전년11월_타생보_신인NC	numeric(13,0)
	 ,	전년11월_NMC_Total		numeric(13,0)
	 ,	전년11월_유지율			numeric(13,1)
	
	 ,	전년12월_Met_NMC		numeric(13,0)
	 ,	전년12월_타생보_신인NC	numeric(13,0)
	 ,	전년12월_NMC_Total		numeric(13,0)
	 ,	전년12월_유지율			numeric(13,1)
	
	 ,	금년1월_Met_NMC			numeric(13,0)
	 ,	금년1월_타생보_신인NC	numeric(13,0)
	 ,	금년1월_NMC_Total		numeric(13,0)
	 ,	금년1월_유지율			numeric(13,1)
	
	,	금년2월_Met_NMC			numeric(13,0)
	,	금년2월_타생보_신인NC	numeric(13,0)
	,	금년2월_NMC_Total		numeric(13,0)
	,	금년2월_유지율			numeric(13,1)
	
	,	금년3월_Met_NMC			numeric(13,0)
	,	금년3월_타생보_신인NC	numeric(13,0)
	,	금년3월_NMC_Total		numeric(13,0)
	,	금년3월_유지율			numeric(13,1)
	
	,	금년4월_Met_NMC			numeric(13,0)
	,	금년4월_타생보_신인NC	numeric(13,0)
	,	금년4월_NMC_Total		numeric(13,0)
	,	금년4월_유지율			numeric(13,1)
	
	,	금년5월_Met_NMC			numeric(13,0)
	,	금년5월_타생보_신인NC	numeric(13,0)
	,	금년5월_NMC_Total		numeric(13,0)
	,	금년5월_유지율			numeric(13,1)
	
	,	금년6월_Met_NMC			numeric(13,0)
	,	금년6월_타생보_신인NC	numeric(13,0)
	,	금년6월_NMC_Total		numeric(13,0)
	,	금년6월_유지율			numeric(13,1)
	
	,	금년7월_Met_NMC			numeric(13,0)
	,	금년7월_타생보_신인NC	numeric(13,0)
	,	금년7월_NMC_Total		numeric(13,0)
	,	금년7월_유지율			numeric(13,1)
	
	,	금년8월_Met_NMC			numeric(13,0)
	,	금년8월_타생보_신인NC	numeric(13,0)
	,	금년8월_NMC_Total		numeric(13,0)
	,	금년8월_유지율			numeric(13,1)
	
	,	금년9월_Met_NMC			numeric(13,0)
	,	금년9월_타생보_신인NC	numeric(13,0)
	,	금년9월_NMC_Total		numeric(13,0)
	,	금년9월_유지율			numeric(13,1)

	,	금년10월_Met_NMC		numeric(13,0)
	,	금년10월_타생보_신인NC	numeric(13,0)
	,	금년10월_NMC_Total		numeric(13,0)
	,	금년10월_유지율			numeric(13,1)

	,	금년11월_Met_NMC		numeric(13,0)
	,	금년11월_타생보_신인NC	numeric(13,0)
	,	금년11월_NMC_Total		numeric(13,0)
	,	금년11월_유지율			numeric(13,1)

	,	금년12월_Met_NMC		numeric(13,0)
	,	금년12월_타생보_신인NC	numeric(13,0)
	,	금년12월_NMC_Total		numeric(13,0)
	,	금년12월_유지율			numeric(13,1)

	,	후년1_유지율			numeric(13,1)
 
 )

 insert into #tmp_최종트래킹_MetNMC
 SELECT	a.사원코드
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도 - 1
		AND RIGHT(a.산출년월,2)			= '07'
		THEN a.Met_NMC
		END AS 전년7_Met_NMC
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도 - 1
		AND RIGHT(a.산출년월,2)			= '07'
		THEN a.본인_신인NC
		END AS 전년7_타생보신인NC
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도 - 1
		AND RIGHT(a.산출년월,2)			= '07'
		THEN a.본인_신인NC + a.Met_NMC
		END AS 전년7_total
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도 - 1
		AND RIGHT(a.산출년월,2)			= '07'
		THEN a.유지율
		END AS 전년7_유지율

 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도 - 1
		AND RIGHT(a.산출년월,2)			= '08'
		THEN a.Met_NMC
		END AS 전년8_Met_NMC
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도 - 1
		AND RIGHT(a.산출년월,2)			= '08'
		THEN a.본인_신인NC
		END AS 전년8_타생보신인NC
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도 - 1
		AND RIGHT(a.산출년월,2)			= '08'
		THEN a.본인_신인NC + a.Met_NMC
		END AS 전년8_total
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도 - 1
		AND RIGHT(a.산출년월,2)			= '08'
		THEN a.유지율
		END AS 전년8_유지율

 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도 - 1
		AND RIGHT(a.산출년월,2)			= '09'
		THEN a.Met_NMC
		END AS 전년9_Met_NMC
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도 - 1
		AND RIGHT(a.산출년월,2)			= '09'
		THEN a.본인_신인NC
		END AS 전년9_타생보신인NC
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도 - 1
		AND RIGHT(a.산출년월,2)			= '09'
		THEN a.본인_신인NC + a.Met_NMC
		END AS 전년9_total
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도 - 1
		AND RIGHT(a.산출년월,2)			= '09'
		THEN a.유지율
		END AS 전년9_유지율

 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도 - 1
		AND RIGHT(a.산출년월,2)			= '10'
		THEN a.Met_NMC
		END AS 전년10_Met_NMC
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도 - 1
		AND RIGHT(a.산출년월,2)			= '10'
		THEN a.본인_신인NC
		END AS 전년10_타생보신인NC
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도 - 1
		AND RIGHT(a.산출년월,2)			= '10'
		THEN a.본인_신인NC + a.Met_NMC
		END AS 전년10_total
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도 - 1
		AND RIGHT(a.산출년월,2)			= '10'
		THEN a.유지율
		END AS 전년10_유지율

 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도 - 1
		AND RIGHT(a.산출년월,2)			= '11'
		THEN a.Met_NMC
		END AS 전년11_Met_NMC
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도 - 1
		AND RIGHT(a.산출년월,2)			= '11'
		THEN a.본인_신인NC
		END AS 전년11_타생보신인NC
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도 - 1
		AND RIGHT(a.산출년월,2)			= '11'
		THEN a.본인_신인NC + a.Met_NMC
		END AS 전년11_total
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도 - 1
		AND RIGHT(a.산출년월,2)			= '11'
		THEN a.유지율
		END AS 전년11_유지율

 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도 - 1
		AND RIGHT(a.산출년월,2)			= '12'
		THEN a.Met_NMC
		END AS 전년12_Met_NMC
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도 - 1
		AND RIGHT(a.산출년월,2)			= '12'
		THEN a.본인_신인NC
		END AS 전년12_타생보신인NC
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도 - 1
		AND RIGHT(a.산출년월,2)			= '12'
		THEN a.본인_신인NC + a.Met_NMC
		END AS 전년12_total
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도 - 1
		AND RIGHT(a.산출년월,2)			= '12'
		THEN a.유지율
		END AS 전년12_유지율

 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도
		AND RIGHT(a.산출년월,2)			= '01'
		THEN a.Met_NMC
		END AS 금년1_Met_NMC
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도
		AND RIGHT(a.산출년월,2)			= '01'
		THEN a.본인_신인NC
		END AS 금년1_타생보신인NC
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도
		AND RIGHT(a.산출년월,2)			= '01'
		THEN a.본인_신인NC + a.Met_NMC
		END AS 금년1_total
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도
		AND RIGHT(a.산출년월,2)			= '01'
		THEN a.유지율
		END AS 금년1_유지율

 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도
		AND RIGHT(a.산출년월,2)			= '02'
		THEN a.Met_NMC
		END AS 금년2_Met_NMC
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도
		AND RIGHT(a.산출년월,2)			= '02'
		THEN a.본인_신인NC
		END AS 금년2_타생보신인NC
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도
		AND RIGHT(a.산출년월,2)			= '02'
		THEN a.본인_신인NC + a.Met_NMC
		END AS 금년2_total
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도
		AND RIGHT(a.산출년월,2)			= '02'
		THEN a.유지율
		END AS 금년2_유지율

 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도
		AND RIGHT(a.산출년월,2)			= '03'
		THEN a.Met_NMC
		END AS 금년3_Met_NMC
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도
		AND RIGHT(a.산출년월,2)			= '03'
		THEN a.본인_신인NC
		END AS 금년3_타생보신인NC
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도
		AND RIGHT(a.산출년월,2)			= '03'
		THEN a.본인_신인NC + a.Met_NMC
		END AS 금년3_total
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도
		AND RIGHT(a.산출년월,2)			= '03'
		THEN a.유지율
		END AS 금년3_유지율

 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도
		AND RIGHT(a.산출년월,2)			= '04'
		THEN a.Met_NMC
		END AS 금년4_Met_NMC
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도
		AND RIGHT(a.산출년월,2)			= '04'
		THEN a.본인_신인NC
		END AS 금년4_타생보신인NC
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도
		AND RIGHT(a.산출년월,2)			= '04'
		THEN a.본인_신인NC + a.Met_NMC
		END AS 금년4_total
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도
		AND RIGHT(a.산출년월,2)			= '04'
		THEN a.유지율
		END AS 금년4_유지율

 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도
		AND RIGHT(a.산출년월,2)			= '05'
		THEN a.Met_NMC
		END AS 금년5_Met_NMC
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도
		AND RIGHT(a.산출년월,2)			= '05'
		THEN a.본인_신인NC
		END AS 금년5_타생보신인NC
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도
		AND RIGHT(a.산출년월,2)			= '05'
		THEN a.본인_신인NC + a.Met_NMC
		END AS 금년5_total
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도
		AND RIGHT(a.산출년월,2)			= '05'
		THEN a.유지율
		END AS 금년5_유지율

 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도
		AND RIGHT(a.산출년월,2)			= '06'
		THEN a.Met_NMC
		END AS 금년6_Met_NMC
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도
		AND RIGHT(a.산출년월,2)			= '06'
		THEN a.본인_신인NC
		END AS 금년6_타생보신인NC
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도
		AND RIGHT(a.산출년월,2)			= '06'
		THEN a.본인_신인NC + a.Met_NMC
		END AS 금년6_total
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도
		AND RIGHT(a.산출년월,2)			= '06'
		THEN a.유지율
		END AS 금년6_유지율

 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도
		AND RIGHT(a.산출년월,2)			= '07'
		THEN a.Met_NMC
		END AS 금년7_Met_NMC
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도
		AND RIGHT(a.산출년월,2)			= '07'
		THEN a.본인_신인NC
		END AS 금년7_타생보신인NC
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도
		AND RIGHT(a.산출년월,2)			= '07'
		THEN a.본인_신인NC + a.Met_NMC
		END AS 금년7_total
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도
		AND RIGHT(a.산출년월,2)			= '07'
		THEN a.유지율
		END AS 금년7_유지율

 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도
		AND RIGHT(a.산출년월,2)			= '08'
		THEN a.Met_NMC
		END AS 금년8_Met_NMC
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도
		AND RIGHT(a.산출년월,2)			= '08'
		THEN a.본인_신인NC
		END AS 금년8_타생보신인NC
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도
		AND RIGHT(a.산출년월,2)			= '08'
		THEN a.본인_신인NC + a.Met_NMC
		END AS 금년8_total
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도
		AND RIGHT(a.산출년월,2)			= '08'
		THEN a.유지율
		END AS 금년8_유지율

 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도
		AND RIGHT(a.산출년월,2)			= '09'
		THEN a.Met_NMC
		END AS 금년9_Met_NMC
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도
		AND RIGHT(a.산출년월,2)			= '09'
		THEN a.본인_신인NC
		END AS 금년9_타생보신인NC
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도
		AND RIGHT(a.산출년월,2)			= '09'
		THEN a.본인_신인NC + a.Met_NMC
		END AS 금년9_total
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도
		AND RIGHT(a.산출년월,2)			= '09'
		THEN a.유지율
		END AS 금년9_유지율

 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도
		AND RIGHT(a.산출년월,2)			= '10'
		THEN a.Met_NMC
		END AS 금년10_Met_NMC
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도
		AND RIGHT(a.산출년월,2)			= '10'
		THEN a.본인_신인NC
		END AS 금년10_타생보신인NC
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도
		AND RIGHT(a.산출년월,2)			= '10'
		THEN a.본인_신인NC + a.Met_NMC
		END AS 금년10_total
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도
		AND RIGHT(a.산출년월,2)			= '10'
		THEN a.유지율
		END AS 금년10_유지율

 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도
		AND RIGHT(a.산출년월,2)			= '11'
		THEN a.Met_NMC
		END AS 금년11_Met_NMC
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도
		AND RIGHT(a.산출년월,2)			= '11'
		THEN a.본인_신인NC
		END AS 금년11_타생보신인NC
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도
		AND RIGHT(a.산출년월,2)			= '11'
		THEN a.본인_신인NC + a.Met_NMC
		END AS 금년11_total
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도
		AND RIGHT(a.산출년월,2)			= '11'
		THEN a.유지율
		END AS 금년11_유지율

,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도
		AND RIGHT(a.산출년월,2)			= '12'
		THEN a.Met_NMC
		END AS 금년12_Met_NMC
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도
		AND RIGHT(a.산출년월,2)			= '12'
		THEN a.본인_신인NC
		END AS 금년12_타생보신인NC
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도
		AND RIGHT(a.산출년월,2)			= '12'
		THEN a.본인_신인NC + a.Met_NMC
		END AS 금년12_total
 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도
		AND RIGHT(a.산출년월,2)			= '12'
		THEN a.유지율
		END AS 금년12_유지율

 ,		CASE WHEN LEFT(a.산출년월,4)	= @기준년도 + 1
		AND RIGHT(a.산출년월,2)			= '01'
		THEN a.유지율
		END AS 후년1_유지율

 FROM #tmp_독립FP_TRAKING a


 SELECT	a.사원코드
		, m.사원명
		, m.지점명
		, m.본부명			
		, ISNULL(MAX(전년7월_Met_NMC		),0)	AS	전년7월_Met_NMC		
		, ISNULL(MAX(전년7월_타생보_신인NC	),0)	AS	전년7월_타생보_신인NC	
		, ISNULL(MAX(전년7월_NMC_Total		),0)	AS	전년7월_NMC_Total		
		, ISNULL(MAX(전년7월_유지율			),0)	AS	전년7월_유지율	
	
		, ISNULL(MAX(전년8월_Met_NMC		),0)	AS	전년8월_Met_NMC		
		, ISNULL(MAX(전년8월_타생보_신인NC	),0)	AS	전년8월_타생보_신인NC	
		, ISNULL(MAX(전년8월_NMC_Total		),0)	AS	전년8월_NMC_Total		
		, ISNULL(MAX(전년8월_유지율			),0)	AS	전년8월_유지율	
	
		, ISNULL(MAX(전년9월_Met_NMC		),0)	AS	전년9월_Met_NMC		
		, ISNULL(MAX(전년9월_타생보_신인NC	),0)	AS	전년9월_타생보_신인NC	
		, ISNULL(MAX(전년9월_NMC_Total		),0)	AS	전년9월_NMC_Total		
		, ISNULL(MAX(전년9월_유지율			),0)	AS	전년9월_유지율
	
		, ISNULL(MAX(전년10월_Met_NMC		),0)	AS	전년10월_Met_NMC		
		, ISNULL(MAX(전년10월_타생보_신인NC	),0)	AS	전년10월_타생보_신인NC	
		, ISNULL(MAX(전년10월_NMC_Total		),0)	AS	전년10월_NMC_Total		
		, ISNULL(MAX(전년10월_유지율		),0)	AS	전년10월_유지율
	
		, ISNULL(MAX(전년11월_Met_NMC		),0)	AS	전년11월_Met_NMC		
		, ISNULL(MAX(전년11월_타생보_신인NC	),0)	AS	전년11월_타생보_신인NC	
		, ISNULL(MAX(전년11월_NMC_Total		),0)	AS	전년11월_NMC_Total		
		, ISNULL(MAX(전년11월_유지율		),0)	AS	전년11월_유지율	
	
		, ISNULL(MAX(전년12월_Met_NMC		),0)	AS	전년12월_Met_NMC		
		, ISNULL(MAX(전년12월_타생보_신인NC	),0)	AS	전년12월_타생보_신인NC	
		, ISNULL(MAX(전년12월_NMC_Total		),0)	AS	전년12월_NMC_Total		
		, ISNULL(MAX(전년12월_유지율		),0)	AS	전년12월_유지율	

		, ISNULL(MAX(금년1월_Met_NMC		),0)	AS	금년1월_Met_NMC		
		, ISNULL(MAX(금년1월_타생보_신인NC	),0)	AS	금년1월_타생보_신인NC	
		, ISNULL(MAX(금년1월_NMC_Total		),0)	AS	금년1월_NMC_Total		
		, ISNULL(MAX(금년1월_유지율			),0)	AS	금년1월_유지율	

		, ISNULL(MAX(금년2월_Met_NMC		),0)	AS	금년2월_Met_NMC		
		, ISNULL(MAX(금년2월_타생보_신인NC	),0)	AS	금년2월_타생보_신인NC	
		, ISNULL(MAX(금년2월_NMC_Total		),0)	AS	금년2월_NMC_Total		
		, ISNULL(MAX(금년2월_유지율			),0)	AS	금년2월_유지율	

		, ISNULL(MAX(금년3월_Met_NMC		),0)	AS	금년3월_Met_NMC		
		, ISNULL(MAX(금년3월_타생보_신인NC	),0)	AS	금년3월_타생보_신인NC	
		, ISNULL(MAX(금년3월_NMC_Total		),0)	AS	금년3월_NMC_Total		
		, ISNULL(MAX(금년3월_유지율			),0)	AS	금년3월_유지율			

		, ISNULL(MAX(금년4월_Met_NMC		),0)	AS	금년4월_Met_NMC		
		, ISNULL(MAX(금년4월_타생보_신인NC	),0)	AS	금년4월_타생보_신인NC	
		, ISNULL(MAX(금년4월_NMC_Total		),0)	AS	금년4월_NMC_Total		
		, ISNULL(MAX(금년4월_유지율			),0)	AS	금년4월_유지율	
		
		, ISNULL(MAX(금년5월_Met_NMC		),0)	AS	금년5월_Met_NMC		
		, ISNULL(MAX(금년5월_타생보_신인NC	),0)	AS	금년5월_타생보_신인NC	
		, ISNULL(MAX(금년5월_NMC_Total		),0)	AS	금년5월_NMC_Total		
		, ISNULL(MAX(금년5월_유지율			),0)	AS	금년5월_유지율

		, ISNULL(MAX(금년6월_Met_NMC		),0)	AS	금년6월_Met_NMC		
		, ISNULL(MAX(금년6월_타생보_신인NC	),0)	AS	금년6월_타생보_신인NC	
		, ISNULL(MAX(금년6월_NMC_Total		),0)	AS	금년6월_NMC_Total		
		, ISNULL(MAX(금년6월_유지율			),0)	AS	금년6월_유지율	
		
		, ISNULL(MAX(금년7월_Met_NMC		),0)	AS	금년7월_Met_NMC		
		, ISNULL(MAX(금년7월_타생보_신인NC	),0)	AS	금년7월_타생보_신인NC	
		, ISNULL(MAX(금년7월_NMC_Total		),0)	AS	금년7월_NMC_Total		
		, ISNULL(MAX(금년7월_유지율			),0)	AS	금년7월_유지율
		
		, ISNULL(MAX(금년8월_Met_NMC		),0)	AS	금년8월_Met_NMC		
		, ISNULL(MAX(금년8월_타생보_신인NC	),0)	AS	금년8월_타생보_신인NC	
		, ISNULL(MAX(금년8월_NMC_Total		),0)	AS	금년8월_NMC_Total		
		, ISNULL(MAX(금년8월_유지율			),0)	AS	금년8월_유지율	
		
		, ISNULL(MAX(금년9월_Met_NMC		),0)	AS	금년9월_Met_NMC		
		, ISNULL(MAX(금년9월_타생보_신인NC	),0)	AS	금년9월_타생보_신인NC	
		, ISNULL(MAX(금년9월_NMC_Total		),0)	AS	금년9월_NMC_Total		
		, ISNULL(MAX(금년9월_유지율			),0)	AS	금년9월_유지율	

		, ISNULL(MAX(금년10월_Met_NMC		),0)	AS	금년10월_Met_NMC		
		, ISNULL(MAX(금년10월_타생보_신인NC	),0)	AS	금년10월_타생보_신인NC	
		, ISNULL(MAX(금년10월_NMC_Total		),0)	AS	금년10월_NMC_Total		
		, ISNULL(MAX(금년10월_유지율		),0)	AS	금년10월_유지율	

		, ISNULL(MAX(금년11월_Met_NMC		),0)	AS	금년11월_Met_NMC		
		, ISNULL(MAX(금년11월_타생보_신인NC	),0)	AS	금년11월_타생보_신인NC	
		, ISNULL(MAX(금년11월_NMC_Total		),0)	AS	금년11월_NMC_Total		
		, ISNULL(MAX(금년11월_유지율		),0)	AS	금년11월_유지율	

		, ISNULL(MAX(금년12월_Met_NMC		),0)	AS	금년12월_Met_NMC		
		, ISNULL(MAX(금년12월_타생보_신인NC	),0)	AS	금년12월_타생보_신인NC	
		, ISNULL(MAX(금년12월_NMC_Total		),0)	AS	금년12월_NMC_Total		
		, ISNULL(MAX(금년12월_유지율		),0)	AS	금년12월_유지율	

		, ISNULL(MAX(전년7월_Met_NMC)	,0)	+ ISNULL(MAX(전년8월_Met_NMC) ,0)	+ ISNULL(MAX(전년9월_Met_NMC) ,0)	
		+ ISNULL(MAX(전년10월_Met_NMC) ,0) + ISNULL(MAX(전년11월_Met_NMC) ,0) + ISNULL(MAX(전년12월_Met_NMC) ,0)
		AS 일분기_MetNMC_Total
		, ISNULL(MAX(전년10월_Met_NMC)	,0)	+ ISNULL(MAX(전년11월_Met_NMC),0)	+ ISNULL(MAX(전년12월_Met_NMC),0)	
		+ ISNULL(MAX(금년1월_Met_NMC),0)	+ ISNULL(MAX(금년2월_Met_NMC),0)	+ ISNULL(MAX(금년3월_Met_NMC),0)	
		AS 이분기_MetNMC_Total
		, ISNULL(MAX(금년1월_Met_NMC)	,0)	+ ISNULL(MAX(금년2월_Met_NMC) ,0)	+ ISNULL(MAX(금년3월_Met_NMC) ,0)	
		+ ISNULL(MAX(금년4월_Met_NMC) ,0)	+ ISNULL(MAX(금년5월_Met_NMC) ,0)	+ ISNULL(MAX(금년6월_Met_NMC) ,0)	
		AS 삼분기_MetNMC_Total
		, ISNULL(MAX(금년4월_Met_NMC) ,0)	+ ISNULL(MAX(금년5월_Met_NMC) ,0)	+ ISNULL(MAX(금년6월_Met_NMC) ,0)		
		+ ISNULL(MAX(금년7월_Met_NMC)	,0)	+ ISNULL(MAX(금년8월_Met_NMC) ,0)	+ ISNULL(MAX(금년9월_Met_NMC) ,0)
		AS 사분기_MetNMC_Total
		
		, ISNULL(MAX(전년7월_타생보_신인NC)	,0)	+ ISNULL(MAX(전년8월_타생보_신인NC) ,0)	+ ISNULL(MAX(전년9월_타생보_신인NC) ,0)
		+ ISNULL(MAX(전년10월_타생보_신인NC) ,0)+ ISNULL(MAX(전년11월_타생보_신인NC) ,0)+ ISNULL(MAX(전년12월_타생보_신인NC) ,0)
		AS 일분기_타생보_신인NC_Total
		, ISNULL(MAX(전년7월_타생보_신인NC),0)	+ ISNULL(MAX(전년8월_타생보_신인NC),0)	+ ISNULL(MAX(전년9월_타생보_신인NC),0)
		+ ISNULL(MAX(금년1월_타생보_신인NC),0)	+ ISNULL(MAX(금년2월_타생보_신인NC),0)	+ ISNULL(MAX(금년3월_타생보_신인NC),0)
		AS 이분기_타생보_신인NC_Total
		, ISNULL(MAX(금년1월_타생보_신인NC),0)	+ ISNULL(MAX(금년2월_타생보_신인NC),0)	+ ISNULL(MAX(금년3월_타생보_신인NC),0)
		+ ISNULL(MAX(금년4월_타생보_신인NC),0)	+ ISNULL(MAX(금년5월_타생보_신인NC),0)	+ ISNULL(MAX(금년6월_타생보_신인NC),0)
		AS 삼분기_타생보_신인NC_Total
		, ISNULL(MAX(금년4월_타생보_신인NC),0)	+ ISNULL(MAX(금년5월_타생보_신인NC),0)	+ ISNULL(MAX(금년6월_타생보_신인NC),0)
		+ ISNULL(MAX(금년7월_타생보_신인NC),0)	+ ISNULL(MAX(금년8월_타생보_신인NC),0)	+ ISNULL(MAX(금년9월_타생보_신인NC),0)
		AS 사분기_타생보_신인NC_Total

		, ISNULL(MAX(전년7월_NMC_Total)	,0)	+ ISNULL(MAX(전년8월_NMC_Total) ,0)	+ ISNULL(MAX(전년9월_NMC_Total) ,0)				
		+ ISNULL(MAX(전년10월_NMC_Total)	,0)	+ ISNULL(MAX(전년11월_NMC_Total) ,0) + ISNULL(MAX(전년12월_NMC_Total) ,0)				
		AS 일분기_NMC_Total_Total													  
		, ISNULL(MAX(전년10월_NMC_Total)	,0)	+ ISNULL(MAX(전년11월_NMC_Total) ,0) + ISNULL(MAX(전년12월_NMC_Total) ,0)		
		+ ISNULL(MAX(금년1월_NMC_Total)	,0)	+ ISNULL(MAX(금년2월_NMC_Total) ,0)	+ ISNULL(MAX(금년3월_NMC_Total) ,0)	
		AS 이분기_NMC_Total_Total
		, ISNULL(MAX(금년1월_NMC_Total)	,0)	+ ISNULL(MAX(금년2월_NMC_Total) ,0)	+ ISNULL(MAX(금년3월_NMC_Total) ,0)				
		+ ISNULL(MAX(금년4월_NMC_Total)	,0)	+ ISNULL(MAX(금년5월_NMC_Total) ,0)	+ ISNULL(MAX(금년6월_NMC_Total) ,0)	
		AS 삼분기_NMC_Total_Total
		, ISNULL(MAX(금년4월_NMC_Total)	,0)	+ ISNULL(MAX(금년5월_NMC_Total) ,0)	+ ISNULL(MAX(금년6월_NMC_Total) ,0)	
		+ ISNULL(MAX(금년7월_NMC_Total)	,0)	+ ISNULL(MAX(금년8월_NMC_Total) ,0)	+ ISNULL(MAX(금년9월_NMC_Total) ,0)	
		AS 사분기_NMC_Total_Total
		
 		, CASE	WHEN
				ISNULL(MAX(전년7월_NMC_Total)	,0)	+ ISNULL(MAX(전년8월_NMC_Total) ,0)	+ ISNULL(MAX(전년9월_NMC_Total) ,0)				
				+ ISNULL(MAX(전년10월_NMC_Total)	,0)	+ ISNULL(MAX(전년11월_NMC_Total) ,0)	+ ISNULL(MAX(전년12월_NMC_Total) ,0)	
				>= 10000000
				THEN 0
				ELSE 
				ISNULL(MAX(전년7월_NMC_Total)	,0)	+ ISNULL(MAX(전년8월_NMC_Total) ,0)	+ ISNULL(MAX(전년9월_NMC_Total) ,0)				
				+ ISNULL(MAX(전년10월_NMC_Total)	,0)	+ ISNULL(MAX(전년11월_NMC_Total) ,0)	+ ISNULL(MAX(전년12월_NMC_Total) ,0)
				- 10000000
				END AS 일분기_NMC_Total_미달업적
 		, CASE	WHEN
				ISNULL(MAX(전년10월_NMC_Total)	,0)	+ ISNULL(MAX(전년11월_NMC_Total) ,0) + ISNULL(MAX(전년12월_NMC_Total) ,0)		
				+ ISNULL(MAX(금년1월_NMC_Total)	,0)	+ ISNULL(MAX(금년2월_NMC_Total) ,0)	+ ISNULL(MAX(금년3월_NMC_Total) ,0)	
				>= 10000000
				THEN 0
				ELSE 
				ISNULL(MAX(전년10월_NMC_Total)	,0)	+ ISNULL(MAX(전년11월_NMC_Total) ,0) + ISNULL(MAX(전년12월_NMC_Total) ,0)		
				+ ISNULL(MAX(금년1월_NMC_Total)	,0)	+ ISNULL(MAX(금년2월_NMC_Total) ,0)	+ ISNULL(MAX(금년3월_NMC_Total) ,0)	
				- 10000000
				END AS 이분기_NMC_Total_미달업적
		, CASE	WHEN
				ISNULL(MAX(금년1월_NMC_Total)	,0)	+ ISNULL(MAX(금년2월_NMC_Total) ,0)	+ ISNULL(MAX(금년3월_NMC_Total) ,0)				
				+ ISNULL(MAX(금년4월_NMC_Total)	,0)	+ ISNULL(MAX(금년5월_NMC_Total) ,0)	+ ISNULL(MAX(금년6월_NMC_Total) ,0)	
				>= 10000000
				THEN 0
				ELSE 
				ISNULL(MAX(금년1월_NMC_Total)	,0)	+ ISNULL(MAX(금년2월_NMC_Total) ,0)	+ ISNULL(MAX(금년3월_NMC_Total) ,0)				
				+ ISNULL(MAX(금년4월_NMC_Total)	,0)	+ ISNULL(MAX(금년5월_NMC_Total) ,0)	+ ISNULL(MAX(금년6월_NMC_Total) ,0)	
				- 10000000
				END AS 삼분기_NMC_Total_미달업적
		, CASE	WHEN
				ISNULL(MAX(금년4월_NMC_Total)	,0)	+ ISNULL(MAX(금년5월_NMC_Total) ,0)	+ ISNULL(MAX(금년6월_NMC_Total) ,0)	
				+ ISNULL(MAX(금년7월_NMC_Total)	,0)	+ ISNULL(MAX(금년8월_NMC_Total) ,0)	+ ISNULL(MAX(금년9월_NMC_Total) ,0)	
				>= 10000000
				THEN 0
				ELSE 
				ISNULL(MAX(금년4월_NMC_Total)	,0)	+ ISNULL(MAX(금년5월_NMC_Total) ,0)	+ ISNULL(MAX(금년6월_NMC_Total) ,0)	
				+ ISNULL(MAX(금년7월_NMC_Total)	,0)	+ ISNULL(MAX(금년8월_NMC_Total) ,0)	+ ISNULL(MAX(금년9월_NMC_Total) ,0)	
				- 10000000
				END AS 사분기_NMC_Total_미달업적


	--	, (ISNULL(MAX(금년1월_유지율)	,0)	+ ISNULL(MAX(금년2월_유지율) ,0)	+ ISNULL(MAX(금년3월_유지율) ,0))/3 AS 일분기_유지율_Total
	--	, (ISNULL(MAX(금년4월_유지율),0)	+ ISNULL(MAX(금년5월_유지율),0)	+ ISNULL(MAX(금년6월_유지율),0))/3 AS 이분기_유지율_Total
	--	, (ISNULL(MAX(금년7월_유지율)	,0)	+ ISNULL(MAX(금년8월_유지율) ,0)	+ ISNULL(MAX(금년9월_유지율) ,0))/3 AS 삼분기_유지율_Total
	--	, (ISNULL(MAX(금년10월_유지율)	,0)	+ ISNULL(MAX(금년11월_유지율) ,0)	+ ISNULL(MAX(금년12월_유지율) ,0))/3 AS 사분기_유지율_Total

		, ISNULL(MAX(전년12월_유지율),0)		AS 일분기_유지율_Total 
		, ISNULL(MAX(금년3월_유지율),0)		AS 이분기_유지율_Total
		, ISNULL(MAX(금년6월_유지율),0)	AS 삼분기_유지율_Total
		, ISNULL(MAX(금년9월_유지율),0)	AS 사분기_유지율_Total

		
		, @시작년월 as 시작, @종료년월 as 종료
					
FROM #tmp_최종트래킹_MetNMC a
inner join 사원마스터V (nolock) m on a.사원코드 = m.사원코드
inner join #tmp_독립FP_자격평가대상자 b on a.사원코드 = b.사원코드
inner join F_ORG_TopDown(@점포코드) d on d.점포코드 = m.직상점포코드
--where 사원코드 = '000667'
GROUP BY a.사원코드, m.사원명, m.지점명, m.본부명

SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
