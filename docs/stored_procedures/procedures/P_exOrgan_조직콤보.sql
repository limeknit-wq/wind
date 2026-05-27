
/*
  조직콤보 자동셋팅시, 조직변경시 처리건.

  P_exOrgan_조직콤보  '0000000001','201101'
  select * from 점포마스터 where   점포분류 = '02' order by 순서3
*/
CREATE proc [dbo].[P_exOrgan_조직콤보]
  @점포코드  varchar(10)=''
 ,@기준년월	 varchar(6)=''
 ,@사원코드  varchar(10) = ''
as
  set nocount on;

  declare @현재년월 varchar(6) 
  select @현재년월 = convert(varchar(6),getdate(),112)
   
 -- if exists(select 'x' from 점포마스터 where 점포코드 = @점포코드 and 점포분류 = '02') -- 본부는 순서3을 타게하고, 나머지는 가나다순으로...

  if @점포코드 ='0000000000'   -- 직상이 회사일때...본부를 가져올때...
       select 점포코드 as code,점포명 as data from  점포변경이력V
		where 직상점포코드 = @점포코드 
		  and 사용여부 = 'T'
		  and convert(varchar(6),getdate(),112) between 시작년월 and 종료년월
		order by 순서3

  else
     
	 if (@기준년월 = @현재년월) begin  -- 현재시점에서는 사용여부가 'T'인것만 가져오기 

	  select 점포코드 as code,점포명 as data   from  점포변경이력V
		where 직상점포코드 = @점포코드 
		  and 사용여부 = 'T'
		  and @기준년월 between 시작년월 and 종료년월
		order by 점포명 

	 end
	 else begin  -- 과거자료를 볼때는 사용여부에 상관없이 보여주기.
	   select 점포코드 as code,점포명 as data   from  점포변경이력_시점별V
		where 직상점포코드 = @점포코드 
		  --and 사용여부 = 'T'
		  and @기준년월 between 시작년월 and 종료년월
		order by 점포명 
     end
 


