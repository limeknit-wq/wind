
/*
  주간업무 첨부 파일 등록.
  P_SyBgntWeeklyReport_주간업무파일첨부 
  select * from SY_BGNTWEEKLYREPORT_FILE
  2016.09.29
  IC,KIM
*/

CREATE proc [dbo].[P_SyBgntWeeklyReport_주간업무파일첨부]
 @SEQNO        BIGINT=0, 
 @FILE_NAME    varchar(200)='',
 @FILE_URL     varchar(200)='',
 @FILE_SIZE    int=0,
 @BINFILE      nvarchar(max),
 @MOD          int=0,
 @BGNT_GBN     int=0
 as
  set nocount on;
  IF (@MOD = 0) BEGIN -- 저장
    INSERT INTO SY_BGNTWEEKLYREPORT_FILE( 
	  BGNT_SEQ
	, [FILE_NAME]
	, FILE_URL
	, FILE_SIZE
	, BINFILE
	, REGDATE
	, BGNT_GBN
    ) VALUES ( 
      @SEQNO,@FILE_NAME,@FILE_URL,@FILE_SIZE,convert(varbinary(max),@BINFILE),GETDATE(), @BGNT_GBN
    )	
  END
  ELSE IF (@MOD = 1) BEGIN --로드
  select 0 AS CHK 
     , BGNT_SEQ
     , FILE_NAME
     , FILE_URL
     , FILE_SIZE
	 , BGNT_GBN
from SY_BGNTWEEKLYREPORT_FILE
where BGNT_SEQ = @SEQNO AND BGNT_GBN = @BGNT_GBN
  END
ELSE IF (@MOD = 2) BEGIN --삭제
  DELETE FROM SY_BGNTWEEKLYREPORT_FILE
WHERE 
	 BGNT_SEQ = @SEQNO AND BGNT_GBN = @BGNT_GBN
END
ELSE IF (@MOD = 4) BEGIN --다운로드를 위해 검색
	select BGNT_SEQ, FILE_NAME, BINFILE
	from SY_BGNTWEEKLYREPORT_FILE
	where BGNT_SEQ = @SEQNO AND BGNT_GBN = @BGNT_GBN
END
