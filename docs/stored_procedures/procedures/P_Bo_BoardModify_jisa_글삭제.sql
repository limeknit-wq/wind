
/*
  게시판 글 논리 삭제.
  2016.09.29
  IC,KIM
*/

 create proc [dbo].[P_Bo_BoardModify_jisa_글삭제]
 @BOARD_TABLE      nvarchar(30) ='',
 @IDX              bigint=0
 as
  set nocount on;
   
    DECLARE @SQL NVARCHAR(500)=''

	--set @SQL =' if not exists(select ''x'' from '+@BOARD_TABLE+' where Parent
	 
	set @SQL =    ' UPDATE '+@BOARD_TABLE+' SET DELYN = 1 WHERE  IDX ='+convert(varchar(10),@IDX)
	EXEC (@SQL);
	/*
   select * from BO_BOARD_00003 where ParentIDX =4672 and ParentLVL > 1
   */ 

