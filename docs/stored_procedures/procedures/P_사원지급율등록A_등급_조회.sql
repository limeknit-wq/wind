-- =============================================
-- Author:		손혜진
-- Create date: 2020.03.17
-- Description:	사원지급율정보
-- exec P_사원지급율등록A_등급_조회 '수수료등급','지급율'
-- exec P_사원지급율등록A_등급_조회 '적립등급','적립율'
-- exec P_사원지급율등록A_등급_조회 '일반등급','지급율'
-- exec P_사원지급율등록A_등급_조회 '자동차등급','지급율'
-- exec P_사원지급율등록A_등급_조회 '유지등급','지급율'
-- =============================================
CREATE PROCEDURE P_사원지급율등록A_등급_조회
 @테이블명	VARCHAR(100) = ''
,@항목명	VARCHAR(100) = ''
AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	declare @sql varchar(1000) = '';

	set @sql = ' select '+@테이블명+' as 등급,등급명,등급구분,지급기준,'+@항목명+' AS 지급율'
			 + ' from '+@테이블명+' order by '+@항목명
			 ;

	EXEC (@sql);

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;


END
