
CREATE proc [dbo].[P_BO_BOARD_FILE_조회]
@BOARD_ID    varchar(8) = '',
@IDX         bigint =0
as

  set nocount on;     

  if @BOARD_ID in ('07010201') begin
    select 0 AS CHK 
		 , SEQ
		 , BOARD_ID
		 , ROW_NUMBER() OVER(ORDER BY FILE_NAME desC) AS IDX
		 , IDX AS 기존일련번호
		 , FILE_NAME
		 , FILE_URL
		 , FILE_SIZE
	from mega2014_bbs..BO_BOARD_FILE with(nolock)
	where BOARD_ID = @BOARD_ID 
	  and IDX = @IDX
	order by REGDATE asc
  end 
  else
	  select 0 AS CHK 
		 , SEQ
		 , BOARD_ID
		 , ROW_NUMBER() OVER(ORDER BY FILE_NAME desC) AS IDX
		 , IDX AS 기존일련번호
		 , FILE_NAME
		 , FILE_URL
		 , FILE_SIZE
	from mega2014_bbs..BO_BOARD_FILE with(nolock)
	where BOARD_ID = @BOARD_ID 
	  and IDX = @IDX
	order by FILE_NAME asc