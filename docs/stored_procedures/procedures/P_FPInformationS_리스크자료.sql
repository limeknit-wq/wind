/*
  - 설계사 리스크 체크

*/ 

-- exec P_FPInformationS_리스크자료 '201016','',''
CREATE proc [dbo].[P_FPInformationS_리스크자료]
  @gbn             varchar(10) = '',
  @관리사원코드    nvarchar(10) = '',
  @조회시작년월    nvarchar(6)='',
  @조회종료년월    nvarchar(6)=''
  as
  set nocount on

  if @gbn ='당해년도' begin
     set @조회시작년월 ='201501'
	 set @조회종료년월 ='201603' 
  end
  if @조회시작년월 = '' set @조회시작년월 ='201501'  -- 임시로, 최근3개월시작일
  if @조회종료년월 = '' set @조회종료년월 ='201603'  -- 임시로..

  select 계약일자, 보험사코드, 증권번호, 보종코드, 상품명, 원보험료, 계약상태, 수금상태   
    into #tmp
   from 계약마스터 
  where 관리사원코드 = @관리사원코드
  and left(계약일자,6) between @조회시작년월 and @조회종료년월 
   -- drop table #tmp_결과
   create table #tmp_결과(
    항목  varchar(50) null,
	보험료     numeric(18,0) default 0,
	보험료율   numeric(18,3) default 0,
	건수       int default 0,
	건수율     numeric(18,3) default 0,
	비고       nvarchar(50) null	     
   )

   -- 1.총계약
   insert into #tmp_결과(항목,보험료,건수)
   select '총계약',isnull(sum(원보험료),0) 총보험료,count(*) 총건수 from #tmp 

   -- 2.종신+보장군
   insert into #tmp_결과(항목,보험료,건수)
   select '종신+보장군', isnull(sum(원보험료),0) 종신보장_보험료,count(*) 종신보장_건수 from #tmp  
    where (보종코드 like '%종' or 보종코드 like '%보')

   -- 3.월말집중계약
   insert into #tmp_결과(항목,보험료,건수)
   select '월말집중계약', isnull(sum(원보험료),0) 월말집중_보험료,count(*) 월말집중_건수
     from #tmp where (계약일자 like '%29' or 계약일자 like '%30' or 계약일자 like '%31')

   -- 4.연체율
   insert into #tmp_결과(항목,보험료,건수)
   select '연체율',0,0

   -- 5.입보현황
   insert into #tmp_결과(항목,보험료,건수)
   select '입보현황',10000000,0 
   
   -- 6.등급분류
   insert into #tmp_결과(항목,비고)
   select '등급분류','집중관리' 

   declare @총보험료 numeric(18,0), @총건수 int
   select @총보험료 = sum(원보험료), @총건수 = count(*)  from #tmp  
   
   select 항목, isnull(보험료,0) as 보험료, 
          case when 보험료 > 0 then round((보험료 / @총보험료)*100,2) else 0 end as 보험료율, 건수,
		  case when 건수 > 0 then round((건수*1.0 / @총건수*1.0)*100.0,2) else 0 end as 건수율,비고 
   from #tmp_결과
	
	  
