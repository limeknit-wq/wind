
/********************************************************************************
* PROCEDURE Name:  P_BO_BOARD_MAKE
* author        :  IC,KIM
* version       :  1.5
* Created       :  2016.01.19
* Modify        :  
* Overview      :  게시판관리자 화면에서 신규게시판 테이블 생성.
* INPUT         :  
* USED          :  
* Ex)           :  
* COMMENTS		:
*******************************************************************************/
-- EXEC P_BO_BOARD_MAKE  '영업제규정지침',20,0,20,30,0,0,1,0,52428800,10,NULL,0,NULL,NULL,NULL,NULL,NULL,NULL,0,0,0,0,NULL
-- select * from BO_BOARD_00002
-- drop table BO_BOARD_00002

CREATE proc [dbo].[P_BO_BOARD_MAKE]
 @BOARDNAME         AS  NVARCHAR(100)
,@SUBJECTLIMIT      AS  NVARCHAR(100)=''
,@AUTHORLIMIT       AS  NVARCHAR(100)=''
,@NOTICENUM         AS  NVARCHAR(100)=''
,@PAGESIZE          AS  NVARCHAR(100)=''
,@USEREPLY          AS  NVARCHAR(100)=''
,@USEANSWER         AS  NVARCHAR(100)=''
,@USEFILE           AS  NVARCHAR(100)=''
,@USEMOVE           AS  NVARCHAR(100)=''
,@FILEMAXLIMIT      AS  NVARCHAR(100)=''
,@FILEMAXNUM        AS  NVARCHAR(100)=''
,@FILEDIRPATH       AS  NVARCHAR(100)=''
,@USECATEGORY       AS  NVARCHAR(100)=''
,@CATEGORIES        AS  NVARCHAR(100)=''
,@VIEWLEVEL         AS  NVARCHAR(300)=''
,@WRITELEVEL        AS  NVARCHAR(300)=''
,@REPLYLEVEL        AS  NVARCHAR(300)=''
,@DELETELEVEL       AS  NVARCHAR(300)=''
,@NOTICEWRITELEVEL  AS  NVARCHAR(300)=''
,@ARTICLENUM        AS  NVARCHAR(100)=''
,@MAINPAGEYN        AS  NVARCHAR(10) =''   -- 메인페이지사용여부
,@POINTYN           AS  NVARCHAR(10) =''   -- 평가사용여부
,@MOVIEYN           AS  NVARCHAR(10) =''   -- 동영상게시판 여부 
,@USETYPE           AS  VARCHAR(50) = ''   -- 추가사용타입 : point(평가사용), insure(보험사), org (조직사용) , movie (동영상)
AS
declare @SQL nvarchar(max) = '',    -- 동적쿼리
        @mkTBL varchar(100) = '',   -- 테이블명
		@maxID varchar(5) = ''      -- 게시판아이디...

-- 게시판아이디 새성...
select @maxID = MAX(convert(int,BOARD_ID))+1 from BO_BOARD_ADMIN
set @maxID = REPLICATE('0', 5 - LEN(@maxID))+@maxID
set @mkTBL = 'BO_BOARD_'+@maxID
if exists (select 'x' from sysobjects where name = @mkTBL) 
 begin
    Raiserror('생성할 게시판명이 이미 등록이 되어 있습니다.  전산실에 문의 하세요...',16, 1, '', '', '')
	return -1
 end

-- 게시판 생성 SQL
  set @SQL =
    'CREATE TABLE ' + @mkTBL + '(' +
	'IDX          BIGINT IDENTITY(1,1) NOT NULL, '+   -- KEY  
	'ParentIDX    bigint NULL,                   '+   -- 같은 주제를 갖는 게시물의 고유번호, 부모글과 부모글로 부터 파생된 자식글은 같은 번호를 갖는다.
	'ParentSEQ    INT NULL,                      '+  -- 같은 그룹내 게시물 순서
	'ParentLVL    INT NULL,                      '+  -- 같은 그룹내 계층
	'CATEGORY     VARCHAR(10) null,              '+  -- 카테고리 코드...
	'USENOTICE    INT         NULL,              '+  -- 공지여부(상단고정) 1:사용,0:미사용
	'GSEQ         int         null,              '+  -- 공지에서 순서(고정글)
	'NOTICEFROM   VARCHAR(8)  NULL,              '+  -- 공지시작일 '20160114'
	'NOTICETO     VARCHAR(8)  NULL,              '+  -- 공지종료일 '20160120'
	'USEIMPORTANT INT         NULL,              '+  -- 중요한 글 여부 1:사용, 0:미사용
	'NO_EMP       VARCHAR(10) NOT NULL,          '+  -- 사원코드          
	'TITLE        NVARCHAR(100)   NOT NULL,       '+  -- 제목
	'CONTENTS     NTEXT          NULL,           '+  -- 내용
	'READLEVEL    VARCHAR(300)   NULL,           '+  -- 내용보기 권한, 권한을 ',' 구분해서 추가,  본부장,지사장,FP	
	'ORGREAD      varcharr(300)  null,           '+  -- 조직읽기권한 => 조직코드 추가....  
	'REPLYCOUNT   INT      DEFAULT 0,            '+  -- 댓글갯수 
	'READCOUNT    INT      DEFAULT 0,            '+  -- 읽은갯수
	'FILECOUNT    INT      DEFAULT 0,            '+  -- 첨부파일갯수 
	'VOTE         INT      NULL,                 '+  -- 투표
	'DELYN        INT      DEFAULT 0,            '+  -- 삭제여부(논리삭제) 1:삭제,0:살아있는거
	'MOVEGBN      INT      DEFAULT 0,            '+   -- 0:기본, 1:이동온거   
	'SND_BOARDID  VARCHAR(100) ,                 '+  -- 0001,0004 ','로 구분해서, 어디 테이블아이디로 갔는지 값을 넣어준다..(BOARD_ID)
	'ORG_BOARDID  VARCHAR(5)   ,                 '+  -- 원본글 BOARD_ID
	'ORG_IDX      BIGINT     ,                   '+  -- 원본글 IDX 
	'MOVIEURL     VARCHAR(200) null,             '+  -- 동영상URL 
	'USETYPE      VARCHAR(50) null,              '+  -- 추가사용타입. 
	'FILEDOWNYN   INT  NULL,                     '+  -- 파일다운여부
	'IP_REG       VARCHAR(100) null,             '+  -- 등록시 IP
	'REGDATE      DATETIME DEFAULT GETDATE(),    '+  -- 등록일자
	'IP_EDIT      VARCHAR(100) null,             '+  -- 수정시 IP 	
	'EDITDATE     DATETIME NULL,                 '+  -- 최종수정일자
	'EDIT_NO_EMP  VARCHAR(10)  NULL,             '+  -- 최종수정자 사번
	'PRIMARY KEY(IDX)							 '+
    ' ) ' 

  EXEC(@SQL) 

  INSERT INTO BO_BOARD_ADMIN( 
	  BOARD_ID
	, BOARDNAME
	, TOTALCOUNT
	, TODAYCOUNT
	, SUBJECTLIMIT
	, AUTHORLIMIT
	, NOTICENUM
	, PAGESIZE
	, USEREPLY     -- 댓글
	, USEANSWER    -- 답글
	, USEFILE      -- 파일첨부사용여부 
	, USEMOVE
	, FILEMAXLIMIT
	, FILEMAXNUM
	, FILEDIRPATH
	, USECATEGORY
	, CATEGORIES
	, VIEWLEVEL
	, WRITELEVEL
	, REPLYLEVEL
	, DELETELEVEL
	, NOTICEWRITELEVEL
	, ARTICLENUM
	, MAINPAGEYN
	, POINTYN
	, MOVIEYN
	, USETYPE 
	, NOWDATE
	, REGDATE
	, EDITDATE
 ) VALUES ( 
	  @maxID
	, @BOARDNAME
	, 0
	, 0
	, @SUBJECTLIMIT
	, @AUTHORLIMIT
	, @NOTICENUM
	, @PAGESIZE
	, @USEREPLY
	, @USEANSWER  -- 답글
	, @USEFILE
	, @USEMOVE
	, @FILEMAXLIMIT
	, @FILEMAXNUM
	, @FILEDIRPATH
	, @USECATEGORY
	, @CATEGORIES
	, @VIEWLEVEL
	, @WRITELEVEL
	, @REPLYLEVEL
	, @DELETELEVEL
	, @NOTICEWRITELEVEL
	, @ARTICLENUM
	, @MAINPAGEYN
	, @POINTYN
	, @MOVIEYN
	, @USETYPE 
	, GETDATE()
	, GETDATE()
	, GETDATE()
 ) 

