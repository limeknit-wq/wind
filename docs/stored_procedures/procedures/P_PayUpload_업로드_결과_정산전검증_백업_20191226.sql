

/***************************************************************/
/*
-- 작성일	:	2016.10.31
-- 작성자	:	BSPARK
-- 설명		:	       
-- 변경이력	:	2016.11.29 203739 대표코드 추가
-- 
-- EXEC P_PayUpload_업로드_결과_정산전검증 '201609','ISR103','',''
select * from RAW_교보생명_공제내역 where 업적년월 = '201609'
*/
/***************************************************************/

CREATE PROC [dbo].[P_PayUpload_업로드_결과_정산전검증_백업_20191226]    
  @업적년월         NVARCHAR(6),
  @보험사코드	    VARCHAR(10),
  @결과1OUT			INT,
  @결과2OUT			INT
AS  
SET QUOTED_IDENTIFIER ON    
SET NOCOUNT ON  

DECLARE
 @보험사명				VARCHAR(30) = '',
 @보험사테이블명		VARCHAR(100) = '',
 @보험사테이블명CUR     VARCHAR(100) = ''

BEGIN

--1.보험사명 설정
SET @보험사명 = (SELECT LTRIM(RTRIM(STR_RELATION10)) from SY_HRCODE WHERE CD_CODE <> '*' AND CL_CODE = 'IS01' AND CD_CODE = @보험사코드)

--2.보험사별 테이블명 설정
SET @보험사테이블명 = 'RAW_'+@보험사명;

DECLARE 								   
  @쿼리1			NVARCHAR(MAX) = '',
  @쿼리2			NVARCHAR(MAX) = '',
  @필드명			NVARCHAR(200) = '',
  @결과1			INT = -1,
  @결과2			INT = -1,
  @ParmDef			nvarchar(500);

CREATE TABLE #결과(
 테이블명			VARCHAR(100),
 증번미매칭			INT,
 계약상태미매칭     INT
 )

	DECLARE AA CURSOR FOR  
	  
	SELECT	테이블명	
	FROM	RAW_보험사별_업로드_정산항목 
	WHERE	보험사코드	=	@보험사코드
	AND		업적년월	=	@업적년월

	      
	OPEN AA;	  
	FETCH AA INTO  @보험사테이블명CUR;
	     
	WHILE @@fetch_status <> -1
	BEGIN
		
		SET @결과1 = -1;
		SET @결과2 = -1;

		SET @쿼리1 = '';
		SET @쿼리2 = '';

		--DECLARE BB CURSOR FOR
		--
		--SELECT COLUMN_NAME
		--FROM INFORMATION_SCHEMA.COLUMNS A
		--WHERE A.TABLE_NAME = @보험사테이블명CUR
		--AND A.COLUMN_NAME IN ('증권번호','계약관리자','점포코드')
		--ORDER BY COLUMN_NAME ASC
		--
		--OPEN BB;
		--
		--FETCH BB INTO  @필드명;
		--
		--WHILE @@fetch_status <> -1
		--BEGIN
		--
		--	PRINT @필드명;
		--
		--	IF @쿼리1 = '' 
		--		BEGIN
		--			SET @쿼리1 = '@결과1OUT  = COUNT(*)'
		--			SET @결과1 = 0;
		--		END
		--	ELSE IF @결과1 = 0
		--		BEGIN
		--			SET @쿼리2 = '@결과2OUT = COUNT(*)';
		--			SET @결과1 = -1;
		--			SET @결과2 = 0;
		--		END
		--	ELSE IF @결과2 = 0
		--		BEGIN
		--			SET @쿼리3 = '@결과3OUT = COUNT(*)';
		--		END
		--
		--	FETCH BB INTO  @필드명;
		--END
	    -- 
		--CLOSE BB;
		--DEALLOCATE BB;

		IF @보험사테이블명CUR IN ('RAW_교보생명_공제내역',    'RAW_교보생명_오피스비용',       'RAW_교보생명_지사시상', 'RAW_교보생명_지역시상',
                    'RAW_동부생명_임차환수',    'RAW_동양생명_임차평가환수',     'RAW_흥국생명_당월임차환수',
                    'RAW_KDB생명_임차평가환수', 'RAW_미래에셋생명_임차평가환수', 'RAW_삼성생명_임차건별', 'RAW_메트라이프생명_임차평가환수', 'RAW_현대라이프_임차평가환수',
					'RAW_KB생명_임차',          'RAW_KB손보_지역시상',           'RAW_동부화재_지역시상', 'RAW_현대해상_지역시상',
					'RAW_동양생명_협회등록응시료환수','RAW_KB손보_응시료공제','RAW_KB손보_통신요금공제')
		BEGIN
			SET @쿼리1 = N'SELECT @결과1OUT = COUNT(*)'
			SET @쿼리1 = @쿼리1 + ' FROM ' + @보험사테이블명CUR + ' WHERE 업적년월 = '''+@업적년월+''''
			SET @쿼리1 = @쿼리1 + N' AND	(ISNULL(점포코드,'''') = '''') '

			SET @ParmDef = N'@결과1OUT INT OUTPUT';
		END
		ELSE
		BEGIN
			SET @쿼리1 = N'SELECT @결과1OUT  = COUNT(*)'
			SET @쿼리1 = @쿼리1 + ' FROM ' + @보험사테이블명CUR
			SET @쿼리1 = @쿼리1 + ' WHERE (업적년월 = '''+@업적년월+'''  AND isnull(계약관리자,'''') = '''')  '
			--SET @쿼리1 = @쿼리1 + ' OR (업적년월 = '''+@업적년월+'''  AND isnull(계약관리자,'''') = ''203739'') '

			SET @ParmDef = N'@결과1OUT INT OUTPUT';
		END

		EXECUTE sp_executesql @쿼리1, @ParmDef, @결과1OUT=@결과1OUT OUTPUT


		SET @쿼리2 = N'SELECT @결과2OUT = COUNT(*)' --+ @쿼리2
		SET @쿼리2 = @쿼리2 + ' FROM ' + @보험사테이블명CUR + ' WHERE 업적년월 = '''+@업적년월+''''
		SET @쿼리2 = @쿼리2 + N' AND	(ISNULL(계약구분정보,'''') = '''') '

		SET @ParmDef = N'@결과2OUT INT OUTPUT';

		PRINT @쿼리2;

		EXECUTE sp_executesql @쿼리2, @ParmDef, @결과2OUT=@결과2OUT OUTPUT

		INSERT INTO #결과(테이블명, 증번미매칭, 계약상태미매칭)
		SELECT  @보험사테이블명CUR
		,		@결과1OUT AS 증번미매칭
		,		@결과2OUT AS 계약상태미매칭

		FETCH AA INTO  @보험사테이블명CUR;
	END

	CLOSE AA;
	DEALLOCATE AA;


	
	SELECT 테이블명, 증번미매칭, 계약상태미매칭
	FROM #결과

END


