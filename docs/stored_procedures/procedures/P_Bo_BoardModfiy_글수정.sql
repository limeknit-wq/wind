/*
 게시판 글수정
 2016.09.29
 IC,KIM
*/ 

CREATE proc [dbo].[P_Bo_BoardModfiy_글수정]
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
	, @ORGREAD				  varchar(300)=''    -- 조직읽기권한,  없으면 모두 open 	
	, @EDIT_NO_EMP            varchar(10) = ''	
as	
declare   
	@SQL         nVARCHAR(MAX)='',	
	@params      nVARCHAR(100)='',
    @orderret    int

  declare @BID varchar(5) = right(@BOARD_TABLE,5),
          @OLD_SND_BOARDID varchar(100) = '',
		  @mSQL nVARCHAR(MAX)=''

    set nocount on;

	if isnull(@SND_BOARDID,'')='' set @SND_BOARDID='' 
    if isnull(@GSEQ,'')=''        set @GSEQ = 99
	if isnull(@READLEVEL,'')= ''  set @READLEVEL=''
    if isnull(@FILEDOWNYN,'')=''  set @FILEDOWNYN=0
	if isnull(@USENOTICE,'')=''   set @USENOTICE=0

	-- 따옴표 처리
	set @TITLE = REPLACE(@TITLE, CHAR(39), '`')	
	set @CONTENTS = REPLACE(@CONTENTS, CHAR(39), '`')
	set @ORGREAD = isnull(@ORGREAD,'')

	/*
	set quoted_identifier off;
	  set @TITLE = replace(@TITLE,"'","''");
	  set @CONTENTS = replace(@CONTENTS,"'","''");
	set quoted_identifier on;
	*/

-- 게시판 등록시, 타 게시판으로도 등록할때...
/*
if isnull(@SND_BOARDID,'') <> '' begin
    
	-- select @OLD_SND_BOARDID = SND_BOARDID from BO_BOARD_00011 where idx = @IDX

	SET @mSQL = 'SELECT @OLD_SND_BOARDID = SND_BOARDID FROM '+ @BOARD_TABLE+' where idx ='+convert(varchar(10),@IDX)

		EXEC SP_EXECUTESQL @mSQL, N'@OLD_SND_BOARDID varchar(100) OUTPUT', @OLD_SND_BOARDID=@OLD_SND_BOARDID OUTPUT  
		 
	--insert into TEST_DATA
	--select @SND_BOARDID,@OLD_SND_BOARDID,getdate()
	
   if @SND_BOARDID <> @OLD_SND_BOARDID begin

    --insert into TEST_DATA
	--select @SND_BOARDID,@OLD_SND_BOARDID+'_001',getdate()
	declare @sIDX varchar(10) = convert(varchar(10),@IDX)
	   -- 이관 게시판 변경시...
       exec P_BO_BOARD_MOVE @BOARD_TABLE,@BID,@sIDX,@SND_BOARDID,@OLD_SND_BOARDID
  end
end  	 
*/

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
	 '+', ORGREAD      = '''+@ORGREAD+'''
	
     '+', GSEQ         = '+convert(varchar(2),@GSEQ)+'
     '+', SND_BOARDID  = '''+@SND_BOARDID+'''
	 '+', FILEDOWNYN   = '+convert(varchar(1),@FILEDOWNYN) 

	 if (@BOARD_TABLE = 'BO_BOARD_00014')  -- 시책게시판일경우, 시책년월을 @MOVIEURL 로 가져와서 넣어준다. 
       set @SQL = @SQL + ' , ACCYYMM = '''+isnull(@MOVIEURL,'')+''''
     else 
       set @SQL = @SQL + ', MOVIEURL     = '''+isnull(@MOVIEURL,'')+''''
	
    set @SQL = @SQL +  
	   ', EDITDATE     = getdate(), EDIT_NO_EMP  = '''+@EDIT_NO_EMP+'''
	 '+' where IDX = '+convert(varchar(10),@IDX)
	   
	 --  print @SQL

  EXECUTE sp_executesql @SQL


	 

  

/*
create table TEST_DATA(
  snd_board  varchar(100),
  old_snd_board  varchar(100),
  regdate  datetime default getdate()
)
select * from TEST_DATA
*/
	
 /*

exec P_Bo_BoardModfiy_글수정
N'BO_BOARD_00003',4644,N'',0,N'20160929',N'20160929',0,N'test3',N'<P>..test3 - 0</P><P>수정.........</P>',N'',0,N'',NULL,0,N'120006'


'BO_BOARD_00003',
4639,
'',
0,N'20160929',N'20160929',0,N'120006',N'test2_수정=========',N'<P>..test3 - 0</P>',NULL,NULL,NULL,NULL,NULL,N'120006'

select top 10 * from bo_board_00003 order by idx desc
 */

					 

