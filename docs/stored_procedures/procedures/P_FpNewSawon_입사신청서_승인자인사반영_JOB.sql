 
/* DESC : Daily JoB 으로 돌린다...

   입사신청자에 승인이 나더라도, 위촉예정일에 최종 승인처리가 되게 한다.
   1. 승인상태 = '02' 
   2. 입사예정일 = 당일
   3. 위촉제한_본부승인 = 'Y' => 특별위촉자임...
*/

CREATE proc [dbo].[P_FpNewSawon_입사신청서_승인자인사반영_JOB]
as

  set nocount on;

  declare @TODAY varchar(8) = convert(varchar(8),getdate(),112),
          @위촉예정일 varchar(8),
		  @사원코드   varchar(10),
		  @일련번호   bigint,
		  @본부승인   varchar(1)

-- 특별위촉자
 
 -- 1. 승인건 처리...
    select 일련번호, 입사자_사원코드,입사자_성명, 위촉제한_본부승인, 승인상태, 
	       위촉예정일, 인사반영여부, 인사반영일자,위촉제한_본부승인 
      from 사원_입사신청서 a 
	 where  승인상태 = '02'
	   and  위촉예정일 <= convert(varchar(8),getdate(),112)
	   and  isnull(인사반영여부,'N') = 'N'

	   begin  -- 위촉예정일이 당일자만 인사에 바로 반영	 -- 특별승인건도 처리 시점 ???
			  update hu
				 set 재직구분 = '001' ,  -- 위촉 (001)
					 재직상세 = '101' ,  -- 위촉 (101)
					 위촉일자 = @위촉예정일
					 -- 특별승인여부 , 특별승인일...
				from 사원마스터 hu
			   where 사원코드 = @사원코드 
			   -- 조직변경이력 ?? 시작년월 = 위촉예정일??

			   -- 인사쪽 반영 체크...
			   update a
				  set 인사반영여부 = 'Y' , 인사반영일자 = getdate()
			   from 사원_입사신청서 a
			  where 일련번호 = @일련번호 
			  
              -- 로그인 가능하게 처리 
			  update a 
			    set yn_use = 'T'
			   from sy_sysuser$$ a
			   where no_emp = @사원코드 
	    end	     