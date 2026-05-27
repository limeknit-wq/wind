
/*
  조직콤보 자동셋팅시, 조직변경시 처리건. => Mutlie 조직사용자...포함

  P_exOrgan_조직콤보_MULTI '0000000342','201905','000088'
  select * from 점포마스터 where   점포분류 = '02' order by 순서3
*/
create proc [dbo].[P_exOrgan_조직콤보_MULTI_후보자등록]
  @점포코드  varchar(10)=''
 ,@기준년월	 varchar(6)=''
 ,@사원코드  varchar(10) = ''
as
  set nocount on;

  declare @현재년월 varchar(6) ,
          @점포분류 varchar(2) ,
		  @조직권한 varchar(2) 

  select @현재년월 = convert(varchar(6),getdate(),112)
   
 -- if exists(select 'x' from 점포마스터 where 점포코드 = @점포코드 and 점포분류 = '02') -- 본부는 순서3을 타게하고, 나머지는 가나다순으로...

  select @조직권한 = 조직권한코드 from 사원마스터v where 사원코드 = @사원코드 
  select @점포분류 = 점포분류 from 점포마스터 where 점포코드 = @점포코드

 if exists( select 'x' from SY_멀티조직권한관리V where 사원코드 = @사원코드 ) begin
    
	if (@점포코드 = '0000000001' )  
	   select 점포코드 as code,점포명 as data, a.점포구분 from  점포변경이력V a
	     inner join ( select distinct 본부 from SY_멀티조직권한관리V where 사원코드 = @사원코드 ) b 
		        on a.점포코드 = b.본부 
		where 직상점포코드 = @점포코드 
		  and 사용여부 = 'T'
		  and convert(varchar(6),getdate(),112) between 시작년월 and 종료년월
		order by 순서3
    
	 else 
	    begin
		  if @점포분류 ='05'
		      select 점포코드 as code,점포명 as data , 점포구분  from  점포변경이력V
		      where 직상점포코드 = @점포코드 
		        and 사용여부 = 'T'
		        and @기준년월 between 시작년월 and 종료년월
		     order by 점포명 
		  else
		      select 점포코드 as code,점포명 as data, a.점포구분 from  점포변경이력V a
				 inner join ( select distinct 지점 from SY_멀티조직권한관리V where 사원코드 = @사원코드 ) b 
						on a.점포코드 = b.지점 
				where 직상점포코드 = @점포코드 
				  and 사용여부 = 'T'
				  and convert(varchar(6),getdate(),112) between 시작년월 and 종료년월
				order by 순서3

            --  select 지점 as code,지점명 as data from SY_멀티조직권한관리V where 사원코드 = @사원코드
	         -- order by 순서3 
	    end		   
	  
 end 

 else begin
  if @점포코드 ='0000000001'   -- 직상이 회사일때...본부를 가져올때...
       select 점포코드 as code,점포명 as data, 점포구분 from  점포변경이력V
		where 직상점포코드 = @점포코드 
		  and 사용여부 = 'T'
		  and convert(varchar(6),getdate(),112) between 시작년월 and 종료년월
		order by 순서3

  else
     
	 if (@기준년월 = @현재년월) begin  -- 현재시점에서는 사용여부가 'T'인것만 가져오기 

	  select 점포코드 as code,점포명 as data , 점포구분  from  점포변경이력V
		where 직상점포코드 = @점포코드 
		  and 사용여부 = 'T'
		  and @기준년월 between 시작년월 and 종료년월
		order by 점포명 

	 end
	 else begin  -- 과거자료를 볼때는 사용여부에 상관없이 보여주기.
	   select 점포코드 as code,점포명 as data , 점포구분  from  점포변경이력_시점별V
		where 직상점포코드 = @점포코드 
		  --and 사용여부 = 'T'
		  and @기준년월 between 시작년월 and 종료년월
		order by 점포명 
     end
  end 

   