
/*
declare @OUT_IDX bigint 
exec BO_BOARD_등록 'BO_BOARD_00022',NULL,0,'20160831','20160831',0,'120006','ㄴㅁㅇㅁㄴㄴ','<P>ㅇㄴㅁ</P>',NULL,0,0,0,NULL,0,0,0,NULL,NULL,NULL,NULL,NULL
,  @OUT_IDX output

  select @OUT_IDX as outdata
 declare @OUT_IDX bigint 
  exec BO_BOARD_등록 'BO_BOARD_00022','',0,'','',0,'120006','글등록테스트1212','ㅇㄹㄴㄹㅇㄴㄹㄴ1212ㄹㅇㄴㄴㄹㄴ',
 '읽기 권한',
  '0',
  '0',
  '0',
  '0',
  '0',
  '0',
  '0',
  '',
  '',
  '0',
  '',
  '',
  @OUT_IDX output

  select @OUT_IDX as outdata
*/
CREATE proc [dbo].[BO_BOARD_등록] 
 @BOARD_TABLE  varchar(50) ='',
 @CATEGORY     varchar(10)='',  -- 원수사
 @USENOTICE    varchar(1) = '0',         -- 공지사용
 @NOTICEFROM   varchar(8) ='',  -- 공지시작
 @NOTICETO     varchar(8) ='',  -- 공지종료
 @USEIMPORTANT varchar(1) = '0',         -- 중요
 @NO_EMP       varchar(10)='',  -- 사원코드
 @TITLE        varchar(100)='', -- 글제목
 @CONTENTS     nvarchar(3000)       ='동영상게시판',
 @READLEVEL    varchar(1000) = '읽기 권한',
 @REPLYCOUNT   varchar(1) = '0',
 @READCOUNT    varchar(1) = '0',
 @FILECOUNT    varchar(1) = '0',
 @GSEQ         varchar(1) = '0',
 @VOTE         varchar(1) = '0',
 @DELYN        varchar(1) = '0',
 @MOVEGBN      varchar(1) = '0',
 @SND_BOARDID  varchar(100) = '',
 @ORG_BOARDID  varchar(5)   = '',
 @ORG_IDX      varchar(5) = '0',
 @IP_REG       varchar(100) = '',
 @IP_EDIT      varchar(100) = '',
 @OUT_IDX     BIGINT OUT
AS
set nocount on;


declare @SQL nvarchar(max) = ''
declare @params as nvarchar(100)
declare @orderret as int
   
 if @REPLYCOUNT is null set  @REPLYCOUNT=0 
 if @READCOUNT    is null set @READCOUNT=0
 if @FILECOUNT    is null set @FILECOUNT=0
 if @GSEQ         is null set @GSEQ=0
 if @VOTE         is null set @VOTE=0
 if @DELYN        is null set @DELYN=0
 if @MOVEGBN      is null set @MOVEGBN=0
 if @SND_BOARDID  is null set @SND_BOARDID=0
 if @ORG_BOARDID  is null set @ORG_BOARDID=0
 if @ORG_IDX      is null set @ORG_IDX=0
 if @IP_REG       is null set @IP_REG=0
 if @IP_EDIT      is null set @IP_EDIT=0
 
 	-- 따옴표 처리
	set @TITLE = REPLACE(@TITLE, CHAR(39), '`')	
	set @CONTENTS = REPLACE(@CONTENTS, CHAR(39), '`')

  set @SQL =
'INSERT INTO '+@BOARD_TABLE+' ( 
	  CATEGORY
	, USENOTICE
	, NOTICEFROM
	, NOTICETO
	, USEIMPORTANT
	, NO_EMP
	, TITLE
	, CONTENTS
	, READLEVEL
	, REPLYCOUNT
	, READCOUNT
	, FILECOUNT
    , GSEQ
	, VOTE
	, DELYN
    , MOVEGBN
    , SND_BOARDID
    , ORG_BOARDID
    , ORG_IDX
	, IP_REG
	, IP_EDIT
	, EDIT_NO_EMP
 ) VALUES ( 
'''+@CATEGORY+'''
'+','+@USENOTICE+'
'+','''+@NOTICEFROM+'''
'+','''+@NOTICETO+'''
'+','+@USEIMPORTANT+'
'+','''+@NO_EMP+'''
'+','''+@TITLE+'''
'+','''+@CONTENTS+'''
'+','''+@READLEVEL+'''
'+','+@REPLYCOUNT+'
'+','+@READCOUNT+'
'+','+@FILECOUNT+'
'+','+@GSEQ+'
'+','+@VOTE+'
'+','+@DELYN+'
'+','+@MOVEGBN+'
'+','''+@SND_BOARDID+'''
'+','''+@ORG_BOARDID+'''
'+','+@ORG_IDX+'
'+','''+@IP_REG+'''
'+','''+@IP_EDIT+'''
'+','''+@NO_EMP+'''
 ) set @ordercnt  =  @@IDENTITY '
--'+','+@NO_EMP+') set @ordercnt  =  @@IDENTITY '
 
 
 	
 -- 파일업로드시, BO_REPLY_COMMENT_FILE 이 테이블을 이용해서 작업..
  
	  
set @params = '@ordercnt as int OUTPUT'
exec sp_executesql @SQL, @params, @ordercnt = @orderret OUTPUT
set @OUT_IDX = @orderret
select @OUT_IDX = @orderret
 -- select * from BO_BOARD_00022


RETURN @OUT_IDX


