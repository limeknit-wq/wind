-- =============================================
-- Author:		손혜진
-- Create date: 2020.01.15
-- Description:	
-- EXEC P_수수료규정등록_초회설정_조회 '','ISR101','201710','0000000004','FC','구분1'
-- SELECT * FROM Pay_교보생명_지급율항목
-- =============================================
CREATE PROCEDURE P_수수료규정등록_초회설정_조회
 @조회구분		VARCHAR(10) = ''
,@보험사코드	VARCHAR(10) = ''
,@업적년월		VARCHAR(6) = ''
,@본부코드		VARCHAR(10) = ''
,@구분			VARCHAR(10) = ''
,@상품구분		VARCHAR(10) = ''

AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE @SQL VARCHAR(500) = ''
			,@테이블명 varchar(200) = ''
			;

	SELECT @테이블명 = STR_RELATION5
	FROM	SY_HRCODE 
	WHERE	CL_CODE = 'IS01'
	AND		CD_CODE = @보험사코드

	SET @SQL = 'SELECT	* 
				FROM	Pay_'+@테이블명+'_지급율항목 (NOLOCK) 
				WHERE	업적년월 = '''+@업적년월+'''
				AND		본부코드 = '''+@본부코드+'''
				AND		상품구분 = '''+@상품구분+'''
				AND		구분 = '''+@구분+'''
				'
				;

	EXEC(@SQL);

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

END
