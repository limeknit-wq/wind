/*
    - 점포규정관리 
	- IC,KIM
	- 2016.03.24
*/
--  exec P_OrgRulMag_점포규정관리 's','201603','',''
--  exec P_OrgRulMag_점포규정관리 'i','J01','K8',0,'201501','999912','500000','0.0123','0.0011',0,0,0,'23','2000',0,'rtests',2,'120006' 
 
 CREATE proc [dbo].[P_OrgRulMag_점포규정관리]
   @GBN            nvarchar(1) = '', 
   @점포구분       nvarchar(5) = '', -- 공통코드, select * from SY_HRCODE where CL_CODE in ('IS21')
   @등급           nvarchar(10) = '', -- 'IS65'
   @일련번호       bigint = 0,
   @시작년월       nvarchar(6)  = '',
   @종료년월       nvarchar(6)  = '',
   @기본경비       numeric(18,0) =0,
   @비례경비       numeric(18,4) =0,
   @위험충당금1    numeric(18,4) =0,
   @리쿠르팅1      numeric(18,4) =0, -- (-)
   @위험충당금2    numeric(18,4) =0,  
   @익월지급율     numeric(18,4) =0,
   @최종지급율     numeric(18,4) =0,
   @최종공제비율   numeric(18,4) =0,
   @비고           nvarchar(200) ='',
   @정렬순서       int = 0,
   @등록사원코드   nvarchar(10) =''
as
set nocount on
  
  if @GBN= 'i' and exists(select 'x' from 점포_규정관리 where 점포구분 = @점포구분 and 등급 = @등급 and 일련번호 = @일련번호 )
     set @GBN = 'u'
	  

  if (@GBN = 'i') begin
     
   -- /// 기존거 날짜변경하고..
   update a
      set a.종료년월 = convert(char(6),DATEADD(month,-1,@시작년월+'01'),112)
     from 점포_규정관리 a
    where a.점포구분 = @점포구분
	  and a.등급 = @등급
	  and a.일련번호 = ( select max(일련번호) from 점포_규정관리 
		                  where 점포구분 = a.점포구분
						    and 등급 = a.등급)
   -- 신규들어오는거 등록.
     insert into 점포_규정관리 (점포구분,등급,시작년월,종료년월,기본경비,비례경비,위험충당금1,위험충당금2,리쿠르팅1, 
	                            익월지급율,최종지급율,최종공제비율,비고,정렬순서,등록사원코드,수정사원코드)
     select @점포구분,@등급,@시작년월,@종료년월,@기본경비,@비례경비,@위험충당금1,@위험충당금2,@리쿠르팅1, 
	                            @익월지급율,@최종지급율,@최종공제비율,@비고,@정렬순서,@등록사원코드,@등록사원코드
  end
   

  if (@GBN = 'u') begin  --수정
    
	 update 점포_규정관리 
	    set 
			 점포구분      =@점포구분     
			,등급          =@등급         			
			,시작년월      =@시작년월     
			,종료년월      =@종료년월     
			,기본경비      =@기본경비     
			,비례경비      =@비례경비     
			,위험충당금1   =@위험충당금1  
			,리쿠르팅1     =@리쿠르팅1    
			,위험충당금2   =@위험충당금2   
			,익월지급율    =@익월지급율   
			,최종지급율    =@최종지급율   
			,최종공제비율  =@최종공제비율 
			,비고          =@비고         
			,정렬순서      =@정렬순서     
			,수정사원코드  =@등록사원코드
			,수정일자      = getdate()
       where 점포구분 = @점포구분 and 등급 = @등급 and 일련번호 = @일련번호
  end

  if (@GBN='d') begin  -- 삭제
        
	  delete from 점포_규정관리 where 점포구분 = @점포구분 and 등급 = @등급 and 일련번호 = @일련번호 

  end


