-- Type: SQL_TABLE_VALUED_FUNCTION

 
/************************************************************
      
 DESC :	 메뉴 상위메뉴 -> 하위메뉴 
 ************************************************************/
   
 --  select * from dbo.F_MENU_TopDown('MN0603')

CREATE FUNCTION [dbo].[F_MENU_TopDown]
(  
  @메뉴코드    varchar(15) = '' 
)

RETURNS @Menu Table
(
  lvl				int,  
  CD_PROGRAM		varchar(15),  -- 메뉴코드
  NM_PROGRAM		varchar(100), -- 메뉴명
  CD_PARENT         varchar(15),  -- 직상메뉴
  NO_LEVEL			varchar(8),   -- 메뉴레벨
  CD_PROGRAMGBN		varchar(50),  -- 메뉴구분 
  YN_USE			varchar(1)    -- 사용여부  
)
AS
BEGIN
--WITH    

   declare @lvl as int
   select @lvl = 0 -- @OG_LEVEL

   -- 0.기준 조직 저장 : 조직코드에 따라 하위가 보여지게... 기본회사 : 0000000001 
   insert into @Menu(lvl, CD_PROGRAM,NM_PROGRAM,CD_PARENT,NO_LEVEL,CD_PROGRAMGBN,YN_USE)
   select @lvl,CD_PROGRAM,NM_PROGRAM,CD_PARENT,NO_LEVEL,CD_PROGRAMGBN,YN_USE
     from SY_MENU_MST AS a (nolock) 
    where CD_PROGRAM = case when @메뉴코드='' then CD_PROGRAM else @메뉴코드 end  
	  and YN_USE = '1'  -- 살아있는 조직..
	   

   While (@@ROWCOUNT > 0) 
   begin
       set @lvl = @lvl + 1 

       insert into @Menu(lvl, CD_PROGRAM,NM_PROGRAM,CD_PARENT,NO_LEVEL,CD_PROGRAMGBN,YN_USE)
       select @lvl,a.CD_PROGRAM,a.NM_PROGRAM,a.CD_PARENT,a.NO_LEVEL,a.CD_PROGRAMGBN,a.YN_USE
	     from SY_MENU_MST a (nolock), @Menu  AS b  
        where b.lvl = @lvl-1   
		  and a.YN_USE = '1'
		  and a.CD_PARENT = b.CD_PROGRAM  
		      
	    

   end 
        
	RETURN 

END 



 

  


