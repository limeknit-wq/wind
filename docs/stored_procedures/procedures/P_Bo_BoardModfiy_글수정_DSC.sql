/*
 게시판 글수정
 2016.09.29
 IC,KIM
*/
CREATE proc [dbo].[P_Bo_BoardModfiy_글수정_DSC]
      @BOARD_TABLE            VARCHAR(50) = ''  -- 게시판테이블 
	, @IDX                    INT = 0            -- idx
	, @CATEGORY               varchar(10) = ''   -- 카테고리    
	, @USENOTICE              int = 0            -- 공지사항여부
	, @NOTICEFROM             varchar(8)=''      -- 공지기간from
	, @NOTICETO               varchar(8)=''      -- 공지기간to
	, @USEIMPORTANT           int = 0            -- 중요 여부 
	, @TITLE                  nvarchar(100)=''   -- 제목      
	, @CONTENTS               NVARCHAR(MAX) = '' -- 내용
	, @READLEVEL              varchar(300)=''    -- 읽기권한,  없으면 모두 open 
    , @GSEQ                   int = 0             -- 공지사항중에서 순서  
    , @SND_BOARDID            varchar(100) = ''   -- 0001,0004 ','로 구분해서, 어디 테이블아이디로 갔는지 값을 넣어준다..(BOARD_ID) 
	, @MOVIEURL               VARCHAR(200) = ''   -- 동영상URL 
    , @FILEDOWNYN             int = 0             -- 파일다운가능 여부 1:화면조회만, 0:다운가능	 
	, @EDIT_NO_EMP            varchar(10) = ''
	, @REGION                 varchar(200) = ''	
as	
declare   
	@SQL         nVARCHAR(MAX)='',	
	@params      nVARCHAR(100)='',
    @orderret    int

    set nocount on;

	if isnull(@SND_BOARDID,'')='' set @SND_BOARDID='' 
    if isnull(@GSEQ,'')=''        set @GSEQ = 0
	if isnull(@READLEVEL,'')= ''  set @READLEVEL=''
    if isnull(@FILEDOWNYN,'')=''  set @FILEDOWNYN=0
	if isnull(@USENOTICE,'')=''   set @USENOTICE=0
	 
	 	-- 따옴표 처리
	set @TITLE = REPLACE(@TITLE, CHAR(39), '`')	
	set @CONTENTS = REPLACE(@CONTENTS, CHAR(39), '`')

  set @SQL =
   ' update '+@BOARD_TABLE+'
     set CATEGORY='''+isnull(@CATEGORY,'')+'''
	 '+', USENOTICE    = '+convert(varchar(1),@USENOTICE)+'
	 '+', NOTICEFROM   = '''+@NOTICEFROM+'''
	 '+', NOTICETO     = '''+@NOTICETO+'''
	 '+', USEIMPORTANT = '+convert(varchar(1),@USEIMPORTANT)+'
	 
	 '+', TITLE        = '''+@TITLE+'''
	 '+', CONTENTS     = '''+@CONTENTS+'''
	 '+', READLEVEL    = '''+@READLEVEL+'''
	
     '+', GSEQ         = '+convert(varchar(2),@GSEQ)+'
     '+', SND_BOARDID  = '''+@SND_BOARDID+'''
	 '+', FILEDOWNYN   = '+convert(varchar(1),@FILEDOWNYN)+'
	 '+', EDITDATE     = getdate()
	 '+', EDIT_NO_EMP  = '''+@EDIT_NO_EMP+'''
	 '+', REGION       = '''+@REGION+'''
	 '+' where IDX = '+convert(varchar(10),@IDX)
	   
  EXECUTE sp_executesql @SQL


	
 /*

exec P_Bo_BoardModfiy_글수정
N'BO_BOARD_00003',4644,N'',0,N'20160929',N'20160929',0,N'test3',N'<P>..test3 - 0</P><P>수정.........</P>',N'',0,N'',NULL,0,N'120006'


'BO_BOARD_00003',
4639,
'',
0,N'20160929',N'20160929',0,N'120006',N'test2_수정=========',N'<P>..test3 - 0</P>',NULL,NULL,NULL,NULL,NULL,N'120006'

select top 10 * from bo_board_00003 order by idx desc
 */

					 

