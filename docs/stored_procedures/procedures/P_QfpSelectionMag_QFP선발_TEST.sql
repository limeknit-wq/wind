
-- exec P_QfpSelectionMag_QFP선발_TEST '2019', '7','admin','001121'


-- BCM 대상자 선발
 CREATE proc [dbo].[P_QfpSelectionMag_QFP선발_TEST]
 @기준년도   varchar(4) = '',
 @기준반기   varchar(1) ='',
 @등록사원코드 varchar(10) ='',
 @사원코드 varchar(10) =''
 as
   set nocount on;
  -- SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

 -- drop table #tmp_BCM
 create table #tmp_BCM(
  사원코드    varchar(10) ,
  구분        varchar(1),
  지점코드    varchar(10),
  대상여부    varchar(1),
  위촉차월    int default 0,
  직책코드    varchar(10),
  위촉일자    varchar(8),
  NMC         numeric(18,0) default 0,
  유지율      numeric(6,2) default 0,
  영윤위      varchar(1) default 'N' 
 )

   declare @기준일자 varchar(8),
           @산출시작월 varchar(6),
		   @산출종료월 varchar(6)

   if @기준반기 = '1' begin
       set @기준일자 = @기준년도+'0101'
	   set @산출시작월 = convert(varchar(4),dateadd(Y,-1,@기준일자),112)+'07'
	   set @산출종료월 = convert(varchar(4),dateadd(Y,-1,@기준일자),112)+'12'
	 end
   else
     begin
       set @기준일자 = @기준년도+'0701'
	   set @산출시작월 = @기준년도+'01'
	   set @산출종료월 = @기준년도+'06'
     end
 -- 1. 6개월단위,  1월, 7월
 --   위촉차월기준 대상자...

	select 사원코드, 지점, 직책코드_new 직책코드, 권한명, 위촉일자, 
	       dbo.UFN_GET_위촉차월수(a.사원코드,@기준일자) as 시점별위촉차월
      into #tmp  -- drop table #tmp
	  from 사원마스터v a
	 where a.사원구분 = '001'  -- 설계사
	   and a.재직구분 ='001'   -- 위촉자.
	   AND a.사원코드 = @사원코드
	--   and a.직책코드_new NOT IN ('00030','00022','00021','00009') -- 00030:CM,00022:AMP,00021:MP,00009:EP --사원 데이터 전부 필요함,,,20190603 김정기
	-- 674


	insert into #tmp_BCM (사원코드, 지점코드,위촉차월,직책코드,위촉일자)
	select 사원코드, 지점, 시점별위촉차월, 직책코드, 위촉일자  
	  from #tmp where 시점별위촉차월 > 6 and 지점 <> ''
	-- 495

	 update a set 구분 =  case when 위촉차월 < 13 then 'A' else 'B' end
	   from #tmp_BCM a

	 update a set 대상여부 =  case when a.직책코드 IN ('00030','00022','00021','00009') then 'N' else 'Y' end -- CM,AMP,MP,EP 는 대상여부 초기에 'N'으로 설정..20190603 김정기
	   from #tmp_BCM a

	-- select * from #tmp_BCM a
				  
     --select * from 계약_유지율_보험사별 where  사원코드 ='000412' 

     -- 월평균 NMC 직전 6개월  : 생보기준 (MLK+타생보)
	  select  a.사원코드, sum(a.nmc)  NMC 
	    into #tmp_nmc  -- drop table #tmp_nmc
		--		  convert(numeric(13,1),avg(확정25유지율)) 산출유지율
       from 계약_유지율_보험사별 a
	     inner join #tmp_BCM b on a.사원코드 = b.사원코드
         inner join sy_hrcode c on a.보험사코드 = c.CD_CODE and c.cl_code = 'IS01' and c.yn_use = 'T' and c.STR_RELATION2 = 'L' -- 생보만. 
        where  a.산출년월 between @산출시작월 and @산출종료월
       group by a.사원코드 


		 update a set NMC = case when b.NMC = 0 then 0 else b.NMC / 6 end
		   from #tmp_BCM a
		  inner join #tmp_nmc b on a.사원코드 = b.사원코드 
   /*
	 -- 유지율 구하기 , QFP선발 당월 유지율
	  select 사원코드, round(avg(응당6유지율),0) A_유지율, round(avg(확정25유지율),0) B_유지율
	     into #tmp_유지율
	    from 계약_유지율_보험사별 a
	     inner join sy_hrcode c on a.보험사코드 = c.CD_CODE and c.cl_code = 'IS01' and c.yn_use = 'T' and c.STR_RELATION2 = 'L' -- 생보만. 
	   where 산출년월 = @산출시작월
	   group by 사원코드 

	     update a 
		    set 유지율 = case when 구분 = 'A' then A_유지율 else B_유지율 end
		   from #tmp_BCM a
		  inner join #tmp_유지율 b on a.사원코드 = b.사원코드 
*/



	 -- 유지율 구하기 , QFP선발 당월 유지율  ------------------------------------------------------

	 -- 1.2~6 응당유지율
	    -- drop table #tmp_2_6응당
	    select b.사원코드,  SUM(유지고) 유지고, SUM(모집고) 모집고 , convert(numeric(5,1),0) as 응당26유지율
		 into #tmp_2_6응당
	    from [dbo].[계약_유지율_보험사항목별] a
		 inner join #tmp_BCM b on a.사원코드 = b.사원코드 
	    where 산출년월 = @산출종료월
		  and 유지율구분 in ('응당2','응당3','응당4','응당5','응당6')
		  and 보험사코드 like 'ISR1%' -- 생보만
	   group by b.사원코드 
	     
	   update a 
	      set 응당26유지율 =  case when 모집고 = 0 then 0 else ROUND(((유지고 / 1000) / (모집고 / 1000)) * 100, 1, 1) end        
		from #tmp_2_6응당 a 
		 

     -- 2 .2~25 IQA 유지율
	    -- drop table #tmp_IQA확정
		 select b.사원코드,    SUM(유지고) 유지고, SUM(모집고) 모집고 ,convert(numeric(5,1),0) as IQA유지율
		 into #tmp_IQA확정
	    from  계약_유지율_보험사항목별 a
		 inner join #tmp_BCM b on a.사원코드 = b.사원코드 
	    where 산출년월 = @산출종료월 -- convert(varchar(6),dateadd(M,-1,@집계일자),112)
		  and 유지율구분 in ('확정2','확정3','확정4','확정5','확정6','확정7','확정8','확정9','확정10',
		                     '확정11','확정12','확정13','확정14','확정15','확정16','확정17','확정18','확정19','확정20',
							 '확정21','확정22','확정23','확정24','확정25')
		and 보험사코드 like 'ISR1%' -- 생보만
	   group by b.사원코드 

	    update a 
	      set IQA유지율 =  case when 모집고 = 0 then 0 else ROUND(((유지고 / 1000) / (모집고 / 1000)) * 100, 1, 1) end        
		from #tmp_IQA확정 a 
		 
		-------------------------------------------------------------
	    -- 위촉차월, 7~12 차월
		update a set 
		   유지율 = b.응당26유지율
		 from  #tmp_BCM a
		  inner join #tmp_2_6응당 b on a.사원코드 = b.사원코드 
		 where 구분 = 'A'  

		 -- 위촉차월, 13 차월이상
		update a set 
		   유지율 = b.IQA유지율
		 from  #tmp_BCM a
		  inner join #tmp_IQA확정 b on a.사원코드 = b.사원코드 
		 where 구분 = 'B'
		  
       -------------------------------------------------------------------------------------------



    -- 영윤위 결과
	  select 사원코드, count(*) 영업정지건수
	      into #tmp_영윤위
	      from 사원_제재이력관리 a 
	     where 제재양정항목 in ('03','04')  -- 03:모집업무정지1개월, 04:모집업무정지2개월
		   and 정지시작일 >=   convert(varchar(8),dateadd(year,-1,@산출시작월+'01'),112)
		  group by 사원코드 

        update a set 영윤위 = case when b.영업정지건수 > 0 then 'Y' else 'N' end
		   from #tmp_BCM a
		  inner join #tmp_영윤위 b on a.사원코드 = b.사원코드


		  select * from #tmp_BCM
		  return;
          
	---- 최종결과 등록
	--    delete 사원_블루계약_QFP where 기준년도 = @기준년도 and 기준반기 = @기준반기 and 등록구분 = 'A'--대상자생성한거만 삭제
	--
	--    insert into 사원_블루계약_QFP(기준년도, 기준반기, 사원코드, 위촉차월, 월평균NMC, 유지율, 영윤위결과, QFP대상여부, 등록구분, 등록사원코드 )
	--     select @기준년도,@기준반기,사원코드, 위촉차월, NMC,유지율, 영윤위, 대상여부, 'A', @등록사원코드
	--	    from #tmp_BCM a 
	--	    where NMC > 2500000 
	--		  and ((구분 = 'A' and 유지율 >= 95) or (구분 = 'B' and 유지율 > 85))
	--         and 영윤위 = 'N'
	--

		 -- SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

