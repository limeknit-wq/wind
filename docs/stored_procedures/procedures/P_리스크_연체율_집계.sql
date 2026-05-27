
-- 연체율...
-- * 2~13회차까지 연체율(수납상태 연체인 보험료합계/모집고) 확인
-- * 매월 15일 전월 추출, 통계 개념으로 값 찍고 변경 불필요

-- 모집고, 연체유지고, 연체율 
-- EXEC P_리스크_연체율_집계 '','202109',''
-- EXEC P_리스크_연체율_집계 'A','','admin'   -- 최종작업년월 조회용
-- EXEC P_리스크_연체율_집계 'B','202109','admin'   -- 실제 집계작업시..

CREATE proc [dbo].[P_리스크_연체율_집계]
 @구분        varchar(1),   -- A:최종작업년월, B:집계시
 @기준년월    varchar(6),
 @작업사원    varchar(10)
 as

 set nocount on;


 
 if ( @구분 = 'A' ) begin  -- 최종작업년월..

      select Max(기준년월) as 최종작업년월 from 리스크_연체율상세(nolock)

 end
 else begin


  -- 2021.03월 기준으로 집계시... 2~13회차는, 20.02월 부터  21.02월 
  -- 집계기준시점.... 매월15일 전월추출.
  declare 
     @시작일자 varchar(8),
	 @종료일자 varchar(8) 
  -- 시작년월일
  select @시작일자 = convert(varchar(6),dateadd(m, -12, @기준년월+'01'),112)+'01'
  -- 종료년월일
  select @종료일자 = convert(varchar(6),dateadd(m, -1, @기준년월+'01'),112)+'31'
   

	
	 
  -- 4월15일 작업시, 3월기준으로 2~13회차 자료 추출
  select isnull(모집사원코드, 수금사원코드) as 사원코드, 보험사코드, 증권번호, 계약상태, 수납상태 ,계약일자, left(최종납입월도,6) 최종납입월도, 최종납입일 
         , DATEDIFF(m,a.계약일자,@기준년월+'01')+1 as 경과회차, 최종납입회차, 초회보험료, case when 수납상태 ='정상' then 0 else 초회보험료  end as 연체유지고
	into #tmp_자료 -- drop table #tmp_자료
    from 계약마스터_통계V a (nolock)
    where 계약일자 between @시작일자 and @종료일자  -- 2회차 ~ 13회차...
	  and 계약상태 in ('C01','C07')
	 -- (425274개 행이 영향을 받음) , 7초
	  


/*
	select 사원코드, 보험사코드, 증권번호 ,count(*) from #tmp_자료 
	group by 사원코드, 보험사코드, 증권번호
	having count(*) > 1
	*/
	--select 경과회차, count(*) from #tmp_자료 group by 경과회차


	-- 이전자료 삭제
	delete 리스크_연체율상세 where 기준년월 = @기준년월
	-- 신규등록
	insert into 리스크_연체율상세(기준년월, 사원코드, 보험사코드, 증권번호, 계약상태,수납상태,계약일자, 최종납입월도, 최종납입일자
	                             ,경과회차,최종납입회차,모집고,유지고,등록사원코드,등록일자)
    select @기준년월, 사원코드, 보험사코드, 증권번호, 계약상태, 수납상태, 계약일자, 최종납입월도, 최종납입일
	         , 경과회차 ,최종납입회차, 초회보험료, 연체유지고, 
			 'admin', getdate() 
	  from  #tmp_자료 
	 where 연체유지고 > 0

    -- 3분소요..
	 

	 update a 
	    set 유지고 = (경과회차 - 최종납입회차) * 유지고
	   from 리스크_연체율상세 a 
	  where 기준년월 = @기준년월
	    and 유지고 > 0

		-- 이전자료 삭제
	delete 리스크_연체율_월별 where 기준년월 = @기준년월

     insert into 리스크_연체율_월별(기준년월, 사원코드, 보험사코드, 모집고, 연체유지고, 연체율)
	 select @기준년월 as 기준년월, 사원코드,보험사코드, sum(모집고) as 모집고, sum(유지고) as 연체유지고,
	   ROUND(((sum(유지고) / 1000) / (sum(모집고) / 1000)) * 100, 1, 1) as 연체율
	   from 리스크_연체율상세 a (nolock)
	  where 기준년월 = @기준년월
	    and 유지고 > 0 
		and 사원코드 <> ''
	  group by 사원코드 ,보험사코드 
 
     return;
  end

	  /*
	  create table 리스크_연체율_월별(
	   기준년월      varchar(6) not null,
	   사원코드      varchar(10) not null,
	   보험사코드    varchar(10) not null,
	   모집고        numeric(18,0) default 0,
	   연체유지고    numeric(18,0) default 0,
	   연체율        numeric(5,1) default 0,
	   작업일자      datetime default getdate(),
	   primary key(기준년월, 사원코드, 보험사코드)
	  )
	 	*/
		 


/*
    drop table 리스크_연체율상세
	create table 리스크_연체율상세(
	기준년월           varchar(6) not null,
	사원코드           varchar(10) not null,
	보험사코드         varchar(10) not null,
	증권번호           varchar(50) not null,
	계약상태           varchar(10) null,
	수납상태           varchar(10) null,
	계약일자           varchar(8) null,
	최종납입월도       varchar(6) null,
	최종납입일자       varchar(8) null,	
	경과회차           int default 0,
	최종납입회차       int default 0,
	모집고             numeric(18,0) default 0,
	유지고             numeric(18,0) default 0,
	등록사원코드       varchar(10) not null,
	등록일자	       datetime default getdate(),
	primary key(기준년월, 사원코드, 보험사코드, 증권번호)
	)
	
	create table 리스크_연체율(
	기준년월           varchar(6) not null,
	사원코드           varchar(10) not null, 
	보험사코드         varchar(10) not null,

	M0_모집고        numeric(18,0) default 0,
	M0_유지고        numeric(18,0) default 0,
	M0_연체율        numeric(5,1) default 0,
	M1_모집고        numeric(18,0) default 0,
	M1_유지고        numeric(18,0) default 0,
	M1_연체율        numeric(5,1) default 0,
	M2_모집고        numeric(18,0) default 0,
	M2_유지고        numeric(18,0) default 0,
	M2_연체율        numeric(5,1) default 0,
	M3_모집고        numeric(18,0) default 0,
	M3_유지고        numeric(18,0) default 0,
	M3_연체율        numeric(5,1) default 0,
	M4_모집고        numeric(18,0) default 0,
	M4_유지고        numeric(18,0) default 0,
	M4_연체율        numeric(5,1) default 0,
	M5_모집고        numeric(18,0) default 0,
	M5_유지고        numeric(18,0) default 0,
	M5_연체율        numeric(5,1) default 0, 

	등록사원코드       varchar(10) not null,
	등록일자	       datetime default getdate(),
	primary key(기준년월, 사원코드, 보험사코드)
	)
*/