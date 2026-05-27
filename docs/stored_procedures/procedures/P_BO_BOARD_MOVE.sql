
/********************************************************************************
* PROCEDURE Name:  [P_BO_BOARD_MOVE]
* author        :  IC,KIM
* version       :  1.0
* Created       :  2016.01.19
* Modify        :  
* Overview      :  타게시판에 추가 개시하는 프로시저
* INPUT         :  
* USED          :  
* Ex)           :  
* COMMENTS		:
*******************************************************************************/

 --select * from FN_SPLIT('00002,00003',',')

-- P_BO_BOARD_MOVE 'BO_BOARD_00023','00023','36','00050,00051',''
/*
 select * from BO_BOARD_00023 where idx =24049
   select * from BO_BOARD_00001 where ORG_BOARDID = 'BO_BOARD_00011'
   
   select * from BO_BOARD_00001 where ORG_IDX = '00011'
*/
CREATE proc [dbo].[P_BO_BOARD_MOVE]
 @BOARD_TABLE         AS  NVARCHAR(100)=''  -- 원본글 테이블
,@BOARD_ID            AS  NVARCHAR(100)=''  -- 원본글 게시판 ID
,@IDX                 AS  NVARCHAR(5) = ''  -- 원본글 ID
,@SND_BOARDID         AS  NVARCHAR(100)=''  -- 보내는 게시판 ID
,@OLD_BOARDID         AS  NVARCHAR(100)=''  -- 수정시, 기존 보냈던 게시판 ID => 아래서 삭제한다.
AS
declare @SQL nvarchar(max) = ''    -- 동적쿼리
      , @SQL2 nvarchar(max) = ''
      , @SQL3 nvarchar(max) = ''
	  , @SQL4 nvarchar(max) = ''
	  , @SQL5 nvarchar(max) = ''
	  , @SQL6 nvarchar(max) = ''
	  , @SQL7 nvarchar(max) = ''
	  , @SQL3_1 nvarchar(max) = ''
	  , @SQL3_2 nvarchar(max) = ''

	  , @SQL4_1 nvarchar(max) = ''

      , @TEMP_MOVE_ID NVARCHAR(5)=''
	  , @TEMP_MOVE_ID2 NVARCHAR(5)=''
	  , @ISCNT INT
	  , @ParentIDX              INT = 0            -- 부모글idx
	 -- ,@SND_BOARDID         AS  NVARCHAR(100)=''  -- 보내는 게시판 ID
     --  ,@OLD_BOARDID         AS  NVARCHAR(100)=''  -- 수정시, 기존 보냈던 게시판 ID => 아래서 삭제한다.
	  ,@SND_BOARD_TABLE     AS  NVARCHAR(100)=''

IF @IDX = ''
	BEGIN
		SET @SQL = 'SELECT @IDX = MAX(IDX) FROM '+ @BOARD_TABLE 

		EXEC SP_EXECUTESQL @SQL, N'@IDX int OUTPUT', @IDX=@IDX OUTPUT  
		SELECT @IDX
	END
	 
/*
	 create table tmp_BO_BOARD_MOVE(
	  BOARD_TABLE           NVARCHAR(100)   -- 원본글 테이블
     ,BOARD_ID              NVARCHAR(100)   -- 원본글 게시판 ID
     ,IDX                   NVARCHAR(5)    -- 원본글 ID
     ,SND_BOARDID           NVARCHAR(100)   -- 보내는 게시판 ID
     ,OLD_BOARDID           NVARCHAR(100)   -- 수정시, 기존 보냈던 게시판 ID => 아래서 삭제한다. 

	 )
 */ 

 --  select * from tmp_BO_BOARD_MOVE
	      

-- 프로시져의 파라메터 리스트 
    DECLARE AA CURSOR FOR 

	select VAL1 from FN_SPLIT(@SND_BOARDID,',') 	
    
	OPEN AA;	     		  
    FETCH NEXT FROM AA INTO  @TEMP_MOVE_ID;
	
	WHILE @@fetch_status = 0
	begin
	      -- DELETE #AA WHERE VAL1 = @TEMP_MOVE_ID
		   SET @SND_BOARD_TABLE ='';

	        SET @SQL2 = 'SELECT @ISCNT = COUNT(IDX) FROM BO_BOARD_'+@TEMP_MOVE_ID+' WHERE ORG_BOARDID = '''+@BOARD_ID+''' AND ORG_IDX = '+@IDX  
		    EXEC SP_EXECUTESQL @SQL2, N'@ISCNT int OUTPUT', @ISCNT=@ISCNT OUTPUT 
		   
		    -- ParentIDX 처리..
	       SET @SND_BOARD_TABLE = 'BO_BOARD_'+@TEMP_MOVE_ID
		 
			SET @ParentIDX  = CASE WHEN IDENT_CURRENT(@SND_BOARD_TABLE) = IDENT_SEED(@SND_BOARD_TABLE) 
                                   THEN IDENT_SEED(@SND_BOARD_TABLE) 
                                   ELSE IDENT_CURRENT(@SND_BOARD_TABLE) + IDENT_INCR(@SND_BOARD_TABLE) 
							  END; 
            --set @ParentLVL = 0;
			--set @ParentSEQ = 0;
	      
	  
		  IF @ISCNT = 0 begin
			 
				SET @SQL3 = 'INSERT INTO BO_BOARD_'+@TEMP_MOVE_ID
						   +' (ParentIDX,ParentSEQ,ParentLVL, CATEGORY, USENOTICE, GSEQ, NOTICEFROM, NOTICETO, USEIMPORTANT, NO_EMP, TITLE, CONTENTS '
						   +', READLEVEL, REPLYCOUNT, READCOUNT, FILECOUNT, VOTE, DELYN, MOVEGBN, SND_BOARDID '
						   +', ORG_BOARDID, ORG_IDX, IP_REG, REGDATE, IP_EDIT, EDITDATE, EDIT_NO_EMP ) '
						   +'  SELECT '+convert(varchar(10),@ParentIDX)+',0,0,CATEGORY, USENOTICE, GSEQ, NOTICEFROM, NOTICETO, USEIMPORTANT, NO_EMP, TITLE, CONTENTS '
						   +',         READLEVEL, REPLYCOUNT, READCOUNT, FILECOUNT, VOTE, DELYN, 1, NULL '
						   +', '''+@BOARD_ID+''', '+@IDX+', IP_REG, GETDATE(), IP_EDIT, GETDATE(), EDIT_NO_EMP FROM '+@BOARD_TABLE+' WHERE IDX = '+@IDX
                EXEC(@SQL3)
				 

				SET @SQL4 = 'INSERT INTO BO_BOARD_FIlE '
						  + '    (BOARD_ID , IDX, FILE_NAME, FILE_URL ,FILE_SIZE, BINFILE, REGDATE) '
						  + 'SELECT '''+@TEMP_MOVE_ID+''',(select MAX(IDX) from BO_BOARD_'+@TEMP_MOVE_ID+'), '
						  + '       FILE_NAME, FILE_URL ,FILE_SIZE, BINFILE, GETDATE()  FROM BO_BOARD_FILE '
						  + 'WHERE BOARD_ID = '''+@BOARD_ID+''' AND IDX = '+@IDX

				 EXEC(@SQL4)
				 
		    end
		    ELSE
			   BEGIN
                SET @SQL5 = 'UPDATE BO_BOARD_'+@TEMP_MOVE_ID+' SET '
						   +'  CATEGORY = m.CATEGORY '
						   +', USENOTICE = m.CATEGORY '
						   +', GSEQ = m.GSEQ '
						   +', NOTICEFROM = m.NOTICEFROM '
						   +', NOTICETO = m.NOTICETO '
						   +', USEIMPORTANT = m.USEIMPORTANT '
						   +', TITLE = m.TITLE '
						   +', CONTENTS = m.CONTENTS '
						   +', READLEVEL = m.READLEVEL '
						   +', DELYN = m.DELYN '
						   +', EDITDATE = GETDATE() '
						   +', EDIT_NO_EMP =  m.EDIT_NO_EMP'
						   +' FROM BO_BOARD_'+@TEMP_MOVE_ID+' a ,'+@BOARD_TABLE+' m '
						   +' WHERE a.ORG_IDX = m.IDX '
						   +'  AND m.IDX = '+@IDX

				SET @SQL6 = 'DELETE FROM BO_BOARD_FIlE '
				          + ' WHERE BOARD_ID = '''+@TEMP_MOVE_ID+''''
						  +'    AND IDX = (SELECT IDX FROM BO_BOARD_'+@TEMP_MOVE_ID
						  +'                  WHERE ORG_IDX = '''+@IDX+''')'

				SET @SQL7 = 'INSERT INTO BO_BOARD_FIlE '
						  + '(BOARD_ID , IDX, FILE_NAME, FILE_URL ,FILE_SIZE, BINFILE, REGDATE) '
						  + 'SELECT '''+@TEMP_MOVE_ID+''',(select MAX(IDX) from BO_BOARD_'+@TEMP_MOVE_ID+'), '
						  + 'FILE_NAME, FILE_URL ,FILE_SIZE, BINFILE, GETDATE()  FROM BO_BOARD_FILE '
						  + 'WHERE BOARD_ID = '''+@BOARD_ID+''' AND IDX = '+@IDX
						   
				EXEC(@SQL5)
				EXEC(@SQL6) 
				EXEC(@SQL7) 
			END
 
	   FETCH NEXT FROM AA INTO  @TEMP_MOVE_ID;
	     
	end
	
	     
	CLOSE AA;
	deallocate AA;  	   

    --  삭제대상...
	
   /*
    if exists(select 'x' from #AA ) begin
			DECLARE BB CURSOR FOR 
			select VAL1 from #AA	
    
			OPEN BB;	     		  
			FETCH NEXT FROM BB INTO  @TEMP_MOVE_ID2;
	
			WHILE @@fetch_status = 0
			begin
						SET @SQL5 = 'UPDATE BO_BOARD_'+@TEMP_MOVE_ID2
								   +' SET DELYN = 1 '
								   +' WHERE ORG_BOARDID = '+@BOARD_ID
								   +'  AND ORG_IDX ='+@IDX	        
						  EXEC(@SQL5) 
			   FETCH NEXT FROM BB INTO  @TEMP_MOVE_ID2;
	     
			end
	
	     
			CLOSE BB;
			deallocate BB; 
	end
	*/

