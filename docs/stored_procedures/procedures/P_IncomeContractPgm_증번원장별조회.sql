/*
select * from RAW_교보생명_건별데이타 where 업적년월 ='201603' and 증권번호='215077008683' 
select * from RAW_교보생명_사원별조서 where 업적년월 ='201603' and 증권번호='215077008683' 
select * from RAW_교보생명_무효해지미유지 where 업적년월 ='201603' and 증권번호='215077008683' 

select * FROM RAW_한화손보_고객관리 (NOLOCK) WHERE 업적년월 = '201603'	and 증권번호 = 'LA20135032505000'
select * FROM RAW_한화손보_계약관리 (NOLOCK) WHERE 업적년월 = '201603'	and 증권번호 = 'LA20135032505000'

SELECT  A.COLUMN_NAME 		          
  FROM INFORMATION_SCHEMA.COLUMNS A
 WHERE A.TABLE_NAME='RAW_한화손보_고객관리'
*/

/*
 설명   : 증권번호 합산내역을 정산항목테이블에가서 상세히 조회가능하게 처리
 작성자 : IC,KIM
 작성일 : 2016.06.09

 -- 다건
 P_IncomeContractPgm_증번원장별조회 '201603','한화손보','환수,계약관리','LA20153567092000'
 -- 한건
 P_IncomeContractPgm_증번원장별조회 '201603','한화손보','환수','LA20153567092000'
*/
CREATE PROC [dbo].[P_IncomeContractPgm_증번원장별조회]
 @업적년월      VARCHAR(8) = '',
 @보험사명      VARCHAR(30) = '',
 @RAW_테이블명  VARCHAR(100) = '',
 @증권번호      VARCHAR(30) = ''
AS
  SET NOCOUNT ON;


DECLARE  @본문 VARCHAR(MAX)='', @인서트 VARCHAR(MAX) ='',
         @쿼리 VARCHAR(MAX)='', @최종쿼리 VARCHAR(MAX) = '',
         @파라메터 VARCHAR(2000), @테이블명 VARCHAR(100), 
		 @필드명   VARCHAR(1000), @i INT = 1,
		 @PARAM_테이블명 VARCHAR(100) = '',
		 @ORG_테이블명 varchar(50) =''
		 --@업적년월 VARCHAR(6) = '201603',
		-- @증권번호 VARCHAR(20) = 'LA20135032505000',		 
		 --@RAW_테이블명 VARCHAR(100) = 'RAW_한화손보_고객관리,RAW_한화손보_계약관리',
		 

-- DROP TABLE #tmp_결과
create table #tmp_결과(
 항목1     varchar(50) null,
 항목2     varchar(50) null,
 항목3     varchar(50) null,
 항목4     varchar(50) null,
 항목5     varchar(50) null,
 항목6     varchar(50) null,
 항목7     varchar(50) null,
 항목8     varchar(50) null,
 항목9     varchar(50) null,
 항목10    varchar(50) null,
 항목11    varchar(50) null,
 항목12    varchar(50) null,
 항목13    varchar(50) null,
 항목14    varchar(50) null,
 항목15    varchar(50) null,
 항목16    varchar(50) null,
 항목17    varchar(50) null,
 항목18    varchar(50) null,
 항목19    varchar(50) null,
 항목20    varchar(50) null,
 항목21    varchar(50) null,
 항목22    varchar(50) null,
 항목23    varchar(50) null,
 항목24    varchar(50) null,
 항목25    varchar(50) null,
 항목26    varchar(50) null,
 항목27    varchar(50) null,
 항목28    varchar(50) null,
 항목29    varchar(50) null,
 항목30    varchar(50) null,
 항목31    varchar(50) null,
 항목32    varchar(50) null,
 항목33    varchar(50) null,
 항목34    varchar(50) null,
 항목35    varchar(50) null,
 항목36    varchar(50) null,
 항목37    varchar(50) null,
 항목38    varchar(50) null,
 항목39    varchar(50) null,
 항목40    varchar(50) null,
 항목41    varchar(50) null,
 항목42    varchar(50) null,
 항목43    varchar(50) null,
 항목44    varchar(50) null,
 항목45    varchar(50) null,
 항목46    varchar(50) null,
 항목47    varchar(50) null,
 항목48    varchar(50) null,
 항목49    varchar(50) null,
 항목50    varchar(50) null,
 항목51    varchar(50) null,
 항목52    varchar(50) null,
 항목53    varchar(50) null,
 항목54    varchar(50) null,
 항목55    varchar(50) null,
 항목56    varchar(50) null,
 항목57    varchar(50) null,
 항목58    varchar(50) null,
 항목59    varchar(50) null,
 항목60    varchar(50) null,
 항목61    varchar(50) null, 
 항목62    varchar(50) null,
 항목63    varchar(50) null,
 항목64    varchar(50) null,
 항목65    varchar(50) null,
 항목66    varchar(50) null,
 항목67    varchar(50) null,
 항목68    varchar(50) null,
 항목69    varchar(50) null,
 항목70    varchar(50) null
)


--SELECT * from  dbo.FN_SPLIT('RAW_한화손보_고객관리,RAW_한화손보_계약관리',',') A
/************************************************************************
  보험사명이 실제 Target Table 명이 상이할 수 있으므로 조정작업(시작) 
*************************************************************************/
 SELECT @보험사명 = LTRIM(RTRIM(STR_RELATION10)) FROM SY_HRCODE  WHERE CL_CODE = 'IS01' AND NM_CODE = @보험사명
/************************************************************************
  보험사명이 실제 Target Table 명이 상이할 수 있으므로 조정작업(끝) 
*************************************************************************/

 DECLARE A CURSOR FOR 

     SELECT 'RAW_'+@보험사명+'_'+VAL1, VAL1 from dbo.FN_SPLIT(@RAW_테이블명,',') A
	 OPEN A;
	  FETCH A INTO  @테이블명,@ORG_테이블명;
	     
		WHILE @@fetch_status <> -1
		BEGIN
	        set @쿼리 = '';
			set @본문 = '';
			set @인서트 = '';
			set @최종쿼리 ='';
			set @i=1;
			-- 프로시져의 파라메터 리스트 
			DECLARE AA CURSOR FOR 

			SELECT A.COLUMN_NAME 		          
			  FROM INFORMATION_SCHEMA.COLUMNS A
			 WHERE A.TABLE_NAME = @테이블명   --'RAW_교보생명_건별데이타'
			   AND A.COLUMN_NAME NOT IN ('일련번호','점포코드','계약관리자','계약구분정보','등록일자','수정일자','등록자','수정자') 

			 OPEN AA;
	     		  
			  FETCH AA INTO  @파라메터;
	     
					WHILE @@fetch_status <> -1
					BEGIN
					   IF (@본문 = '') BEGIN
						  SET @본문 = @본문 +''''+ @파라메터+'''';
						  SET @인서트 = @인서트 + '항목'+CONVERT(CHAR(2),@i) 
						  SET @쿼리 = @쿼리 + @파라메터 
						  END
					   ELSE BEGIN
						  SET @본문 = @본문 +','+''''+ @파라메터+'''';
						  SET @인서트 = @인서트 +','+ '항목'+CONVERT(CHAR(2),@i) 
						  SET @쿼리 = @쿼리 +','+ @파라메터 
						  END
          
					   SET @i = @i + 1;
					   FETCH AA INTO  @파라메터;
	     
					END
	     
			  CLOSE AA;
			 DEALLOCATE AA; 
			  	   
			 SET @최종쿼리 = @최종쿼리+  ' INSERT INTO #tmp_결과(항목1) SELECT '+''''+@ORG_테이블명+''''; 
			 SET @최종쿼리 = @최종쿼리+  ' INSERT INTO #tmp_결과('+@인서트+')';    
             SET @최종쿼리 = @최종쿼리 + ' SELECT '+@본문;  
             SET @최종쿼리 = @최종쿼리 + ' INSERT INTO #tmp_결과('+@인서트+')';    
             SET @최종쿼리 = @최종쿼리 + ' SELECT '+@쿼리 +' FROM '+@테이블명+' WHERE 업적년월 ='+''''+@업적년월+''''+' AND 증권번호 = '+''''+@증권번호+'''' ;
			 
			EXEC(@최종쿼리)
			 
         FETCH A INTO  @테이블명,@ORG_테이블명;
      END
	CLOSE A;
	DEALLOCATE A;  
	  

      SELECT * FROM #tmp_결과 
