
 -- drop table 리스크_자기계약_마스터
/* create table 리스크_자기계약_마스터(
 기준년월              varchar(6) not null,
 모집사원코드          varchar(10) not null,

 모집직상점포          varchar(10) not null,
 전전월비율_건수       numeric(6,1) default 0 ,
 전전월비율_보험료     numeric(6,1) default 0 ,
 전월비율_건수         numeric(6,1) default 0 ,
 전월비율_보험료       numeric(6,1) default 0 ,
 당월비율_건수         numeric(6,1) default 0 ,
 당월비율_보험료       numeric(6,1) default 0 ,
 당월신계약_건수       int default 0,
 당월신계약_보험료     numeric(18,0) default 0,
 
 생보건수              int default 0, 
 생보보험료            numeric(18,0) default 0,
 손보건수              int default 0,
 손보보험료            numeric(18,0) default 0,
 총건수                int default 0,
 총보험료              numeric(18,0) default 0,
 
 인사유의자등록여부    varchar(1) null,  -- Y/N
 연속여부_3개월        varchar(1) null,  -- Y/N 
 사유서여부            varchar(1) null, --  Y/N

 등록사원코드          varchar(10) not null ,
 등록일자              datetime default getdate(),
 primary key(기준년월, 모집사원코드) 
 ) 

 -- drop table 리스크_자기계약_상세
 create table 리스크_자기계약_상세(
 기준년월              varchar(6) not null,
 모집사원코드          varchar(10) not null,
 모집직상점포          varchar(10) not null,
 보험사코드            varchar(10) not null,
 증권번호              varchar(50) not null,
 계약일자              varchar(8)  null,
 보종코드              varchar(50) null,
 보험료                numeric(18,0) default 0, 

 등록사원코드          varchar(10) not null ,
 등록일자              datetime default getdate(),
 primary key(기준년월, 모집사원코드, 모집직상점포, 보험사코드, 증권번호) 
 )
  */

 /*
   리스크,, 본인계약 집계 및 조회
   ic,Kim
   2020.04.07

  */
 -- 집계생성
  -- P_리스크_자기계약_생성  '202101', 'admin' 
   
 CREATE proc [dbo].[P_리스크_자기계약_생성] 
 @기준년월      varchar(6) ='', 
 @작업사원코드  varchar(10) = ''
 as

  set nocount on;

 -- drop table #리스크_자기계약_마스터
 create table #리스크_자기계약_마스터(
 --기준년월              varchar(6) not null,
 모집사원코드          varchar(10) not null, 

 모집직상점포          varchar(10) not null,
 전전월비율_건수       numeric(6,1) default 0 ,
 전전월비율_보험료     numeric(6,1) default 0 ,
 전월비율_건수         numeric(6,1) default 0 ,
 전월비율_보험료       numeric(6,1) default 0 ,
 당월비율_건수         numeric(6,1) default 0 ,
 당월비율_보험료       numeric(6,1) default 0 ,
 당월신계약_건수       int default 0,
 당월신계약_보험료     numeric(18,0) default 0,
 
 생보건수              int default 0, 
 생보보험료            numeric(18,0) default 0,
 손보건수              int default 0,
 손보보험료            numeric(18,0) default 0,
 총건수                int default 0,
 총보험료              numeric(18,0) default 0 ,
 순서3                 numeric(18,0) default 0,
 primary key( 모집사원코드 ) 
 )


  -- 0. 자기계약 집계
   -- select convert(varchar(8),dateadd(m,-12,'202003'+'01'),112) 
   declare @전월 varchar(6) ,
           @전전월  varchar(6)
   select @전월   =  convert(varchar(6),dateadd(m,-1,@기준년월+'01'),112) 
   select @전전월 =  convert(varchar(6),dateadd(m,-2,@기준년월+'01'),112) 
    

	   delete 리스크_자기계약_상세 where 기준년월 = @기준년월

	   insert into 리스크_자기계약_상세(기준년월, 모집사원코드, 모집직상점포, 보험사코드, 증권번호, 계약일자, 보종코드, 보험료, 등록사원코드)
	   select @기준년월,모집사원코드,모집_직상점포, 보험사코드, 증권번호,계약일자, isnull(보종코드,'') , 원보험료, @작업사원코드
		 from 계약마스터_통계V a
	   -- inner join 사원마스터 b (nolock) on a.모집사원코드 = b.사원코드 
		where 계약일자 between convert(varchar(8),dateadd(m,-12,@기준년월+'01'),112) and @기준년월+'31'
		  and (계약자명 = 모집_사원명 )-- or 
 
  -- end

  -- if @구분 = 's' begin  ----------------------------------------------------------
   
 -- 당월자료 추출 => 당월비율은 전체 대비... 
   select 모집사원코드,모집직상점포, sum(case when left(계약일자,6) = @기준년월 then 1 else 0 end) as 당월건수,  count(*) 전체건수,
                        sum(case when left(계약일자,6) = @기준년월 then 보험료 else 0 end) as 당월보험료,sum(보험료) 전체보험료
	into #tmp_당월자료   -- drop table #tmp_당월자료
    from 리스크_자기계약_상세 a(nolock)  
    where 기준년월 = @기준년월 
	group by 모집사원코드 ,모집직상점포

	-- select * from #tmp_당월자료

  -- 1.당월비율
   
    insert into #리스크_자기계약_마스터(모집사원코드, 모집직상점포 )
	select 모집사원코드, 모집직상점포--, 
	                   --  case when 당월건수 = 0 or 전체건수=0     then 0 else (당월건수*1.0 / 전체건수*1.0)*100.0 end 당월건수비율,
	                    -- case when 당월보험료 = 0 or 전체보험료=0 then 0 else (당월보험료*1.0 / 전체보험료*1.0)*100.0 end 당월보험료비율 
	  from #tmp_당월자료
	  
   -- select * from #리스크_자기계약_마스터

 -- 2.전전월비율
 /*
    select 모집사원코드,당월비율_건수 as 전전월비율_건수, 당월비율_보험료 as 전전월비율_보험료
	into #tmp_전전월비율   -- drop table #tmp_당월자료
    from 리스크_자기계약_마스터(nolock)
    where 기준년월 = @전전월    

	update a set 전전월비율_건수 = b.전전월비율_건수
	            ,전전월비율_보험료 = b.전전월비율_보험료
	 from #리스크_자기계약_마스터 a
	  inner join #tmp_전전월비율 b on a.모집사원코드 = b.모집사원코드 

	-- select * from #리스크_자기계약_마스터


	-- 3.전월비율
	select 모집사원코드,당월비율_건수 as 전월비율_건수, 당월비율_보험료 as 전월비율_보험료
	into #tmp_전월비율   -- drop table #tmp_당월자료
    from 리스크_자기계약_마스터(nolock)
    where 기준년월 = @전월    

	update a set 전월비율_건수 = b.전월비율_건수
	            ,전월비율_보험료 = b.전월비율_보험료
	 from #리스크_자기계약_마스터 a
	  inner join #tmp_전월비율 b on a.모집사원코드 = b.모집사원코드 
*/

/*
    select 모집사원코드,모집직상점포, sum(case when left(계약일자,6) = @전월 then 1 else 0 end) as 당월건수,  count(*) 전체건수,
                        sum(case when left(계약일자,6) = @전월 then 보험료 else 0 end) as 당월보험료,sum(보험료) 전체보험료
	into #tmp_전월자료   -- drop table #tmp_당월자료
    from 리스크_자기계약_상세(nolock)
    where 기준년월 = @전월  
	group by 모집사원코드 ,모집직상점포

	
	CREATE NONCLUSTERED INDEX [<idx_002>]
	ON [dbo].[#tmp_전월자료] ([모집사원코드])
	INCLUDE ([모집직상점포],[당월건수],[전체건수],[당월보험료],[전체보험료])

	select a.모집사원코드, a.모집직상점포, case when 당월건수 = 0 or 전체건수=0     then 0 else (당월건수*1.0 / 전체건수*1.0)*100.0 end 전월건수비율,
	                     case when 당월보험료 = 0 or 전체보험료=0 then 0 else (당월보험료*1.0 / 전체보험료*1.0)*100.0 end 전월보험료비율 
	  into #tmp_전월비율
	  from #tmp_전전월자료 a
	   inner join #리스크_자기계약_마스터 b on a.모집사원코드 = b.모집사원코드 

	update a set 전월비율_건수 = b.전월건수비율
	            ,전월비율_보험료 = b.전월보험료비율
	 from #리스크_자기계약_마스터 a
	  inner join #tmp_전월비율 b on a.모집사원코드 = b.모집사원코드 

	-- select * from #리스크_자기계약_마스터
	 */

  -- 4.당월 신계약 구하기
   select a.모집사원코드 ,  count(*) 신계약건수,     sum(원보험료) 신계약보험료
	into #tmp_당월신계약   -- drop table #tmp_당월신계약
    from #리스크_자기계약_마스터(nolock) a
	 inner join 계약마스터_통계V b on a.모집사원코드 = b.모집사원코드  -- and left(b.계약일자,6) = @기준년월 and ( b.계약자명 = b.모집_사원명 )
	      and b.계약일자 between convert(varchar(8),dateadd(m,-12,@기준년월+'01'),112) and @기준년월+'31' 
	group by a.모집사원코드  
    
	update a set 당월신계약_건수   = b.신계약건수
	            ,당월신계약_보험료 = b.신계약보험료
	 from #리스크_자기계약_마스터 a
	  inner join #tmp_당월신계약 b on a.모집사원코드 = b.모집사원코드 
	   
	-- select * from #리스크_자기계약_마스터
	 

 -- 5. 생손보 건수및 보험료셋팅
  select 모집사원코드, sum(case when 보험사코드 like 'ISR1%' then 1 else 0 end) as 생보건수,
                       sum(case when 보험사코드 like 'ISR1%' then 보험료 else 0 end) as 생보보험료,
					   sum(case when 보험사코드 like 'ISR2%' then 1 else 0 end) as 손보건수,
                       sum(case when 보험사코드 like 'ISR2%' then 보험료 else 0 end) as 손보보험료,
					   count(*) 총건수, sum(보험료) 총보험료
	into #tmp_생손보집계
 from 리스크_자기계약_상세(nolock)
    where 기준년월 = @기준년월 
	group by 모집사원코드  

  update a
    set 생보건수 = b.생보건수, 생보보험료 = b.생보보험료,
	    손보건수 = b.손보건수, 손보보험료 = b.손보보험료,
		총건수 = b.총건수, 
		총보험료 = b.총보험료 
   from #리스크_자기계약_마스터 a
      inner join #tmp_생손보집계 b on a.모집사원코드 = b.모집사원코드 

     update a
	   set 당월비율_건수   = case when 당월신계약_건수 = 0 or 총건수=0     then 0 else (총건수*1.0 / 당월신계약_건수*1.0)*100.0 end  ,
	       당월비율_보험료 = case when 당월신계약_보험료 = 0 or 총보험료=0 then 0 else (총보험료*1.0 / 당월신계약_보험료*1.0)*100.0 end  
	  from #리스크_자기계약_마스터 a  
   

    update a set 순서3= b.순서3 from #리스크_자기계약_마스터 a
	 inner join 점포마스터 b on a.모집직상점포 = b.점포코드 

	delete 리스크_자기계약_마스터 where 기준년월 = @기준년월

	insert into 리스크_자기계약_마스터(
		  기준년월
		, 모집사원코드
		, 모집직상점포
		, 전전월비율_건수
		, 전전월비율_보험료
		, 전월비율_건수
		, 전월비율_보험료
		, 당월비율_건수
		, 당월비율_보험료
		, 당월신계약_건수
		, 당월신계약_보험료
		, 생보건수
		, 생보보험료
		, 손보건수
		, 손보보험료
		, 총건수
		, 총보험료 
		, 등록사원코드 
		)
	select @기준년월,모집사원코드, 모집직상점포, 전전월비율_건수, 전전월비율_보험료, 전월비율_건수, 전월비율_보험료,당월비율_건수,당월비율_보험료
	       ,당월신계약_건수, 당월신계약_보험료, 생보건수,생보보험료,손보건수,손보보험료,총건수,총보험료, @작업사원코드 
	  from #리스크_자기계약_마스터  
  
   