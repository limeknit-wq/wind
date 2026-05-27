
/*
  사용자 메뉴 접속 로그

*/
 

CREATE proc [dbo].[P_SY_MENU_ACCESS_메뉴접속로그]
 @사원코드    nvarchar(10)='',
 @메뉴코드    nvarchar(10)='',
 @메뉴버전    numeric(18,0)=0
 as
   set nocount on;
   declare @Max_메뉴버전 numeric(18,0)=0,
           @Max_알림메시지 varchar(300)=''

   insert into SY_MENU_ACCESS_LOG(사원코드,메뉴코드)
   select @사원코드,@메뉴코드 

   
   select @Max_메뉴버전 = max(메뉴버전) from SY_프로그램버전관리	   

   if @메뉴버전 <> @Max_메뉴버전 begin 

       select @Max_알림메시지 = 알림메시지  
	     from SY_프로그램버전관리 
		where 메뉴버전 = @Max_메뉴버전

       if (isnull(@Max_알림메시지,'') ='' ) set @Max_알림메시지 = ' 변경[수정]된 프로그램이 존재 합니다!!  원활한 사용을 위하여 재로그인 하시기 바랍니다.';

       Raiserror(@Max_알림메시지,16, -1, '', '', '');
	   return -1;

   end
   
    
  -- EXEC P_SY_MENU_ACCESS_메뉴접속로그 'ADMIN','MN0101003','102'

   --select * from SY_MENU_ACCESS_LOG order by 시스템일자 desc

   /*
   insert into SY_프로그램버전관리(메뉴버전,사용여부)
   select 102,'T'

   select * from SY_프로그램버전관리

   create table SY_프로그램버전관리(
    일련번호      bigint not null identity(1,1),
	메뉴버전      numeric(18,0)  not null default 0,
	사용여부      varchar(1) not null default 'T',
	등록사원코드  varchar(10) not null default 'ADMIN',
	등록일자      datetime not null default getdate(),
	primary key(일련번호)
	)
	*/
   
