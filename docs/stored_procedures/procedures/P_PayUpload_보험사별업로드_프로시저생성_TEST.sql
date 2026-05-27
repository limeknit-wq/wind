

-- drop proc P_PayUpload_보험사별업로드_프로시저생성

-- exec P_PayUpload_보험사별업로드_프로시저생성_TEST 'P_RAW2_교보생명_대리점건별'

CREATE PROCEDURE [dbo].[P_PayUpload_보험사별업로드_프로시저생성_TEST]
	@프로시저명	VARCHAR(200)='' 
AS
SET NOCOUNT ON;

DECLARE  @본문 VARCHAR(MAX), @파라메터 VARCHAR(2000), @테이블명 VARCHAR(100), @필드명 VARCHAR(1000)

SET @테이블명 = REPLACE(@프로시저명,'P_','')

IF EXISTS (SELECT 'X' FROM SYSOBJECTS WHERE name = @프로시저명)
   SET @본문 = 'ALTER PROCEDURE  '+@프로시저명+'   '+ '@gbn char(1)='''','
ELSE  
   SET @본문 = 'CREATE PROCEDURE '+@프로시저명+'   '+ '@gbn char(1)='''','
 
-- 프로시져의 파라메터 리스트 
DECLARE AA CURSOR FOR 

  SELECT '@'+CONVERT(NVARCHAR(50), A.COLUMN_NAME)+'     '+ 
         CASE WHEN A.DATA_TYPE IN ('NVARCHAR', 'VARCHAR', 'char', 'nchar')                   THEN A.DATA_TYPE + '('+CONVERT(VARCHAR(10), A.CHARACTER_MAXIMUM_LENGTH)+')=''''' 						
   			WHEN A.DATA_TYPE IN ('int','smallint','bigint', 'float', 'decimal', 'numeric') THEN 'VARCHAR(' +CONVERT(VARCHAR(10), A.NUMERIC_PRECISION)+')=0' END +' ,' 			          
    FROM INFORMATION_SCHEMA.COLUMNS A
   WHERE A.TABLE_NAME = @테이블명   --'RAW_교보생명_건별데이타'
     AND A.COLUMN_NAME NOT IN ('일련번호','계약구분정보','계약관리자','등록일자','수정일자','등록자','수정자',
                               '계약관리자명_검증','계약관리자점포명_검증',
							   '모집사원코드_검증','모집사원명_검증','모집사원점포코드_검증','모집사원점포명_검증',
							   '수금사원코드_검증','수금사원명_검증','수금사원점포코드_검증','수금사원점포명_검증')
   UNION ALL
   SELECT '@'+CONVERT(NVARCHAR(50), A.COLUMN_NAME)+'     '+ 
          CASE WHEN A.DATA_TYPE IN ('NVARCHAR', 'VARCHAR', 'char', 'nchar')                   THEN A.DATA_TYPE + '('+CONVERT(VARCHAR(10), A.CHARACTER_MAXIMUM_LENGTH)+')=''''' 						
    			WHEN A.DATA_TYPE IN ('int','smallint','bigint', 'float', 'decimal', 'numeric') THEN 'VARCHAR(' +CONVERT(VARCHAR(10), A.NUMERIC_PRECISION)+')=0' END +' ,' 			          
     FROM INFORMATION_SCHEMA.COLUMNS A
    WHERE A.TABLE_NAME = @테이블명
      AND A.COLUMN_NAME IN ('등록자','수정자') 

OPEN AA;
	     		  
FETCH AA INTO  @파라메터;
	     
WHILE @@fetch_status <> -1
BEGIN

   SELECT @본문 = @본문 + @파라메터;
   FETCH AA INTO  @파라메터;
	     
END
	     
CLOSE AA;
DEALLOCATE AA;  	   
   
SELECT @본문 = LEFT(@본문, LEN(@본문)-1)
   
SELECT @본문 = @본문 +' AS '+
                      ' BEGIN TRY '+
                      ' IF @gbn=''d'' DELETE FROM '+@테이블명+' WHERE 업적년월 = @업적년월 '+
                      ' ELSE INSERT '+@테이블명+'('
 

-- 테이블의 필드명
DECLARE BB CURSOR FOR 

SELECT '['+A.COLUMN_NAME+'],'
  FROM INFORMATION_SCHEMA.COLUMNS A
 WHERE A.TABLE_NAME = @테이블명
   AND A.COLUMN_NAME NOT IN ('일련번호','계약구분정보','계약관리자','등록일자','수정일자','등록자','수정자',
                             '계약관리자명_검증','계약관리자점포명_검증',
							 '모집사원코드_검증','모집사원명_검증','모집사원점포코드_검증','모집사원점포명_검증',
							 '수금사원코드_검증','수금사원명_검증','수금사원점포코드_검증','수금사원점포명_검증')
UNION ALL
SELECT '['+A.COLUMN_NAME+'],'
  FROM INFORMATION_SCHEMA.COLUMNS A
 WHERE A.TABLE_NAME = @테이블명
   AND A.COLUMN_NAME IN ('등록자','수정자') 
	      
OPEN BB;
	     		  
FETCH BB INTO  @필드명;
	     
WHILE @@fetch_status <> -1
BEGIN

   SELECT @본문 = @본문 + @필드명;
   FETCH BB INTO  @필드명;
	     
END
	     
CLOSE BB;
DEALLOCATE BB;  	   

SELECT @본문 = LEFT(@본문, LEN(@본문)-1)+') VALUES ('
   
-- 인서트문장의 values 에 매칭되는 파라메터   
DECLARE CC CURSOR FOR 

SELECT    -- int,numeric 일때, ',' 제거..
       (
        CASE WHEN A.DATA_TYPE IN ('int','smallint','bigint', 'float', 'decimal', 'numeric') AND A.NUMERIC_SCALE = 0 THEN (
                    ' CASE WHEN REPLACE(@'+CONVERT(VARCHAR(50), A.COLUMN_NAME) +','','','''') = '''' THEN 0 ELSE ROUND(replace(@'+CONVERT(VARCHAR(50), A.COLUMN_NAME) +','','',''''),0,1) END,'  --소수점이 없는 경우에는 절사
                   )
             WHEN a.DATA_TYPE IN ('int','smallint','bigint', 'float', 'decimal', 'numeric') AND A.NUMERIC_SCALE <> 0 THEN (
                    ' CASE WHEN REPLACE(@'+CONVERT(VARCHAR(50), A.COLUMN_NAME) +','','','''') = '''' THEN 0 ELSE CONVERT(numeric('+CONVERT(VARCHAR(10), A.NUMERIC_PRECISION)+','+CONVERT(VARCHAR(10), A.NUMERIC_SCALE)+'),REPLACE(@'+CONVERT(VARCHAR(50), A.COLUMN_NAME) +','','','''')) END,'
                   )    
             WHEN A.DATA_TYPE IN ('NVARCHAR', 'VARCHAR', 'char', 'nchar') 
			      AND (COLUMN_NAME like '%일자' OR COLUMN_NAME IN ('개시일','경과일','계약일','기준일','납입일','소멸일','승낙일','영수일','위촉일','이체일','입금일','지급일','처리일','청약일','보험시기','계상일','원계약청약일')) THEN	(
				  'LEFT(REPLACE(REPLACE(REPLACE(@'+CONVERT(VARCHAR(50), A.COLUMN_NAME)+',''-'',''''),''/'',''''),''.'',''''),8),'
				  )	
			 WHEN A.DATA_TYPE IN ('NVARCHAR', 'VARCHAR', 'char', 'nchar')			-- 월와 일 까지인걸로 구분 처리
			      AND (COLUMN_NAME like '%년월' OR COLUMN_NAME = '계약월') THEN	(
				  'LEFT(REPLACE(REPLACE(REPLACE(@'+CONVERT(VARCHAR(50), A.COLUMN_NAME)+',''-'',''''),''/'',''''),''.'',''''),6),'
				  )					           
	         ELSE '@'+CONVERT(VARCHAR(50), A.COLUMN_NAME)+','
        END
	   )				         
  FROM INFORMATION_SCHEMA.COLUMNS A
 WHERE A.TABLE_NAME = @테이블명
   AND A.COLUMN_NAME NOT IN ('일련번호','계약구분정보','계약관리자','등록일자','수정일자','등록자','수정자',                             
                             '계약관리자명_검증','계약관리자점포명_검증',
							 '모집사원코드_검증','모집사원명_검증','모집사원점포코드_검증','모집사원점포명_검증',
							 '수금사원코드_검증','수금사원명_검증','수금사원점포코드_검증','수금사원점포명_검증')
UNION ALL
SELECT    -- int,numeric 일때, ',' 제거..
       (
        CASE WHEN A.DATA_TYPE IN ('int','smallint','bigint', 'float', 'decimal', 'numeric') AND A.NUMERIC_SCALE = 0 THEN (
                    ' CASE WHEN REPLACE(@'+CONVERT(VARCHAR(50), A.COLUMN_NAME) +','','','''') = '''' THEN 0 ELSE ROUND(replace(@'+CONVERT(VARCHAR(50), A.COLUMN_NAME) +','','',''''),0,1) END,'  --소수점이 없는 경우에는 절사
                   )
             WHEN a.DATA_TYPE IN ('int','smallint','bigint', 'float', 'decimal', 'numeric') AND A.NUMERIC_SCALE <> 0 THEN (
                    ' CASE WHEN REPLACE(@'+CONVERT(VARCHAR(50), A.COLUMN_NAME) +','','','''') = '''' THEN 0 ELSE CONVERT(numeric('+CONVERT(VARCHAR(10), A.NUMERIC_PRECISION)+','+CONVERT(VARCHAR(10), A.NUMERIC_SCALE)+'),REPLACE(@'+CONVERT(VARCHAR(50), A.COLUMN_NAME) +','','','''')) END,'
                   )    
             WHEN A.DATA_TYPE IN ('NVARCHAR', 'VARCHAR', 'char', 'nchar') 
			      AND (COLUMN_NAME like '%일자' OR COLUMN_NAME IN ('개시일','경과일','계약일','기준일','납입일','소멸일','승낙일','영수일','위촉일','이체일','입금일','지급일','처리일','청약일','보험시기','계상일','원계약청약일')) THEN	(
				  'LEFT(REPLACE(REPLACE(REPLACE(@'+CONVERT(VARCHAR(50), A.COLUMN_NAME)+',''-'',''''),''/'',''''),''.'',''''),8),'
				  )	
			 WHEN A.DATA_TYPE IN ('NVARCHAR', 'VARCHAR', 'char', 'nchar') 
			      AND (COLUMN_NAME like '%년월' OR COLUMN_NAME = '계약월') THEN	(
				  'LEFT(REPLACE(REPLACE(REPLACE(@'+CONVERT(VARCHAR(50), A.COLUMN_NAME)+',''-'',''''),''/'',''''),''.'',''''),6),'
				  )					           
	         ELSE '@'+CONVERT(VARCHAR(50), A.COLUMN_NAME)+','
        END
	   )				         
  FROM INFORMATION_SCHEMA.COLUMNS A
 WHERE A.TABLE_NAME = @테이블명
   AND A.COLUMN_NAME IN ('등록자','수정자') 
         
	      
OPEN CC;
	     		  
FETCH CC INTO  @파라메터;
	     
WHILE @@fetch_status <> -1
BEGIN

   SELECT @본문 = @본문 + @파라메터;
   FETCH CC INTO  @파라메터;
	     
END
	     
CLOSE CC;
DEALLOCATE CC;  	   
  
	   
SELECT @본문 = LEFT(@본문, LEN(@본문)-1)+')'


SELECT @본문 = @본문 +' END TRY '+
                      '  '+
					  ' BEGIN CATCH '+    
					  ' DECLARE @ErrorMessage	AS  VARCHAR(500); ' +
					  --' SET @ErrorMessage = (ERROR_MESSAGE() '+ '+'+''' [증권번호 : ''+'+'@증권번호'+'+'']'''+'); '+
					  ' RAISERROR(@ErrorMessage,16,-1); '+
					  ' END CATCH '
					  
-- 업로드..
select(@본문)  --EXEC(@본문)


