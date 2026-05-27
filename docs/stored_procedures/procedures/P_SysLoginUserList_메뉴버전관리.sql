/*
  -- 메뉴버전관리
*/

-- P_SysLoginUserList_메뉴버전관리 'u',101,'F','aa','ADMIN'
CREATE proc [dbo].[P_SysLoginUserList_메뉴버전관리]
 @구분    varchar(10)='s',
 @메뉴버전   numeric(18,0)=0,
 @사용여부   varchar(1)='T',
 @알림메시지 varchar(200)='',
 @등록사원코드  varchar(10)='ADMIN'
as

 			 
 if @구분 = 's'
	select * ,(select 사원명 from 사원마스터 where 사원코드 = a.등록사원코드) 등록사원명 
	 from SY_프로그램버전관리 a
	order by 일련번호 desc

 if @구분 = 'i' begin
     
    if (isnull(@메뉴버전,0) = 0 ) begin
       select @메뉴버전 = max(메뉴버전)+1 from SY_프로그램버전관리
     end

     if not exists(select 'x' from SY_프로그램버전관리 where 메뉴버전 = @메뉴버전 )
	    insert into SY_프로그램버전관리(메뉴버전,사용여부,알림메시지,등록사원코드)
		select @메뉴버전,@사용여부,@알림메시지,@등록사원코드

 end
 if @구분 = 'u' begin

        update a 
		   set 사용여부 =@사용여부,
		       알림메시지 = @알림메시지,
			   등록사원코드 = @등록사원코드
		 from SY_프로그램버전관리 a
		where 메뉴버전 = @메뉴버전 


 end 

  if @구분 = 'd' begin 
     delete  from SY_프로그램버전관리  where 메뉴버전 = @메뉴버전 
  end
