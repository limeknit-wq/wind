
/***************************************************************
-- 작성일	:	2016.11.07
-- 작성자	:	BSPARK
-- 설명		:	지사수수료계산_통합

-- 변경이력	:	
-- EXEC P_InComeCalcPgm_지사수수료계산_통합_FP일괄정산 '201609','ISR209','ADMIN'
***************************************************************/

CREATE PROCEDURE [dbo].[P_InComeCalcPgm_지사수수료계산_통합_FP일괄정산]
  @업적년월          VARCHAR(6),
  @보험사코드	     VARCHAR(10),
  @작업자	         VARCHAR(10)	
AS  

SET QUOTED_IDENTIFIER ON    
SET NOCOUNT ON  

DECLARE 
  @SQL01			AS NVARCHAR(300)	= '',
  @점포코드         AS VARCHAR(10)		= '0000000001',
  @작업구분         AS VARCHAR(10)		= 'BATCH',
  @작업내용         AS VARCHAR(10)		= 'JISA',
  @항목구분코드     AS VARCHAR(10)		= 'C01',
  @항목코드         AS VARCHAR(10)      = 'ALL',
  @보험사명         AS VARCHAR(30)      = '',
  @보험사테이블명   AS VARCHAR(50)      = '',
  @SP명             AS VARCHAR(200)     = '',
  @보험사쿼리실행문 AS VARCHAR(MAX)     = ''
BEGIN

       --1.보험사명 설정
       ---------------------------------------------------------------------//START
       --1.보험사명 설정
       SET @보험사명 = (SELECT LTRIM(RTRIM(STR_RELATION10)) FROM SY_HRCODE (NOLOCK) WHERE CD_CODE <> '*' AND CL_CODE = 'IS01' AND CD_CODE = @보험사코드)
       
       --2.보험사별 테이블명 설정 (※명명규칙 = Pay_보험사명)
       SET @보험사테이블명 = 'Pay_'+@보험사명;

       --3.보험사별 SP명 설정 (※명명규칙 = P_InComeCalcPgm_보험사명_FP건별_기초자료)
       SET @SP명 = 'P_InComeCalcPgm_'+@보험사명+'_FP건별_기초자료';
       ---------------------------------------------------------------------//END

       --2.LOCAL TABLE DELETE
       ---------------------------------------------------------------------//START
	   --1.지사수수료 RAW DATA 삭제             
       SET @보험사쿼리실행문 = 'DELETE A  '+
		                       '  FROM ' + @보험사테이블명 +' A '+
                               ' WHERE A.업적년월 = '''+ @업적년월 +''' '+
		                       '   AND A.항목구분코드 = '''+ @항목구분코드 +''' '+
							   '   AND A.항목코드 LIKE ''5%'' '
       EXEC(@보험사쿼리실행문);

       --2. IS_INCOMERESULT 삭제
	   DELETE A
        FROM IS_INCOMERESULT A
        WHERE A.ACCYYMM	   = @업적년월		          
          AND A.ISRCORPCD  = @보험사코드
          AND A.INITEMGBCD = 'C01'
          AND A.INITEMCD  LIKE '5%'       --FP건별 생성 작업(C01_500번대)
       ---------------------------------------------------------------------//END


		SET @작업내용 = 'JISA';
		SET @SQL01 = @SP명 + ' '''+@업적년월+''''+','+''''+@점포코드+''''+','+''''+@작업구분+''''+','+''''+@작업내용+''''+','+''''+@항목구분코드+''''+','+''''+@항목코드+''''+','+''''+@작업자+'''';
		EXEC(@SQL01);

		SET @작업내용 = 'COMPANY';
		SET @SQL01 = @SP명 + ' '''+@업적년월+''''+','+''''+@점포코드+''''+','+''''+@작업구분+''''+','+''''+@작업내용+''''+','+''''+@항목구분코드+''''+','+''''+@항목코드+''''+','+''''+@작업자+'''';
		EXEC(@SQL01);

END



