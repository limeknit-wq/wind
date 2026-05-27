
/*
  게시판 첨부 파일 삭제.
  2016.09.29
  IC,KIM
*/

 CREATE proc [dbo].[P_Bo_BoardModify_파일첨부_삭제] 
 @SEQ   bigint = 0
 as
  set nocount on;
   
    DELETE FROM BO_BOARD_FILE WHERE SEQ = @SEQ
	
   

