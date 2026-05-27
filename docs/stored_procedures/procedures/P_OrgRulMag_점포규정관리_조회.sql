/*
    - 점포규정관리 
	- IC,KIM
	- 2016.03.24
*/
--  exec P_OrgRulMag_점포규정관리_조회 's','201605',NULL,NULL 
 CREATE proc [dbo].[P_OrgRulMag_점포규정관리_조회]
   @GBN            nvarchar(1) = '',
   @기준년월       nvarchar(6) = '',
   @점포구분       nvarchar(5) = '', -- 공통코드, select * from SY_HRCODE where CL_CODE in ('IS21')
   @등급           nvarchar(10) = ''  -- 'IS65'
    
as
set nocount on
   
   if @GBN='s' begin
      if(@점포구분 is NULL) set @점포구분 = ''
	  if(@등급 is NULL) set @등급=''

	  select * 
	    from 점포_규정관리
	   where 점포구분 like @점포구분+'%' 
	     and 등급  like    @등급+'%' 
		 and @기준년월 between 시작년월 and 종료년월
	  order by 정렬순서

  end
  if @GBN='h' begin 

	  select * , (select 사원명 from 사원마스터 where 사원코드 = a.수정사원코드) as 사원명
	    from 점포_규정관리 a
	   where 점포구분 =  @점포구분
	     and 등급 =      @등급 
	  order by 종료년월 desc

  end

   
