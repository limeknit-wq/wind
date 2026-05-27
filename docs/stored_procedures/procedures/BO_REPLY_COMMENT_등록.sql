
/*
설명 : 댓글화면에, 대댓글 다는 로직...
작성일 : 2016.06.16
작성자 : IC,KIM

-- 1.등록
truncate table  BO_REPLY_COMMENT

KGA_ONL..BO_REPLY_COMMENT_등록(
  	#GBN#
	, #BOARD_ID#
	, #IDX#
	, #grpParent#
	, #grpNum#
	, #NO_EMP#
	, #COMMENT#
)

DECLARE @CCC BIGINT
exec BO_REPLY_COMMENT_등록 'i','00006',18,3,3,'120006','333gggggg',@CCC OUTPUT
SELECT @CCC


exec BO_REPLY_COMMENT_등록 'i','00004',3,NULL,NULL,'120006','댓글2'
exec BO_REPLY_COMMENT_등록 'i','00004',3,1,1,'120006','1-대댓글3'
exec BO_REPLY_COMMENT_등록 'i','00004',3,1,1,'120006','1-대댓글4'
exec BO_REPLY_COMMENT_등록 'i','00004',3,2,2,'120006','2-대댓글5'

exec BO_REPLY_COMMENT_등록 'i','00006',16,NULL,NULL,'120006','ㅇㅇ', ''

-- 2.조회
exec BO_REPLY_COMMENT_등록 's','00004',3


-- 결과조회...
select * from BO_REPLY_COMMENT
 order by grpNum,grpOrdNo 

select * from BO_REPLY_COMMENT
select * from BO_BOARD_00004
*/

CREATE proc [dbo].[BO_REPLY_COMMENT_등록]
 @GBN         varchar(1)='i',  -- 작업구분
 @BOARD_ID    varchar(5) = '', -- 게시판아이디
 @IDX         bigint     = 3,  -- 게시판원글
 @CSEQ        bigint     = 0,  -- 댓글 SEQ    -- grpParent , 댓글parent 
 @GRPNUM      bigint     = 0,  -- 댓글 그룹번호.. 
 @NO_EMP      varchar(10)= '', -- 사원코드
 @COMMNET     ntext      = '',  -- 댓글...,
 @NM_KOREAN   varchar(20)= '', -- 작성자명
 @OUT_IDX     BIGINT OUT
AS


 IF @GBN = 'i' BEGIN 

		 select @grpNum = isnull(@grpNum,0);
		 select @CSEQ   = isnull(@CSEQ,0);

		 declare @GRPDEPTH  BIGINT = 0,
				 @GRPORDNO  INT    = 0,
				 @GRPPARENT INT    = 0,
				 @idx_new   bigint 


		-- 1.최초댓글 (대댓글이 아닌경우, 본게시글의 첫 댓글)
		if (@CSEQ = 0 or @CSEQ is null) begin
		   set @GRPDEPTH  = 1;
		   set @GRPORDNO  = 1;
		   set @GRPPARENT = 1;   
		end
		else begin -- 
		   -- 그룹번호 = @그룹번호 and 상위번호 = @댓글SEQ 체크하여, 게시물깊이(grpDepth)...생성할것.  
			 select @GRPDEPTH = (select grpDepth + 1 from BO_REPLY_COMMENT where BOARD_ID=@BOARD_ID and IDX=@IDX and grpNum = @GRPNUM and SEQ = @CSEQ)  

			 update BO_REPLY_COMMENT
			    set grpOrdNo = grpOrdNo + 1
			  where grpNum = @GRPNUM
			    and grpOrdNo > (select grpOrdNo from BO_REPLY_COMMENT where BOARD_ID=@BOARD_ID and IDX=@IDX and SEQ = @CSEQ )
				--(select max(grpOrdNo) from BO_REPLY_COMMENT where grpNum = @GRPNUM and grpDepth = @GRPDEPTH);

           --end

		   select @GRPORDNO = isnull(grpOrdNo,0) + 1 from BO_REPLY_COMMENT where BOARD_ID=@BOARD_ID and IDX=@IDX and SEQ = @CSEQ    
		   -- ),1)
		end

		-- 2.댓글 등록...
		insert into BO_REPLY_COMMENT(BOARD_ID,IDX,grpNum,grpDepth,grpOrdNo,grpParent,NO_EMP,COMMENT,NM_KORNAME)
		select @BOARD_ID,@IDX,
			   case when @GRPNUM= 0 then  IDENT_CURRENT('BO_REPLY_COMMENT')  else @GRPNUM end,
			   @GRPDEPTH,@GRPORDNO,
			   case when @CSEQ= 0 then  IDENT_CURRENT('BO_REPLY_COMMENT')  else @CSEQ end,
			   @NO_EMP,@COMMNET,@NM_KOREAN

		 -- 파일업로드시, BO_REPLY_COMMENT_FILE 이 테이블을 이용해서 작업..
		 set @OUT_IDX =  @@IDENTITY
		 RETURN @OUT_IDX

 END

 IF @GBN = 's' BEGIN  -- 조회 

		-- 결과조회,  댓글순서에 맞게....
		select * from BO_REPLY_COMMENT
		  where BOARD_ID = @BOARD_ID
			and IDX = @IDX
	  order by grpNum,grpOrdNo--,grpDepth,grpParent --grpNum,grpOrdNo
 END

 /*

  select * from BO_BOARD_00009
  select * from [dbo].[BO_REPLY_COMMENT] where board_id ='00009'

  select * 
  -- delete
   from BO_REPLY_COMMENT
		  where BOARD_ID = '00009'
			and IDX = 1
	  order by grpNum,grpOrdNo --,grpDepth,grpParent

*/
 

