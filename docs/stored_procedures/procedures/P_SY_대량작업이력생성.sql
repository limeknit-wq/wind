
	/*
	- 프로시저 시작시,,, log 생성
    - 종료시 log 생성...

	
   -- 1. 대량작업로그생성작업 ==> 시작시...
	declare   @A_프로시져명 varchar(200) = object_name(@@procid)
	        , @Rtn_일련번호 bigint   -- 시작시 생성 일련번호
	        , @tmp_일련번호 bigint   -- 종료시,,, 임시.
			, @A_작업사원 varchar(10) = 'admin'
			, @A_작업명   varchar(200) = '영업일보 총괄조회' 
    exec P_SY_대량작업이력생성 'i', @A_프로시져명 , @A_작업명, @A_작업사원, 0, @Rtn_일련번호 output   
	
	-- 해당 프로시저 작업진행..  
	--- ~~~~~~~~ ~~~~
	
	-- 2.대량작업로그생성작업 ==> 종료시..
	exec P_SY_대량작업이력생성 'e', @A_프로시져명 , @A_작업명, @A_작업사원, @Rtn_일련번호, @tmp_일련번호 output  
 


    select * from SY_대량작업이력

   */
   CREATE proc [dbo].[P_SY_대량작업이력생성]
   @구분          varchar(1) = 'i', -- i:시작, e:종료 
   @프로시져명    varchar(200)='',  -- object_name(@@procid)
   @작업명        varchar(200) ='',
   @작업사원      varchar(10)='', 
   @일련번호      bigint = 0 ,
   @업무부문      varchar(100) = '',
   @Rtn_일련번호  bigint output
   as 

  -- if not exists(select 'x' from SY_대량작업이력(nolock) where 일련번호 = @일련번호 ) begin
  -- 1. 시작시 처리...
   if @구분 = 'i' begin  
	   insert into  SY_대량작업이력(프로시져명,작업사원코드,작업명칭, 업무부문)
	   select  @프로시져명, @작업사원,@작업명,@업무부문

	   select @Rtn_일련번호 = SCOPE_IDENTITY();

   end
   -- 2.종료시 처리...
   else begin

      update a  
	     set 종료일시 = getdate(), 작업완료여부 = 'Y'
	    from SY_대량작업이력 a
		where 일련번호 = @일련번호
        
		select @Rtn_일련번호 = @일련번호;
   end 
    
  -- select @Rtn_일련번호 -- return value