
/*
   -- 댓글삭제로직
*/
CREATE proc [dbo].[P_Comment_댓글삭제]
@SEQ   int  
as
set nocount on;


--BEGIN TRY
 

 declare @Board_id   varchar(10),
         @Idx        int
 
 select @Board_id = BOARD_ID,@Idx = IDX  from BO_REPLY_COMMENT where SEQ = @SEQ
 
 if exists( select 'x' from BO_REPLY_COMMENT where BOARD_ID =@Board_id and idx=@idx and grpParent =@SEQ and grpParent <> SEQ) begin
     --print 'error';
		--UPDATE BO_REPLY_COMMENT set DEL_YN = 1, COMMENT='작성자가 삭제한 글입니다', NM_KORNAME='삭제됨' , NO_EMP='' where SEQ = @SEQ -- 논리적 삭제 ..... 아래 댓글을 지울시 원부모 댓글도 지울수 있다면 지울수 있게 하는 방안이 요구됨
	    Raiserror(' 댓글에 댓글이 있어서 삭제할수 없습니다....',16, -1, '', '', '')
		RETURN

 end
 else begin 
    begin tran
     print 'ok';
	 DELETE FROM BO_REPLY_COMMENT_FILE WHERE SEQ=@SEQ
	 DELETE FROM BO_REPLY_COMMENT WHERE SEQ=@SEQ
	 --COMMIT TRANSACTION
	  IF @@ERROR > 0
			BEGIN
				ROLLBACK TRAN
			END
	   ELSE
			BEGIN
				COMMIT TRAN
			END

 
end
      

--END TRY
--BEGIN CATCH
--ROLLBACK TRANSACTION
--END CATCH


