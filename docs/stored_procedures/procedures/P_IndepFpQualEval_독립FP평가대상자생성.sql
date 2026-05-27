

-- 독립FP평가 => 자격유지 여부
/*
  1. 대상자 : 독립FP 위임차월이 7차월 이상이 된사람이 대상자임
              분기별 평가임,  1,4,7,10 월에 평가.
  2. 자격유지조건
    1) 직전 6개월 누계 NMC  : 10,000,000 달성여부
       NMC = 모집MC - 환수MC - 부활MC +_ 대체계약MC
       (생보전체), 본인 100% + 멘티 업적 20% 포함
    2) 유지율 (25회)  : 75%
	3) 2분기 연속 미달시, FP 로 자격 전환.

 
  Made by IC,Kim  2019.03.06
   
     P_IndepFpQualEval_독립FP평가대상자생성 '2019','1','admin'

*/
CREATE proc [dbo].[P_IndepFpQualEval_독립FP평가대상자생성]
@기준년도      varchar(4) = '2019',
@분기          varchar(1) = '1',  -- 1 (1~3월),2 (4~6월),3(7~9),4(10~12)
@등록사원코드  varchar(10) = ''
as

 set nocount on;

 -- 직전6개월 
 declare @시작년월 varchar(6),
         @종료년월 varchar(6), 
		 @월도     varchar(2),
		 @직전평가년도 varchar(4),
		 @직전평가분기 varchar(1) 
  
   if @분기 = '1' set @월도 = '04'
   if @분기 = '2' set @월도 = '07'
   if @분기 = '3' set @월도 = '10'
   if @분기 = '4' set @월도 = '01'
    
   set @시작년월   =  convert(varchar(6),dateadd(m,-6,@기준년도+@월도+'01'),112)
   set @종료년월   =  convert(varchar(6),dateadd(d,-1,@기준년도+@월도+'01'),112)
   
   set @직전평가년도 = case when @분기 in ('2','3','4') then @기준년도 else convert(varchar(4),dateadd(year,-1,@기준년도+@월도+'01'),112) end 
   set @직전평가분기 = case when @분기 = '1'  then '4'
                            when @분기 = '2'  then '1'
							when @분기 = '3'  then '2'
							when @분기 = '4'  then '3'
                       end

 -- drop table #tmp_독립FP_TRAKING
create table #tmp_독립FP_TRAKING(
 산출년월           varchar(6) ,
 사원코드           varchar(10) ,  
 Met_NMC            numeric(13,0), -- Met
 본인_신인NC        numeric(13,0), -- 타생보
 본인_NMC           numeric(13,0), -- Met_nmc + 본인_신인NC  
 유지율             numeric(13,2),
 모집고             numeric(18,0) default 0,
 유지고             numeric(18,0) default 0   
)

-- Tracking 자료 
 insert into #tmp_독립FP_TRAKING(산출년월, 사원코드, Met_NMC, 본인_신인NC,본인_NMC,유지율,모집고, 유지고) 
 select 산출년월, 사원코드, sum(case when 보험사코드 ='ISR112' then 성적이월NMC else 0 end) Met_NMC, 
                  sum(case when 보험사코드 ='ISR112' then 0 else 성적이월NMC end) 타생보_신인NC ,
				  sum(성적이월NMC) 본인_NMC, 
				  0 -- case when SUM(확정25모집) = 0 then 0 else ROUND(((SUM(확정25유지) / 1000) / (SUM(확정25모집) / 1000)) * 100, 1, 1) end 산출유지율
				  ,SUM(확정25모집),SUM(확정25유지)
   from 계약_유지율_보험사별 a
   inner join sy_hrcode c on a.보험사코드 = c.CD_CODE and c.cl_code = 'IS01' and c.yn_use = 'T' and c.STR_RELATION2 = 'L' -- 생보만. 
  where  산출년월 between @시작년월 and @종료년월
  group by 산출년월,사원코드 
   
 -- select * from  #tmp_멘토TRAKING a

 create table #tmp_사원별결과( 
 사원코드           varchar(10) ,  
 Met_NMC            numeric(13,0), -- Met
 본인_신인NC        numeric(13,0), -- 타생보
 본인_NMC           numeric(13,0), -- Met_nmc + 본인_신인NC  
 유지율             numeric(13,2) 
)
 
  insert into #tmp_사원별결과
  select 사원코드,  sum(isnull(Met_NMC,0)) Met_NMC, sum(isnull(본인_신인NC,0)) 본인_신인NC,
         sum(isnull(본인_NMC,0)) 본인_NMC ,  
		 case when SUM(모집고) = 0 then 0 else ROUND(((SUM(유지고) / 1000) / (SUM(모집고) / 1000)) * 100, 1, 1) end 유지율
	--into #tmp_사원별결과  -- drop table  #tmp_사원별결과
   from  #tmp_독립FP_TRAKING a
   group by 사원코드
   
 --  select * from #tmp_사원별결과

-- drop table #tmp_독립FP_자격평가대상자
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

 --select * from 사원_직급변경이력 where 사원코드 ='000930'

-- 독립FP 자격평가
select a.사원코드,a.권한코드, 위촉일자, b.직책위임월, dbo.UFN_GET_위촉차월수(a.사원코드, @기준년도+@월도+'01') 시점_위촉차월   , 
				  
			      datediff(m,b.직책위임월+'01', @기준년도+@월도+'01')+1 as 독립위임차월수
  into #tmp_대상자   -- drop table #tmp_대상자
   from 사원마스터v  a
       left outer join ( select 사원코드, max(직책위임월) 직책위임월 from  사원점포변경이력 where 직책코드 ='00032' group by 사원코드 ) b 
	    on a.사원코드 = b.사원코드   
  where a.재직구분 ='001'   -- 위촉중...
	and isnull(a.위촉일자,'') <> ''
	and a.본부 <> '0000000180'  -- 본사직원 제외...
    and a.권한코드 = '00032'  -- 직책임,  독립 : 00032 
	 


  insert into #tmp_독립FP_자격평가대상자(사원코드, 독립위임차월, 위촉차월)
  select 사원코드, 독립위임차월수, 시점_위촉차월 from #tmp_대상자 where 독립위임차월수 >= 7

  update a set Met_NMC = b.Met_NMC, 본인_신인NC = b.본인_신인NC, 본인_NMC = b.본인_NMC, 
               유지율 = b.유지율  
     from #tmp_독립FP_자격평가대상자 a
    inner join #tmp_사원별결과 b on a.사원코드 = b.사원코드 
	 
  -- select 사원코드, 멘토사원코드,count(*) cnt from #tmp_사원별결과 a group by 사원코드, 멘토사원코드 having count(*) > 1
 
	 
  -- 당기평가 결과...
	 update a
	    set 당기평가결과 = case when (Met_NMC+본인_신인NC) >= 10000000 and 유지율 >= 75.0 then 'Y' else 'N' end	       
	   from #tmp_독립FP_자격평가대상자 a

  -- 직전 평가결과 적용하기
    update a 
       set 직전평가결과 = b.당기평가결과
      from #tmp_독립FP_자격평가대상자 a
     inner join 사원_평가관리_독립FP자격 b on a.사원코드 = b.대상사원코드 
	                and 평가년도 = @직전평가년도 and 평가분기 = @직전평가분기


  -- 최종결과...
  delete 사원_평가관리_독립FP자격 where 평가년도 = @기준년도 and 평가분기 = @분기

   insert into 사원_평가관리_독립FP자격(  평가년도, 평가분기, 대상사원코드, 위촉차월, 독립FP위임차월
                                          , 본인NMC, 본인신인NC, 전체업적, 유지율, 당기평가결과, 전분기평가결과
                                          , 등록사원코드, 수정사원코드 )
   select @기준년도,@분기,사원코드, 위촉차월, 독립위임차월,
          Met_NMC, 본인_신인NC,(Met_NMC+본인_신인NC), 유지율, 
		  당기평가결과,직전평가결과,@등록사원코드,@등록사원코드
    from #tmp_독립FP_자격평가대상자


	-- 임시평가결과에 기본 로직반영해서 넣어주기.
    -- 당기평가 ='Y' and 직전평가='Y' => 자격유지 : 01 
	   update a  
	      set 임시평가결과 = '01', 결과반영여부 ='01'
         from 사원_평가관리_독립FP자격 a
		 where 평가년도 = @기준년도
		   and 평가분기 = @분기
		   and (당기평가결과 = 'Y' and isnull(전분기평가결과,'N')='Y')
	-- 당기평가 ='N' and 직전평가='N' => 직책전환 : 04
	   update a  
	      set 임시평가결과 = '04' 
         from 사원_평가관리_독립FP자격 a
	    where 평가년도 = @기준년도 
		  and 평가분기 = @분기
		  and (당기평가결과 = 'N' and isnull(전분기평가결과,'N')='N')
	-- 당기평가 ='N' and 직전평가='Y' => 자격정지 : 02
	   update a  
	      set 임시평가결과 = '02' 
         from 사원_평가관리_독립FP자격 a
	    where 평가년도 = @기준년도
		  and 평가분기 = @분기
		  and (당기평가결과 = 'N' and isnull(전분기평가결과,'N')='Y')
	-- 당기평가 ='Y' and 직전평가='N' => 자격정지해제 : 03 , 현재, 자격중지 중이면... 
	   update a  
	      set 임시평가결과 = '03' 
         from 사원_평가관리_독립FP자격 a
	    where 평가년도 = @기준년도
		  and 평가분기 = @분기
		  and (당기평가결과 = 'Y' and isnull(전분기평가결과,'N')='N')

   -- select * from 사원_평가관리_멘토자격  where 평가년도 ='2019' and 평가반기 = '1'