/*
 게시판 글등록
 2016.09.29
 IC,KIM
*/
 
CREATE proc [dbo].[P_Bo_BoardModfiy_글등록]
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
	, @MOVIEURL               VARCHAR(200) = ''   -- 동영상URL , 보험사사용여부를 쓰는 게시판에서는 보험사값이 들어옴...
    , @FILEDOWNYN             int = 0             -- 파일다운가능 여부 1:화면조회만, 0:다운가능	 
	, @EDIT_NO_EMP            varchar(10) = ''
	, @ORGREAD				  varchar(300)=''    -- 조직읽기권한,  없으면 모두 open 	
	/*
	, @ETC2                   varchar(100) = ''    -- 기타 게시판에서 추가로 사용하는 필드
	, @ETC3                   varchar(100) = ''    -- 기타 게시판에서 추가로 사용하는 필드
	, @ETC4                   varchar(100) = ''    -- 기타 게시판에서 추가로 사용하는 필드
	, @ETC5                   varchar(100) = ''    -- 기타 게시판에서 추가로 사용하는 필드
	*/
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
	--Set @CONTENTS = REPLACE(@CONTENTS, NCHAR(8203),N'');		
	--Set @CONTENTS = REPLACE(@CONTENTS, N'>?</SPAN>',N'></SPAN>');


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
	, ORGREAD
    , GSEQ
    , SND_BOARDID
	, FILEDOWNYN '

  if (@BOARD_TABLE = 'BO_BOARD_00014')  -- 시책게시판일경우, 시책년월을 @MOVIEURL 로 가져와서 넣어준다. 
     set @SQL = @SQL + ' , ACCYYMM '
  else 
     set @SQL = @SQL + ' , MOVIEURL '

  set @SQL = @SQL + '  , EDIT_NO_EMP 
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
'+','''+isnull(@ORGREAD,'')+'''
'+','+convert(varchar(2),@GSEQ)+'
'+','''+isnull(@SND_BOARDID,'')+'''
'+','''+convert(varchar(1),@FILEDOWNYN)+'''
'+','''+isnull(@MOVIEURL,'')+'''
'+','''+@NO_EMP+'''
 ) set @ordercnt  =  SCOPE_IDENTITY() '
 
--'+','+@NO_EMP+') set @ordercnt  =  @@IDENTITY  SCOPE_IDENTITY() '
-- print @SQL
 
set @params = '@ordercnt as BIGINT OUTPUT'
exec sp_executesql @SQL, @params, @ordercnt = @orderret OUTPUT
set @OUT_IDX = @orderret  

-- 게시판 등록시, 타 게시판으로도 등록할때...
/*if isnull(@SND_BOARDID,'') <> '' begin
  declare @BID varchar(5) = right(@BOARD_TABLE,5)
  --  select SND_BOARDID from BO_BOARD_00011 where idx = 24050
  exec P_BO_BOARD_MOVE @BOARD_TABLE,@BID,@OUT_IDX,@SND_BOARDID,''
end
*/
RETURN @OUT_IDX
  	  
 	
 /*


declare @out_idx2 int

exec P_Bo_BoardModfiy_글등록
N'BO_BOARD_00003',NULL,0,0,NULL,0,N'20160929',N'20160929',0,N'120006',N'dd122dd',N'<P>dddd</P>',NULL,NULL,NULL,NULL,NULL,N'120006',@out_idx2 output
select @out_idx2 as ddd

select top 10 * from bo_board_00003 order by idx desc
 */


/*	
	 select * from BO_BOARD_00001 where idx=4893
	select * from BO_BOARD_00041 where idx=4893

	 -- 교육공지 이관...
 set identity_insert BO_BOARD_00041 on 
 insert into kga_onl..BO_BOARD_00041(
  IDX
, ParentIDX
, ParentSEQ
, ParentLVL
, CATEGORY
, USENOTICE
, GSEQ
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
, VOTE
, DELYN
, MOVEGBN
, SND_BOARDID
, ORG_BOARDID
, ORG_IDX
, MOVIEURL
, FILEDOWNYN
, IP_REG
, REGDATE
, IP_EDIT
, EDITDATE
, EDIT_NO_EMP	 
	 )
 select 
   IDX
, ParentIDX
, ParentSEQ
, ParentLVL
, CATEGORY
, USENOTICE
, GSEQ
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
, VOTE
, DELYN
, MOVEGBN
, SND_BOARDID
, ORG_BOARDID
, ORG_IDX
, MOVIEURL
--, ADMIN_ID
, FILEDOWNYN
, IP_REG
, REGDATE
, IP_EDIT
, EDITDATE
, EDIT_NO_EMP
  from kga_onl..BO_BOARD_00001 where idx=4922
   and not exists(select 1 from kga_onl..BO_BOARD_00041 where idx=4922)
 set identity_insert BO_BOARD_00041 OFF


 -- 파일이관
  INSERT INTO kga_onl..BO_BOARD_FILE(BOARD_ID,IDX,FILE_NAME,FILE_URL,
		 FILE_SIZE,BINFILE,REGDATE)
 select  
	 '00041'
	, IDX
	, FILE_NAME
	, FILE_URL
	, FILE_SIZE
	, BINFILE
	, REGDATE
		 from kga_onl..BO_BOARD_FILE a 
		 where board_id='00001' and idx=4922
          and not exists(select 'x' from kga_onl..BO_BOARD_FILE where board_id='00041' and idx=a.idx )
 */


					 

