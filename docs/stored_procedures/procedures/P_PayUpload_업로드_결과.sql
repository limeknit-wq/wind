
/***************************************************************/
/*
-- 작성일	:	2016.10.27
-- 작성자	:	BSPARK
-- 설명		:	       
-- 변경이력	:	2016.11.29 203739 대표코드 추가
       신전산 메가 GA : 점포코드, 계약관리자, 계약구분정보 칼럼 사용하지 않음(2019.12.26 백성흠)

-- EXEC P_PayUpload_업로드_결과 '201607','RAW_한화생명_신계약건별업적','',''
*/
/***************************************************************/

CREATE PROC [dbo].[P_PayUpload_업로드_결과]    
  @업적년월         NVARCHAR(6),
  @테이블명			NVARCHAR(100) = '',
  @결과1OUT			INT = 0,
  @결과2OUT			INT = 0
AS  
SET QUOTED_IDENTIFIER ON    
SET NOCOUNT ON  


BEGIN

DECLARE 								   
  @쿼리1			NVARCHAR(MAX) = '',
  @쿼리2			NVARCHAR(MAX) = '',
  @필드명			NVARCHAR(200) = '',
  @결과1			INT = -1,
  @결과2			INT = -1,
  @ParmDef			nvarchar(500);

	--DECLARE AA CURSOR FOR  
	--  
	--SELECT COLUMN_NAME
	--FROM INFORMATION_SCHEMA.COLUMNS A
    --WHERE A.TABLE_NAME = @테이블명
    --AND A.COLUMN_NAME IN ('증권번호','계약관리자','점포코드')
	--ORDER BY COLUMN_NAME ASC
	--
	----1계약관리자
	----2점포코드
	----3증권번호
	--      
	--OPEN AA;
	--     		  
	--FETCH AA INTO  @필드명;
	--     
	--WHILE @@fetch_status <> -1
	--BEGIN
	--   IF @쿼리1 = '' 
	--		BEGIN
	--			SET @쿼리1 = '@결과1OUT  = COUNT(*)'
	--			SET @결과1 = 0;
	--		END
	-- ELSE IF @결과1 = 0
	--	BEGIN
	--		SET @쿼리2 = '@결과2OUT = COUNT(*)';
	--		SET @결과1 = -1;
	--		SET @결과2 = 0;
	--	END
	-- ELSE IF @결과2 = 0
	--	BEGIN
	--		SET @쿼리3 = '@결과3OUT = COUNT(*)';
	--	END
	--
	--   FETCH AA INTO  @필드명;
	--END
	--     
	--CLOSE AA;
	--DEALLOCATE AA;
	/*
	IF @테이블명 IN ('RAW_교보생명_공제내역',    'RAW_교보생명_오피스비용',       'RAW_교보생명_지사시상', 'RAW_교보생명_지역시상',
                    'RAW_동부생명_임차환수',    'RAW_동양생명_임차평가환수',     'RAW_흥국생명_당월임차환수',
                    'RAW_KDB생명_임차평가환수', 'RAW_미래에셋생명_임차평가환수', 'RAW_삼성생명_임차건별', 'RAW_메트라이프생명_임차평가환수', 'RAW_현대라이프_임차평가환수',
					'RAW_KB생명_임차',          'RAW_KB손보_지역시상',           'RAW_동부화재_지역시상', 'RAW_현대해상_지역시상',
					'RAW_동양생명_협회등록응시료환수','RAW_KB손보_응시료공제','RAW_KB손보_통신요금공제')
	BEGIN
        SET @쿼리1 = N'SELECT @결과1OUT = COUNT(*)'
		SET @쿼리1 = @쿼리1 + ' FROM ' + @테이블명 + ' WHERE 업적년월 = '''+@업적년월+''''
		SET @쿼리1 = @쿼리1 + N' AND	(ISNULL(점포코드,'''') = '''') '

		SET @ParmDef = N'@결과1OUT INT OUTPUT';
	END
	ELSE
	BEGIN
		SET @쿼리1 = N'SELECT @결과1OUT  = COUNT(*)'
		SET @쿼리1 = @쿼리1 + ' FROM ' + @테이블명
		SET @쿼리1 = @쿼리1 + ' WHERE (업적년월 = '''+@업적년월+''' )  '
		--SET @쿼리1 = @쿼리1 + ' WHERE (업적년월 = '''+@업적년월+'''  AND isnull(계약관리자,'''') = '''')  '
	    --SET @쿼리1 = @쿼리1 + ' OR (업적년월 = '''+@업적년월+'''  AND isnull(계약관리자,'''') = ''203739'') '

		SET @ParmDef = N'@결과1OUT INT OUTPUT';
	END

	EXECUTE sp_executesql @쿼리1, @ParmDef, @결과1OUT=@결과1OUT OUTPUT
	*/

	

	/*
	SET @쿼리2 = N'SELECT @결과2OUT = COUNT(*)'
	SET @쿼리2 = @쿼리2 + ' FROM ' + @테이블명 + ' WHERE 업적년월 = '''+@업적년월+''''
	SET @쿼리2 = @쿼리2 + N' AND	(ISNULL(계약구분정보,'''') = '''') '
	
	SET @ParmDef = N'@결과2OUT INT OUTPUT';

	EXECUTE sp_executesql @쿼리2, @ParmDef, @결과2OUT=@결과2OUT OUTPUT	
	*/

	SELECT  @결과1OUT AS 증번미매칭
	,		@결과2OUT AS 계약상태미매칭

END

