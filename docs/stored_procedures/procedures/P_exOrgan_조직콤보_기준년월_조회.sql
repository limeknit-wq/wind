
/*
  조직콤보 자동셋팅시, 조직변경시 처리건. => Mutlie 조직사용자...포함

  P_exOrgan_조직콤보_MULTI_MEGA_test '0000000026','202002','M210194'
							
  P_exOrgan_조직콤보_MULTI_MEGA_test '0000000000','202002','M212825'
						
  P_exOrgan_조직콤보_MULTI_MEGA_test '0000000003','202005','M216652'
						
  P_exOrgan_조직콤보_MULTI_MEGA_test '0000001757','202005','M215695'
						
  P_exOrgan_조직콤보_MULTI_MEGA_test '0000000000','201911','admin'
  P_exOrgan_조직콤보_MULTI_MEGA_test '0000000000','202006','admin'

  select * from 점포마스터 where   점포분류 = '02' order by 순서3
  select * from 점포마스터 where   점포분류 = '01' order by 순서3
  select * from 점포변경이력v where 점포코드 = '0000000001'
*/ 

 /*select distinct 조직권한코드, 조직권한명 from 사원마스터v 
  order by 조직권한코드 
  */
 -- select * from SY_멀티권한V  
create proc [dbo].[P_exOrgan_조직콤보_기준년월_조회]
  @점포코드  varchar(10)=''
 ,@기준년월	 varchar(6)=''
 ,@사원코드  varchar(10) = ''
as
  set nocount on;

  declare @현재년월 varchar(6);

  select @현재년월 = convert(varchar(6),getdate(),112)
  set @기준년월 = case when isnull(@기준년월 ,'') = '' then @현재년월 else @기준년월 end;
  set @기준년월 = left(@기준년월,6);
 
	if @점포코드 ='0000000000'   -- 직상이 회사일때...본부를 가져올때...
       select 점포코드 as code,점포명 as data from  점포변경이력V(nolock)
		where 직상점포코드 = @점포코드 
		  and 사용여부  = 'T'
		  and @기준년월 between 시작년월 and 종료년월
		order by 순서3
	else
	begin 
		 if (@기준년월 = @현재년월) begin  -- 현재시점에서는 사용여부가 'T'인것만 가져오기 

		  select 점포코드 as code,점포명 as data   from  점포변경이력V(nolock)
			where 직상점포코드 = @점포코드 
			  and 사용여부 = 'T'
			  and @기준년월 between 시작년월 and 종료년월
			order by 순서3 
	
		 end
		 else begin  -- 과거자료를 볼때는 사용여부에 상관없이 보여주기.
		   select 점포코드 as code,점포명 as data   from  점포변경이력_시점별V(nolock)
			where 직상점포코드 = @점포코드 
			  and @기준년월 between 시작년월 and 종료년월
			order by 순서3 
		 end
	end
