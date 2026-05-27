-- Type: SQL_INLINE_TABLE_VALUED_FUNCTION

CREATE FUNCTION [dbo].[F_프로시져조회] 
(	
  @조회문자			    AS	NVARCHAR(50)  
)

RETURNS TABLE
AS
 
	RETURN

	   select  top 1 name as 프로시저명
		from	sys.sysobjects O
				join sys.syscomments C
				on O.id = C.id
		where	O.xtype = 'P'
		and		C.text like '%' + @조회문자 + '%'