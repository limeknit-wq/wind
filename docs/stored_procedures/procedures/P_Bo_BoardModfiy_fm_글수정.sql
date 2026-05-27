/*
 게시판 글수정
 2016.12.20
 S.H.J
*/
 
CREATE proc [dbo].[P_Bo_BoardModfiy_fm_글수정]
      @BOARD_TABLE            VARCHAR(50) = ''  -- 게시판테이블 
	, @IDX                    INT = 0            -- idx
	, @GUBUN				AS VARCHAR(40) = ''	 -- 행사구분		
	, @USENOTICE			AS INT = 0			 -- USENOTICE	
	, @CCDT					AS VARCHAR(20) = ''	 -- 행사일		
	, @TITLE				AS NVARCHAR(100)	 -- 행사명		
	, @CONTENTS				AS NVARCHAR(MAX) = '' -- 내용			
	, @CD_DEPT				AS VARCHAR(10) = ''  -- 부서코드		
	, @TEL					AS VARCHAR(100)	= '' -- 연락처		
	, @WHO					AS VARCHAR(20) = ''	 -- 행사대상		
	, @PLACE				AS VARCHAR(100)	= '' -- 행사장소		
	, @NO_RESZIP			AS VARCHAR(6)	= '' -- 우편번호		
	, @NM_RESADDR			AS VARCHAR(200)	= '' -- 주소			
	, @NO_EMP				AS VARCHAR(10)	= '' -- 신청자사번	
	, @DELYN				AS INT	= 0			 -- DELYN
	, @FILEDOWNYN			AS INT	= 0			 -- 파일다운가능 여부 1:화면조회만, 0:다운가능	 
	, @EDIT_NO_EMP			AS VARCHAR(10) = ''	 -- 수정자ID
as	
declare   
	@SQL         nVARCHAR(MAX)='',	
	@params      nVARCHAR(100)='',
    @orderret    int

  declare @BID varchar(5) = right(@BOARD_TABLE,5),
          @OLD_SND_BOARDID varchar(100) = '',
		  @mSQL nVARCHAR(MAX)=''

    set nocount on;

    if isnull(@FILEDOWNYN,'')=''  set @FILEDOWNYN=0
	if isnull(@USENOTICE,'')=''   set @USENOTICE=0

  	-- 따옴표 처리
	set @TITLE = REPLACE(@TITLE, CHAR(39), '`')	
	set @CONTENTS = REPLACE(@CONTENTS, CHAR(39), '`')


  set @SQL =
   ' update '+@BOARD_TABLE+'
     set GUBUN='''+isnull(@GUBUN,'')+'''								 
	 '+', USENOTICE		= '+convert(varchar(1),@USENOTICE)+'					
	 '+', CCDT			= '''+@CCDT+'''									 	
	 '+', TITLE			= '''+@TITLE+'''								 
	 '+', CONTENTS		= '''+@CONTENTS+'''								 
	 '+', CD_DEPT		= '''+@CD_DEPT+'''								 
	 '+', WHO			= '''+@WHO+'''
	 '+', PLACE			= '''+@PLACE+'''
	 '+', NO_RESZIP		= '''+@NO_RESZIP+'''
	 '+', NM_RESADDR	= '''+@NM_RESADDR+'''
	 '+', NO_EMP		= '''+@NO_EMP+'''
	 '+', TEL			= '''+@TEL+'''																																	 									
	 '+', FILEDOWNYN    = '+convert(varchar(1),@FILEDOWNYN)+'				 
	 '+', EDITDATE      =  getdate()																						 
	 '+', EDIT_NO_EMP   = '''+@EDIT_NO_EMP+'''							 						 
	 '+' where IDX = '+convert(varchar(10),@IDX)							
	   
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

					 

