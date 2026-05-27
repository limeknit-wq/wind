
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
CREATE proc [dbo].[P_exOrgan_조직콤보_MULTI_MEGA_test]
  @점포코드  varchar(10)=''
 ,@기준년월	 varchar(6)=''
 ,@사원코드  varchar(10) = ''
as
  set nocount on;

  declare @현재년월 varchar(6) ,
          @점포분류 varchar(2) ,
		  @조직권한 varchar(2) ,
		  @사용여부 varchar(10) = 'T';

  select @현재년월 = convert(varchar(6),getdate(),112)
  
  set @기준년월 = case when isnull(@기준년월 ,'') = '' then @현재년월 else @기준년월 end;
  set @기준년월 = left(@기준년월,6);
  set @사용여부 = case when @현재년월 = @기준년월 then 'T' else '' end;

 -- if exists(select 'x' from 점포마스터 where 점포코드 = @점포코드 and 점포분류 = '02') -- 본부는 순서3을 타게하고, 나머지는 가나다순으로...

  select   @조직권한 =  조직권한코드 from 사원마스터v(nolock) where 사원코드 = @사원코드 -- 'M216652'  
  select   @점포분류 = 점포분류  from 점포마스터(nolock) where 점포코드 = @점포코드  -- '0000000003'

  -- select * from SY_멀티권한V where 사원코드 ='M216652' 

 if exists( select 'x' from SY_멀티권한V(nolock) where 사원코드 = @사원코드 and 조직권한구분 = 
      case @점포분류 when '00' then '01'
	                 when '01' then '02'
					 when '02' then '04'
					 when '04' then '05'
					 when '05' then '06'
	  end
	  ) begin
    
	if (@점포코드 = '0000000000' )  -- 회사...레벨,,,  사업단을 멀티로 ???
	   select 점포코드 as code,점포명 as data from  점포변경이력V a(nolock)
	     inner join ( select distinct 사업단 from SY_멀티권한V (nolock) where 사원코드 = @사원코드 and 조직권한구분 ='01' ) b 
		        on a.점포코드 = b.사업단 
		where 직상점포코드 = @점포코드 
		  and 사용여부 like @사용여부+'%'
		  and @기준년월 between 시작년월 and 종료년월
		order by 순서3
    
	 else 
	    begin
		  -- 사업단이 들어왔을때....하위,,본부찾기  ----------------------------------------------------------------------
		  -- 점포분류=사업단, 조직권한=본부레벨
		 if (@점포분류 = '01' and @조직권한 ='02') begin
		       -- 본인 기본소속 본부
		       select 점포코드 as code,점포명 as data from  점포변경이력V a(nolock)
				 inner join ( select distinct 본부 from 사원마스터V (nolock) where 사원코드 = @사원코드 ) b  on a.점포코드 = b.본부 
				where 직상점포코드 =  @점포코드 
				  and 사용여부 like @사용여부+'%'
				  and @기준년월 between 시작년월 and 종료년월  

				union 
				-- 멀티권한 소속 본부
				 select  본부, 본부명 from SY_멀티권한V a(nolock)
				  where 사원코드 = @사원코드
				    and 조직권한구분 ='02'   
				    and @기준년월 between 시작년월 and 종료년월 
          end

		  if @점포분류 = '02'  -- 본부가 들어왔을때....하위,,지점찾기
		        

				 -- 본인 기본소속 지점
		       select 점포코드 as code,점포명 as data from  점포변경이력V a(nolock)
				 inner join ( select distinct 지점 from 사원마스터V (nolock) where 사원코드 = @사원코드 ) b  on a.점포코드 = b.지점 
				where 직상점포코드 =  @점포코드 
				  and 사용여부 like @사용여부+'%'
				  and @기준년월 between 시작년월 and 종료년월  

				union 
				-- 멀티권한 소속 지점
				 select  지점, 지점명 from SY_멀티권한V a(nolock)
				  where 사원코드 = @사원코드
				    and 조직권한구분 ='04'   
				    and @기준년월 between 시작년월 and 종료년월 
            /*
		       select 점포코드 as code,점포명 as data from  점포변경이력V a
				 inner join ( select distinct 지점 from SY_멀티권한V where 사원코드 = @사원코드  and 조직권한구분 ='04') b 
						on a.점포코드 = b.지점 
				where 직상점포코드 =  @점포코드 
				  and 사용여부 = 'T'
				  and convert(varchar(6),getdate(),112) between 시작년월 and 종료년월
				order by 순서3
            */


		  if @점포분류 ='04'  --  지점이 들어왔을때....하위,,센터찾기

		       /* select 점포코드 as code,점포명 as data from  점포변경이력V a
				 inner join ( select distinct 센터 from SY_멀티권한V where 사원코드 = @사원코드  and 조직권한구분 ='05') b 
						on a.점포코드 = b.센터 
				where 직상점포코드 =  @점포코드 
				  and 사용여부 = 'T'
				  and convert(varchar(6),getdate(),112) between 시작년월 and 종료년월
				--order by 순서3
				*/
				-- 본인 기본소속 지점
		       select 점포코드 as code,점포명 as data from  점포변경이력V a(nolock)
				 inner join ( select distinct 센터 from 사원마스터V(nolock) where 사원코드 = @사원코드 ) b  on a.점포코드 = b.센터 
				where 직상점포코드 =  @점포코드 
				  and 사용여부 like @사용여부+'%'
				  and @기준년월 between 시작년월 and 종료년월  

				union 

				-- 멀티권한 소속 지점
				 select  센터, 센터명 from SY_멀티권한V a(nolock)
				  where 사원코드 = @사원코드
				    and 조직권한구분 ='05'   
				    and @기준년월 between 시작년월 and 종료년월 

		  if @점포분류 ='05'  --  센터가 들어왔을때....하위,,팀찾기 
		  		 
		       select 점포코드 as code,점포명 as data from  점포변경이력V a(nolock)
				 inner join ( select distinct 팀 from SY_멀티권한V(nolock) where 사원코드 = @사원코드  and 조직권한구분 ='06') b 
						on a.점포코드 = b.팀 
				where 직상점포코드 =  @점포코드 
				  and 사용여부 like @사용여부+'%'
				  and @기준년월 between 시작년월 and 종료년월
				order by 순서3
				 
	    end		   
	  
 end 

 else begin  ---------  멀티권한자가 아닌 일반인....

  if @점포코드 ='0000000000'   -- 직상이 회사일때...본부를 가져올때...
       select 점포코드 as code,점포명 as data from  점포변경이력V(nolock)
		where 직상점포코드 = @점포코드 
		  and 사용여부 like @사용여부+'%'
		  and @기준년월 between 시작년월 and 종료년월
		order by 순서3

  else
    begin 
		 if (@기준년월 = @현재년월) begin  -- 현재시점에서는 사용여부가 'T'인것만 가져오기 

		  select 점포코드 as code,점포명 as data   from  점포변경이력V(nolock)
			where 직상점포코드 = @점포코드 
			  and 사용여부 like @사용여부+'%'
			  and @기준년월 between 시작년월 and 종료년월
			order by 순서3 

		 end
		 else begin  -- 과거자료를 볼때는 사용여부에 상관없이 보여주기.
		   select 점포코드 as code,점포명 as data   from  점포변경이력_시점별V(nolock)
			where 직상점포코드 = @점포코드 
			  --and 사용여부 = 'T'
			  and @기준년월 between 시작년월 and 종료년월
			order by 순서3 
		 end
	end
  end 
