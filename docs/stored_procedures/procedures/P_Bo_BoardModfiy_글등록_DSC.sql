/*
 게시판 글등록
 2016.09.29
 IC,KIM
*/
 
CREATE proc [dbo].[P_Bo_BoardModfiy_글등록_DSC]
      @BOARD_TABLE             VARCHAR(50) = ''  -- 게시판테이블 
	, @ParentIDX              INT = 0            -- 부모글idx
	, @ParentSEQ              int = 0            -- 부모글순서
	, @ParentLVL              int = 0            -- 부모글레벨
	, @CATEGORY               varchar(10) = ''   -- 카테고리    
	, @USENOTICE              int = 0            -- 공지사항여부
	, @NOTICEFROM             varchar(8)=''      -- 공지기간from
	, @NOTICETO               varchar(8)=''      -- 공지기간to
	, @USEIMPORTANT           int = 0            -- 중요 여부
	, @NO_EMP                 varchar(10) =''    -- 등록사원코드
	, @TITLE                  nvarchar(100)=''   -- 제목      
	, @CONTENTS               NVARCHAR(MAX) = '' -- 내용
	, @READLEVEL              varchar(300)=''    -- 읽기권한,  없으면 모두 open 
    , @GSEQ                   int = 0             -- 공지사항중에서 순서  
    , @SND_BOARDID            varchar(100) = ''   -- 0001,0004 ','로 구분해서, 어디 테이블아이디로 갔는지 값을 넣어준다..(BOARD_ID) 
	, @MOVIEURL               VARCHAR(200) = ''   -- 동영상URL 
    , @FILEDOWNYN             int = 0             -- 파일다운가능 여부 1:화면조회만, 0:다운가능	 
	, @EDIT_NO_EMP            varchar(10) = ''
	, @REGION                 VARCHAR(200) = ''
	, @OUT_IDX                BIGINT OUT          -- 등록된 글IDX 리턴
as	
declare   
    @PRE_SQL     nvarchar(max)='',
	@SQL         nVARCHAR(MAX)='',	
	@params      nVARCHAR(100)='',
    @orderret    BIGINT

    set nocount on;
    if isnull(@ParentIDX,'')=''   set @ParentIDX = 0
	if isnull(@ParentSEQ,'')=''   set @ParentSEQ = 0
	if isnull(@ParentLVL,'')=''   set @ParentLVL = 0
	if isnull(@READLEVEL,'')=''   set @READLEVEL=''
	if isnull(@SND_BOARDID,'')='' set @SND_BOARDID='' 
    if isnull(@GSEQ,'')=''        set @GSEQ = 0
    if isnull(@FILEDOWNYN,'')=''  set @FILEDOWNYN=0

		-- 따옴표 처리
	set @TITLE = REPLACE(@TITLE, CHAR(39), '`')	
	set @CONTENTS = REPLACE(@CONTENTS, CHAR(39), '`') 

	if (@ParentIDX = 0) -- 신규등록글, (부모글에대한 댓글이 아닌경우.)
	BEGIN
			SET @ParentIDX  = CASE WHEN IDENT_CURRENT(@BOARD_TABLE) = IDENT_SEED(@BOARD_TABLE) 
                                   THEN IDENT_SEED(@BOARD_TABLE) 
                                   ELSE IDENT_CURRENT(@BOARD_TABLE) + IDENT_INCR(@BOARD_TABLE) 
							  END; 
            set @ParentLVL = 0;
			set @ParentSEQ = 0;
	END
	ELSE BEGIN  -- 답변글 처리

	 		 -- 답변글을 중간에 삽입하기 이전에 질문글의 번호보다 큰 번호를 모두 +1씩 증가시킨다.
     set @SQL = ' update '+@BOARD_TABLE+' set ParentSEQ = isnull(ParentSEQ,0) + 1 where ParentIDX = ' +convert(varchar(10),@ParentIDX)+ ' and delyn=0 and isnull(ParentSEQ,0) > '+convert(varchar(10),@ParentSEQ)
	 

		  	 -- 답변글의 단계 + 1 증가
			 set @ParentLVL = @ParentLVL + 1
			 -- 답변글의 순번 + 1 증가.
             set @ParentSEQ = @ParentSEQ + 1

  	END
	--select * from BO_BOARD_00003

	/*	
	SELECT SCOPE_IDENTITY() -- 현재 세션에서 INSERT된 마지막 ID값.
	SELECT IDENT_CURRENT('BO_BOARD_00003') -- 현재 테이블의 마지막ID 값 ( INSERT 되기 전 )
	SELECT IDENT_SEED('BO_BOARD_00003') -- 초기 ID 값..
	SELECT IDENT_INCR('BO_BOARD_00003') -- ID 증가값.
	
	SELECT MAX(IDX) FROM BO_BOARD_00003 
	*/  

  set @SQL = @SQL +  
   ' INSERT INTO '+@BOARD_TABLE+' ( 
      ParentIDX
	, ParentSEQ
	, ParentLVL
	, CATEGORY
	, USENOTICE
	, NOTICEFROM
	, NOTICETO
	, USEIMPORTANT
	, NO_EMP
	, TITLE
	, CONTENTS
	, READLEVEL
    , GSEQ
    , SND_BOARDID
	, FILEDOWNYN
	, EDIT_NO_EMP
	, REGION
 ) VALUES ( 
  
'+convert(varchar(10),@ParentIDX)+'
'+','+convert(varchar(5),@ParentSEQ)+'
'+','+convert(varchar(5),@ParentLVL)+'
'+','''+isnull(@CATEGORY,'')+'''
'+','''+convert(varchar(1),@USENOTICE)+'''
'+','''+@NOTICEFROM+'''
'+','''+@NOTICETO+'''
'+','+convert(varchar(1),@USEIMPORTANT)+'
'+','''+@NO_EMP+'''
'+','''+@TITLE+'''
'+','''+@CONTENTS+'''
'+','''+isnull(@READLEVEL,'')+'''
'+','+convert(varchar(2),@GSEQ)+'
'+','''+isnull(@SND_BOARDID,'')+'''
'+','''+convert(varchar(1),@FILEDOWNYN)+'''
'+','''+@NO_EMP+'''
'+','''+@REGION+'''
 ) set @ordercnt  =  SCOPE_IDENTITY() '
 
--'+','+@NO_EMP+') set @ordercnt  =  @@IDENTITY  SCOPE_IDENTITY() '
-- print @SQL
 
set @params = '@ordercnt as BIGINT OUTPUT'
exec sp_executesql @SQL, @params, @ordercnt = @orderret OUTPUT
set @OUT_IDX = @orderret  

RETURN @OUT_IDX
  	  
 	
 /*


declare @out_idx2 int

exec P_Bo_BoardModfiy_글등록
N'BO_BOARD_00003',NULL,0,0,NULL,0,N'20160929',N'20160929',0,N'120006',N'dd122dd',N'<P>dddd</P>',NULL,NULL,NULL,NULL,NULL,N'120006',@out_idx2 output
select @out_idx2 as ddd

select top 10 * from bo_board_00003 order by idx desc
 */

					 

