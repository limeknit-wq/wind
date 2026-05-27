
/********************************************************************************
* PROCEDURE Name:  P_BO_BOARD_MAKE
* author        :  IC,KIM
* version       :  1.5
* Created       :  2016.01.19
* Modify        :  
* Overview      :  게시판관리 테이블, 수정삭제
* INPUT         :  
* USED          :  
* Ex)           :  
* COMMENTS		:
*******************************************************************************/
 CREATE proc [dbo].[P_BO_BOARD_ADMIN_수정삭제] 
 @GBN               varchar(1) = 'U'
,@SEQ               int = 0
,@BOARDNAME         varchar(100)=''
,@ADMIN_NM		    varchar(100)=''
,@ADMIN_ID		    varchar(100)=''
,@ADMIN_PASSWD	    varchar(10)=''
,@USEYN             INT=0
,@TOTALCOUNT		int=0
,@TODAYCOUNT		int=0
,@SUBJECTLIMIT	    int=0
,@AUTHORLIMIT	    int=0
,@NOTICENUM 		int=0
,@PAGESIZE 		    int=0
,@USEREPLY 		    int=0  -- 댓글
,@USEANSWER         INT=0  -- 답글
,@USEFILE 		    int=0
,@USEMOVE 		    int=0
,@FILEMAXLIMIT 	    int=0
,@FILEMAXNUM 	    int=0
,@FILEDIRPATH 	    varchar(100)=''
,@USECATEGORY 	    int=0
,@CATEGORIES		varchar(10)=''
,@VIEWLEVEL		    varchar(800)=''
,@WRITELEVEL		varchar(800)=''
,@REPLYLEVEL		varchar(800)=''
,@DELETELEVEL	    varchar(800)=''
,@NOTICEWRITELEVEL  varchar(800)=''
,@ARTICLENUM		int=0
,@MAINPAGEYN		int=0
,@POINTYN		    int=0
,@USETYPE		    varchar(50)=''
,@MOVIEYN		    int=0
 
AS 
  set nocount on;

  if @GBN = 'D'
     delete from BO_BOARD_ADMIN where SEQ = @SEQ

  if @GBN = 'U'
		  UPDATE 
 			 BO_BOARD_ADMIN
		  SET 
			  BOARDNAME        = @BOARDNAME
			, BOARDNAME_ADMIN  = @ADMIN_NM
			, ADMIN_ID         = @ADMIN_ID
			, ADMIN_PASSWD     = @ADMIN_PASSWD
			, USEYN            = @USEYN
			, TOTALCOUNT       = @TOTALCOUNT
			, TODAYCOUNT       = @TODAYCOUNT
			, SUBJECTLIMIT     = @SUBJECTLIMIT
			, AUTHORLIMIT      = @AUTHORLIMIT
			, NOTICENUM        = @NOTICENUM 
			, PAGESIZE         = @PAGESIZE 
			, USEREPLY         = @USEREPLY    -- 댓글
			, USEANSWER        = @USEANSWER   -- 답글
			, USEFILE          = @USEFILE 
			, USEMOVE          = @USEMOVE 
			, FILEMAXLIMIT     = @FILEMAXLIMIT 
			, FILEMAXNUM       = @FILEMAXNUM 
			, FILEDIRPATH      = @FILEDIRPATH 
			, USECATEGORY      = @USECATEGORY 
			, CATEGORIES       = @CATEGORIES
			, VIEWLEVEL        = @VIEWLEVEL
			, WRITELEVEL       = @WRITELEVEL
			, REPLYLEVEL       = @REPLYLEVEL
			, DELETELEVEL      = @DELETELEVEL
			, NOTICEWRITELEVEL = @NOTICEWRITELEVEL
			, ARTICLENUM       = @ARTICLENUM
			, MAINPAGEYN       = @MAINPAGEYN
			, POINTYN          = @POINTYN
			, USETYPE          = @USETYPE
			, MOVIEYN          = @MOVIEYN
			, NOWDATE          =  GETDATE()
			, EDITDATE          = GETDATE()
		WHERE 
			 SEQ = @SEQ

/*
  INSERT INTO BO_BOARD_ADMIN( 
	  BOARD_ID
	, BOARDNAME
	, TOTALCOUNT
	, TODAYCOUNT
	, SUBJECTLIMIT
	, AUTHORLIMIT
	, NOTICENUM
	, PAGESIZE
	, USEREPLY
	, USEFILE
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
 */

