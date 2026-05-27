
 -- P_후보자생성멀티조직 'admin'
 -- P_후보자생성멀티조직 'M216372'
CREATE proc [dbo].[P_후보자생성멀티조직]
@사원코드  varchar(10) = ''
as
  set nocount on; 

  
  -- select * from 사원점포변경이력v where 사원코드 ='admin'
   
  if not exists(select 'x' from SY_멀티조직권한관리V (NOLOCK)
              where 사원코드 = @사원코드 
			  and convert(varchar(6),getdate(),112) between 시작년월 and 종료년월) 
	begin
     
	  

		select	'' as 점포코드, '- 전체 -' as 점포명, '' as 점포분류,'' as 직상점포코드, 0 as 순서

		union all

		select	점포코드 ,점포명, 점포분류, 직상점포코드 , 순서3 as 순서 
		from	점포변경이력V (NOLOCK)
		where	점포코드 <> '0000000000'
		and		사용여부 = 'T'
		--and		convert(varchar(6), getdate() ,112) between 시작년월 and 종료년월
		and		convert(varchar(6),dateadd(m,2,getdate()),112) between 시작년월 and 종료년월
			   
			  
		order by  순서,점포분류,점포코드

                
    end
  else begin
   
		   select * into #tmp_조직정보
			 from (
			    select	'' as 점포코드, '- 전체 -' as 점포명, '' as 점포분류,'' as 직상점포코드, 0 as 순서

		        union  
				 select distinct b.점포코드,b.점포명, b.점포분류,b.직상점포코드, b.순서3 as 순서 
				   from 사원점포변경이력v a (NOLOCK)
					 inner join 점포마스터 b (NOLOCK) on a.채널 = b.점포코드                             
					 where 사원코드 = @사원코드 
					   and convert(varchar(6),getdate(),112) between 시작년월 and 종료년월

				 union 
				  select distinct b.점포코드,b.점포명, b.점포분류,b.직상점포코드, b.순서3 as 순서 
				   from 사원점포변경이력v a (NOLOCK)
					 inner join 점포마스터 b (NOLOCK) on a.본부  = b.점포코드                             
					 where 사원코드 = @사원코드 
					   and convert(varchar(6),getdate(),112) between 시작년월 and 종료년월

				 union 
				  select distinct b.점포코드,b.점포명, b.점포분류,b.직상점포코드, b.순서3 as 순서
				   from 사원점포변경이력v a (NOLOCK)
					 --inner join 점포마스터 b on a.지사 = b.점포코드                             
					 inner join 점포마스터 b (NOLOCK) on a.지점 = b.점포코드                             
					 where 사원코드 =@사원코드 
					   and convert(varchar(6),getdate(),112) between 시작년월 and 종료년월

				 union 
				  select distinct b.점포코드,b.점포명, b.점포분류,b.직상점포코드, b.순서3 as 순서
				   from 사원점포변경이력v a (NOLOCK)
					 inner join 점포마스터 b (NOLOCK) on a.팀 = b.점포코드                             
					 where 사원코드 =@사원코드 
					   and convert(varchar(6),getdate(),112) between 시작년월 and 종료년월

                 --- 멀티조직권한 추가....
				 union
				  select distinct b.점포코드,b.점포명, b.점포분류,b.직상점포코드, b.순서3 as 순서 
				   from SY_멀티조직권한관리V a (NOLOCK)
					 --inner join 점포마스터 b on a.채널 = b.점포코드                             
					  inner join 점포마스터 b (NOLOCK) on a.사업단 = b.점포코드                             
					 where 사원코드 =@사원코드 
					   and convert(varchar(6),getdate(),112) between 시작년월 and 종료년월
				union
                 select distinct b.점포코드,b.점포명, b.점포분류,b.직상점포코드, b.순서3 as 순서 
				   from SY_멀티조직권한관리V a (NOLOCK)
					 inner join 점포마스터 b (NOLOCK) on a.본부 = b.점포코드                             
					 where 사원코드 =@사원코드 
					   and convert(varchar(6),getdate(),112) between 시작년월 and 종료년월
				 union
				  select distinct b.점포코드,b.점포명, b.점포분류,b.직상점포코드, b.순서3 as 순서
				   from SY_멀티조직권한관리V a (NOLOCK)
					 --inner join 점포마스터 b on a.지사 = b.점포코드                             
					  inner join 점포마스터 b (NOLOCK) on a.지점 = b.점포코드 
					 where 사원코드 =@사원코드 
					   and convert(varchar(6),getdate(),112) between 시작년월 and 종료년월
				 
                union
				  select	점포코드 ,점포명, 점포분류, 직상점포코드 , 순서3 as 순서 
					from	점포변경이력V (NOLOCK)
					where	점포분류 = '06'
					and		사용여부 = 'T'
					and		convert(varchar(6),getdate(),112) between 시작년월 and 종료년월

				union 
				select	점포코드 ,점포명, 점포분류, a.직상점포코드 , 순서3
				from		점포변경이력V a (NOLOCK)
				inner join SY_멀티조직권한관리V b (NOLOCK)
				on b.사원코드 =@사원코드  
				where	a.점포코드 <> '0000000000'
				and		ISNULL(a.사용여부,'') = 'T'
				and		ISNULL(a.점포분류,'') > '02'
				--and		convert(varchar(6), getdate() ,112) between 시작년월 and 종료년월
				and		convert(varchar(6),dateadd(m,2,getdate()),112) between a.시작년월 and a.종료년월
				and		case when b.조직권한코드 = '02' then '1' else '2' end = '1'

				union 
				select	점포코드 ,점포명, 점포분류, a.직상점포코드 , 순서3
				from		점포변경이력V a (NOLOCK)
				inner join SY_멀티조직권한관리V b  (NOLOCK)
				on b.사원코드 =@사원코드  
				where	a.점포코드 <> '0000000000'
				and		ISNULL(a.사용여부,'') = 'T'
				and		ISNULL(a.점포분류,'') > '04'
				--and		convert(varchar(6), getdate() ,112) between 시작년월 and 종료년월
				and		convert(varchar(6),dateadd(m,2,getdate()),112) between a.시작년월 and a.종료년월
				and		case when b.조직권한코드 = '04' then '1' else '2' end = '1'

				union 
				select	점포코드 ,점포명, 점포분류, a.직상점포코드 , 순서3
				from	점포변경이력V a (NOLOCK)
				inner join SY_멀티조직권한관리V b  (NOLOCK)
				on b.사원코드 =@사원코드  
				where	a.점포코드 <> '0000000000'
				and		ISNULL(a.사용여부,'') = 'T'
				and		ISNULL(a.점포분류,'') > '05'
				--and		convert(varchar(6), getdate() ,112) between 시작년월 and 종료년월
				and		convert(varchar(6),dateadd(m,2,getdate()),112) between a.시작년월 and a.종료년월
				and		case when b.조직권한코드 = '05' then '1' else '2' end = '1'

		   ) A 

		   SELECT distinct * FROM #tmp_조직정보
		   order by 순서 
  end

