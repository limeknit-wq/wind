/*

동일 지점에 근무하는 설계사의 25회차 이내 계약 중 동일계약자(이름 기준)가 여러 모집자에게 가입힌 경우 추출하는  계약 중 동일계약자가 여러 모집인에게 가입한 경우 

-- 동일계약자분산계약
지점기준
계약자명
회차 = 25회차이내  => 
2명이상의 설계사 


 select convert(varchar(8),dateadd(m,-5, '20200101'),112)

 select 증권번호, 계약일자, 계약자명, 수금_지점, 수금_지점명,수금사원코드, 수금_사원명,계약상태 
  from 계약마스터_통계V
 where 계약일자 between convert(varchar(8),dateadd(m,-25, '20200301'),112) and '20200301'
 */
 -- P_리스크_동일계약자자료생성 '202101', 'admin'
 -- 24월치집계시 예상시간. => 10분.
 CREATE proc [dbo].[P_리스크_동일계약자자료생성]
 @기준년월   varchar(6) = '',
 @작업사원코드 varchar(10) = 'admin'
 as 

 set nocount on 

 declare @집계시작일 varchar(8)  -- 20190801
        ,@집계종료일 varchar(8) 
		,@직전월     varchar(6)
		,@전전월     varchar(6)
		 
		set @집계시작일  =   convert(varchar(8),dateadd(m,-24, @기준년월+'01'),112)  -- 20190801
        set @집계종료일  = @기준년월+'31'
		set @직전월 =   convert(varchar(6), dateadd(m,-1, @기준년월+'01'),112)
		set @전전월 =   convert(varchar(6), dateadd(m,-2, @기준년월+'01'),112)


 -- 1. 기본집계테이블
 -- 월 1회 집계,, 혹은 수시집계
 /*
 drop table 리스크_동일계약자_기본자료
 create table 리스크_동일계약자_기본자료(
 기준년월        varchar(6)  not null, 
 수금지점코드    varchar(10) not null,
 계약자명        varchar(100) not null,
 수금사원코드    varchar(10) not null, 
 건수            int default 0,
 등록사원코드    varchar(10) not null,
 등록일자        datetime default getdate(),
 primary key(기준년월,수금지점코드, 수금사원코드, 계약자명)
 )
 */
    declare @어드민_권한코드 varchar(10);  -- 0005 : admin 권한임.
     select @어드민_권한코드 = 권한코드 from 사원마스터v where 사원코드 = @작업사원코드

	--if ((@어드민_권한코드 <> '0005') and exists ( select 'x' from 리스크_동일계약자_기본자료 where 기준년월 = @기준년월 ))
	--begin
	       -- RAISERROR(' 재생성할 권한이 없습니다. 담담자에게 문의하세요!.',16,-1);
			--RETURN -1;
	--end
	 
  -- (225651개 행이 영향을 받음)


  
 -- 기초 자료 생성.. 
 -- drop table #tmp_작업1  ==> 모집사원기준으로 변경.
 select 모집_지점 as 수금_지점, 계약자명, 모집사원코드 as 수금사원코드, count(*) 건수  --,'admin' -- @작업사원코드 
  into #tmp_작업1
  from 계약마스터_통계V(nolock)
 where 계약일자 between   @집계시작일 and @집계종료일
   and isnull(모집_지점,'') <> ''
   and 계약상태 not in ('C04','C02')  -- 반송, 청약철회 제외, 해지 제외.
   group by 모집_지점,계약자명, 모집사원코드 
	 

 delete  -- select * --into #tmp_기준자료
    리스크_동일계약자_기본자료 where 기준년월 =   @기준년월 

	
   insert into 리스크_동일계약자_기본자료(기준년월, 수금지점코드, 계약자명,수금사원코드,건수,  등록사원코드)
	select @기준년월, a.수금_지점, a.계약자명, 수금사원코드, 건수, @작업사원코드 
    from #tmp_작업1 a
 ---------------------------------------------------------------------------------
   


 -- 2. 통계
 /*
 drop table  리스크_동일계약자_통계
 create table 리스크_동일계약자_통계( 
 일련번호        bigint not null identity(1,1),
 구분            varchar(1)  not null, -- A:모집사원기준, B:계약자기준 
 기준년월        varchar(6)  not null, 
 직상점포코드    varchar(10) not null, 
 수금지점코드    varchar(10) not null,
 수금사원코드    varchar(10) not null, 
 계약자명        varchar(80) null,
 동일계약자수    int default 0,
 동일계약건수    int default 0, 
 정상            int default 0,
 실효			 int default 0,
 해약			 int default 0,
 해지			 int default 0,
 반송			 int default 0,
 청약철회		 int default 0,

 진행상태        varchar(10) null,
 인사유의자여부  varchar(10) null,
 사유등록        varchar(100) null,
 전전월해당유무  varchar(1) null,
 직전월해당유무  varchar(1) null,

 primary key(일련번호,기준년월 )
 )
 */ 
  

 delete 리스크_동일계약자_통계 where 기준년월 = @기준년월 
  
 
 -- B. 계약자 기준 ----------------------------------------------------------------------------------------------
 
 select 수금지점코드, 계약자명,  
      count(*) 분산모집자수, sum(건수) 동일계약건수 
   into #tmp_통계_계약자  -- drop table #tmp_통계_계약자
   from 리스크_동일계약자_기본자료(nolock)
   where 기준년월 = @기준년월
     --and 수금지점코드 ='0000002729'
     group by 수금지점코드, 계약자명 
	 having count(*) > 1


	-- select * from #tmp_통계_계약자   

 -- B:계약자 기준 => 기본통계
 -- delete  from 리스크_동일계약자_통계 where 구분 ='B' and 기준년월 = @기준년월 

 
 delete 리스크_동일계약자_통계 where 기준년월 = @기준년월 

 insert into 리스크_동일계약자_통계(구분,기준년월, 직상점포코드, 수금지점코드,수금사원코드, 계약자명, 동일계약자수, 동일계약건수)
 select 'B',@기준년월, 수금지점코드 , 수금지점코드, '', 계약자명, 분산모집자수, 동일계약건수
   from #tmp_통계_계약자 a
  -- inner join 사원마스터v b on a.수금사원코드 = b.사원코드 
   
 -- 계약상태별 통계 
 -- drop table #tmp_계약상태통계_계약자명
 select a.수금_직상점포, a.모집_지점 as 수금지점코드 , a.계약자명, a.계약상태명 , count(*) 건수
   into #tmp_계약상태통계_계약자명
   from 계약마스터_통계V  a(nolock)
   inner join 리스크_동일계약자_기본자료 b on b.기준년월 =  @기준년월
              and a.모집_지점    = b.수금지점코드     
              and a.모집사원코드 = b.수금사원코드 
			  and a.계약자명     = b.계약자명
 where a.계약일자 between   @집계시작일 and @집계종료일
  group by a.수금_직상점포, a.모집_지점 , a.계약자명, a.계약상태명
  -- 1분46초 소요
  -- (203884개 행이 영향을 받음)


  --select * from 리스크_동일계약자_통계 where 구분 ='B' 
  --select * from #tmp_계약상태통계_계약자명


  update a set 정상 =   b.건수  
    from 리스크_동일계약자_통계 a
     inner join #tmp_계약상태통계_계약자명 b on  a.수금지점코드 = b.수금지점코드 and a.계약자명 = b.계약자명 and b.계약상태명 ='정상'
    where a.구분 = 'B' and 기준년월 =  @기준년월

  update a set 실효 =   b.건수  
    from 리스크_동일계약자_통계 a
     inner join #tmp_계약상태통계_계약자명 b on  a.수금지점코드 = b.수금지점코드 and a.계약자명 = b.계약자명 and b.계약상태명 ='실효'
    where a.구분 = 'B' and 기준년월 =  @기준년월

   update a set 해약 =   b.건수  
    from 리스크_동일계약자_통계 a
     inner join #tmp_계약상태통계_계약자명 b on  a.수금지점코드 = b.수금지점코드 and a.계약자명 = b.계약자명 and b.계약상태명 ='해약'
    where a.구분 = 'B' and 기준년월 = @기준년월

	update a set 해지 =   b.건수  
    from 리스크_동일계약자_통계 a
     inner join #tmp_계약상태통계_계약자명 b on  a.수금지점코드 = b.수금지점코드 and a.계약자명 = b.계약자명 and b.계약상태명 ='해지'
    where a.구분 = 'B' and 기준년월 =  @기준년월
	
	/*
 -- B: 계약자명 기준 조회	
  select g.사업단명, g.본부명, g.지점명, a.* 
    from 리스크_동일계약자_통계 a 
    inner join F_ORG_TopDown('0000000000') g on a.수금지점코드 = g.점포코드 
  where  a.구분 = 'B' and a.기준년월 = '202002' --@기준년월
  order by g.순서3


-- 상세조회  
 select 증권번호, 계약일자, 계약자명, 수금_지점, 수금_지점명,수금사원코드, 수금_사원명,계약상태명 ,수금_직상점포, *
  from 계약마스터_통계V
 where 계약일자 between convert(varchar(8),dateadd(m,-5, '20200101'),112) and '20200101' 
   and 수금_지점 = '0000000848'
   and 계약자명 = '문인옥'

   */
------------------------------------------------------------------------------------------------------------------


 
 -- A:모집자기준 => 기본통계
 -- 설계사 기준...대상건... -------------------------------------------------------------------------
 
   -- select * from 리스크_동일계약자_통계 where 기준년월 ='202101' and 구분 ='B'
 
    -- 공통처리...
	select a.기준년월, a.수금지점코드,b.모집사원코드 as 수금사원코드, a.계약자명, count(*) 건수
	  into #tmp_모집자건수   -- drop table #tmp_모집자건수
	  from 리스크_동일계약자_기본자료(nolock) a
	  inner join 리스크_동일계약자_통계(nolock) a2 on a.수금지점코드 = a2.수금지점코드 and a.계약자명 = a2.계약자명  and a2.기준년월 = a.기준년월 and a2.구분 = 'B'
	  inner join 계약마스터_통계V b(nolock) on
	                                 b.계약일자 between @집계시작일 and @집계종료일
									 and  b.계약상태 not in ('C04','C02')  -- 반송, 청약철회 제외 
	                                 and  b.모집_지점     = a.수금지점코드   
	                                 and  b.모집사원코드  = a.수금사원코드  
	                                 and  b.계약자명      = a.계약자명 
	                                 
	 where a.기준년월 =  @기준년월   
	 --  and a.수금지점코드 ='0000002729'
	  group by a.기준년월, a.수금지점코드,b.모집사원코드, a.계약자명 
   -- (165529개 행이 영향을 받음)
   -- (74546개 행이 영향을 받음)
     
	 --------------------------------------------------------------------------------------------------
 

	 -- 1. 모집자기준...
	 select 기준년월,  수금지점코드, 수금사원코드, count(*) 동일계약자수, sum(건수) 동일계약건수
	   into #tmp_모집자  -- drop table #tmp_모집자
	   from #tmp_모집자건수 a   
	  group by 기준년월, 수금지점코드, 수금사원코드

	 -- select * from #tmp_모집자건수

	 -- select * from #tmp_모집자 where 수금지점코드 ='0000002729'
	 
	-- select * delete from 리스크_동일계약자_통계 where 기준년월 ='202101' and 구분='A'


     insert into 리스크_동일계약자_통계(구분,기준년월,  직상점포코드, 수금지점코드, 수금사원코드, 동일계약자수, 동일계약건수)
     select 'A',기준년월, b.직상점포코드, a.수금지점코드, a.수금사원코드, 동일계약자수, 동일계약건수
	   from #tmp_모집자 a 
	     inner join 사원마스터v  b on a.수금사원코드 = b.사원코드  
	 -- where 기준년월 =   @기준년월 
	  /*
 select 'A',@기준년월, 직상점포코드 , 수금지점코드, 수금사원코드, 동일계약자수, 동일계약건수
   from #tmp_통계 a
   inner join 사원마스터v b on a.수금사원코드 = b.사원코드 
   */

 -- 계약상태별 통계 
 select a.모집_직상점포 as 수금_직상점포, b.수금지점코드 , b.수금사원코드, a.계약상태명 , count(*) 건수
    into #tmp_계약상태통계
   from 계약마스터_통계V  a(nolock)
    inner join #tmp_모집자건수 b on a.모집사원코드 = b.수금사원코드 and a.계약자명 = b.계약자명    
  where a.계약일자 between   @집계시작일 and @집계종료일
    and a.계약상태 not in ('C04','C02' )  -- 반송, 청약철회 제외
	--and b.수금지점코드 ='0000002729'
  group by a.모집_직상점포, b.수금지점코드 , b.수금사원코드, a.계약상태명
  -- 4분소요
   
	CREATE NONCLUSTERED INDEX [<idx_#tmp_계약상태통계>]
	ON [dbo].[#tmp_계약상태통계]([계약상태명])
	INCLUDE ([수금_직상점포],[수금지점코드],[수금사원코드],[건수])

 -- select * from 리스크_동일계약자_통계

  update a set 정상 =   b.건수  
    from 리스크_동일계약자_통계 a
    inner join #tmp_계약상태통계 b on a.직상점포코드 = b.수금_직상점포 
	             and a.수금지점코드 = b.수금지점코드 and a.수금사원코드 = b.수금사원코드 and b.계약상태명 ='정상'
    where a.구분 = 'A' and 기준년월 =  @기준년월

	update a set 실효 =   b.건수  
      from 리스크_동일계약자_통계 a
     inner join #tmp_계약상태통계 b on a.직상점포코드 = b.수금_직상점포 
	             and a.수금지점코드 = b.수금지점코드 and a.수금사원코드 = b.수금사원코드 and  b.계약상태명 ='실효'
    where  a.구분 = 'A' and 기준년월 =   @기준년월

	update a set 해약 =   b.건수  
      from 리스크_동일계약자_통계 a
     inner join #tmp_계약상태통계 b on a.직상점포코드 = b.수금_직상점포 
	             and a.수금지점코드 = b.수금지점코드 and a.수금사원코드 = b.수금사원코드 and b.계약상태명 ='해약'
    where  a.구분 = 'A'  and 기준년월 =  @기준년월
 
	update a set 해지 =   b.건수  
      from 리스크_동일계약자_통계 a
     inner join #tmp_계약상태통계 b on a.직상점포코드 = b.수금_직상점포 
	             and a.수금지점코드 = b.수금지점코드 and a.수금사원코드 = b.수금사원코드 and  b.계약상태명 ='해지'
    where  a.구분 = 'A' and 기준년월 = @기준년월
	 
	/* 
	 update a set 동일계약건수 =  ( 정상 + 실효 + 해약 + 해지)  
      from 리스크_동일계약자_통계 a 
    where  a.구분 = 'A' 
	  and 기준년월 =@기준년월
	 */

	 -- 직전월 M-1
	 update a set 직전월해당유무 ='Y'
	   from 리스크_동일계약자_통계 a 
      where a.기준년월 = @기준년월
	    and 구분 = 'A'
	    and a.수금사원코드 in ( select 수금사원코드 from 리스크_동일계약자_통계 where 기준년월 = @직전월 and 구분 = 'A')

     -- 전전월 M-2
      update a set 전전월해당유무 ='Y'
	    from 리스크_동일계약자_통계 a 
       where a.기준년월 = @기준년월
	     and 구분 = 'A'
	     and a.수금사원코드 in ( select 수금사원코드 from 리스크_동일계약자_통계 where 기준년월 = @전전월 and 구분 = 'A')
   



---------------------------------------------------------------------------------- 
--- end of 모집사원기준
---------------------------------------------------------------------------------






 