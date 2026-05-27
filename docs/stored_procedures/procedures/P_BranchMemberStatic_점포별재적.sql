 
 
 /*
 -- 1. 점포별 직급통계
 -- 순서 : 멘토, 독립, 멘티, 일반
select 직책명, count(*) from F_재적기준('0000000001','201909')
 where 집계대상  = 'Y' 
 group by 직책명

 select * from F_재적기준('0000000001','201909')
 where 집계대상  = 'Y'  and 재적대상여부 = 'Y'
 -- 798
 */
 -- P_BranchMemberStatic_점포별재적 '0000000000','202003'

 CREATE proc [dbo].[P_BranchMemberStatic_점포별재적](
  @점포코드    varchar(10) = '',
  @기준년월    varchar(6) = '' 
 )
 as

 set nocount on;

 
  declare @전월 int = 0, @전전월 int=0, 
          @전월_YYMM varchar(6),
		  @전전월_YYMM varchar(6)

  select @전월_YYMM   = convert(varchar(6),dateadd(M,-1,@기준년월+'01'),112)  
  select @전전월_YYMM = convert(varchar(6),dateadd(M,-2,@기준년월+'01'),112)

 -- 집계테이블 작성
 -- drop table  #tmp_재적
  create table #tmp_재적(
  사업단명      varchar(80),
  사업단        varchar(10),
  본부명        varchar(80) ,
  본부          varchar(10) ,
  지점명        varchar(80) ,
  지점          varchar(10) ,
  센터명        varchar(80) ,
  센터          varchar(10) ,
  팀명          varchar(80) ,
  팀            varchar(10) ,
  당월          int default 0 ,
  전월          int default 0 ,
  전전월        int default 0 ,
  사업단장      int default 0 ,
  본부장        int default 0 ,
  지점장        int default 0 ,
  FC            int default 0 ,
  내근          int default 0 , 
  순서          numeric(18,0) default 0 ,
  ROW_LEVEL     int default 0,
  점포코드      varchar(10) null
  )
   

  -- 0. 회사전체 (당월)
 insert into #tmp_재적
 select '전체' 사업단명, '' 사업단, '' 본부명 ,'' 본부, '' 지점명,'' 지점 , '' 센터명, '' 센터,  '' 팀명 , '' 팀 
        ,sum(case when 재적대상여부 = 'Y' then 1 else 0 end) 당월
		,0 전월, 0 전전월 
		,sum(case when 재적대상여부 = 'Y'   and 직급코드='B00' then 1 else 0 end) 사업단장 
		,sum(case when 재적대상여부 = 'Y'   and 직급코드='C00' then 1 else 0 end) 본부장
		,sum(case when 재적대상여부 = 'Y'   and 직급코드='D00' then 1 else 0 end) 지점장
		,sum(case when 재적대상여부 = 'Y' and isnull(내근여부,'') <> 'T' and 직급코드 IN ('E00','F05','F02','F00','F01') then 1 else 0 end) FC
		,sum(case when 재적대상여부 = 'Y' and isnull(내근여부,'') = 'T'   then 1 else 0 end) 내근		 
        ,0 순서 , 0 레벨 , '0000000000' 점포코드
  from F_재적기준('0000000000',@기준년월) a  
  where a.집계대상 = 'Y'

  -- 회사전체,, 전월, 전전월 합계
  select  
      @전월 = sum(case when 재적대상여부 = 'Y' then 1 else 0 end) 
   from F_재적기준('0000000000',@전월_YYMM) a 
  where a.집계대상 = 'Y'

   select  
      @전전월 = sum(case when 재적대상여부 = 'Y' then 1 else 0 end)  
   from F_재적기준('0000000000',@전전월_YYMM) a 
  where a.집계대상 = 'Y' 

  update a set 전월 = @전월, 전전월 = @전전월 from  #tmp_재적 a
   

   -- 사업단 이하 집계용...
   select *
    into #tmp_재적대상자
   from F_재적기준(@점포코드,@기준년월) a 
  where a.집계대상 = 'Y'


  -- 1. 사업단 전체
 insert into #tmp_재적
 select 사업단명, 사업단, '' 본부명 ,'' 본부, '' 지점명,'' 지점, '' 센터명, '' 센터,  '' 팀명 , '' 팀 
        ,sum(case when 재적대상여부 = 'Y' then 1 else 0 end) 당월
		,0 전월, 0 전전월 
		,sum(case when 재적대상여부 = 'Y'   and 직급코드='B00' then 1 else 0 end) 사업단장 
		,sum(case when 재적대상여부 = 'Y'   and 직급코드='C00' then 1 else 0 end) 본부장
		,sum(case when 재적대상여부 = 'Y'   and 직급코드='D00' then 1 else 0 end) 지점장
		,sum(case when 재적대상여부 = 'Y' and isnull(내근여부,'') <> 'T' and 직급코드 IN ('E00','F05','F02','F00','F01') then 1 else 0 end) FC
		,sum(case when 재적대상여부 = 'Y' and isnull(내근여부,'') = 'T'   then 1 else 0 end) 내근		 
        ,1 순서, 1 레벨, 사업단 as 점포코드
   from #tmp_재적대상자 a 
   inner join F_ORG_TopDown(@점포코드) b on a.직상점포코드 = b.점포코드 
  group by 사업단명 , 사업단

   -- 2. 본부 전체
 insert into #tmp_재적
 select 사업단명, 사업단,  본부명 , 본부, '' 지점명,'' 지점, '' 센터명, '' 센터,  '' 팀명 , '' 팀 
        ,sum(case when 재적대상여부 = 'Y' then 1 else 0 end) 당월
		,0 전월, 0 전전월 
		,sum(case when 재적대상여부 = 'Y'   and 직급코드='B00' then 1 else 0 end) 사업단장 
		,sum(case when 재적대상여부 = 'Y'   and 직급코드='C00' then 1 else 0 end) 본부장
		,sum(case when 재적대상여부 = 'Y'   and 직급코드='D00' then 1 else 0 end) 지점장
		,sum(case when 재적대상여부 = 'Y' and isnull(내근여부,'') <> 'T' and 직급코드 IN ('E00','F05','F02','F00','F01') then 1 else 0 end) FC
		,sum(case when 재적대상여부 = 'Y' and isnull(내근여부,'') = 'T'   then 1 else 0 end) 내근	 
        ,2 순서, 2 레벨, 본부 as 점포코드 
   from #tmp_재적대상자 a 
   inner join F_ORG_TopDown(@점포코드) b on a.직상점포코드 = b.점포코드 
   where 본부 <> ''
  group by 사업단명 , 사업단, 본부명, 본부

  
  -- 2. 지점
 insert into #tmp_재적
  select 사업단명, 사업단,  본부명 , 본부, 지점명, 지점, '' 센터명, '' 센터,  '' 팀명 , '' 팀 
        ,sum(case when 재적대상여부 = 'Y' then 1 else 0 end) 당월
		,0 전월, 0 전전월 
		,sum(case when 재적대상여부 = 'Y'   and 직급코드='B00' then 1 else 0 end) 사업단장 
		,sum(case when 재적대상여부 = 'Y'   and 직급코드='C00' then 1 else 0 end) 본부장
		,sum(case when 재적대상여부 = 'Y'   and 직급코드='D00' then 1 else 0 end) 지점장
		,sum(case when 재적대상여부 = 'Y' and isnull(내근여부,'') <> 'T' and 직급코드 IN ('E00','F05','F02','F00','F01') then 1 else 0 end) FC
		,sum(case when 재적대상여부 = 'Y' and isnull(내근여부,'') = 'T'   then 1 else 0 end) 내근
        ,3 순서, 3 레벨, 지점 as 점포코드
    from #tmp_재적대상자 a 
   inner join F_ORG_TopDown(@점포코드) b on a.직상점포코드 = b.점포코드 
   --inner join F_ORG_TopDown_과거시점조직연동(@점포코드,@기준년월) b on a.직상점포코드 = b.점포코드 
   where 지점 <> ''
  group by 사업단명 , 사업단, 본부명, 본부, 지점명, 지점

  
  -- 센터와 팀은 별도로...  작업.. 

  select a.*,  사업단명, 사업단,  본부명 , 본부, 지점명, 지점
         ,case when isnull(센터, '')='' then 팀명 else 센터명 end 센터명
		 ,case when isnull(센터, '')='' then 팀   else 센터   end  센터 
		 ,case when 센터 <> '' then 팀명 else '' end 팀명 
		 ,case when 센터 <> '' then 팀   else '' end 팀
   into #tmp_센터팀
   from #tmp_재적대상자 a 
   inner join F_ORG_TopDown_과거시점조직연동(@점포코드,@기준년월) b on a.직상점포코드 = b.점포코드 
  

  -- 3. 센터
 insert into #tmp_재적
  select 사업단명, 사업단,  본부명 , 본부, 지점명, 지점
         ,센터명
		 ,센터,  '' 팀명 , '' 팀 
        ,sum(case when 재적대상여부 = 'Y' then 1 else 0 end) 당월
		,0 전월, 0 전전월 
		,sum(case when 재적대상여부 = 'Y'   and 직급코드='B00' then 1 else 0 end) 사업단장 
		,sum(case when 재적대상여부 = 'Y'   and 직급코드='C00' then 1 else 0 end) 본부장
		,sum(case when 재적대상여부 = 'Y'   and 직급코드='D00' then 1 else 0 end) 지점장
		,sum(case when 재적대상여부 = 'Y' and isnull(내근여부,'') <> 'T' and 직급코드 IN ('E00','F05','F02','F00','F01') then 1 else 0 end) FC
		,sum(case when 재적대상여부 = 'Y' and isnull(내근여부,'') = 'T'   then 1 else 0 end) 내근
        ,4 순서, 4 레벨, 센터 as 점포코드 
   from #tmp_센터팀 a  
    where 센터 <> ''
  group by 사업단명 , 사업단, 본부명, 본부, 지점명, 지점, 센터명, 센터 
  
  -- 4. 팀
 insert into #tmp_재적
  select 사업단명, 사업단,  본부명 , 본부, 지점명, 지점,  센터명,  센터,  팀명 , 팀 
        ,sum(case when 재적대상여부 = 'Y' then 1 else 0 end) 당월
		,0 전월, 0 전전월 
		,sum(case when 재적대상여부 = 'Y'   and 직급코드='B00' then 1 else 0 end) 사업단장 
		,sum(case when 재적대상여부 = 'Y'   and 직급코드='C00' then 1 else 0 end) 본부장
		,sum(case when 재적대상여부 = 'Y'   and 직급코드='D00' then 1 else 0 end) 지점장
		,sum(case when 재적대상여부 = 'Y' and isnull(내근여부,'') <> 'T' and 직급코드 IN ('E00','F05','F02','F00','F01') then 1 else 0 end) FC
		,sum(case when 재적대상여부 = 'Y' and isnull(내근여부,'') = 'T'   then 1 else 0 end) 내근
        ,5 순서, 5 레벨, 팀 as 점포코드 
    from #tmp_센터팀 a  
    where 센터 <> ''
      and 팀 <> ''
  group by 사업단명 , 사업단, 본부명, 본부, 지점명, 지점,센터명,센터, 팀명, 팀

   
  update a set 순서 = b.순서3 from #tmp_재적 a
    inner join 점포마스터 b on a.점포코드 = b.점포코드 
  
 -- 최종결과
  select * from #tmp_재적 a order by 순서