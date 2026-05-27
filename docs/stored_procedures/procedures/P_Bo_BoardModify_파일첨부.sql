
/*
  게시판 첨부 파일 등록.
  2016.09.29
  IC,KIM
*/

CREATE proc [dbo].[P_Bo_BoardModify_파일첨부] 
 @BOARD_ID     varchar(10)='',
 @IDX          bigint=0,
 @FILE_NAME    varchar(200)='',
 @FILE_URL     varchar(200)='',
 @FILE_SIZE    int=0,
 @BINFILE      nvarchar(max)
 as
  set nocount on;
   
    INSERT INTO BO_BOARD_FILE( 
	  BOARD_ID
	, IDX
	, [FILE_NAME]
	, FILE_URL
	, FILE_SIZE
	, BINFILE
	, REGDATE
    ) VALUES ( 
     @BOARD_ID,@IDX,@FILE_NAME,@FILE_URL,@FILE_SIZE,convert(varbinary(max),@BINFILE),GETDATE()
    )	
   

