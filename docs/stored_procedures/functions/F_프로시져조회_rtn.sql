-- Type: SQL_SCALAR_FUNCTION


create FUNCTION [dbo].[F_프로시져조회_rtn] 
(	
  @조회문자			    AS	NVARCHAR(50)  
)

RETURNS varchar(50)
AS
 begin
     declare @aa varchar(100)
	 
   select @aa = 프로시저명 from (
	   select top 1 name as 프로시저명
		from	sys.sysobjects O
				join sys.syscomments C
				on O.id = C.id
		where	O.xtype = 'P'
		and		C.text like '%' + @조회문자 + '%'
  ) AA
		return @aa
 end