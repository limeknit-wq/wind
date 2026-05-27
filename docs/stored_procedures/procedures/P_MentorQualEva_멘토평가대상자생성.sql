

-- 멘토평가 => 자격유지 여부
/*
  1. 대상자 : 멘토 위임차월이 7차월 이상이 된사람이 대상자임
  2. 자격유지조건
    1) 직전 6개월 누계 NMC  : 15,000,000 달성여부
       NMC = 모집MC - 환수MC - 부활MC +_ 대체계약MC
       (생보전체), 본인 100% + 멘티 업적 20% 포함
    2) 유지율 (25회)  : 75%

 
  Made by IC,Kim  2019.03.05
   
     P_MentorQualEva_멘토평가대상자생성 '2019','7','admin'

*/
CREATE proc [dbo].[P_MentorQualEva_멘토평가대상자생성]
@기준년도      varchar(4) = '2019',
@반기          varchar(1) = '1',  -- 1 , 7 
@등록사원코드  varchar(10) = ''
as

 set nocount on;

 -- 직전6개월 
 declare @시작년월 varchar(6),
         @종료년월 varchar(6), 
		 @월도     varchar(2),
		 @직전평가년도 varchar(4),
		 @직전평가반기 varchar(1) 
  
   if @반기 = '1' set @월도 = '01'
   if @반기 = '7' set @월도 = '07'
     

   set @시작년월   =   convert(varchar(6),dateadd(m,-6,@기준년도+@월도+'01'),112)
   set @종료년월   =   convert(varchar(6),dateadd(d,-1,@기준년도+@월도+'01'),112)
   set @직전평가년도 = case when @반기 = '7' then @기준년도 else convert(varchar(4),dateadd(d,-1,@기준년도+@월도+'01'),112) end 
   set @직전평가반기 = case when @반기 = '1' then '7' else '1' end

 -- drop table #tmp_멘토TRAKING
create table #tmp_멘토TRAKING(
 산출년월           varchar(6) ,
 사원코드           varchar(10) , 
 멘토사원코드       varchar(10) , 
 Met_NMC            numeric(13,0),
 본인_신인NC        numeric(13,0),-- 타생보
 본인_NMC           numeric(13,0), -- Met_nmc + 본인_신인NC
 맨티인정_NMC       numeric(13,0), -- 하위, 멘티들거
 멘티인정_신인NC    numeric(13,0),  -- 하위, 멘티들거
 유지율             numeric(13,2)                
) 

-- Tracking 자료 
 insert into #tmp_멘토TRAKING(산출년월, 사원코드, Met_NMC, 본인_신인NC,본인_NMC,유지율) 
 select 산출년월, a.사원코드, 
                  sum(case when 보험사코드 ='ISR112' then 성적이월NMC else 0 end) Met_NMC, 
                  sum(case when 보험사코드 ='ISR112' then 0 else 성적이월NMC end) 타생보_신인NC ,
				  sum(성적이월NMC) 본인_NMC,
				  -- 0 Mentee_인정업적, 
				  case when SUM(확정25모집) = 0 then 0 else ROUND(((SUM(확정25유지) / 1000) / (SUM(확정25모집) / 1000)) * 100, 1, 1) end 산출유지율
   from 계약_유지율_보험사별 a
   inner join sy_hrcode c on a.보험사코드 = c.CD_CODE and c.cl_code = 'IS01' and c.yn_use = 'T' and c.STR_RELATION2 = 'L' -- 생보만. 
   INNER JOIN 사원마스터V M ON A.사원코드 = M.사원코드 
  where  a.산출년월 between @시작년월 and @종료년월
   and   a.산출년월 < ( case when isnull(M.해촉일자,'') ='' then '999912' else left(M.해촉일자,6) end )  -- 위촉기간중 실적만 반영, 멘티
  group by a.산출년월,a.사원코드 

  update a set 멘토사원코드 = d.사원코드 
     from #tmp_멘토TRAKING a
    --inner join 사원마스터v b on a.사원코드 = b.사원코드 
	inner join 사원점포변경이력 c      on a.사원코드 = c.사원코드 and a.산출년월 between c.시작년월 and c.종료년월 
	inner join 점포_수수료지사장이력 d on c.팀 = d.점포코드 and d.구분 = 'MT' and a.산출년월 between d.시작년월 and d.종료년월 
  
 -- select * from  #tmp_멘토TRAKING a

  select 사원코드, 멘토사원코드 , sum(isnull(Met_NMC,0)) Met_NMC, sum(isnull(본인_신인NC,0)) 본인_신인NC,
         sum(isnull(본인_NMC,0)) 본인_NMC  --, convert(numeric(5,1),0) 유지율
	into #tmp_사원별결과  -- drop table  #tmp_사원별결과
   from  #tmp_멘토TRAKING a
   group by 사원코드, 멘토사원코드 
   
 --  select * from #tmp_사원별결과

-- drop table #tmp_멘토자격평가대상자
create table #tmp_멘토자격평가대상자(  
 사원코드           varchar(10) ,  
 멘토위임차월       int default 0,
 위촉차월           int default 0,
 Met_NMC            numeric(13,0),
 본인_신인NC        numeric(13,0),-- 타생보
 본인_NMC           numeric(13,0), -- Met_nmc + 본인_신인NC
 맨티인정_NMC       numeric(13,0), -- 하위, 멘티들거
 멘티인정_신인NC    numeric(13,0),  -- 하위, 멘티들거
 유지율             numeric(13,2),          
 당기평가결과       varchar(1) default 'N',
 직전평가결과       varchar(1)
)

 --select * from 사원_직급변경이력 where 사원코드 ='000930'

-- 멘토자격평가
select a.사원코드,a.권한코드, 위촉일자, b.직책위임월, dbo.UFN_GET_위촉차월수(a.사원코드, @기준년도+@월도+'01') 시점_위촉차월   , 
				     datediff(m,b.직책위임월+'01', @기준년도+@월도+'01')+1 as 멘토위임차월수
    into #tmp_대상자   -- drop table #tmp_대상자
    from 사원마스터v  a
       left outer join ( select 사원코드, max(직책위임월) 직책위임월 from  사원점포변경이력 where 직책코드 ='00023' group by 사원코드 ) b 
	    on a.사원코드 = b.사원코드   
  where a.재직구분 ='001'  -- 위촉...자.. 
	and isnull(a.위촉일자,'') <> ''
	and a.본부 <> '0000000180'  -- 본사직원 제외...
    and a.권한코드 = '00023'  -- 직책임,  Mentor : 00023 
	--and a.사원코드 ='000058'
	 


  insert into #tmp_멘토자격평가대상자(사원코드, 멘토위임차월, 위촉차월)
  select 사원코드, 멘토위임차월수, 시점_위촉차월 from #tmp_대상자 where 멘토위임차월수 >= 7

  update a set Met_NMC = b.Met_NMC, 본인_신인NC = b.본인_신인NC, 본인_NMC = b.본인_NMC 
     from #tmp_멘토자격평가대상자 a
    inner join #tmp_사원별결과 b on a.사원코드 = b.사원코드 

  update a set 맨티인정_NMC    = (b.멘티인정_NMC * 0.2),     -- 맨티인정 => 20% 반영 
               멘티인정_신인NC = (b.멘티인정_신인C * 0.2) 
   from #tmp_멘토자격평가대상자 a
    inner join (  select 멘토사원코드, sum(Met_NMC) 멘티인정_NMC, sum(본인_신인NC) 멘티인정_신인C 
	               from #tmp_사원별결과 where 사원코드 <> 멘토사원코드
	               group by 멘토사원코드 ) b on a.사원코드 = b.멘토사원코드 



	  -- 2~25회차 IQA유지율 
	   select a.사원코드,  --ROUND(((SUM(유지고) / 1000) / (SUM(모집고) / 1000)) * 100, 1, 1) 유지율_225_IQA ,
	               case when sum(모집고 ) = 0 then 0 else ROUND(((SUM(유지고) / 1000) / (SUM(모집고) / 1000)) * 100, 1, 1) end as 유지율_225_IQA
	     into #tmp_유지율
		      -- SUM(유지고) 유지고, SUM(모집고) 모집고
	    from [dbo].[계약_유지율_보험사항목별] a
		inner join #tmp_멘토자격평가대상자 b on a.사원코드 = b.사원코드 
	    where 산출년월 =  ( select max(산출년월) from 계약_유지율_보험사항목별 where 산출년월 <  @기준년도 + @월도 ) -- 유지율 최종반영된 산출년월을 가져오기위해...
		  and 유지율구분 in ('확정2','확정3','확정4','확정5','확정6','확정7','확정8','확정9','확정10',
		                     '확정11','확정12','확정13','확정14','확정15','확정16','확정17','확정18','확정19','확정20',
							 '확정21','확정22','확정23','확정24','확정25')
		and 보험사코드 like 'ISR1%' -- 생보만
	   group by a.사원코드

       update a set 유지율 = b.유지율_225_IQA
	     from #tmp_멘토자격평가대상자 a
	      inner join #tmp_유지율 b on a.사원코드 = b.사원코드 


  -- select 사원코드, 멘토사원코드,count(*) cnt from #tmp_사원별결과 a group by 사원코드, 멘토사원코드 having count(*) > 1
  /*  update a set 유지율 = b.유지율  
	 from  #tmp_멘토자격평가대상자 a
     inner join #tmp_사원별결과 b on a.사원코드 = b.사원코드 
  */	 
  -- 당기평가 결과...
	 update a
	    set 당기평가결과 = case when (isnull(Met_NMC,0)+isnull(맨티인정_NMC,0)+isnull(본인_신인NC,0)+isnull(멘티인정_신인NC,0)) >= 15000000 and 유지율 >= 75.0 then 'Y' else 'N' end	       
	   from #tmp_멘토자격평가대상자 a

  -- 직전 평가결과 적용하기
    update a 
       set 직전평가결과 = b.당기평가결과
      from #tmp_멘토자격평가대상자 a
     inner join 사원_평가관리_멘토자격 b on a.사원코드 = b.대상사원코드 
	                and 평가년도 = @직전평가년도 and 평가반기 = @직전평가반기
					 
     



  -- 최종결과...
  delete 사원_평가관리_멘토자격 where 평가년도 = @기준년도 and 평가반기 = @반기

   insert into 사원_평가관리_멘토자격(  평가년도, 평가반기, 대상사원코드, 위촉차월, 멘토위임차월, 
                                        본인NMC, 멘티인정NMC, 본인신인NC, 멘티인정신인NC, 전체NMC, 유지율,
										당기평가결과, 직전평가결과 , 등록사원코드, 수정사원코드 )
   select @기준년도,@반기,사원코드, 위촉차월, 멘토위임차월,
          isnull(Met_NMC,0), isnull(맨티인정_NMC,0),isnull(본인_신인NC,0),isnull(멘티인정_신인NC,0),(isnull(Met_NMC,0)+isnull(맨티인정_NMC,0)+isnull(본인_신인NC,0)+isnull(멘티인정_신인NC,0)),    
		  유지율, 당기평가결과,직전평가결과,@등록사원코드,@등록사원코드
    from #tmp_멘토자격평가대상자

	-- 임시평가결과에 기본 로직반영해서 넣어주기.
    -- 당기평가 ='Y' and 직전평가='Y' => 자격유지 : 01 
	   update a  
	      set 임시평가결과 = '01', 결과반영여부 ='01'
         from 사원_평가관리_멘토자격 a
		 where 평가년도 = @기준년도
		   and 평가반기 = @반기
		   and (당기평가결과 = 'Y' and isnull(직전평가결과,'N')='Y')
	-- 당기평가 ='N' and 직전평가='N' => 직책전환 : 04
	   update a  
	      set 임시평가결과 = '04' 
         from 사원_평가관리_멘토자격 a
	    where 평가년도 = @기준년도 
		  and 평가반기 = @반기
		  and (당기평가결과 = 'N' and isnull(직전평가결과,'N')='N')
	-- 당기평가 ='N' and 직전평가='Y' => 자격정지 : 02
	   update a  
	      set 임시평가결과 = '02' 
         from 사원_평가관리_멘토자격 a
	    where 평가년도 = @기준년도
		  and 평가반기 = @반기
		  and (당기평가결과 = 'N' and isnull(직전평가결과,'N')='Y')
	-- 당기평가 ='Y' and 직전평가='N' => 자격정지해제 : 03 , 현재, 자격중지 중이면... 
	   update a  
	      set 임시평가결과 = '03' 
         from 사원_평가관리_멘토자격 a
	    where 평가년도 = @기준년도
		  and 평가반기 = @반기
		  and (당기평가결과 = 'Y' and isnull(직전평가결과,'N')='N')