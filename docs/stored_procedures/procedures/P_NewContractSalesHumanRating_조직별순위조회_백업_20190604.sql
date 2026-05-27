
  /*
  DESC : 조직별 마감 순위...
  IC,Kim  2019.04.17
  */

-- P_NewContractSalesHumanRating_조직별순위조회_백업_20190604 '201901', '2', '','0000000001','팀'   
create proc [dbo].[P_NewContractSalesHumanRating_조직별순위조회_백업_20190604]
 @업적년월    varchar(6)='', 
 @순위조건    varchar(10)='',   -- 1: MC , 2: 월납, 3 : 건수 
 @생손보      varchar(10)='',   -- '': 전체, L : 생보, N : 손보
 @점포코드    varchar(10)='',
 @조직단위    varchar(10)=''    -- 팀, 지점
 as
  set nocount on;

  declare @접수상태 varchar(20) = '정산'

  select 사원코드, sum(신계약건수) 건수, 
         sum(MC) as MC, 
		 0 as 전월MC,
		 0 as 월납,
		 0 as 비월납,
		 0 as 일시납 
   into #tmp_조직별마감순위   -- drop table #tmp_조직별마감순위
   from 계약_유지율_보험사별 a(nolock) 
   inner join sy_hrcode c(nolock) on a.보험사코드 = c.CD_CODE and c.cl_code = 'IS01' and c.STR_RELATION2 like @생손보+'%' -- 'L' -- 생보만.  --and c.yn_use = 'T' --
  where  a.산출년월 =   @업적년월 
  group by a.사원코드 
   
   -- select * from #tmp_조직별마감순위

	  if not exists (select 1 from 신계약마스터v where left(계약일자,6) = @업적년월 and 접수상태 = '정산')
	     begin
		    set @접수상태 = '접수';
		 end 

       select 모집인사원코드 
	          , sum(case when 납입방법 = '월납'                 then isnull(월납P,0) else 0 end) as 월납
			  , sum(case when 납입방법 not in ('월납','일시납') then isnull(월납P,0) else 0 end) as 비월납
			  , sum(case when 납입방법 = '일시납'               then isnull(실납입보험료,0) else 0 end) as 일시납 
		into #tmp_신계약납방별금액 -- drop table #tmp_신계약납방별금액
	     from 신계약마스터v 
		where left(계약일자,6) =  @업적년월 
		  and 접수상태 = @접수상태
        group by 모집인사원코드

      -- 전월MC구하기
		 select 사원코드, 
				 sum(MC) as MC 
		   into #tmp_전월MC   -- drop table #tmp_전월MC
		   from 계약_유지율_보험사별 a(nolock) 
		   inner join sy_hrcode c(nolock) on a.보험사코드 = c.CD_CODE and c.cl_code = 'IS01' and c.STR_RELATION2 like  @생손보+'%' -- 'L' -- 생보만.  --and c.yn_use = 'T' --
		  where  a.산출년월 =  @업적년월 
		  group by a.사원코드 

      update a 
	     set 월납 = b.월납, 
		     비월납 = b.비월납,
			 일시납 = b.일시납
	   from #tmp_조직별마감순위 a
	   inner join #tmp_신계약납방별금액 b on a.사원코드 = b.모집인사원코드

	    update a 
	     set 전월MC = b.MC
	   from #tmp_조직별마감순위 a
	   inner join #tmp_전월MC b on a.사원코드 = b.사원코드
	    

	   -- drop table #tmp_조직별마감결과
	   create table #tmp_조직별마감결과(
	    본부명      varchar(80) ,
		지점명      varchar(80) ,
		지점코드    varchar(10) ,
		팀명        varchar(80) ,
		팀코드      varchar(10) ,

		직상점포    varchar(10) ,
		소속장      varchar(80) ,
		건수        int default 0,
		MC          numeric(18,0) default 0,
		전월MC      numeric(18,0) default 0,
		월납        numeric(18,0) default 0,
		비월납      numeric(18,0) default 0,
		일시납	    numeric(18,0) default 0
	   )

	   if @조직단위 = '팀' begin
		   insert into #tmp_조직별마감결과 (본부명, 지점명,지점코드, 팀명,팀코드,직상점포,  건수, MC, 전월MC, 월납, 비월납, 일시납)
		   select hu.본부명, hu.지점명,hu.지점, hu.팀명, hu.팀 , hu.팀, 
				  sum(a.건수) 건수, sum(a.MC) MC, sum(a.전월MC) 전월MC , sum(a.월납) 월납, sum(a.비월납) 비월납, sum(a.일시납) 일시납
			from #tmp_조직별마감순위 a
			inner join 사원마스터v hu on a.사원코드 = hu.사원코드 
			inner join F_ORG_TopDown(@점포코드) OG on hu.직상점포코드 = OG.점포코드
			where (월납+비월납+일시납) > 0 
			 group by  hu.본부명, hu.지점명,hu.지점, hu.팀명, hu.팀

			 
			 update a set 소속장 =  hu.사원명 
			    from #tmp_조직별마감결과 a
			    left outer join 점포_수수료지사장이력 b on a.팀코드 = b.점포코드
				    and  b.종료년월 = ( select max(종료년월) from 점포_수수료지사장이력 where 점포코드 = b.점포코드)
                left outer join 사원마스터 hu on b.사원코드 = hu.사원코드 

			--	select * from #tmp_조직별마감결과
       end

      if @조직단위 = '지점' begin
		   insert into #tmp_조직별마감결과 (본부명, 지점명,지점코드, 직상점포, 건수, MC, 전월MC, 월납, 비월납, 일시납)
		   select hu.본부명, hu.지점명, hu.지점, hu.지점,  
				  sum(a.건수) 건수, sum(a.MC) MC, sum(a.전월MC) 전월MC , sum(a.월납) 월납, sum(a.비월납) 비월납, sum(a.일시납) 일시납
			from #tmp_조직별마감순위 a
			inner join 사원마스터v hu on a.사원코드 = hu.사원코드 
			inner join F_ORG_TopDown(@점포코드) OG on hu.직상점포코드 = OG.점포코드
			where (월납+비월납+일시납) > 0 
			 group by  hu.본부명, hu.지점명 ,hu.지점 
			
			 update a set 소속장 =  hu.사원명 
			    from #tmp_조직별마감결과 a
			    left outer join 점포_수수료지사장이력 b on a.지점코드 = b.점포코드
				    and  b.종료년월 = ( select max(종료년월) from 점포_수수료지사장이력 where 점포코드 = b.점포코드)
                left outer join 사원마스터 hu on b.사원코드 = hu.사원코드 

       end

   if (@순위조건 = '1' )
       select  a.*, MC- 전월MC as 전월대비
	    from #tmp_조직별마감결과 a 
		inner join F_ORG_TopDown(@점포코드) OG on a.직상점포 = OG.점포코드
		where (월납+비월납+일시납) > 0 
		order by MC desc

	 if (@순위조건 = '2' )
       select a.*, MC- 전월MC as 전월대비
	    from #tmp_조직별마감결과 a 
		inner join F_ORG_TopDown(@점포코드) OG on a.직상점포 = OG.점포코드
		where (월납+비월납+일시납) > 0 
		order by 월납 desc

	 if (@순위조건 = '3' )
       select a.*, MC- 전월MC as 전월대비
	    from #tmp_조직별마감결과 a 
		inner join F_ORG_TopDown(@점포코드) OG on a.직상점포 = OG.점포코드
		where (월납+비월납+일시납) > 0 
		order by 건수 desc

