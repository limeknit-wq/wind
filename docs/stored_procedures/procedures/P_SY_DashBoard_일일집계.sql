
-- Dash Board
  
/*
  일일 집계 - DashBoard 용
  매일 새벽 3시에 돌린다.

  EXEC P_SY_DashBoard_일일집계
  -- 10초 소요됨.

*/
CREATE proc [dbo].[P_SY_DashBoard_일일집계]
as

  set nocount on;

  declare 
       @집계일자 varchar(8)  =  convert(varchar(8),dateadd(day,-1,getdate()),112),  -- 전일자 ( 새벽에 집계를 돌리기 때문에.)
	   @접수구분 varchar(10),
	   @전월_접수구분 varchar(10) = '접수',
       @기준년월 varchar(6)
	
 -- job 처리이력 생성
  exec P_SY_JOB_이력관리 'SY_DashBoard_일일집계','Daily','DashBoard용 자료 일일생성','S','start'
   
  if right(convert(varchar(8),getdate(),112),2) in ('01','02','03','04','05') -- 월초 D-5 일까지는 전월마감 기준으로...처리.
  begin

     set @집계일자 =  CONVERT(Char(8), DateAdd(day, -1, DateAdd(month, 0, left(@집계일자, 6) + '01')), 112)
	  
  end
		  
  -- drop table #tmp_업적현황_마스터
  create table #tmp_업적현황_마스터( 
  사원코드        varchar(10) not null,
  직상점포코드    varchar(10) null,
  재적대상여부    varchar(1) null,
  가동재적여부    varchar(1) null,
  업적대상여부    varchar(1) null,
  위촉일자        varchar(8) null,
  해촉일자        varchar(8) null, 
  위촉차월        int default 1,

  -- 재적
  직책			  varchar(10) null,
  직책명          varchar(30) null,
  Mentor          int default 0,
  FP			  int default 0,              
  당월위촉            int default 0,
  당월해촉            int default 0,
  당해위촉            int default 0,
  당해해촉            int default 0,

  -- 실적상세
  생손보_가동       int default 0,
  타생보_가동       int default 0,
  MLK_가동          int default 0,
  생손보_건수       numeric(7,1) default 0, 
  타생보_건수       numeric(7,1) default 0, 
  MLK_건수          numeric(7,1) default 0, 
  생손보_MIP        numeric(18,0) default 0, 
  타생보_MIP        numeric(18,0) default 0, 
  MLK_MIP           numeric(18,0) default 0, 
  생보_MC           numeric(18,0) default 0, 
  MLK_MC            numeric(18,0) default 0, 

  건수              numeric(7,1) default 0, 
  MC                numeric(18,0) default 0,  
  MIP               numeric(18,0) default 0,  
  월평균_건수       numeric(4,1) default 0,
  월평균_MC         numeric(18,0) default 0,  
  월평균_MIP        numeric(18,0) default 0,   

  건수1              numeric(7,1) default 0,                 -- 1개월전
  MC1                numeric(18,0) default 0,  
  MIP1               numeric(18,0) default 0,  

  건수2              numeric(7,1) default 0,                -- 2개월전
  MC2                numeric(18,0) default 0,  
  MIP2               numeric(18,0) default 0,   

  건수3              numeric(7,1) default 0, 
  MC3                numeric(18,0) default 0,  
  MIP3               numeric(18,0) default 0,  

  건수4              numeric(7,1) default 0,  
  MC4                numeric(18,0) default 0,  
  MIP4               numeric(18,0) default 0,  

  건수5              numeric(7,1) default 0, 
  MC5                numeric(18,0) default 0,  
  MIP5               numeric(18,0) default 0,  
	
  건수6              numeric(7,1) default 0,               -- 6개월전
  MC6                numeric(18,0) default 0,  
  MIP6               numeric(18,0) default 0, 

  유지율_2_6응당         numeric(4,1) default 0,  
  유지율_2_6응당_유지    numeric(18,0) default 0,
  유지율_2_6응당_모집    numeric(18,0) default 0,

  유지율_2_13확정        numeric(4,1) default 0,
  유지율_2_13확정_유지   numeric(18,0) default 0,
  유지율_2_13확정_모집   numeric(18,0) default 0,

  유지율_2_25IQA         numeric(4,1) default 0, 
  유지율_2_25IQA_유지    numeric(18,0) default 0,
  유지율_2_25IQA_모집    numeric(18,0) default 0, 

  유지율_2_13응당        numeric(4,1) default 0,   
  유지율_2_13응당_유지   numeric(18,0) default 0,
  유지율_2_13응당_모집   numeric(18,0) default 0,

  유지율_13확정     numeric(4,1) default 0,
  유지율_13확정_유지   numeric(18,0) default 0,
  유지율_13확정_모집   numeric(18,0) default 0,
   
  유지율_25확정     numeric(4,1) default 0,
  유지율_25확정_유지   numeric(18,0) default 0,
  유지율_25확정_모집   numeric(18,0) default 0,
   
  MMC_Point         numeric(18,0) default 0, 
  달성율_Point      numeric(4,1) default 0, 
  MMC_유지율        numeric(4,1) default 0, 
  잔여_MMC          numeric(18,0) default 0,
  primary key ( 사원코드)
  )



 --  대상자 추출 
 -- 제외자 :  활동중지, 신계약입력정지,
 -- 포함자 :  영업정지  

    -- declare @집계일자 varchar(8) = '20190430'

	 -- 4. 전체 대상자 우선 등록  --------------------------------
	  insert into #tmp_업적현황_마스터(사원코드, 직상점포코드,재적대상여부, 가동재적여부, 업적대상여부,
	                                   직책, 직책명,위촉일자,해촉일자, 위촉차월)
	  select 사원코드, 직상점포코드,재적대상여부, 가동재적여부,업적대상여부,직책코드,직책명,위촉일자, 해촉일자,시점위촉차월
	    from F_재적기준 ('0000000001',  left(@집계일자,6))


    /*
	  select 사원코드, 직상점포코드, 재적대상여부, 가동재적여부, 업적대상여부,
	                직책코드, 직책명, 위촉일자, 해촉일자, 위촉차월수  
	  from #tmp_대상자추출 a	    
	   where 집계대상 = 'Y'
   */
     -- 전년도 해촉자 제외...
	 delete from #tmp_업적현황_마스터 where 해촉일자 <> '' and 해촉일자 < left(@집계일자,4)+'0101' 

	  -- 5. 재적 구하기   ------------------------------------------------------------
	 
     -- select distinct 직책명 from #tmp_업적현황_마스터   where 재적대상여부 = 'Y' 

	     -- 직책별 재적인원
		   update a
			  set Mentor = case when 직책 = '00023' then 1 else 0 end ,
				  FP = case when 직책 <> '00023' then 1 else 0 end 
			from #tmp_업적현황_마스터 a
		   where 재적대상여부 = 'Y' 

	      -- 위,해촉자 처리
		  update a 
		    set 당월위촉 = case when left(위촉일자,6) = left(@집계일자,6) then 1 else 0 end,
			    당월해촉 = case when left(해촉일자,6) = left(@집계일자,6) then 1 else 0 end,
				당해위촉 = case when left(위촉일자,4) = left(@집계일자,4) then 1 else 0 end,
			    당해해촉 = case when left(해촉일자,4) = left(@집계일자,4) then 1 else 0 end
		   from #tmp_업적현황_마스터 a
		  where 직책 in ('00023','00025','00027','00032') 

		 -- select * from #tmp_업적현황_마스터
		  


     --- 6.  대상 신계약 가져오기  ---------------------------------------- 
	  -- 당월자료는 = 접수 분에서 가져온다.
	   select su.사원코드 as 모집인사원코드,  a.보험사코드, 'L' as 생손보구분, 납입방법  
	     , (1 * (su.공유율 / 100.0)) 건수
	     , FLOOR((월납P  * (su.공유율 / 100.0)))   as MIP
		 , FLOOR((MC_1차년도  * (su.공유율 / 100.0))) as MC 
	     into #tmp_신계약
	    from 신계약마스터 a(nolock)
		  inner join 수수료공유자 su(nolock) on a.보험사코드 = su.보험사코드 and a.증권번호 = su.증권번호 
		  --inner join SY_HRCODE b(nolock) on a.보험사코드 = b.cd_code and b.CL_CODE = 'IS01' and b.STR_RELATION2 = 'L' -- 생보만
		 where left(계약일자,6) = left(@집계일자,6)
		  and a.보험사코드 like 'ISR1%'
		   and 접수상태 = '접수'

		   -- 6.1  최근6개월자료 가져오기... , 추세 그래프 그리기위해...
		     -- 전월, 정산분이 없으면 접수분 반영....
			 if not exists( select 'x' from 신계약마스터(nolock) where left(계약일자,6) = convert(varchar(6),dateadd(M,-1,@집계일자),112) and 접수상태 = '정산')
			    set @전월_접수구분 = '접수'
			 else
			    set @전월_접수구분 = '정산'

			 select 사원코드 as 모집인사원코드,left(계약일자,6) 업적년월 
			        , sum(1 * (su.공유율 / 100.0)) 건수
	               , FLOOR(sum(월납P  * (su.공유율 / 100.0)))   as MIP1
		          , FLOOR(sum(MC_1차년도  * (su.공유율 / 100.0))) as MC1 
		     into #tmp_신계약_전월
			from 신계약마스터 a(nolock) 
			inner join 수수료공유자 su(nolock) on a.보험사코드 = su.보험사코드 and a.증권번호 = su.증권번호 
			 where left(계약일자,6) = convert(varchar(6),dateadd(M,-1,@집계일자),112)
			   and 접수상태 = '정산'  -- @전월_접수구분
			   and a.보험사코드 like 'ISR1%'  -- 생보만
			   group by su.사원코드, left(계약일자,6)
			    			   


			  update a 
			     set 건수1 = b.건수, MIP1 = b.MIP1 , MC1= b.MC1 
			   from #tmp_업적현황_마스터 a
			    inner join  #tmp_신계약_전월 b on a.사원코드 = b.모집인사원코드 

			 -- 5개월 전체....
			select su.사원코드 as 모집인사원코드,left(계약일자,6) 업적년월  
			       , sum(1 * (su.공유율 / 100.0)) 건수
	               , FLOOR(sum(월납P  * (su.공유율 / 100.0)))   as MIP 
		          , FLOOR(sum(MC_1차년도  * (su.공유율 / 100.0))) as MC 
		     into #tmp_신계약_5개월   -- drop table #tmp_신계약_5개월
			from 신계약마스터 a(nolock)
			   inner join 수수료공유자 su(nolock) on a.보험사코드 = su.보험사코드 and a.증권번호 = su.증권번호 
			  --inner join SY_HRCODE b(nolock) on a.보험사코드 = b.cd_code and b.CL_CODE = 'IS01'
			 where left(계약일자,6) between convert(varchar(6),dateadd(M,-6,@집계일자),112) and convert(varchar(6),dateadd(M,-2,@집계일자),112)
			   and 접수상태 = '정산'
			   and a.보험사코드 like 'ISR1%'  -- 생보만
	          group by su.사원코드, left(계약일자,6)

			 -- select * from #tmp_신계약_5개월
                  -- 반영 -2개월
				  update a 
					 set 건수2 = b.건수, MIP2 = b.MIP , MC2= b.MC 
				   from #tmp_업적현황_마스터 a
					inner join  #tmp_신계약_5개월 b on a.사원코드 = b.모집인사원코드 
				   where b.업적년월 = convert(varchar(6),dateadd(M,-2,@집계일자),112)
				  -- 반영 -3개월
				  update a 
					 set 건수3 = b.건수, MIP3 = b.MIP , MC3= b.MC 
				   from #tmp_업적현황_마스터 a
					inner join  #tmp_신계약_5개월 b on a.사원코드 = b.모집인사원코드 
				   where b.업적년월 = convert(varchar(6),dateadd(M,-3,@집계일자),112)
                  -- 반영 -4개월
				  update a 
					 set 건수4 = b.건수, MIP4 = b.MIP , MC4= b.MC 
				   from #tmp_업적현황_마스터 a
					inner join  #tmp_신계약_5개월 b on a.사원코드 = b.모집인사원코드 
				   where b.업적년월 = convert(varchar(6),dateadd(M,-4,@집계일자),112)
				   -- 반영 -5개월
				  update a 
					 set 건수5 = b.건수, MIP5 = b.MIP , MC5= b.MC 
				   from #tmp_업적현황_마스터 a
					inner join  #tmp_신계약_5개월 b on a.사원코드 = b.모집인사원코드 
				   where b.업적년월 = convert(varchar(6),dateadd(M,-5,@집계일자),112)
			     -- 반영 -6개월
				  update a 
					 set 건수6 = b.건수, MIP6 = b.MIP , MC6= b.MC 
				   from #tmp_업적현황_마스터 a
					inner join  #tmp_신계약_5개월 b on a.사원코드 = b.모집인사원코드 
				   where b.업적년월 = convert(varchar(6),dateadd(M,-6,@집계일자),112)

			-- select * from #tmp_업적현황_마스터

		   
	  -- 7. 가동  구하기...----------------------------------------------------------------------------------------------------

	       -- 가동, 전체
		    select 모집인사원코드, sum(a.건수) 생손보, 
			       sum(case when (생손보구분 = 'L' and 보험사코드 not in ('ISR112')) then a.건수 else 0 end) 타생보,
				   sum(case when 보험사코드 = 'ISR112' then a.건수 else 0 end) MLK
			 into #tmp_가동  -- drop table #tmp_가동
			 from #tmp_신계약 a
			 inner join  #tmp_업적현황_마스터 b on a.모집인사원코드 = b.사원코드 and b.가동재적여부 ='Y'
			 group by 모집인사원코드
	  
             update a 
			    set 생손보_가동 = b.생손보,
				    타생보_가동 = case when b.타생보 > 0 then 타생보 else 0 end,
					MLK_가동    = case when b.MLK > 0 then MLK else 0 end
			   from #tmp_업적현황_마스터 a
			   inner join #tmp_가동 b on a.사원코드 = b.모집인사원코드
			  where a.가동재적여부 ='Y'


	   -- 8. 업적구하기  --------------------------------------------------------------------------------------------------
	       -- CASE  :  신계약 건수 , 
	       -- MIP :  월납P ,  당월 납방=월납 의 월납초회보험료 (비월납제외), 
	       -- MC  :  MC_1차년도 
           -- select * from #tmp_업적현황_마스터
	       -- select * from #tmp_신계약 a

		   -- 건수 CASE
		   select 모집인사원코드, sum(a.건수) 생손보, 
			       sum(case when (생손보구분 = 'L' and 보험사코드 not in ('ISR112')) then a.건수 else 0 end) 타생보,
				   sum(case when 보험사코드 = 'ISR112' then a.건수 else 0 end) MLK
			 into #tmp_업적건수  -- drop table #tmp_업적건수
			 from #tmp_신계약 a
			-- inner join  #tmp_업적현황_마스터 b on a.모집인사원코드 = b.사원코드 and b.가동재적여부 ='Y'
			 group by 모집인사원코드 

			 update a 
			    set 생손보_건수 = b.생손보,
				    타생보_건수   = b.타생보 ,
					MLK_건수    = b.MLK 
			   from #tmp_업적현황_마스터 a
			  inner join #tmp_업적건수 b on a.사원코드 = b.모집인사원코드

           -- MIP
		    select 모집인사원코드, sum(MIP) 생손보, 
			       sum(case when (생손보구분 = 'L' and 보험사코드 not in ('ISR112')) then MIP else 0 end) 타생보,
				   sum(case when 보험사코드 = 'ISR112' then MIP else 0 end) MLK
			 into #tmp_MIP  -- drop table #tmp_MIP
			 from #tmp_신계약 a
			where 납입방법 = '월납'
			 group by 모집인사원코드 

			  update a 
			    set 생손보_MIP = b.생손보,
				    타생보_MIP = b.타생보 ,
					MLK_MIP    = b.MLK 
			   from #tmp_업적현황_마스터 a
			  inner join #tmp_MIP b on a.사원코드 = b.모집인사원코드

			   -- MC
		    select 모집인사원코드, 
			       sum(case when (생손보구분 = 'L' and 보험사코드 not in ('ISR112')) then MC else 0 end) 타생보,
				   sum(case when 보험사코드 = 'ISR112' then MC else 0 end) MLK
			 into #tmp_MC  -- drop table #tmp_MC
			 from #tmp_신계약 a
			 group by 모집인사원코드 

			  update a 
			    set  
				    생보_MC   = b.타생보 ,
					MLK_MC    = b.MLK 
			   from #tmp_업적현황_마스터 a
			  inner join #tmp_MC b on a.사원코드 = b.모집인사원코드
			   

	       -- 조직집계시,  업적대상여부 인것만 반영해서 처리
           --select sum(생손보_MIP) from #tmp_업적현황_마스터 where 업적대상여부 = 'Y'
	 
	 -- 9.  MMC 현황
	     declare @max_mmc_업적년월 varchar(6) 
		  select @max_mmc_업적년월 = max(업적년월) from Promotion_MMC_Racing 

	     update a 
		    set MMC_Point  = MMC.Point
			  , MMC_유지율 = MMC.통산유지율
			  , 달성율_Point = case when c.MMC_Point = 0 then 0 else ROUND(( MMC.Point / 1000) / ( isnull(c.MMC_Point,0)  / 1000) * 100,1,1) end   
			  , 잔여_MMC = MMC.남은점수_MMC  
		  from #tmp_업적현황_마스터 a
		  inner join  dbo.F_Promotion_MMC_조회('0000000001',@max_mmc_업적년월,'','') MMC on a.사원코드 = MMC.사원코드
		  left outer join (
		      select case when 영업개시월시작= left(@집계일자,4) then '200001' else 영업개시월시작 end 시작일자,
			         case when 영업개시월종료= left(@집계일자,4) then convert(varchar(4),dateadd(year,-1,@집계일자),112)+'12' else 영업개시월종료 end 종료일자,    
					 MMC_Point 
			   from Promotion_MMC_Point기준 where left(영업개시월시작,4) = left(@집계일자,4)
		  ) c on left(a.위촉일자,6) between c.시작일자 and c.종료일자 
		     


    -- 10. Personal Index
	     -- Avg 기간을 MMC 기간으로 변경,  ex) 2019 MMC => start : 2018.12 ~ 2019.11
		 declare @mmc_시작년월 varchar(6) = left(convert(varchar(6),dateadd(year,-1,@집계일자),112),4)+'12',
		         @mmc_종료년월 varchar(6) = left(@집계일자,4)+'11' ,
				 @mmc_분모 int

                 if (@집계일자 > @mmc_종료년월+'01') begin
				    set @mmc_종료년월 = left(@집계일자,4)
                 end

                 set @mmc_분모 = datediff(m,@mmc_시작년월+'01',@집계일자)+1
				 
	     -- Avg Case : 전체계약건수
		 select 모집사원코드, count(*) AvgCase, sum(월납P) as MIP, sum(MC_1차년도) as MC
	     into #tmp_신계약_전체  -- drop table #tmp_신계약_전체
	    from 계약마스터 a(nolock)
		  inner join SY_HRCODE b(nolock) on a.보험사코드 = b.cd_code and b.CL_CODE = 'IS01' and b.STR_RELATION2 = 'L' -- 생보만
		 where 계약상태 = 'C01'
		   and left(계약일자,6) between @mmc_시작년월 and @mmc_종료년월
		   --and 모집사원코드 ='000020'
		 group by 모집사원코드 

         update a
		    set 월평균_건수 = b.AvgCase / @mmc_분모,
			    월평균_MC   = b.MC  / @mmc_분모,
				월평균_MIP  = b.MIP  / @mmc_분모
		  from #tmp_업적현황_마스터 a
		  inner join #tmp_신계약_전체 b on a.사원코드 = b.모집사원코드
     
	   -- 실적셋팅.
        update a
		  set  건수 = 생손보_건수, 
		       MC   = 생보_MC+MLK_MC , 
			   MIP  = 생손보_MIP
	     from #tmp_업적현황_마스터 a

	-- 11. 유지율 구하기.. /////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	 --  select distinct 유지율구분 from 계약_유지율_보험사항목별 
	 -- D - 6개월... 
	   -- drop table #tmp_유지율_6개월
	   create table #tmp_유지율_6개월(
	   --집계일자                 varchar(8) not null,
	   --본부코드                 varchar(10) not null,
	   --지점코드                 varchar(10) not null,
	   사원코드                 varchar(10) not null,
	   기준년월                 varchar(6)  null,
	   --유지율26_응당            numeric(4,1) default 0, 
	   유지율26_응당_모집고		numeric(18,0) default 0,
	   유지율26_응당_유지고		numeric(18,0) default 0,
	   --유지율213_확정           numeric(4,1) default 0, 
	   유지율213_확정_모집고	numeric(18,0) default 0,
	   유지율213_확정_유지고	numeric(18,0) default 0,
	   --유지율_225_IQA           numeric(4,1) default 0, 
	   유지율_225_IQA_모집고	numeric(18,0) default 0,
	   유지율_225_IQA_유지고	numeric(18,0) default 0,
	   --유지율_2_13응당          numeric(4,1) default 0, 
	   유지율_213응당_모집고	numeric(18,0) default 0,
	   유지율_213응당_유지고	numeric(18,0) default 0,
	   --유지율_13확정            numeric(4,1) default 0, 
	   유지율_13확정_모집고		numeric(18,0) default 0,
	   유지율_13확정_유지고		numeric(18,0) default 0,
	   --유지율_25확정            numeric(4,1) default 0, 
	   유지율_25확정_모집고		numeric(18,0) default 0,
	   유지율_25확정_유지고		numeric(18,0) default 0,
	   )  

	  -- 응당 2~6 ---------------------------------------------------------------------------------------------------------
	  -- 산출년월:당월, 산출대상년월은 전월임.
	  -- D-1
	   insert into #tmp_유지율_6개월(사원코드, 기준년월,유지율26_응당_유지고,유지율26_응당_모집고)
	   select  y1.사원코드 , convert(varchar(6),dateadd(M,-1,@집계일자),112) 기준년월,
		     유지율26_응당_유지고 = y1.유지고,
			 유지율26_응당_모집고 = y1.모집고
	    from #tmp_업적현황_마스터 a
	  inner join (
       select 사원코드, --ROUND(((SUM(유지고) / 1000) / (SUM(모집고) / 1000)) * 100, 1, 1) 유지율_26_응당,
	          SUM(유지고) 유지고, SUM(모집고) 모집고
	    from [dbo].[계약_유지율_보험사항목별] 
	    where 산출년월 = convert(varchar(6),dateadd(M,-1,@집계일자),112)
		  and 유지율구분 in ('응당2','응당3','응당4','응당5','응당6')
		  and 보험사코드 like 'ISR1%' -- 생보만
	   group by 사원코드 ) y1 on a.사원코드 = y1.사원코드 
	   -- D-2
      insert into #tmp_유지율_6개월(사원코드, 기준년월,유지율26_응당_유지고,유지율26_응당_모집고)
	  select y1.사원코드 ,convert(varchar(6),dateadd(M,-2,@집계일자),112) 기준년월,
		     유지율26_응당_유지고 = y1.유지고,
			 유지율26_응당_모집고 = y1.모집고
	    from #tmp_업적현황_마스터 a
	  inner join (
       select 사원코드, --ROUND(((SUM(유지고) / 1000) / (SUM(모집고) / 1000)) * 100, 1, 1) 유지율_26_응당,
	          SUM(유지고) 유지고, SUM(모집고) 모집고
	    from [dbo].[계약_유지율_보험사항목별] 
	    where 산출년월 = convert(varchar(6),dateadd(M,-2,@집계일자),112) and 유지율구분 in ('응당2','응당3','응당4','응당5','응당6')
		  and 보험사코드 like 'ISR1%' -- 생보만
	   group by 사원코드 ) y1 on a.사원코드 = y1.사원코드 
	   -- D-3
       insert into #tmp_유지율_6개월(사원코드, 기준년월,유지율26_응당_유지고,유지율26_응당_모집고)
	  select y1.사원코드 ,convert(varchar(6),dateadd(M,-3,@집계일자),112) 기준년월,
		     유지율26_응당_유지고 = y1.유지고,
			 유지율26_응당_모집고 = y1.모집고
	    from #tmp_업적현황_마스터 a
	  inner join (
       select 사원코드, --ROUND(((SUM(유지고) / 1000) / (SUM(모집고) / 1000)) * 100, 1, 1) 유지율_26_응당,
	          SUM(유지고) 유지고, SUM(모집고) 모집고
	    from [dbo].[계약_유지율_보험사항목별] 
	    where 산출년월 = convert(varchar(6),dateadd(M,-3,@집계일자),112) and 유지율구분 in ('응당2','응당3','응당4','응당5','응당6')
		  and 보험사코드 like 'ISR1%' -- 생보만
	   group by 사원코드 ) y1 on a.사원코드 = y1.사원코드 
	    -- D-4
       insert into #tmp_유지율_6개월(사원코드, 기준년월,유지율26_응당_유지고,유지율26_응당_모집고)
	  select y1.사원코드 ,convert(varchar(6),dateadd(M,-4,@집계일자),112) 기준년월,
		     유지율26_응당_유지고 = y1.유지고,
			 유지율26_응당_모집고 = y1.모집고
	    from #tmp_업적현황_마스터 a
	  inner join (
       select 사원코드, --ROUND(((SUM(유지고) / 1000) / (SUM(모집고) / 1000)) * 100, 1, 1) 유지율_26_응당,
	          SUM(유지고) 유지고, SUM(모집고) 모집고
	    from [dbo].[계약_유지율_보험사항목별] 
	    where 산출년월 = convert(varchar(6),dateadd(M,-4,@집계일자),112) and 유지율구분 in ('응당2','응당3','응당4','응당5','응당6')
		  and 보험사코드 like 'ISR1%' -- 생보만
	   group by 사원코드 ) y1 on a.사원코드 = y1.사원코드 
	     -- D-5
       insert into #tmp_유지율_6개월(사원코드, 기준년월,유지율26_응당_유지고,유지율26_응당_모집고)
	  select y1.사원코드 ,convert(varchar(6),dateadd(M,-5,@집계일자),112) 기준년월,
		     유지율26_응당_유지고 = y1.유지고,
			 유지율26_응당_모집고 = y1.모집고
	    from #tmp_업적현황_마스터 a
	  inner join (
       select 사원코드, --ROUND(((SUM(유지고) / 1000) / (SUM(모집고) / 1000)) * 100, 1, 1) 유지율_26_응당,
	          SUM(유지고) 유지고, SUM(모집고) 모집고
	    from [dbo].[계약_유지율_보험사항목별] 
	    where 산출년월 = convert(varchar(6),dateadd(M,-5,@집계일자),112) and 유지율구분 in ('응당2','응당3','응당4','응당5','응당6')
		  and 보험사코드 like 'ISR1%' -- 생보만
	   group by 사원코드 ) y1 on a.사원코드 = y1.사원코드 
	     -- D-6
       insert into #tmp_유지율_6개월(사원코드, 기준년월,유지율26_응당_유지고,유지율26_응당_모집고)
	  select y1.사원코드 ,convert(varchar(6),dateadd(M,-6,@집계일자),112) 기준년월,
		     유지율26_응당_유지고 = y1.유지고,
			 유지율26_응당_모집고 = y1.모집고
	    from #tmp_업적현황_마스터 a
	  inner join (
       select 사원코드, --ROUND(((SUM(유지고) / 1000) / (SUM(모집고) / 1000)) * 100, 1, 1) 유지율_26_응당,
	          SUM(유지고) 유지고, SUM(모집고) 모집고
	    from [dbo].[계약_유지율_보험사항목별] 
	    where 산출년월 = convert(varchar(6),dateadd(M,-6,@집계일자),112) and 유지율구분 in ('응당2','응당3','응당4','응당5','응당6')
		  and 보험사코드 like 'ISR1%' -- 생보만
	   group by 사원코드 ) y1 on a.사원코드 = y1.사원코드 
	   ------------------------------------------------------------------------------------------------------------------------------------------

	   

      -- 확정 2~13 ------------------------------------------------------------------------------------------------------------------------------
	  -- D-1
	    insert into #tmp_유지율_6개월(사원코드, 기준년월,유지율213_확정_유지고,유지율213_확정_모집고)
	    select y2.사원코드, convert(varchar(6),dateadd(M,-1,@집계일자),112),
		     유지율213_확정_유지고 = y2.유지고,
			 유지율213_확정_모집고 = y2.모집고
	    from #tmp_업적현황_마스터 a
	  inner join (
	  select 사원코드, --ROUND(((SUM(유지고) / 1000) / (SUM(모집고) / 1000)) * 100, 1, 1) 유지율_213_확정,
	         SUM(유지고) 유지고, SUM(모집고) 모집고
	    from [dbo].[계약_유지율_보험사항목별] 
	    where 산출년월 = convert(varchar(6),dateadd(M,-1,@집계일자),112) 
		and 유지율구분 in ('확정2','확정3','확정4','확정5','확정6','확정7','확정8','확정9','확정10','확정11','확정12','확정13')
		and 보험사코드 like 'ISR1%' -- 생보만
	   group by 사원코드 )  y2 on a.사원코드 = y2.사원코드 
	    -- D-2
	    insert into #tmp_유지율_6개월(사원코드, 기준년월,유지율213_확정_유지고,유지율213_확정_모집고)
	    select  y2.사원코드,convert(varchar(6),dateadd(M,-2,@집계일자),112),
		     유지율213_확정_유지고 = y2.유지고,
			 유지율213_확정_모집고 = y2.모집고
	    from #tmp_업적현황_마스터 a
	  inner join (
	  select 사원코드, ROUND(((SUM(유지고) / 1000) / (SUM(모집고) / 1000)) * 100, 1, 1) 유지율_213_확정,
	         SUM(유지고) 유지고, SUM(모집고) 모집고
	    from [dbo].[계약_유지율_보험사항목별] 
	    where 산출년월 = convert(varchar(6),dateadd(M,-2,@집계일자),112) and 유지율구분 in ('확정2','확정3','확정4','확정5','확정6','확정7','확정8','확정9','확정10','확정11','확정12','확정13')
		and 보험사코드 like 'ISR1%' -- 생보만
	   group by 사원코드 )  y2 on a.사원코드 = y2.사원코드 
	    -- D-3
	    insert into #tmp_유지율_6개월(사원코드, 기준년월,유지율213_확정_유지고,유지율213_확정_모집고)
	    select  y2.사원코드,convert(varchar(6),dateadd(M,-3,@집계일자),112),
		     유지율213_확정_유지고 = y2.유지고,
			 유지율213_확정_모집고 = y2.모집고
	    from #tmp_업적현황_마스터 a
	  inner join (
	  select 사원코드, ROUND(((SUM(유지고) / 1000) / (SUM(모집고) / 1000)) * 100, 1, 1) 유지율_213_확정,
	         SUM(유지고) 유지고, SUM(모집고) 모집고
	    from [dbo].[계약_유지율_보험사항목별] 
	    where 산출년월 = convert(varchar(6),dateadd(M,-3,@집계일자),112) and 유지율구분 in ('확정2','확정3','확정4','확정5','확정6','확정7','확정8','확정9','확정10','확정11','확정12','확정13')
		and 보험사코드 like 'ISR1%' -- 생보만
	   group by 사원코드 )  y2 on a.사원코드 = y2.사원코드 
	    -- D-4
	    insert into #tmp_유지율_6개월(사원코드, 기준년월,유지율213_확정_유지고,유지율213_확정_모집고)
	    select  y2.사원코드,convert(varchar(6),dateadd(M,-4,@집계일자),112),
		     유지율213_확정_유지고 = y2.유지고,
			 유지율213_확정_모집고 = y2.모집고
	    from #tmp_업적현황_마스터 a
	  inner join (
	  select 사원코드, ROUND(((SUM(유지고) / 1000) / (SUM(모집고) / 1000)) * 100, 1, 1) 유지율_213_확정,
	         SUM(유지고) 유지고, SUM(모집고) 모집고
	    from [dbo].[계약_유지율_보험사항목별] 
	    where 산출년월 = convert(varchar(6),dateadd(M,-4,@집계일자),112) and 유지율구분 in ('확정2','확정3','확정4','확정5','확정6','확정7','확정8','확정9','확정10','확정11','확정12','확정13')
		and 보험사코드 like 'ISR1%' -- 생보만
	   group by 사원코드 )  y2 on a.사원코드 = y2.사원코드 
	    -- D-5
	    insert into #tmp_유지율_6개월(사원코드, 기준년월,유지율213_확정_유지고,유지율213_확정_모집고)
	    select  y2.사원코드,convert(varchar(6),dateadd(M,-5,@집계일자),112),
		     유지율213_확정_유지고 = y2.유지고,
			 유지율213_확정_모집고 = y2.모집고
	    from #tmp_업적현황_마스터 a
	  inner join (
	  select 사원코드, ROUND(((SUM(유지고) / 1000) / (SUM(모집고) / 1000)) * 100, 1, 1) 유지율_213_확정,
	         SUM(유지고) 유지고, SUM(모집고) 모집고
	    from [dbo].[계약_유지율_보험사항목별] 
	    where 산출년월 = convert(varchar(6),dateadd(M,-5,@집계일자),112) and 유지율구분 in ('확정2','확정3','확정4','확정5','확정6','확정7','확정8','확정9','확정10','확정11','확정12','확정13')
		and 보험사코드 like 'ISR1%' -- 생보만
	   group by 사원코드 )  y2 on a.사원코드 = y2.사원코드 
	    -- D-6
	    insert into #tmp_유지율_6개월(사원코드, 기준년월,유지율213_확정_유지고,유지율213_확정_모집고)
	    select  y2.사원코드,convert(varchar(6),dateadd(M,-6,@집계일자),112),
		     유지율213_확정_유지고 = y2.유지고,
			 유지율213_확정_모집고 = y2.모집고
	    from #tmp_업적현황_마스터 a
	  inner join (
	  select 사원코드, ROUND(((SUM(유지고) / 1000) / (SUM(모집고) / 1000)) * 100, 1, 1) 유지율_213_확정,
	         SUM(유지고) 유지고, SUM(모집고) 모집고
	    from [dbo].[계약_유지율_보험사항목별] 
	    where 산출년월 = convert(varchar(6),dateadd(M,-6,@집계일자),112) and 유지율구분 in ('확정2','확정3','확정4','확정5','확정6','확정7','확정8','확정9','확정10','확정11','확정12','확정13')
		and 보험사코드 like 'ISR1%' -- 생보만
	   group by 사원코드 )  y2 on a.사원코드 = y2.사원코드 

	   ------------------------------------------------------------------------------------------------------------------------------------------------
	   -- IQA : 2~25 확정
	   -- D-1
	    insert into #tmp_유지율_6개월(사원코드, 기준년월,유지율_225_IQA_유지고,유지율_225_IQA_모집고)
	    select  y3.사원코드,convert(varchar(6),dateadd(M,-1,@집계일자),112),
		     유지율_225_IQA_유지고 = y3.유지고,
			 유지율_225_IQA_모집고 = y3.모집고
	    from #tmp_업적현황_마스터 a
	  inner join (
	    select 사원코드, --ROUND(((SUM(유지고) / 1000) / (SUM(모집고) / 1000)) * 100, 1, 1) 유지율_225_IQA,
		       SUM(유지고) 유지고, SUM(모집고) 모집고
	    from [dbo].[계약_유지율_보험사항목별] 
	    where 산출년월 = convert(varchar(6),dateadd(M,-1,@집계일자),112)
		  and 유지율구분 in ('확정2','확정3','확정4','확정5','확정6','확정7','확정8','확정9','확정10',
		                     '확정11','확정12','확정13','확정14','확정15','확정16','확정17','확정18','확정19','확정20',
							 '확정21','확정22','확정23','확정24','확정25')
		and 보험사코드 like 'ISR1%' -- 생보만
	   group by 사원코드 )  y3 on a.사원코드 = y3.사원코드 
	    -- D-2
	    insert into #tmp_유지율_6개월(사원코드, 기준년월,유지율_225_IQA_유지고,유지율_225_IQA_모집고)
	    select  y3.사원코드,convert(varchar(6),dateadd(M,-2,@집계일자),112),
		     유지율_225_IQA_유지고 = y3.유지고,
			 유지율_225_IQA_모집고 = y3.모집고
	    from #tmp_업적현황_마스터 a
	  inner join (
	    select 사원코드, --ROUND(((SUM(유지고) / 1000) / (SUM(모집고) / 1000)) * 100, 1, 1) 유지율_225_IQA,
		       SUM(유지고) 유지고, SUM(모집고) 모집고
	    from [dbo].[계약_유지율_보험사항목별] 
	    where 산출년월 = convert(varchar(6),dateadd(M,-2,@집계일자),112)
		  and 유지율구분 in ('확정2','확정3','확정4','확정5','확정6','확정7','확정8','확정9','확정10',
		                     '확정11','확정12','확정13','확정14','확정15','확정16','확정17','확정18','확정19','확정20',
							 '확정21','확정22','확정23','확정24','확정25')
		and 보험사코드 like 'ISR1%' -- 생보만
	   group by 사원코드 )  y3 on a.사원코드 = y3.사원코드 

       -- D-3
	    insert into #tmp_유지율_6개월(사원코드, 기준년월,유지율_225_IQA_유지고,유지율_225_IQA_모집고)
	    select  y3.사원코드,convert(varchar(6),dateadd(M,-3,@집계일자),112),
		     유지율_225_IQA_유지고 = y3.유지고,
			 유지율_225_IQA_모집고 = y3.모집고
	    from #tmp_업적현황_마스터 a
	  inner join (
	    select 사원코드, --ROUND(((SUM(유지고) / 1000) / (SUM(모집고) / 1000)) * 100, 1, 1) 유지율_225_IQA,
		       SUM(유지고) 유지고, SUM(모집고) 모집고
	    from [dbo].[계약_유지율_보험사항목별] 
	    where 산출년월 = convert(varchar(6),dateadd(M,-3,@집계일자),112)
		  and 유지율구분 in ('확정2','확정3','확정4','확정5','확정6','확정7','확정8','확정9','확정10',
		                     '확정11','확정12','확정13','확정14','확정15','확정16','확정17','확정18','확정19','확정20',
							 '확정21','확정22','확정23','확정24','확정25')
		and 보험사코드 like 'ISR1%' -- 생보만
	   group by 사원코드 )  y3 on a.사원코드 = y3.사원코드 

        -- D-4
	    insert into #tmp_유지율_6개월(사원코드, 기준년월,유지율_225_IQA_유지고,유지율_225_IQA_모집고)
	    select  y3.사원코드,convert(varchar(6),dateadd(M,-4,@집계일자),112),
		     유지율_225_IQA_유지고 = y3.유지고,
			 유지율_225_IQA_모집고 = y3.모집고
	    from #tmp_업적현황_마스터 a
	  inner join (
	    select 사원코드, --ROUND(((SUM(유지고) / 1000) / (SUM(모집고) / 1000)) * 100, 1, 1) 유지율_225_IQA,
		       SUM(유지고) 유지고, SUM(모집고) 모집고
	    from [dbo].[계약_유지율_보험사항목별] 
	    where 산출년월 = convert(varchar(6),dateadd(M,-4,@집계일자),112)
		  and 유지율구분 in ('확정2','확정3','확정4','확정5','확정6','확정7','확정8','확정9','확정10',
		                     '확정11','확정12','확정13','확정14','확정15','확정16','확정17','확정18','확정19','확정20',
							 '확정21','확정22','확정23','확정24','확정25')
		and 보험사코드 like 'ISR1%' -- 생보만
	   group by 사원코드 )  y3 on a.사원코드 = y3.사원코드 

       -- D-5
	    insert into #tmp_유지율_6개월(사원코드, 기준년월,유지율_225_IQA_유지고,유지율_225_IQA_모집고)
	    select  y3.사원코드,convert(varchar(6),dateadd(M,-5,@집계일자),112),
		     유지율_225_IQA_유지고 = y3.유지고,
			 유지율_225_IQA_모집고 = y3.모집고
	    from #tmp_업적현황_마스터 a
	  inner join (
	    select 사원코드, --ROUND(((SUM(유지고) / 1000) / (SUM(모집고) / 1000)) * 100, 1, 1) 유지율_225_IQA,
		       SUM(유지고) 유지고, SUM(모집고) 모집고
	    from [dbo].[계약_유지율_보험사항목별] 
	    where 산출년월 = convert(varchar(6),dateadd(M,-5,@집계일자),112)
		  and 유지율구분 in ('확정2','확정3','확정4','확정5','확정6','확정7','확정8','확정9','확정10',
		                     '확정11','확정12','확정13','확정14','확정15','확정16','확정17','확정18','확정19','확정20',
							 '확정21','확정22','확정23','확정24','확정25')
		and 보험사코드 like 'ISR1%' -- 생보만
	   group by 사원코드 )  y3 on a.사원코드 = y3.사원코드 

       -- D-6
	    insert into #tmp_유지율_6개월(사원코드, 기준년월,유지율_225_IQA_유지고,유지율_225_IQA_모집고)
	    select  y3.사원코드,convert(varchar(6),dateadd(M,-6,@집계일자),112),
		     유지율_225_IQA_유지고 = y3.유지고,
			 유지율_225_IQA_모집고 = y3.모집고
	    from #tmp_업적현황_마스터 a
	  inner join (
	    select 사원코드, --ROUND(((SUM(유지고) / 1000) / (SUM(모집고) / 1000)) * 100, 1, 1) 유지율_225_IQA,
		       SUM(유지고) 유지고, SUM(모집고) 모집고
	    from [dbo].[계약_유지율_보험사항목별] 
	    where 산출년월 = convert(varchar(6),dateadd(M,-6,@집계일자),112)
		  and 유지율구분 in ('확정2','확정3','확정4','확정5','확정6','확정7','확정8','확정9','확정10',
		                     '확정11','확정12','확정13','확정14','확정15','확정16','확정17','확정18','확정19','확정20',
							 '확정21','확정22','확정23','확정24','확정25')
		and 보험사코드 like 'ISR1%' -- 생보만
	   group by 사원코드 )  y3 on a.사원코드 = y3.사원코드 


       -- 응당 2~13 --------------------------------------------------------------------------------------------------------------------------
	   -- D-1
	     insert into #tmp_유지율_6개월(사원코드, 기준년월,유지율_213응당_유지고,유지율_213응당_모집고)
	     select  y4.사원코드,convert(varchar(6),dateadd(M,-1,@집계일자),112) 
		        ,유지율_213응당_유지고 = y4.유지고
			    ,유지율_213응당_모집고 = y4.모집고 
	    from #tmp_업적현황_마스터 a
	    inner join (
	    select 사원코드--, ROUND(((SUM(유지고) / 1000) / (SUM(모집고) / 1000)) * 100, 1, 1) 유지율_213_응당 
		               , sum(유지고) 유지고, sum(모집고) 모집고
	    from [dbo].[계약_유지율_보험사항목별] 
	    where 산출년월 = convert(varchar(6),dateadd(M,-1,@집계일자),112)
		  and 유지율구분 in ('응당2','응당3','응당4','응당5','응당6','응당7','응당8','응당9','응당10','응당11','응당12','응당13')
		  and 보험사코드 like 'ISR1%' -- 생보만
	   group by 사원코드 )  y4 on a.사원코드 = y4.사원코드 
	   -- D-2
	     insert into #tmp_유지율_6개월(사원코드, 기준년월,유지율_213응당_유지고,유지율_213응당_모집고)
	     select  y4.사원코드,convert(varchar(6),dateadd(M,-2,@집계일자),112) 
		        ,유지율_213응당_유지고 = y4.유지고
			    ,유지율_213응당_모집고 = y4.모집고 
	    from #tmp_업적현황_마스터 a
	    inner join (
	    select 사원코드--, ROUND(((SUM(유지고) / 1000) / (SUM(모집고) / 1000)) * 100, 1, 1) 유지율_213_응당 
		               , sum(유지고) 유지고, sum(모집고) 모집고
	    from [dbo].[계약_유지율_보험사항목별] 
	    where 산출년월 = convert(varchar(6),dateadd(M,-2,@집계일자),112) 
		  and 유지율구분 in ('응당2','응당3','응당4','응당5','응당6','응당7','응당8','응당9','응당10','응당11','응당12','응당13')
		  and 보험사코드 like 'ISR1%' -- 생보만
	   group by 사원코드 )  y4 on a.사원코드 = y4.사원코드
	   -- D-3
	     insert into #tmp_유지율_6개월(사원코드, 기준년월,유지율_213응당_유지고,유지율_213응당_모집고)
	     select  y4.사원코드,convert(varchar(6),dateadd(M,-3,@집계일자),112) 
		        ,유지율_213응당_유지고 = y4.유지고
			    ,유지율_213응당_모집고 = y4.모집고 
	    from #tmp_업적현황_마스터 a
	    inner join (
	    select 사원코드--, ROUND(((SUM(유지고) / 1000) / (SUM(모집고) / 1000)) * 100, 1, 1) 유지율_213_응당 
		               , sum(유지고) 유지고, sum(모집고) 모집고
	    from [dbo].[계약_유지율_보험사항목별] 
	    where 산출년월 = convert(varchar(6),dateadd(M,-3,@집계일자),112) 
		  and 유지율구분 in ('응당2','응당3','응당4','응당5','응당6','응당7','응당8','응당9','응당10','응당11','응당12','응당13')
		  and 보험사코드 like 'ISR1%' -- 생보만
	   group by 사원코드 )  y4 on a.사원코드 = y4.사원코드
	   -- D-4
	     insert into #tmp_유지율_6개월(사원코드, 기준년월,유지율_213응당_유지고,유지율_213응당_모집고)
	     select  y4.사원코드,convert(varchar(6),dateadd(M,-4,@집계일자),112) 
		        ,유지율_213응당_유지고 = y4.유지고
			    ,유지율_213응당_모집고 = y4.모집고 
	    from #tmp_업적현황_마스터 a
	    inner join (
	    select 사원코드--, ROUND(((SUM(유지고) / 1000) / (SUM(모집고) / 1000)) * 100, 1, 1) 유지율_213_응당 
		               , sum(유지고) 유지고, sum(모집고) 모집고
	    from [dbo].[계약_유지율_보험사항목별] 
	    where 산출년월 = convert(varchar(6),dateadd(M,-4,@집계일자),112) 
		  and 유지율구분 in ('응당2','응당3','응당4','응당5','응당6','응당7','응당8','응당9','응당10','응당11','응당12','응당13')
		  and 보험사코드 like 'ISR1%' -- 생보만
	   group by 사원코드 )  y4 on a.사원코드 = y4.사원코드
	   -- D-5
	     insert into #tmp_유지율_6개월(사원코드, 기준년월,유지율_213응당_유지고,유지율_213응당_모집고)
	     select  y4.사원코드,convert(varchar(6),dateadd(M,-5,@집계일자),112) 
		        ,유지율_213응당_유지고 = y4.유지고
			    ,유지율_213응당_모집고 = y4.모집고 
	    from #tmp_업적현황_마스터 a
	    inner join (
	    select 사원코드--, ROUND(((SUM(유지고) / 1000) / (SUM(모집고) / 1000)) * 100, 1, 1) 유지율_213_응당 
		               , sum(유지고) 유지고, sum(모집고) 모집고
	    from [dbo].[계약_유지율_보험사항목별] 
	    where 산출년월 = convert(varchar(6),dateadd(M,-5,@집계일자),112) 
		  and 유지율구분 in ('응당2','응당3','응당4','응당5','응당6','응당7','응당8','응당9','응당10','응당11','응당12','응당13')
		  and 보험사코드 like 'ISR1%' -- 생보만
	   group by 사원코드 )  y4 on a.사원코드 = y4.사원코드
	   -- D-6
	     insert into #tmp_유지율_6개월(사원코드, 기준년월,유지율_213응당_유지고,유지율_213응당_모집고)
	     select  y4.사원코드,convert(varchar(6),dateadd(M,-6,@집계일자),112) 
		        ,유지율_213응당_유지고 = y4.유지고
			    ,유지율_213응당_모집고 = y4.모집고 
	    from #tmp_업적현황_마스터 a
	    inner join (
	    select 사원코드--, ROUND(((SUM(유지고) / 1000) / (SUM(모집고) / 1000)) * 100, 1, 1) 유지율_213_응당 
		               , sum(유지고) 유지고, sum(모집고) 모집고
	    from [dbo].[계약_유지율_보험사항목별] 
	    where 산출년월 = convert(varchar(6),dateadd(M,-6,@집계일자),112) 
		  and 유지율구분 in ('응당2','응당3','응당4','응당5','응당6','응당7','응당8','응당9','응당10','응당11','응당12','응당13')
		  and 보험사코드 like 'ISR1%' -- 생보만
	   group by 사원코드 )  y4 on a.사원코드 = y4.사원코드

	   -- 확정 13  -------------------------------------------------------------------------------------------------------------------------------
	   -- D-1
	    insert into #tmp_유지율_6개월(사원코드, 기준년월,유지율_13확정_유지고,유지율_13확정_모집고)
	     select  y5.사원코드, convert(varchar(6),dateadd(M,-1,@집계일자),112)
		     ,유지율_13확정_유지고 = y5.유지고
			 ,유지율_13확정_모집고 = y5.모집고
	    from #tmp_업적현황_마스터 a
	  inner join (
	     select 사원코드, --ROUND(((SUM(유지고) / 1000) / (SUM(모집고) / 1000)) * 100, 1, 1) 유지율_13_확정,
		        sum(유지고) 유지고, sum(모집고) 모집고
	    from [dbo].[계약_유지율_보험사항목별] 
	    where 산출년월 = convert(varchar(6),dateadd(M,-1,@집계일자),112)  and 유지율구분 in ('확정13')
		  and 보험사코드 like 'ISR1%' -- 생보만
	   group by 사원코드 )  y5 on a.사원코드 = y5.사원코드 
	    -- D-2
	    insert into #tmp_유지율_6개월(사원코드, 기준년월,유지율_13확정_유지고,유지율_13확정_모집고)
	     select  y5.사원코드,convert(varchar(6),dateadd(M,-2,@집계일자),112) 
		     ,유지율_13확정_유지고 = y5.유지고
			 ,유지율_13확정_모집고 = y5.모집고
	    from #tmp_업적현황_마스터 a
	  inner join (
	     select 사원코드, --ROUND(((SUM(유지고) / 1000) / (SUM(모집고) / 1000)) * 100, 1, 1) 유지율_13_확정,
		        sum(유지고) 유지고, sum(모집고) 모집고
	    from [dbo].[계약_유지율_보험사항목별] 
	    where 산출년월 =convert(varchar(6),dateadd(M,-2,@집계일자),112) and 유지율구분 in ('확정13')
		  and 보험사코드 like 'ISR1%' -- 생보만
	   group by 사원코드 )  y5 on a.사원코드 = y5.사원코드 
	    -- D-3
	    insert into #tmp_유지율_6개월(사원코드, 기준년월,유지율_13확정_유지고,유지율_13확정_모집고)
	     select  y5.사원코드,convert(varchar(6),dateadd(M,-3,@집계일자),112) 
		     ,유지율_13확정_유지고 = y5.유지고
			 ,유지율_13확정_모집고 = y5.모집고
	    from #tmp_업적현황_마스터 a
	  inner join (
	     select 사원코드, --ROUND(((SUM(유지고) / 1000) / (SUM(모집고) / 1000)) * 100, 1, 1) 유지율_13_확정,
		        sum(유지고) 유지고, sum(모집고) 모집고
	    from [dbo].[계약_유지율_보험사항목별] 
	    where 산출년월 =convert(varchar(6),dateadd(M,-3,@집계일자),112) and 유지율구분 in ('확정13')
		  and 보험사코드 like 'ISR1%' -- 생보만
	   group by 사원코드 )  y5 on a.사원코드 = y5.사원코드 
	    -- D-4
	    insert into #tmp_유지율_6개월(사원코드, 기준년월,유지율_13확정_유지고,유지율_13확정_모집고)
	     select  y5.사원코드,convert(varchar(6),dateadd(M,-4,@집계일자),112) 
		     ,유지율_13확정_유지고 = y5.유지고
			 ,유지율_13확정_모집고 = y5.모집고
	    from #tmp_업적현황_마스터 a
	  inner join (
	     select 사원코드, --ROUND(((SUM(유지고) / 1000) / (SUM(모집고) / 1000)) * 100, 1, 1) 유지율_13_확정,
		        sum(유지고) 유지고, sum(모집고) 모집고
	    from [dbo].[계약_유지율_보험사항목별] 
	    where 산출년월 =convert(varchar(6),dateadd(M,-4,@집계일자),112) and 유지율구분 in ('확정13')
		  and 보험사코드 like 'ISR1%' -- 생보만
	   group by 사원코드 )  y5 on a.사원코드 = y5.사원코드 
	    -- D-5
	    insert into #tmp_유지율_6개월(사원코드, 기준년월,유지율_13확정_유지고,유지율_13확정_모집고)
	     select  y5.사원코드,convert(varchar(6),dateadd(M,-5,@집계일자),112) 
		     ,유지율_13확정_유지고 = y5.유지고
			 ,유지율_13확정_모집고 = y5.모집고
	    from #tmp_업적현황_마스터 a
	  inner join (
	     select 사원코드, --ROUND(((SUM(유지고) / 1000) / (SUM(모집고) / 1000)) * 100, 1, 1) 유지율_13_확정,
		        sum(유지고) 유지고, sum(모집고) 모집고
	    from [dbo].[계약_유지율_보험사항목별] 
	    where 산출년월 =convert(varchar(6),dateadd(M,-5,@집계일자),112) and 유지율구분 in ('확정13')
		  and 보험사코드 like 'ISR1%' -- 생보만
	   group by 사원코드 )  y5 on a.사원코드 = y5.사원코드 
	    -- D-6
	    insert into #tmp_유지율_6개월(사원코드, 기준년월,유지율_13확정_유지고,유지율_13확정_모집고)
	     select  y5.사원코드,convert(varchar(6),dateadd(M,-6,@집계일자),112) 
		     ,유지율_13확정_유지고 = y5.유지고
			 ,유지율_13확정_모집고 = y5.모집고
	    from #tmp_업적현황_마스터 a
	  inner join (
	     select 사원코드, --ROUND(((SUM(유지고) / 1000) / (SUM(모집고) / 1000)) * 100, 1, 1) 유지율_13_확정,
		        sum(유지고) 유지고, sum(모집고) 모집고
	    from [dbo].[계약_유지율_보험사항목별] 
	    where 산출년월 =convert(varchar(6),dateadd(M,-6,@집계일자),112) and 유지율구분 in ('확정13')
		  and 보험사코드 like 'ISR1%' -- 생보만
	   group by 사원코드 )  y5 on a.사원코드 = y5.사원코드 


	   -- 확정 25  ----------------------------------------------------------------------------------------------------------------------------
	   -- D-1
	    insert into #tmp_유지율_6개월(사원코드, 기준년월,유지율_25확정_유지고,유지율_25확정_모집고)
	     select  y6.사원코드, convert(varchar(6),dateadd(M,-1,@집계일자),112) 
		     ,유지율_25확정_유지고 = y6.유지고 
		     ,유지율_25확정_모집고 = y6.모집고 
	    from #tmp_업적현황_마스터 a
	  inner join (
	     select 사원코드, --ROUND(((SUM(유지고) / 1000) / (SUM(모집고) / 1000)) * 100, 1, 1) 유지율_25_확정,
		                  sum(유지고) 유지고, sum(모집고) 모집고
	    from [dbo].[계약_유지율_보험사항목별] 
	    where 산출년월 =  convert(varchar(6),dateadd(M,-1,@집계일자),112)  and 유지율구분 in ('확정25')
		and 보험사코드 like 'ISR1%' -- 생보만
	   group by 사원코드 )  y6 on a.사원코드 = y6.사원코드 
	    -- D-2
	    insert into #tmp_유지율_6개월(사원코드, 기준년월,유지율_25확정_유지고,유지율_25확정_모집고)
	     select  y6.사원코드,convert(varchar(6),dateadd(M,-2,@집계일자),112) 
		     ,유지율_25확정_유지고 = y6.유지고 
		     ,유지율_25확정_모집고 = y6.모집고 
	    from #tmp_업적현황_마스터 a
	  inner join (
	     select 사원코드, --ROUND(((SUM(유지고) / 1000) / (SUM(모집고) / 1000)) * 100, 1, 1) 유지율_25_확정,
		                  sum(유지고) 유지고, sum(모집고) 모집고
	    from [dbo].[계약_유지율_보험사항목별] 
	    where 산출년월 = convert(varchar(6),dateadd(M,-2,@집계일자),112) and 유지율구분 in ('확정25')
		and 보험사코드 like 'ISR1%' -- 생보만
	   group by 사원코드 )  y6 on a.사원코드 = y6.사원코드 
	    -- D-3
	    insert into #tmp_유지율_6개월(사원코드, 기준년월,유지율_25확정_유지고,유지율_25확정_모집고)
	     select  y6.사원코드,convert(varchar(6),dateadd(M,-3,@집계일자),112) 
		     ,유지율_25확정_유지고 = y6.유지고 
		     ,유지율_25확정_모집고 = y6.모집고 
	    from #tmp_업적현황_마스터 a
	  inner join (
	     select 사원코드, --ROUND(((SUM(유지고) / 1000) / (SUM(모집고) / 1000)) * 100, 1, 1) 유지율_25_확정,
		                  sum(유지고) 유지고, sum(모집고) 모집고
	    from [dbo].[계약_유지율_보험사항목별] 
	    where 산출년월 = convert(varchar(6),dateadd(M,-3,@집계일자),112) and 유지율구분 in ('확정25')
		and 보험사코드 like 'ISR1%' -- 생보만
	   group by 사원코드 )  y6 on a.사원코드 = y6.사원코드 
	    -- D-4
	    insert into #tmp_유지율_6개월(사원코드, 기준년월,유지율_25확정_유지고,유지율_25확정_모집고)
	     select  y6.사원코드,convert(varchar(6),dateadd(M,-4,@집계일자),112) 
		     ,유지율_25확정_유지고 = y6.유지고 
		     ,유지율_25확정_모집고 = y6.모집고 
	    from #tmp_업적현황_마스터 a
	  inner join (
	     select 사원코드, --ROUND(((SUM(유지고) / 1000) / (SUM(모집고) / 1000)) * 100, 1, 1) 유지율_25_확정,
		                  sum(유지고) 유지고, sum(모집고) 모집고
	    from [dbo].[계약_유지율_보험사항목별] 
	    where 산출년월 = convert(varchar(6),dateadd(M,-4,@집계일자),112) and 유지율구분 in ('확정25')
		and 보험사코드 like 'ISR1%' -- 생보만
	   group by 사원코드 )  y6 on a.사원코드 = y6.사원코드 
	    -- D-5
	    insert into #tmp_유지율_6개월(사원코드, 기준년월,유지율_25확정_유지고,유지율_25확정_모집고)
	     select  y6.사원코드,convert(varchar(6),dateadd(M,-5,@집계일자),112) 
		     ,유지율_25확정_유지고 = y6.유지고 
		     ,유지율_25확정_모집고 = y6.모집고 
	    from #tmp_업적현황_마스터 a
	  inner join (
	     select 사원코드, --ROUND(((SUM(유지고) / 1000) / (SUM(모집고) / 1000)) * 100, 1, 1) 유지율_25_확정,
		                  sum(유지고) 유지고, sum(모집고) 모집고
	    from [dbo].[계약_유지율_보험사항목별] 
	    where 산출년월 = convert(varchar(6),dateadd(M,-5,@집계일자),112) and 유지율구분 in ('확정25')
		and 보험사코드 like 'ISR1%' -- 생보만
	   group by 사원코드 )  y6 on a.사원코드 = y6.사원코드 
	    -- D-6
	    insert into #tmp_유지율_6개월(사원코드, 기준년월,유지율_25확정_유지고,유지율_25확정_모집고)
	     select  y6.사원코드,convert(varchar(6),dateadd(M,-6,@집계일자),112) 
		     ,유지율_25확정_유지고 = y6.유지고 
		     ,유지율_25확정_모집고 = y6.모집고 
	    from #tmp_업적현황_마스터 a
	  inner join (
	     select 사원코드, --ROUND(((SUM(유지고) / 1000) / (SUM(모집고) / 1000)) * 100, 1, 1) 유지율_25_확정,
		                  sum(유지고) 유지고, sum(모집고) 모집고
	    from [dbo].[계약_유지율_보험사항목별] 
	    where 산출년월 = convert(varchar(6),dateadd(M,-6,@집계일자),112) and 유지율구분 in ('확정25')
		and 보험사코드 like 'ISR1%' -- 생보만
	   group by 사원코드 )  y6 on a.사원코드 = y6.사원코드 
	   /*
	   insert into tmp_유지율_6개월
	   select * from #tmp_유지율_6개월
	   insert into #tmp_유지율_6개월
	   select * from tmp_유지율_6개월
	   */
	   -- 사원별, 월별
	   select 사원코드, 기준년월
	   , sum(유지율26_응당_모집고 ) as 유지율26_응당_모집고
       , sum(유지율26_응당_유지고 )	as 유지율26_응당_유지고
	   , case when sum(유지율26_응당_모집고 ) = 0 then 0 else ROUND(((SUM(유지율26_응당_유지고) / 1000) / (SUM(유지율26_응당_모집고) / 1000)) * 100, 1, 1) end as 유지율26응당
       , sum(유지율213_확정_모집고)	as 유지율213_확정_모집고
       , sum(유지율213_확정_유지고)	as 유지율213_확정_유지고
	   , case when sum(유지율213_확정_모집고 ) = 0 then 0 else ROUND(((SUM(유지율213_확정_유지고) / 1000) / (SUM(유지율213_확정_모집고) / 1000)) * 100, 1, 1) end as 유지율213확정
       , sum(유지율_225_IQA_모집고) as 유지율_225_IQA_모집고
       , sum(유지율_225_IQA_유지고) as 유지율_225_IQA_유지고
	   , case when sum(유지율_225_IQA_모집고 ) = 0 then 0 else ROUND(((SUM(유지율_225_IQA_유지고) / 1000) / (SUM(유지율_225_IQA_모집고) / 1000)) * 100, 1, 1) end as 유지율225IQA
       , sum(유지율_213응당_모집고)	as 유지율_213응당_모집고
       , sum(유지율_213응당_유지고)	as 유지율_213응당_유지고
	   , case when sum(유지율_213응당_모집고 ) = 0 then 0 else ROUND(((SUM(유지율_213응당_유지고) / 1000) / (SUM(유지율_213응당_모집고) / 1000)) * 100, 1, 1) end as 유지율213응당
       , sum(유지율_13확정_모집고 )	as 유지율_13확정_모집고
       , sum(유지율_13확정_유지고 )	as 유지율_13확정_유지고
	   , case when sum(유지율_13확정_모집고 ) = 0 then 0 else ROUND(((SUM(유지율_13확정_유지고) / 1000) / (SUM(유지율_13확정_모집고) / 1000)) * 100, 1, 1) end as 유지율13확정
       , sum(유지율_25확정_모집고 )	as 유지율_25확정_모집고
       , sum(유지율_25확정_유지고 )	as 유지율_25확정_유지고
	   , case when sum(유지율_25확정_모집고 ) = 0 then 0 else ROUND(((SUM(유지율_25확정_유지고) / 1000) / (SUM(유지율_25확정_모집고) / 1000)) * 100, 1, 1) end as 유지율25확정
	   into #tmp_유지율_6개월_결과
	   from #tmp_유지율_6개월
	  -- where 사원코드 ='000020'
	   group by 사원코드, 기준년월

	   
	    select @집계일자 as 집계일자, b.본부, b.지점, a.* 
	    into #tmp_유지율결과
	    from #tmp_유지율_6개월_결과 a
	    inner join 사원마스터v b on a.사원코드 = b.사원코드 

	   -- 사원별 6개월 평균
	   select 본부,지점,사원코드 
	   , sum(유지율26_응당_모집고 ) as 유지율26_응당_모집고
       , sum(유지율26_응당_유지고 )	as 유지율26_응당_유지고
	   , case when sum(유지율26_응당_모집고 ) = 0 then 0 else ROUND(((SUM(유지율26_응당_유지고) / 1000) / (SUM(유지율26_응당_모집고) / 1000)) * 100, 1, 1) end as 유지율26응당
       , sum(유지율213_확정_모집고)	as 유지율213_확정_모집고
       , sum(유지율213_확정_유지고)	as 유지율213_확정_유지고
	   , case when sum(유지율213_확정_모집고 ) = 0 then 0 else ROUND(((SUM(유지율213_확정_유지고) / 1000) / (SUM(유지율213_확정_모집고) / 1000)) * 100, 1, 1) end as 유지율213확정
       , sum(유지율_225_IQA_모집고) as 유지율_225_IQA_모집고
       , sum(유지율_225_IQA_유지고) as 유지율_225_IQA_유지고
	   , case when sum(유지율_225_IQA_모집고 ) = 0 then 0 else ROUND(((SUM(유지율_225_IQA_유지고) / 1000) / (SUM(유지율_225_IQA_모집고) / 1000)) * 100, 1, 1) end as 유지율225IQA
       , sum(유지율_213응당_모집고)	as 유지율_213응당_모집고
       , sum(유지율_213응당_유지고)	as 유지율_213응당_유지고
	   , case when sum(유지율_213응당_모집고 ) = 0 then 0 else ROUND(((SUM(유지율_213응당_유지고) / 1000) / (SUM(유지율_213응당_모집고) / 1000)) * 100, 1, 1) end as 유지율213응당
       , sum(유지율_13확정_모집고 )	as 유지율_13확정_모집고
       , sum(유지율_13확정_유지고 )	as 유지율_13확정_유지고
	   , case when sum(유지율_13확정_모집고 ) = 0 then 0 else ROUND(((SUM(유지율_13확정_유지고) / 1000) / (SUM(유지율_13확정_모집고) / 1000)) * 100, 1, 1) end as 유지율13확정
       , sum(유지율_25확정_모집고 )	as 유지율_25확정_모집고
       , sum(유지율_25확정_유지고 )	as 유지율_25확정_유지고
	   , case when sum(유지율_25확정_모집고 ) = 0 then 0 else ROUND(((SUM(유지율_25확정_유지고) / 1000) / (SUM(유지율_25확정_모집고) / 1000)) * 100, 1, 1) end as 유지율25확정
	   into #tmp_유지율_사원별평균  -- drop table #tmp_유지율_사원별평균
	   from #tmp_유지율결과
	    --where 사원코드 ='000020'
	   group by 본부, 지점, 사원코드  
		
	   update a
	   set    유지율_2_6응당         = b.유지율26응당
	         ,유지율_2_6응당_유지    = b.유지율26_응당_유지고
			 ,유지율_2_6응당_모집    = b.유지율26_응당_모집고	    
	         ,유지율_2_13확정		 = b.유지율213확정
			 ,유지율_2_13확정_유지   = b.유지율213_확정_유지고
			 ,유지율_2_13확정_모집   = b.유지율213_확정_모집고
			 ,유지율_2_25IQA         = b.유지율225IQA
			 ,유지율_2_25IQA_유지    = b.유지율_225_IQA_유지고
			 ,유지율_2_25IQA_모집    = b.유지율_225_IQA_모집고
			 ,유지율_2_13응당        = b.유지율213응당
			 ,유지율_2_13응당_유지   = b.유지율_213응당_유지고
			 ,유지율_2_13응당_모집   = b.유지율_213응당_모집고
			 ,유지율_13확정          = b.유지율13확정
			 ,유지율_13확정_유지     = b.유지율_13확정_유지고
			 ,유지율_13확정_모집     = b.유지율_13확정_모집고
			 ,유지율_25확정          = b.유지율25확정
			 ,유지율_25확정_유지     = b.유지율_25확정_유지고
			 ,유지율_25확정_모집     = b.유지율_25확정_모집고
	    from #tmp_업적현황_마스터 a
		 inner join #tmp_유지율_사원별평균 b on a.사원코드 = b.사원코드 

		-- 유지율 결과 사원별,기간별 반영...
	   delete SY_DashBoard_일일집계_유지율 where 집계일자 = @집계일자

	   insert into SY_DashBoard_일일집계_유지율
	   select *  from #tmp_유지율결과


	   -- 지점별, 6개월 평균
	   delete SY_DashBoard_일일집계_유지율_지점 where 집계일자 = @집계일자

	   insert into  SY_DashBoard_일일집계_유지율_지점
	   select @집계일자, 지점 , 기준년월 
	   , sum(유지율26_응당_모집고 ) as 유지율26_응당_모집고
       , sum(유지율26_응당_유지고 )	as 유지율26_응당_유지고
	   , case when sum(유지율26_응당_모집고 ) = 0 then 0 else ROUND(((SUM(유지율26_응당_유지고) / 1000) / (SUM(유지율26_응당_모집고) / 1000)) * 100, 1, 1) end as 유지율26응당
       , sum(유지율213_확정_모집고)	as 유지율213_확정_모집고
       , sum(유지율213_확정_유지고)	as 유지율213_확정_유지고
	   , case when sum(유지율213_확정_모집고 ) = 0 then 0 else ROUND(((SUM(유지율213_확정_유지고) / 1000) / (SUM(유지율213_확정_모집고) / 1000)) * 100, 1, 1) end as 유지율213확정
       , sum(유지율_225_IQA_모집고) as 유지율_225_IQA_모집고
       , sum(유지율_225_IQA_유지고) as 유지율_225_IQA_유지고
	   , case when sum(유지율_225_IQA_모집고 ) = 0 then 0 else ROUND(((SUM(유지율_225_IQA_유지고) / 1000) / (SUM(유지율_225_IQA_모집고) / 1000)) * 100, 1, 1) end as 유지율225IQA
       , sum(유지율_213응당_모집고)	as 유지율_213응당_모집고
       , sum(유지율_213응당_유지고)	as 유지율_213응당_유지고
	   , case when sum(유지율_213응당_모집고 ) = 0 then 0 else ROUND(((SUM(유지율_213응당_유지고) / 1000) / (SUM(유지율_213응당_모집고) / 1000)) * 100, 1, 1) end as 유지율213응당
       , sum(유지율_13확정_모집고 )	as 유지율_13확정_모집고
       , sum(유지율_13확정_유지고 )	as 유지율_13확정_유지고
	   , case when sum(유지율_13확정_모집고 ) = 0 then 0 else ROUND(((SUM(유지율_13확정_유지고) / 1000) / (SUM(유지율_13확정_모집고) / 1000)) * 100, 1, 1) end as 유지율13확정
       , sum(유지율_25확정_모집고 )	as 유지율_25확정_모집고
       , sum(유지율_25확정_유지고 )	as 유지율_25확정_유지고
	   , case when sum(유지율_25확정_모집고 ) = 0 then 0 else ROUND(((SUM(유지율_25확정_유지고) / 1000) / (SUM(유지율_25확정_모집고) / 1000)) * 100, 1, 1) end as 유지율25확정 
	   from #tmp_유지율결과
	   --where 지점 ='0000000688'
	   group by   지점  , 기준년월 
		 


     --  select * from SY_DashBoard_일일집계_유지율


 /*
	create table SY_DashBoard_일일집계_유지율(
	   집계일자                 varchar(8) not null,
	   본부코드                 varchar(10) not null,
	   지점코드                 varchar(10) not null,
	   사원코드                 varchar(10) not null,
	   기준년월                 varchar(6)  null, 
	   유지율26_응당_모집고		numeric(18,0) default 0,
	   유지율26_응당_유지고		numeric(18,0) default 0,
	   유지율26응당             numeric(4,1) default 0, 
	   유지율213_확정_모집고	numeric(18,0) default 0,
	   유지율213_확정_유지고	numeric(18,0) default 0,
	   유지율213확정            numeric(4,1) default 0,  
	   유지율_225_IQA_모집고	numeric(18,0) default 0,
	   유지율_225_IQA_유지고	numeric(18,0) default 0,
	   유지율_225IQA            numeric(4,1) default 0,  
	   유지율_213응당_모집고	numeric(18,0) default 0,
	   유지율_213응당_유지고	numeric(18,0) default 0,
	   유지율_213응당           numeric(4,1) default 0,   
	   유지율_13확정_모집고		numeric(18,0) default 0,
	   유지율_13확정_유지고		numeric(18,0) default 0,
	   유지율_13확정            numeric(4,1) default 0,  
	   유지율_25확정_모집고		numeric(18,0) default 0,
	   유지율_25확정_유지고		numeric(18,0) default 0,
	   유지율_25확정            numeric(4,1) default 0
	   ) 
  */
--///////////// 최종결과 FP ////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	   	
	-- FP 기준 결과 반영....  FP용 
	  delete from SY_DashBoard_일일집계_FP where 집계일자 = @집계일자
	  insert into SY_DashBoard_일일집계_FP(
	     집계일자, 사원코드, 직책, 직급, 위촉일자, 해촉일자,위촉차월, 직상점포코드, 재적대상여부, 가동재적여부, 본부, 본부명, 지점, 지점명, 팀, 팀명
		 , 건수, MC, MIP
		 , 건수1, MC1, MIP1
		 , 건수2, MC2, MIP2
		 , 건수3, MC3, MIP3
		 , 건수4, MC4, MIP4
		 , 건수5, MC5, MIP5
		 , 건수6, MC6, MIP6 
		 , AvgCase, AvgMC, AvgMIP
		 , 유지율_2_6응당,  유지율_2_6응당_유지,  유지율_2_6응당_모집
		 , 유지율_2_13확정, 유지율_2_13확정_유지, 유지율_2_13확정_모집
		 , 유지율_2_25IQA, 유지율_2_25IQA_유지,   유지율_2_25IQA_모집
		 , 유지율_2_13응당, 유지율_2_13응당_유지, 유지율_2_13응당_모집
		 , 유지율_13확정  , 유지율_13확정_유지,   유지율_13확정_모집
		 , 유지율_25확정  , 유지율_25확정_유지  , 유지율_25확정_모집
         , MMC_Point, 달성율_Point, MMC_유지율 , 잔여_MMC)

      select @집계일자, a.사원코드, b.직책코드_new, b.직급코드_new, a.위촉일자, a.해촉일자, a.위촉차월, b.직상점포코드 
	         , case when a.재적대상여부='Y' then 1 else 0 end
			 , case when a.가동재적여부='Y' then 1 else 0 end
	         , b.본부, b.본부명, b.지점, b.지점명, b.팀, b.팀명
			 , a.건수, a.MC, a.MIP
			 , a.건수1, a.MC1, a.MIP1
			 , a.건수2, a.MC2, a.MIP2
			 , a.건수3, a.MC3, a.MIP3
			 , a.건수4, a.MC4, a.MIP4
			 , a.건수5, a.MC5, a.MIP5
			 , a.건수6, a.MC6, a.MIP6 
			 , a.월평균_건수 
			 , a.월평균_MC
			 , a.월평균_MIP 
			 , 유지율_2_6응당 , 유지율_2_6응당_유지, 유지율_2_6응당_모집
			 , 유지율_2_13확정, 유지율_2_13확정_유지, 유지율_2_13확정_모집
			 , 유지율_2_25IQA,  유지율_2_25IQA_유지,  유지율_2_25IQA_모집
			 , 유지율_2_13응당 , 유지율_2_13응당_유지, 유지율_2_13응당_모집
			 , 유지율_13확정   , 유지율_13확정_유지,   유지율_13확정_모집
			 , 유지율_25확정   , 유지율_25확정_유지  , 유지율_25확정_모집
			 , MMC_Point, 달성율_Point, MMC_유지율, 잔여_MMC
	    from  #tmp_업적현황_마스터 a
	     inner join 사원마스터v b on a.사원코드 = b.사원코드 




   --/// 메인페이지, 사원 당월 기본현황 조회... 

	   select su.사원코드,  a.보험사코드, case when left(a.보험사코드,4) = 'ISR1' then 'L' else 'N' end as 생손보구분,납입방법 -- 월납P as MIP, MC_1차년도 as MC
	     , (1 * (su.공유율 / 100.0)) 건수
	     , FLOOR((월납P  * (su.공유율 / 100.0)))   as MIP
		 , FLOOR((MC_1차년도  * (su.공유율 / 100.0))) as MC 

	     into #tmp_신계약_당월   -- drop table #tmp_신계약_당월
	     from 신계약마스터 a(nolock)
		  inner join 수수료공유자 su(nolock) on a.보험사코드 = su.보험사코드 and a.증권번호 = su.증권번호 
		  --inner join SY_HRCODE b(nolock) on a.보험사코드 = b.cd_code and b.CL_CODE = 'IS01' -- and b.STR_RELATION2 = 'L' -- 생보만
		 where left(계약일자,6) = left(@집계일자,6)
		   and 접수상태 = '접수'
		     
		select  사원코드, 
		        sum(case when 보험사코드 ='ISR112' then 건수 else 0 end)   as 당월_met_건수, 
				sum(case when 보험사코드 ='ISR112' then MC else 0 end)  as 당월_met_MC,
				sum(case when 보험사코드 ='ISR112' then MIP else 0 end) as 당월_met_MIP,

		        sum(case when (생손보구분 = 'L' and 보험사코드 not in ('ISR112')) then 건수 else 0 end)   당월_타생보_건수,
				sum(case when (생손보구분 = 'L' and 보험사코드 not in ('ISR112')) then MC else 0 end)  당월_타생보_MC,
				sum(case when (생손보구분 = 'L' and 보험사코드 not in ('ISR112')) then MIP else 0 end) 당월_타생보_MIP,

				sum(case when (생손보구분 = 'N') then 건수 else 0 end)   당월_타손보_건수,
				sum(case when (생손보구분 = 'N') then MC else 0 end)  당월_타손보_MC,
				sum(case when (생손보구분 = 'N') then MIP else 0 end) 당월_타손보_MIP	
	  	   into #tmp_신계약_당월_결과			 
		   from #tmp_신계약_당월
		 group by 사원코드 

		 update a 
		    set   당월_met_건수    = b.당월_met_건수
				, 당월_met_mc      = b.당월_met_mc
				, 당월_met_mip     = b.당월_met_mip
				, 당월_타생보_건수 = b.당월_타생보_건수
				, 당월_타생보_mc   = b.당월_타생보_mc
				, 당월_타생보_mip  = b.당월_타생보_mip
				, 당월_타손보_건수 = b.당월_타손보_건수
				, 당월_타손보_mc   = b.당월_타손보_mc
				, 당월_타손보_mip  = b.당월_타손보_mip
		   from SY_DashBoard_일일집계_FP a
		   inner join #tmp_신계약_당월_결과 b on a.사원코드 = b.사원코드 
        where a.집계일자 = @집계일자

 --@@@@@@ 지점 레벨 집계시작... /////////////////////////////////////////////////////////////////////////////////////////
    /*
	 select a.*
	  from #tmp_업적현황_마스터 a
	   inner join 사원마스터v b on a.사원코드 = b.사원코드 
  
  */ 
  /*
   update a set 점포코드 = b.점포코드
    from tmp_점포목표 a
   inner join 점포마스터 b on a.점포명+'지점' = b.점포명 and b.점포분류 = '05'
	where a.점포구분 = '지점'

	
   update a set   점포코드 = b.점포코드
    from tmp_점포목표 a
   inner join 점포마스터 b on a.점포명+'본부' = b.점포명 and b.점포분류 = '02'
	where a.점포구분 = '본부'
	
	select * from tmp_점포목표 where 점포코드 is null  and 점포구분 <> '신규'

  insert into SY_점포KPI(목표년도, 점포코드, 점포구분, 재적_6월말,재적_12월말,생보가동률,생보인당MIP,생보인당MC,생보인당건수,응당_213회,확정_13회,확정_25회)
  select '2019', 점포코드, case when 점포구분 ='본부' then '02' else '05' end as 점포구분 
         ,재적_6월말 , 재적_12월말 , replace(생보가동율,'%',''), 생보인당MIP, 생보인당MC 
		 ,생보인당건수, replace(응당_213회,'%',''), replace(확정_13회,'%',''), replace(확정_25회,'%','') 
   from tmp_점포목표
    where 점포코드 is not null


  create table SY_점포KPI(
   목표년도         varchar(4) not null,   
   점포코드         varchar(10) not null,
   점포구분         varchar(2) not null,
   재적_6월말       int default 0,
   재적_12월말      int default 0,
   생보가동률       numeric(5,1) default 0, 
   생보인당MIP      numeric(18,0) default 0, 
   생보인당MC       numeric(18,0) default 0,
   생보인당건수     numeric(5,1) default 0,
   응당_213회       numeric(5,1) default 0,
   확정_13회        numeric(5,1) default 0,
   확정_25회        numeric(5,1) default 0,
   
   등록사원코드     varchar(10) not null default 'admin',
   등록일자         datetime default getdate(),
   수정사원코드     varchar(10) null,
   수정일자         datetime null,
   primary key ( 목표년도, 점포코드 )
  ) 

  -- 본부,지점레벨
    drop table SY_DashBoard_일일집계_본부지점

	create table SY_DashBoard_일일집계_본부지점(
    집계일자          varchar(8)   not null,
	본부              varchar(10)  not null,
    지점              varchar(10)  not null,
	지점명            varchar(100) null, 

	재적            int default 0,
	위촉            int default 0,
	해촉            int default 0,

	재적BP대비_6월    numeric(4,1) default 0,
	재적BP대비_12월   numeric(4,1) default 0,

	가동율            numeric(4,1) default 0,
	가동율_멘토       numeric(4,1) default 0,
	가동율_독립       numeric(4,1) default 0,
	가동율_멘티       numeric(4,1) default 0,
	가동율_일반       numeric(4,1) default 0,

	총건수            int default 0,
	인당건수          numeric(4,1) default 0,
	인당건수_멘토     numeric(4,1) default 0,
	인당건수_독립	  numeric(4,1) default 0,
	인당건수_멘티	  numeric(4,1) default 0,
	인당건수_일반	  numeric(4,1) default 0,
	
	총MIP             numeric(18,0) default 0,
	인당MIP           numeric(18,1) default 0,  
	인당MIP_멘토      numeric(18,1) default 0,
	인당MIP_독립	  numeric(18,1) default 0,
	인당MIP_멘티	  numeric(18,1) default 0,
	인당MIP_일반	  numeric(18,1) default 0,

	유지율_2_13응당        numeric(4,1) default 0,   
    유지율_2_13응당_유지   numeric(18,0) default 0,
    유지율_2_13응당_모집   numeric(18,0) default 0,
    
    유지율_13확정         numeric(4,1) default 0,
    유지율_13확정_유지    numeric(18,0) default 0,
    유지율_13확정_모집    numeric(18,0) default 0,
     
    유지율_25확정        numeric(4,1) default 0,
    유지율_25확정_유지   numeric(18,0) default 0,
    유지율_25확정_모집   numeric(18,0) default 0,
	
	순서              numeric(18,0) default 0, 
	등록일자          datetime default getdate(),
	primary key(집계일자, 본부, 지점)
	)
  */
  /*
  select * from SY_점포KPI

  select * from SY_DashBoard_일일집계_본부지점
  
  select * from SY_DashBoard_일일집계_FP
  */
  -- 0. 전체 통계
  
  delete SY_DashBoard_일일집계_본부지점 where 집계일자 = @집계일자

  insert into SY_DashBoard_일일집계_본부지점( 집계일자, 본부, 지점, 지점명,순서, 재적, 위촉, 해촉, 재적BP대비_6월, 재적BP대비_12월
                                             , 가동율, 총건수, 인당건수, 총MIP, 인당MIP
											 , 유지율_2_13응당 ,유지율_2_13응당_유지, 유지율_2_13응당_모집
											 , 유지율_13확정   ,유지율_13확정_유지  , 유지율_13확정_모집
											 , 유지율_25확정   ,유지율_25확정_유지  , 유지율_25확정_모집)

   select @집계일자 집계일자, a.본부, a.지점, 지점명,b.순서3, sum(재적대상여부) 재적 --, sum(가동재적여부) 가동대상자
	       , sum(case when left(위촉일자,6) = left(@집계일자,6) then 1 else 0 end) as 당월위촉자
		   , sum(case when left(해촉일자,6) = left(@집계일자,6) then 1 else 0 end) as 당월해촉자
		   , 0 as BP대비재적_6개월
		   , 0 as BP대비재적_12개월
		   , case when max(가동재적여부) = 0 then 0 else isnull(convert(numeric(5,1),( sum(case when 건수 >= 1.0 then 1 else 0 end)*100.) / sum(가동재적여부)),0) end 가동율 
		   , sum(건수) 총건수
		   , case when max(가동재적여부) = 0 then 0 else isnull(convert(numeric(5,1),(sum(건수)*1.) / sum(가동재적여부)),0) end 인당건수
		   , sum(MIP) 총MIP
		   , case when max(가동재적여부) = 0 then 0 else isnull(convert(numeric(18,0),( sum(MIP)) / sum(가동재적여부)),0) end 인당MIP 
		   , case when sum(유지율_2_13응당_모집) = 0 then 0 else ROUND(((SUM(유지율_2_13응당_유지) / 1000) / (SUM(유지율_2_13응당_모집) / 1000)) * 100, 1, 1) end 유지율_213_응당  
		   , sum(유지율_2_13응당_유지), sum(유지율_2_13응당_모집)
		   , case when sum(유지율_13확정_모집) = 0 then 0 else ROUND(((SUM(유지율_13확정_유지) / 1000) / (SUM(유지율_13확정_모집) / 1000)) * 100, 1, 1) end 유지율_13확정  
		   , sum(유지율_13확정_유지), sum(유지율_13확정_모집)
		   , case when sum(유지율_25확정_모집) = 0 then 0 else ROUND(((SUM(유지율_25확정_유지) / 1000) / (SUM(유지율_25확정_모집) / 1000)) * 100, 1, 1) end 유지율_25확정  
		   , sum(유지율_25확정_유지), sum(유지율_25확정_모집)
		    
	-- into #tmp_본부지점
     from SY_DashBoard_일일집계_FP a(nolock)
	 inner join 점포마스터 b on a.지점 = b.점포코드 and b.사용여부 ='T'
	 where 집계일자 = @집계일자
	   and not (isnull(a.본부,'') = '' or isnull(a.지점,'') = '')
	   and a.본부 <> '0000000180'
    group by a.본부, a.지점, 지점명,b.순서3
	order by b.순서3

   select 본부, 지점, 직책
          , sum(case when 건수 >= 1.0 then 1 else 0 end) 가동건수
		  , sum(가동재적여부) 가동재적
		  , sum(건수) 총건수 
          , sum(MIP)  총MIP
	 into #tmp_직책별  -- drop table #tmp_직책별
     from SY_DashBoard_일일집계_FP 
	 where 직책 in ('00023','00032','00025','00027')
	   and 집계일자 = @집계일자
	 group by 본부, 지점, 직책

	 select 본부, 지점, 직책
	        , case when sum(가동재적) = 0 then 0 else convert(numeric(5,1),sum((가동건수 * 100.)) / sum(가동재적)) end 가동율_직책
	        , case when sum(가동재적) = 0 then 0 else convert(numeric(5,1),sum((총건수 * 1.))  / sum(가동재적)) end 인당건수_직책
			, case when sum(가동재적) = 0 then 0 else convert(numeric(18,1), sum((총MIP*1.))   / sum(가동재적)) end 인당MIP_직책
	  into #tmp_직책별결과
	  from #tmp_직책별
     group by 본부, 지점, 직책

	-- select * from #tmp_직책별결과
  
     -- 6월 재적 BP대비, 12월 재적 BP대비
	  update a
	    /*set  재적BP대비_6월 =  convert(numeric(5,1),(재적*100. /  -- 재적_6월말)) => 당월기준으로 변경.
		                     isnull((  case substring(@집계일자,5,2)    
							                                     when '01' then  case when isnull(b.재적_1월,1) =0 then 1 else isnull(b.재적_1월,1) end 
		    													 when '02' then  case when isnull(b.재적_1월,1) =0 then 1 else isnull(b.재적_1월,1) end
		    													 when '03' then  case when isnull(b.재적_2월,1) =0 then 1 else isnull(b.재적_2월,1) end
		    													 when '04' then  case when isnull(b.재적_3월,1) =0 then 1 else isnull(b.재적_3월,1) end
		    													 when '05' then  case when isnull(b.재적_4월,1) =0 then 1 else isnull(b.재적_4월,1) end
		    													 when '06' then  case when isnull(b.재적_5월,1) =0 then 1 else isnull(b.재적_5월,1) end
		    													 when '07' then  case when isnull(b.재적_6월,1) =0 then 1 else isnull(b.재적_6월,1) end
		    													 when '08' then  case when isnull(b.재적_7월,1) =0 then 1 else isnull(b.재적_7월,1) end
		    													 when '09' then  case when isnull(b.재적_8월,1) =0 then 1 else isnull(b.재적_8월,1) end
		    													 when '10' then  case when isnull(b.재적_9월,1) =0 then 1 else isnull(b.재적_9월,1) end
		    													 when '11' then  case when isnull(b.재적_10월,1)=0 then 1 else isnull(b.재적_10월,1) end
		    													 when '12' then  case when isnull(b.재적_11월,1)=0 then 1 else isnull(b.재적_11월,1) end
		    							else 1 end ),1)
									)
								)
		    
		  , 재적BP대비_12월 = convert(numeric(5,1),(재적*100. / 재적_12월말)) 
		  */
		   set 재적BP대비_6월 = -- 전월대비로 변경 
		                   convert(varchar,(재적 - 
								case substring(@집계일자,5,2)    when '01' then  b.재적_1월 
		    													 when '02' then  b.재적_1월
		    													 when '03' then  b.재적_2월
		    													 when '04' then  b.재적_3월
		    													 when '05' then  b.재적_4월
		    													 when '06' then  b.재적_5월
		    													 when '07' then  b.재적_6월
		    													 when '08' then  b.재적_7월
		    													 when '09' then  b.재적_8월
		    													 when '10' then  b.재적_9월
		    													 when '11' then  b.재적_10월
		    													 when '12' then  b.재적_11월
		    							else 0 end
			          ) ) 

		  , 재적BP대비_12월 =  convert(varchar,(재적 - b.재적_12월))
		  , 재적BP대비_당월 = 		  
		      convert(varchar,(재적 - 
								case substring(@집계일자,5,2)    when '01' then  b.재적_1월 
		    													 when '02' then  b.재적_2월
		    													 when '03' then  b.재적_3월
		    													 when '04' then  b.재적_4월
		    													 when '05' then  b.재적_5월
		    													 when '06' then  b.재적_6월
		    													 when '07' then  b.재적_7월
		    													 when '08' then  b.재적_8월
		    													 when '09' then  b.재적_9월
		    													 when '10' then  b.재적_10월
		    													 when '11' then  b.재적_11월
		    													 when '12' then  b.재적_12월
		    							else 0 end
			)) 
	   from SY_DashBoard_일일집계_본부지점 a
	   inner join SY_점포KPI b on a.지점 = b.점포코드 and b.목표년도 = left(a.집계일자,4)
     where a.집계일자 =  @집계일자


      -- 직책별 처리 ------------------
	    update a 
	    set   가동율_멘토   =  b.가동율_직책 
		    , 인당건수_멘토 =  b.인당건수_직책
			, 인당MIP_멘토  = b.인당MIP_직책
	  from SY_DashBoard_일일집계_본부지점 a
	   inner join #tmp_직책별결과 b on a.본부 = b.본부 and a.지점 = b.지점 
     where a.집계일자 = @집계일자
	   and b.직책 = '00023'

	    update a 
	    set   가동율_독립 =   가동율_직책 
		    , 인당건수_독립 =  b.인당건수_직책
			, 인당MIP_독립  = b.인당MIP_직책  
	  from SY_DashBoard_일일집계_본부지점 a
	   inner join #tmp_직책별결과 b on a.본부 = b.본부 and a.지점 = b.지점 
     where a.집계일자 = @집계일자
	   and b.직책 = '00032'

	    update a 
	    set   가동율_멘티 =  가동율_직책 
		    , 인당건수_멘티 =  b.인당건수_직책
			, 인당MIP_멘티  = b.인당MIP_직책  
	  from SY_DashBoard_일일집계_본부지점 a
	   inner join #tmp_직책별결과 b on a.본부 = b.본부 and a.지점 = b.지점 
     where a.집계일자 = @집계일자
	   and b.직책 = '00025'

	   update a 
	    set   가동율_일반 =  가동율_직책  
			  , 인당건수_일반 =  b.인당건수_직책
			  , 인당MIP_일반  = b.인당MIP_직책
	  from SY_DashBoard_일일집계_본부지점 a
	   inner join #tmp_직책별결과 b on a.본부 = b.본부 and a.지점 = b.지점 
     where a.집계일자 = @집계일자
	   and b.직책 = '00027'
    --------------------------------------------------------------
	-- 2. 년간 재적 추이..
	/*
	  drop table SY_DashBoard_직책별월별재직
	 create table SY_DashBoard_직책별월별재직(
	     집계일자 varchar(8) not null,
		 지점     varchar(10) not null,
		 직책     varchar(10) not null,
		 월도     varchar(10) not null,
		 월구분   int ,
		 재적     varchar(10) default '',
		 등록일자  datetime default getdate(),
		 primary key (집계일자,지점,직책,월도)
	 )
	 */
	-- drop table #tmp_직책별월별재직
	 create table #tmp_직책별월별재직(
	    -- 집계일자 varchar(8) not null,
		 지점     varchar(10) not null,
		 직책     varchar(10) not null,
		 월도     varchar(10) not null,
		 월구분   int ,
		 재적     varchar(10) default '',
		 primary key (지점,직책,월도)
	 )
	  
	/*  insert into #tmp_직책별월별재직
	  select distinct 지점 from SY_DashBoard_일일집계_본부지점
	   where 집계일자 = '20190401'
	   */



  declare @점포코드	varchar(10),
          @멘토 varchar(10) = '00023',
		  @독립 varchar(10) = '00032',
		  @멘티 varchar(10) = '00025',
		  @일반 varchar(10) = '00027'
		    
  DECLARE AA CURSOR FOR 


     -- 지점가져오기.
     select distinct 지점 from SY_DashBoard_일일집계_본부지점
	   where 집계일자 = @집계일자


		OPEN AA;
	     		  
		FETCH AA INTO  @점포코드;
	     
		WHILE @@fetch_status <> -1
		BEGIN
		  -- 1. 지점별 월별기본자료 셋팅
		  -- 멘토
		  insert into #tmp_직책별월별재직(지점, 직책, 월도, 월구분)
		  select @점포코드, @멘토, 'Jan',1
		  insert into #tmp_직책별월별재직(지점, 직책, 월도, 월구분)
		  select @점포코드, @멘토, 'Feb',2
		  insert into #tmp_직책별월별재직(지점, 직책, 월도, 월구분)
		  select @점포코드, @멘토, 'Mar',3
		  insert into #tmp_직책별월별재직(지점, 직책, 월도, 월구분)
		  select @점포코드, @멘토, 'Apr',4
		  insert into #tmp_직책별월별재직(지점, 직책, 월도, 월구분)
		  select @점포코드, @멘토, 'May',5
		  insert into #tmp_직책별월별재직(지점, 직책, 월도, 월구분)
		  select @점포코드, @멘토, 'Jun',6
		  insert into #tmp_직책별월별재직(지점, 직책, 월도, 월구분)
		  select @점포코드, @멘토, 'Jul',7
		  insert into #tmp_직책별월별재직(지점, 직책, 월도, 월구분)
		  select @점포코드, @멘토, 'Aug',8
		  insert into #tmp_직책별월별재직(지점, 직책, 월도, 월구분)
		  select @점포코드, @멘토, 'Sep',9
		  insert into #tmp_직책별월별재직(지점, 직책, 월도, 월구분)
		  select @점포코드, @멘토, 'Oct',10
		  insert into #tmp_직책별월별재직(지점, 직책, 월도, 월구분)
		  select @점포코드, @멘토, 'Nov',11
		  insert into #tmp_직책별월별재직(지점, 직책, 월도, 월구분)
		  select @점포코드, @멘토, 'Dec',12
		  -- 독립
		  insert into #tmp_직책별월별재직(지점, 직책, 월도, 월구분)
		  select @점포코드, @독립, 'Jan',1
		  insert into #tmp_직책별월별재직(지점, 직책, 월도, 월구분)
		  select @점포코드, @독립, 'Feb',2
		  insert into #tmp_직책별월별재직(지점, 직책, 월도, 월구분)
		  select @점포코드, @독립, 'Mar',3
		  insert into #tmp_직책별월별재직(지점, 직책, 월도, 월구분)
		  select @점포코드, @독립, 'Apr',4
		  insert into #tmp_직책별월별재직(지점, 직책, 월도, 월구분)
		  select @점포코드, @독립, 'May',5
		  insert into #tmp_직책별월별재직(지점, 직책, 월도, 월구분)
		  select @점포코드, @독립, 'Jun',6
		  insert into #tmp_직책별월별재직(지점, 직책, 월도, 월구분)
		  select @점포코드, @독립, 'Jul',7
		  insert into #tmp_직책별월별재직(지점, 직책, 월도, 월구분)
		  select @점포코드, @독립, 'Aug',8
		  insert into #tmp_직책별월별재직(지점, 직책, 월도, 월구분)
		  select @점포코드, @독립, 'Sep',9
		  insert into #tmp_직책별월별재직(지점, 직책, 월도, 월구분)
		  select @점포코드, @독립, 'Oct',10
		  insert into #tmp_직책별월별재직(지점, 직책, 월도, 월구분)
		  select @점포코드, @독립, 'Nov',11
		  insert into #tmp_직책별월별재직(지점, 직책, 월도, 월구분)
		  select @점포코드, @독립, 'Dec',12
		  -- 멘티
		  insert into #tmp_직책별월별재직(지점, 직책, 월도, 월구분)
		  select @점포코드, @멘티, 'Jan',1
		  insert into #tmp_직책별월별재직(지점, 직책, 월도, 월구분)
		  select @점포코드, @멘티, 'Feb',2
		  insert into #tmp_직책별월별재직(지점, 직책, 월도, 월구분)
		  select @점포코드, @멘티, 'Mar',3
		  insert into #tmp_직책별월별재직(지점, 직책, 월도, 월구분)
		  select @점포코드, @멘티, 'Apr',4
		  insert into #tmp_직책별월별재직(지점, 직책, 월도, 월구분)
		  select @점포코드, @멘티, 'May',5
		  insert into #tmp_직책별월별재직(지점, 직책, 월도, 월구분)
		  select @점포코드, @멘티, 'Jun',6
		  insert into #tmp_직책별월별재직(지점, 직책, 월도, 월구분)
		  select @점포코드, @멘티, 'Jul',7
		  insert into #tmp_직책별월별재직(지점, 직책, 월도, 월구분)
		  select @점포코드, @멘티, 'Aug',8
		  insert into #tmp_직책별월별재직(지점, 직책, 월도, 월구분)
		  select @점포코드, @멘티, 'Sep',9
		  insert into #tmp_직책별월별재직(지점, 직책, 월도, 월구분)
		  select @점포코드, @멘티, 'Oct',10
		  insert into #tmp_직책별월별재직(지점, 직책, 월도, 월구분)
		  select @점포코드, @멘티, 'Nov',11
		  insert into #tmp_직책별월별재직(지점, 직책, 월도, 월구분)
		  select @점포코드, @멘티, 'Dec',12
		  -- 일반
		  insert into #tmp_직책별월별재직(지점, 직책, 월도, 월구분)
		  select @점포코드, @일반, 'Jan',1
		  insert into #tmp_직책별월별재직(지점, 직책, 월도, 월구분)
		  select @점포코드, @일반, 'Feb',2
		  insert into #tmp_직책별월별재직(지점, 직책, 월도, 월구분)
		  select @점포코드, @일반, 'Mar',3
		  insert into #tmp_직책별월별재직(지점, 직책, 월도, 월구분)
		  select @점포코드, @일반, 'Apr',4
		  insert into #tmp_직책별월별재직(지점, 직책, 월도, 월구분)
		  select @점포코드, @일반, 'May',5
		  insert into #tmp_직책별월별재직(지점, 직책, 월도, 월구분)
		  select @점포코드, @일반, 'Jun',6
		  insert into #tmp_직책별월별재직(지점, 직책, 월도, 월구분)
		  select @점포코드, @일반, 'Jul',7
		  insert into #tmp_직책별월별재직(지점, 직책, 월도, 월구분)
		  select @점포코드, @일반, 'Aug',8
		  insert into #tmp_직책별월별재직(지점, 직책, 월도, 월구분)
		  select @점포코드, @일반, 'Sep',9
		  insert into #tmp_직책별월별재직(지점, 직책, 월도, 월구분)
		  select @점포코드, @일반, 'Oct',10
		  insert into #tmp_직책별월별재직(지점, 직책, 월도, 월구분)
		  select @점포코드, @일반, 'Nov',11
		  insert into #tmp_직책별월별재직(지점, 직책, 월도, 월구분)
		  select @점포코드, @일반, 'Dec' ,12
	 
 	  FETCH AA INTO  @점포코드;
	     
   END
	    
   CLOSE AA;
   DEALLOCATE AA;  	   

   --  select * from #tmp_직책별월별재직 order by 지점, 직책, 월구분 

	  -- 1월
  if (substring(@집계일자,5,2)) >= '01'
	 update a set 재적 = isnull(m.위촉자수 ,0)
	  from #tmp_직책별월별재직 a
	  inner join ( 
	  select a.지점, a.직책코드, count(*) 위촉자수 --사원코드, 시작년월, 종료년월,직책코드, 직책위임월 
	    from 사원점포변경이력 a
		 inner join 사원마스터 b on a.사원코드 = b.사원코드 and ( isnull(b.해촉일자,'') ='' or left(b.해촉일자,6) > left(@집계일자,4)+'01' )
		        and  사원구분 = '001'  and 재직구분 not in ('003','004') 
	    where  a.직책코드 in ('00023','00032','00025','00027')
          and left(@집계일자,4)+'01' between 시작년월 and 종료년월   
		 group by a.지점, a.직책코드 
		 ) m on a.지점 = m.지점 and a.직책 = m.직책코드 and 월구분 = 1

     -- 2월
  if (substring(@집계일자,5,2)) >= '02'
	 update a set 재적 = isnull(m.위촉자수 ,0)
	  from #tmp_직책별월별재직 a
	  inner join ( 
	  select a.지점, a.직책코드, count(*) 위촉자수 --사원코드, 시작년월, 종료년월,직책코드, 직책위임월 
	    from 사원점포변경이력 a
		 inner join 사원마스터 b on a.사원코드 = b.사원코드 and ( isnull(b.해촉일자,'') ='' or left(b.해촉일자,6) > left(@집계일자,4)+'02' )
		        and  사원구분 = '001'  and 재직구분 not in ('003','004') 
	    where  a.직책코드 in ('00023','00032','00025','00027')
          and left(@집계일자,4)+'02' between 시작년월 and 종료년월    
		 group by a.지점, a.직책코드 
		 ) m on a.지점 = m.지점 and a.직책 = m.직책코드 and 월구분 = 2

	 -- 3월
  if (substring(@집계일자,5,2)) >= '03'
	 update a set 재적 = isnull(m.위촉자수 ,0)
	  from #tmp_직책별월별재직 a
	  inner join ( 
	  select a.지점, a.직책코드, count(*) 위촉자수 
	    from 사원점포변경이력 a
		 inner join 사원마스터 b on a.사원코드 = b.사원코드 and ( isnull(b.해촉일자,'') ='' or left(b.해촉일자,6) > left(@집계일자,4)+'03' )
		        and  사원구분 = '001'  and 재직구분 not in ('003','004') 
	    where  a.직책코드 in ('00023','00032','00025','00027')
          and left(@집계일자,4)+'03' between 시작년월 and 종료년월   
		 group by a.지점, a.직책코드 
		 ) m on a.지점 = m.지점 and a.직책 = m.직책코드 and 월구분 = 3

     -- 4월
   if (substring(@집계일자,5,2)) >= '04'
	 update a set 재적 = isnull(m.위촉자수 ,0)
	  from #tmp_직책별월별재직 a
	  inner join ( 
	  select a.지점, a.직책코드, count(*) 위촉자수 --사원코드, 시작년월, 종료년월,직책코드, 직책위임월 
	    from 사원점포변경이력 a
		 inner join 사원마스터 b on a.사원코드 = b.사원코드 and ( isnull(b.해촉일자,'') ='' or left(b.해촉일자,6) >left(@집계일자,4)+'04' )
		        and  사원구분 = '001'  and 재직구분 not in ('003','004') 
	    where  a.직책코드 in ('00023','00032','00025','00027')
          and left(@집계일자,4)+'04' between 시작년월 and 종료년월  
		 group by a.지점, a.직책코드 
		 ) m on a.지점 = m.지점 and a.직책 = m.직책코드 and 월구분 = 4
		  
       -- 5월
    if (substring(@집계일자,5,2)) >= '05'
	 update a set 재적 = isnull(m.위촉자수 ,0)
	  from #tmp_직책별월별재직 a
	  inner join ( 
	  select a.지점, a.직책코드, count(*) 위촉자수 --사원코드, 시작년월, 종료년월,직책코드, 직책위임월 
	    from 사원점포변경이력 a
		 inner join 사원마스터 b on a.사원코드 = b.사원코드 and ( isnull(b.해촉일자,'') ='' or left(b.해촉일자,6) > left(@집계일자,4)+'05' )
		        and  사원구분 = '001'  and 재직구분 not in ('003','004') 
	    where  a.직책코드 in ('00023','00032','00025','00027')
          and left(@집계일자,4)+'05' between 시작년월 and 종료년월    
		 group by a.지점, a.직책코드 
		 ) m on a.지점 = m.지점 and a.직책 = m.직책코드 and 월구분 = 5

     -- 6월
  if (substring(@집계일자,5,2)) >= '06'
	 update a set 재적 = isnull(m.위촉자수 ,0)
	  from #tmp_직책별월별재직 a
	  inner join ( 
	  select a.지점, a.직책코드, count(*) 위촉자수 
	    from 사원점포변경이력 a
		 inner join 사원마스터 b on a.사원코드 = b.사원코드 and ( isnull(b.해촉일자,'') ='' or left(b.해촉일자,6) > left(@집계일자,4)+'06' )
		        and  사원구분 = '001'  and 재직구분 not in ('003','004') 
	    where  a.직책코드 in ('00023','00032','00025','00027')
          and left(@집계일자,4)+'06' between 시작년월 and 종료년월    
		 group by a.지점, a.직책코드 
		 ) m on a.지점 = m.지점 and a.직책 = m.직책코드 and 월구분 = 6

	 -- 7월
   if (substring(@집계일자,5,2)) >= '07'
	 update a set 재적 = isnull(m.위촉자수 ,0)
	  from #tmp_직책별월별재직 a
	  inner join ( 
	  select a.지점, a.직책코드, count(*) 위촉자수 
	    from 사원점포변경이력 a
		 inner join 사원마스터 b on a.사원코드 = b.사원코드 and ( isnull(b.해촉일자,'') ='' or left(b.해촉일자,6) > left(@집계일자,4)+'07' )
		        and  사원구분 = '001'  and 재직구분 not in ('003','004') 
	    where  a.직책코드 in ('00023','00032','00025','00027')
          and left(@집계일자,4)+'07' between 시작년월 and 종료년월    
		 group by a.지점, a.직책코드 
		 ) m on a.지점 = m.지점 and a.직책 = m.직책코드 and 월구분 = 7

     -- 8월
   if (substring(@집계일자,5,2)) >= '08'
	 update a set 재적 = isnull(m.위촉자수 ,0)
	  from #tmp_직책별월별재직 a
	  inner join ( 
	  select a.지점, a.직책코드, count(*) 위촉자수 --사원코드, 시작년월, 종료년월,직책코드, 직책위임월 
	    from 사원점포변경이력 a
		 inner join 사원마스터 b on a.사원코드 = b.사원코드 and ( isnull(b.해촉일자,'') ='' or left(b.해촉일자,6) > left(@집계일자,4)+'08' )
		        and  사원구분 = '001'  and 재직구분 not in ('003','004') 
	    where  a.직책코드 in ('00023','00032','00025','00027')
          and left(@집계일자,4)+'08' between 시작년월 and 종료년월    
		 group by a.지점, a.직책코드 
		 ) m on a.지점 = m.지점 and a.직책 = m.직책코드 and 월구분 = 8

      -- 9월
	if (substring(@집계일자,5,2)) >= '09'
	 update a set 재적 = isnull(m.위촉자수 ,0)
	  from #tmp_직책별월별재직 a
	  inner join ( 
	  select a.지점, a.직책코드, count(*) 위촉자수 
	    from 사원점포변경이력 a
		 inner join 사원마스터 b on a.사원코드 = b.사원코드 and ( isnull(b.해촉일자,'') ='' or left(b.해촉일자,6) >left(@집계일자,4)+'09' )
		        and  사원구분 = '001'  and 재직구분 not in ('003','004') 
	    where  a.직책코드 in ('00023','00032','00025','00027')
          and left(@집계일자,4)+'09' between 시작년월 and 종료년월   
		 group by a.지점, a.직책코드 
		 ) m on a.지점 = m.지점 and a.직책 = m.직책코드 and 월구분 = 9

     -- 10월
	if (substring(@집계일자,5,2)) >= '10'
	 update a set 재적 = isnull(m.위촉자수 ,0)
	  from #tmp_직책별월별재직 a
	  inner join ( 
	  select a.지점, a.직책코드, count(*) 위촉자수 --사원코드, 시작년월, 종료년월,직책코드, 직책위임월 
	    from 사원점포변경이력 a
		 inner join 사원마스터 b on a.사원코드 = b.사원코드 and ( isnull(b.해촉일자,'') ='' or left(b.해촉일자,6) > left(@집계일자,4)+'10' )
		        and  사원구분 = '001'  and 재직구분 not in ('003','004') 
	    where  a.직책코드 in ('00023','00032','00025','00027')
          and left(@집계일자,4)+'10' between 시작년월 and 종료년월  
		 group by a.지점, a.직책코드 
		 ) m on a.지점 = m.지점 and a.직책 = m.직책코드 and 월구분 = 10

	 -- 11월
	 if (substring(@집계일자,5,2)) >= '11'
	 update a set 재적 = isnull(m.위촉자수 ,0)
	  from #tmp_직책별월별재직 a
	  inner join ( 
	  select a.지점, a.직책코드, count(*) 위촉자수  
	    from 사원점포변경이력 a
		 inner join 사원마스터 b on a.사원코드 = b.사원코드 and ( isnull(b.해촉일자,'') ='' or left(b.해촉일자,6) > left(@집계일자,4)+'11' )
		        and  사원구분 = '001'  and 재직구분 not in ('003','004') 
	    where  a.직책코드 in ('00023','00032','00025','00027')
          and left(@집계일자,4)+'11' between 시작년월 and 종료년월    
		 group by a.지점, a.직책코드 
		 ) m on a.지점 = m.지점 and a.직책 = m.직책코드 and 월구분 = 11

     -- 12월
	 if (substring(@집계일자,5,2)) >= '12'
	 update a set 재적 = isnull(m.위촉자수 ,0)
	  from #tmp_직책별월별재직 a
	  inner join ( 
	  select a.지점, a.직책코드, count(*) 위촉자수 
	    from 사원점포변경이력 a
		 inner join 사원마스터 b on a.사원코드 = b.사원코드 and ( isnull(b.해촉일자,'') ='' or left(b.해촉일자,6) > left(@집계일자,4)+'12' )
		        and  사원구분 = '001'  and 재직구분 not in ('003','004') 
	    where  a.직책코드 in ('00023','00032','00025','00027')
          and left(@집계일자,4)+'12' between 시작년월 and 종료년월    
		 group by a.지점, a.직책코드 
		 ) m on a.지점 = m.지점 and a.직책 = m.직책코드 and 월구분 =12


		 
     delete  SY_DashBoard_직책별월별재직 where 집계일자 = @집계일자
	 insert into SY_DashBoard_직책별월별재직(집계일자, 지점, 직책,월도,월구분,재적)
	 select @집계일자,지점, 직책, 월도, 월구분, 재적 from #tmp_직책별월별재직

	 update a set 재적='0' 
	 from SY_DashBoard_직책별월별재직 a 
	 where 월구분 <= convert(int,substring(@집계일자,5,2) ) 
	 and 재적 =''
	  
    --/////////////    지점 , MP 레벨 집계 종료 

	
  -- 본부 레벨
  --  drop table SY_DashBoard_일일집계_회사본부
  /*
	create table SY_DashBoard_일일집계_회사본부(
    집계일자          varchar(8)   not null,
	본부              varchar(10)  not null, 
	본부명            varchar(100) null, 

	재적            int default 0, 
	재적BP대비_6월    numeric(4,1) default 0,
	재적BP대비_12월   numeric(4,1) default 0,

	가동율            numeric(4,1) default 0, 

	총건수            int default 0,
	인당건수          numeric(4,1) default 0, 
	
	총MIP             numeric(18,0) default 0,
	인당MIP           numeric(18,1) default 0,  

	유지율_2_13응당        numeric(4,1) default 0,   
    유지율_2_13응당_유지   numeric(18,0) default 0,
    유지율_2_13응당_모집   numeric(18,0) default 0,
    
    유지율_13확정         numeric(4,1) default 0,
    유지율_13확정_유지    numeric(18,0) default 0,
    유지율_13확정_모집    numeric(18,0) default 0,
     
    유지율_25확정        numeric(4,1) default 0,
    유지율_25확정_유지   numeric(18,0) default 0,
    유지율_25확정_모집   numeric(18,0) default 0,
	 
	등록일자          datetime default getdate(),
	primary key(집계일자, 본부)
	)
	*/
	-- ////  본부 레벨 집계 시작...
	delete SY_DashBoard_일일집계_회사본부 where 집계일자 = @집계일자


	-- 1. 본부별 기본 집계
	insert into SY_DashBoard_일일집계_회사본부(
		집계일자, 본부 
	   , 재적  --, 재적BP대비_6월, 재적BP대비_12월
	   , 가동율   , 총건수 , 인당건수
	   , 총MIP, 인당MIP
	   , 유지율_2_13응당
	   , 유지율_2_13응당_유지
	   , 유지율_2_13응당_모집
	   , 유지율_13확정
	   , 유지율_13확정_유지
	   , 유지율_13확정_모집
	   , 유지율_25확정
	   , 유지율_25확정_유지
	   , 유지율_25확정_모집 )
    	 
	 select @집계일자, 본부, sum(재적대상여부) 재적 
	        , case when sum(가동재적여부) =0 then 0 else  convert(numeric(5,1),(sum( case when 가동재적여부 =1 and 건수 >= 1.0 then 1 else 0 end)*100. / sum(가동재적여부))) end 가동율 
			, sum(건수) 총건수
			, case when sum(가동재적여부) = 0 then 0 else isnull(convert(numeric(5,1),(sum(건수)*1.) / sum(가동재적여부)),0) end 인당건수
			, sum(MIP) 총MIP
		    , case when max(가동재적여부) = 0 then 0 else isnull(convert(numeric(18,0),( sum(MIP)) / sum(가동재적여부)),0) end 인당MIP 
			, case when sum(유지율_2_13응당_모집) = 0 then 0 else ROUND(((SUM(유지율_2_13응당_유지) / 1000) / (SUM(유지율_2_13응당_모집) / 1000)) * 100, 1, 1) end 유지율_213_응당  
		    , sum(유지율_2_13응당_유지), sum(유지율_2_13응당_모집)
		    , case when sum(유지율_13확정_모집) = 0 then 0 else ROUND(((SUM(유지율_13확정_유지) / 1000) / (SUM(유지율_13확정_모집) / 1000)) * 100, 1, 1) end 유지율_13확정  
		    , sum(유지율_13확정_유지), sum(유지율_13확정_모집)
		    , case when sum(유지율_25확정_모집) = 0 then 0 else ROUND(((SUM(유지율_25확정_유지) / 1000) / (SUM(유지율_25확정_모집) / 1000)) * 100, 1, 1) end 유지율_25확정  
		    , sum(유지율_25확정_유지), sum(유지율_25확정_모집)
	 -- select *
	  from SY_DashBoard_일일집계_FP
	   where 집계일자 = @집계일자
	     and 본부 is not null
	  group by 본부
    
	-- 1.1 회사 전체 집계...
	  insert into SY_DashBoard_일일집계_회사본부(
	   	 집계일자, 본부 , 본부명
	   , 재적  --, 재적BP대비_6월, 재적BP대비_12월
	   , 가동율   , 총건수 , 인당건수
	   , 총MIP, 인당MIP
	   , 유지율_2_13응당
	   , 유지율_2_13응당_유지
	   , 유지율_2_13응당_모집
	   , 유지율_13확정
	   , 유지율_13확정_유지
	   , 유지율_13확정_모집
	   , 유지율_25확정
	   , 유지율_25확정_유지
	   , 유지율_25확정_모집 )
    
	  select @집계일자, '0000000001', '회사전체', sum(재적대상여부) 재적 
	        , case when sum(가동재적여부) =0 then 0 else  convert(numeric(5,1),(sum( case when 가동재적여부 =1 and 건수 >= 1.0 then 1 else 0 end)*100. / sum(가동재적여부))) end 가동율 
			, sum(건수) 총건수
			, case when sum(가동재적여부) = 0 then 0 else isnull(convert(numeric(5,1),(sum(건수)*1.) / sum(가동재적여부)),0) end 인당건수
			, sum(MIP) 총MIP
		    , case when max(가동재적여부) = 0 then 0 else isnull(convert(numeric(18,0),( sum(MIP)) / sum(가동재적여부)),0) end 인당MIP 
			, case when sum(유지율_2_13응당_모집) = 0 then 0 else ROUND(((SUM(유지율_2_13응당_유지) / 1000) / (SUM(유지율_2_13응당_모집) / 1000)) * 100, 1, 1) end 유지율_213_응당  
		    , sum(유지율_2_13응당_유지), sum(유지율_2_13응당_모집)
		    , case when sum(유지율_13확정_모집) = 0 then 0 else ROUND(((SUM(유지율_13확정_유지) / 1000) / (SUM(유지율_13확정_모집) / 1000)) * 100, 1, 1) end 유지율_13확정  
		    , sum(유지율_13확정_유지), sum(유지율_13확정_모집)
		    , case when sum(유지율_25확정_모집) = 0 then 0 else ROUND(((SUM(유지율_25확정_유지) / 1000) / (SUM(유지율_25확정_모집) / 1000)) * 100, 1, 1) end 유지율_25확정  
		    , sum(유지율_25확정_유지), sum(유지율_25확정_모집)
	 -- select *
	  from SY_DashBoard_일일집계_FP
	   where 집계일자 = @집계일자
	   
	   
	  -- 6월 재적 BP대비, 12월 재적 BP대비
	update a 
	    set 재적BP대비_6월 = -- 전월대비로 변경 
		                   convert(varchar,(재적 - 
								case substring(@집계일자,5,2)    when '01' then  b.재적_1월 
		    													 when '02' then  b.재적_1월
		    													 when '03' then  b.재적_2월
		    													 when '04' then  b.재적_3월
		    													 when '05' then  b.재적_4월
		    													 when '06' then  b.재적_5월
		    													 when '07' then  b.재적_6월
		    													 when '08' then  b.재적_7월
		    													 when '09' then  b.재적_8월
		    													 when '10' then  b.재적_9월
		    													 when '11' then  b.재적_10월
		    													 when '12' then  b.재적_11월
		    							else 0 end
			          ) )

		               /* isnull(convert(numeric(5,1),(재적*100. / --재적_6월말)),0)  => 전월..
		                             isnull((  case substring(@집계일자,5,2)    
							                                     when '01' then  case when isnull(b.재적_1월,1) =0 then 1 else isnull(b.재적_1월,1) end 
		    													 when '02' then  case when isnull(b.재적_1월,1) =0 then 1 else isnull(b.재적_1월,1) end
		    													 when '03' then  case when isnull(b.재적_2월,1) =0 then 1 else isnull(b.재적_2월,1) end
		    													 when '04' then  case when isnull(b.재적_3월,1) =0 then 1 else isnull(b.재적_3월,1) end
		    													 when '05' then  case when isnull(b.재적_4월,1) =0 then 1 else isnull(b.재적_4월,1) end
		    													 when '06' then  case when isnull(b.재적_5월,1) =0 then 1 else isnull(b.재적_5월,1) end
		    													 when '07' then  case when isnull(b.재적_6월,1) =0 then 1 else isnull(b.재적_6월,1) end
		    													 when '08' then  case when isnull(b.재적_7월,1) =0 then 1 else isnull(b.재적_7월,1) end
		    													 when '09' then  case when isnull(b.재적_8월,1) =0 then 1 else isnull(b.재적_8월,1) end
		    													 when '10' then  case when isnull(b.재적_9월,1) =0 then 1 else isnull(b.재적_9월,1) end
		    													 when '11' then  case when isnull(b.재적_10월,1)=0 then 1 else isnull(b.재적_10월,1) end
		    													 when '12' then  case when isnull(b.재적_11월,1)=0 then 1 else isnull(b.재적_11월,1) end
		    							else 1 end ),1)
									)
								),0) */

		  , 재적BP대비_12월 =  convert(varchar,(재적 - b.재적_12월))
		  , 재적BP대비_당월 = 		  
		    convert(varchar,(재적 - 
								case substring(@집계일자,5,2)    when '01' then  b.재적_1월 
		    													 when '02' then  b.재적_2월
		    													 when '03' then  b.재적_3월
		    													 when '04' then  b.재적_4월
		    													 when '05' then  b.재적_5월
		    													 when '06' then  b.재적_6월
		    													 when '07' then  b.재적_7월
		    													 when '08' then  b.재적_8월
		    													 when '09' then  b.재적_9월
		    													 when '10' then  b.재적_10월
		    													 when '11' then  b.재적_11월
		    													 when '12' then  b.재적_12월
		    							else 0 end
			))
	   from SY_DashBoard_일일집계_회사본부 a
	   left outer join SY_점포KPI b on a.본부 = b.점포코드 and b.목표년도 = left(a.집계일자,4)
     where a.집계일자 = @집계일자

	 --   select * from SY_DashBoard_일일집계_회사본부

	 
	-- 작업이력...E end  
	declare @errMSG varchar(100) = ERROR_MESSAGE(); 
	exec P_SY_JOB_이력관리 'SY_DashBoard_일일집계','Daily','DashBoard용 자료 일일생성','E',@errMSG


/*
	 select * from SY_DashBoard_일일집계_본부지점
	  where 지점 ='0000000477'

	   


 select * from SY_DashBoard_일일집계_본부지점

 
  insert into SY_DashBoard_일일집계_본부지점( 집계일자, 본부, 지점, 지점명, 재적, 위촉, 해촉, 재적BP대비_6월, 재적BP대비_12월
                                             , 가동율, 총건수, 인당건수, 총MIP, 인당MIP, 유지율_2_13응당, 유지율_13확정, 유지율_25확정 )
  select * from #tmp_본부지점

  -- 1. 재적
    select 본부,본부명, 지점, 지점명, sum(재적대상여부) 재적 
	       , sum(case when left(위촉일자,6) = left('20190401',6) then 1 else 0 end) as 당월위촉자
		   , sum(case when left(해촉일자,6) = left('20190401',6) then 1 else 0 end) as 당월해촉자
		   , isnull(convert(numeric(5,1),( sum(case when 건수 > 0 then 1 else 0 end)*100.) / sum(가동재적여부)),0) 가동율
		   , sum(건수) 총건수
		   , isnull(convert(numeric(5,1),( sum(건수)*100.) / sum(가동재적여부)),0) 인당건수
		   , sum(MIP) 총MIP
		   , isnull(convert(numeric(5,1),( sum(MIP)*100.) / sum(가동재적여부)),0) 인당MIP
     from SY_DashBoard_일일집계_FP 
	 where 집계일자 = '20190401'
    group by 본부,본부명, 지점, 지점명
 
 -- 2. 생산성 : 가동율
   select 본부,본부명, 지점,지점명, 직책, 
          isnull(convert(numeric(5,1),( sum(case when 건수 > 0 then 1 else 0 end)*100.) / sum(가동재적여부)),0)
     from SY_DashBoard_일일집계_FP 
	 where 집계일자 = '20190401'
	  and 가동재적여부 = 1
	  group by 본부,본부명, 지점,지점명, 직책

 -- 3. 유지 : 유지율
  */