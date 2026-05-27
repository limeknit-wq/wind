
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

-- P_BO_BOARD_MOVE 'BO_BOARD_00001','00001','4','00002','00002,00003'


--  P_BO_BOARD_MOVE_TEST 'BO_BOARD_00013','00013',1,'00009,00012',NULL

CREATE proc [dbo].[P_BO_BOARD_MOVE_test]
 @BOARD_TABLE         AS  NVARCHAR(100)='' --BO_BOARD_00001
,@BOARD_ID      AS  NVARCHAR(100)=''
,@IDX           AS  NVARCHAR(5) = ''
,@SND_BOARDID     AS  NVARCHAR(100)=''
,@OLD_BOARDID     AS  NVARCHAR(100)=''
AS
declare @SQL nvarchar(max) = ''    -- 동적쿼리
      , @SQL2 nvarchar(max) = ''
      , @SQL3 nvarchar(max) = ''
	  , @SQL4 nvarchar(max) = ''
	  , @SQL5 nvarchar(max) = ''
	  , @SQL6 nvarchar(max) = ''
	  , @SQL7 nvarchar(max) = ''
      , @TEMP_MOVE_ID NVARCHAR(5)=''
	  , @ISCNT INT
IF @IDX = ''
	BEGIN
		SET @SQL = 'SELECT @IDX = MAX(IDX) FROM '+ @BOARD_TABLE 

		EXEC SP_EXECUTESQL @SQL, N'@IDX int OUTPUT', @IDX=@IDX OUTPUT  
	END


	/*
IF CHARINDEX(',',@SND_BOARDID) = 0
	BEGIN  
       SET @TEMP_MOVE_ID=SUBSTRING(@SND_BOARDID,1,LEN(@SND_BOARDID))

	   SET @SQL2 = 'SELECT @ISCNT = COUNT(IDX) FROM BO_BOARD_'+@TEMP_MOVE_ID+' WHERE ORG_BOARDID = '''+@BOARD_ID+''' AND ORG_IDX = '+@IDX
	   
	   EXEC SP_EXECUTESQL @SQL2, N'@ISCNT int OUTPUT', @ISCNT=@ISCNT OUTPUT 

	   IF @ISCNT = 0
	      BEGIN
		    SET @SQL3 = 'INSERT INTO BO_BOARD_'+@TEMP_MOVE_ID
			           +' (CATEGORY, USENOTICE, NOTICEFROM, NOTICETO, USEIMPORTANT, NO_EMP, TITLE, CONTENTS '
					   +', READLEVEL, REPLYCOUNT, READCOUNT, FILECOUNT, VOTE, DELYN, MOVEGBN, SND_BOARDID '
					   +', ORG_BOARDID, ORG_IDX, IP_REG, REGDATE, IP_EDIT, EDITDATE, EDIT_NO_EMP ) '
					   +'  SELECT CATEGORY, USENOTICE, NOTICEFROM, NOTICETO, USEIMPORTANT, NO_EMP, TITLE, CONTENTS '
					   +', READLEVEL, REPLYCOUNT, READCOUNT, FILECOUNT, VOTE, DELYN, 1, null '
					   +', '''+@BOARD_ID+''', '+@IDX+', IP_REG, GETDATE(), IP_EDIT, GETDATE(), EDIT_NO_EMP FROM '+@BOARD_TABLE+' WHERE IDX = '+@IDX

			SET @SQL4 = 'INSERT INTO BO_BOARD_FIlE '
			          + '(BOARD_ID , IDX, FILE_NAME, FILE_URL ,FILE_SIZE, BINFILE, REGDATE) '
					  + 'SELECT '''+@TEMP_MOVE_ID+''',(select MAX(IDX) from BO_BOARD_'+@TEMP_MOVE_ID+'), '
					  + 'FILE_NAME, FILE_URL ,FILE_SIZE, BINFILE, GETDATE()  FROM BO_BOARD_FILE '
					  + 'WHERE BOARD_ID = '''+@BOARD_ID+''' AND IDX = '+@IDX 
			EXEC(@SQL3) 
			EXEC(@SQL4) 
		END
	END
ELSE
*/  

    if @OLD_BOARDID is null set @OLD_BOARDID = ''
	select * INTO #AA from FN_SPLIT(@OLD_BOARDID,',') 

-- 프로시져의 파라메터 리스트 
    DECLARE AA CURSOR FOR 

	select VAL1 from FN_SPLIT(@SND_BOARDID,',') 	
    
	OPEN AA;	     		  
    FETCH NEXT FROM AA INTO  @TEMP_MOVE_ID;
	
	WHILE @@fetch_status = 0
	begin
	       DELETE #AA WHERE VAL1 = @TEMP_MOVE_ID

	       SET @SQL2 = 'SELECT @ISCNT = COUNT(IDX) FROM BO_BOARD_'+@TEMP_MOVE_ID+' WHERE ORG_BOARDID = '''+@BOARD_ID+''' AND ORG_IDX = '+@IDX 

		   EXEC SP_EXECUTESQL @SQL2, N'@ISCNT int OUTPUT', @ISCNT=@ISCNT OUTPUT 
		    
		   IF @ISCNT = 0
			  BEGIN
				SET @SQL3 = 'INSERT INTO BO_BOARD_'+@TEMP_MOVE_ID
						   +' (CATEGORY, USENOTICE, GSEQ, NOTICEFROM, NOTICETO, USEIMPORTANT, NO_EMP, TITLE, CONTENTS '
						   +', READLEVEL, REPLYCOUNT, READCOUNT, FILECOUNT, VOTE, DELYN, MOVEGBN, SND_BOARDID '
						   +', ORG_BOARDID, ORG_IDX, IP_REG, REGDATE, IP_EDIT, EDITDATE, EDIT_NO_EMP ) '
						   +'  SELECT CATEGORY, USENOTICE, GSEQ, NOTICEFROM, NOTICETO, USEIMPORTANT, NO_EMP, TITLE, CONTENTS '
						   +', READLEVEL, REPLYCOUNT, READCOUNT, FILECOUNT, VOTE, DELYN, 1, NULL '
						   +', '''+@BOARD_ID+''', '+@IDX+', IP_REG, GETDATE(), IP_EDIT, GETDATE(), EDIT_NO_EMP FROM '+@BOARD_TABLE+' WHERE IDX = '+@IDX

				SET @SQL4 = 'INSERT INTO BO_BOARD_FIlE '
						  + '(BOARD_ID , IDX, FILE_NAME, FILE_URL ,FILE_SIZE, BINFILE, REGDATE) '
						  + 'SELECT '''+@TEMP_MOVE_ID+''',(select MAX(IDX) from BO_BOARD_'+@TEMP_MOVE_ID+'), '
						  + 'FILE_NAME, FILE_URL ,FILE_SIZE, BINFILE, GETDATE()  FROM BO_BOARD_FILE '
						  + 'WHERE BOARD_ID = '''+@BOARD_ID+''' AND IDX = '+@IDX

				EXEC(@SQL3)
				EXEC(@SQL4) 
		    END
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
				          + ' WHERE BOARD_ID = '+@TEMP_MOVE_ID
						  +'    AND IDX = (SELECT IDX FROM BO_BOARD_'+@TEMP_MOVE_ID
						  +'                  WHERE ORG_IDX = '''+@IDX+''')'

				SET @SQL7 = 'INSERT INTO BO_BOARD_FIlE '
						  + '(BOARD_ID , IDX, FILE_NAME, FILE_URL ,FILE_SIZE, BINFILE, REGDATE) '
						  + 'SELECT '''+@TEMP_MOVE_ID+''',(select MAX(IDX) from BO_BOARD_'+@TEMP_MOVE_ID+'), '
						  + 'FILE_NAME, FILE_URL ,FILE_SIZE, BINFILE, GETDATE()  FROM BO_BOARD_FILE '
						  + 'WHERE BOARD_ID = '''+@BOARD_ID+''' AND IDX = '+@IDX

			--	EXEC(@SQL5)
			--	EXEC(@SQL6) 
			--	EXEC(@SQL7)
				
				PRINT @SQL5
				PRINT @SQL6
				PRINT @SQL7

			END

	   FETCH NEXT FROM AA INTO  @TEMP_MOVE_ID;
	     
	end
	
	     
	CLOSE AA;
	deallocate AA;  	   

    --  삭제대상...
	DECLARE BB CURSOR FOR 
	select VAL1 from #AA	
    
	OPEN BB;	     		  
    FETCH NEXT FROM BB INTO  @TEMP_MOVE_ID;
	
	WHILE @@fetch_status = 0
	begin
                SET @SQL5 = 'UPDATE BO_BOARD_'+@TEMP_MOVE_ID
						   +' SET DELYN = 1 '
						   +' WHERE ORG_BOARDID = '+@BOARD_ID
						   +'  AND ORG_IDX ='+@IDX	        
                 EXEC(@SQL5)
	   FETCH NEXT FROM BB INTO  @TEMP_MOVE_ID;
	     
	end
	
	     
	CLOSE BB;
	deallocate BB; 


