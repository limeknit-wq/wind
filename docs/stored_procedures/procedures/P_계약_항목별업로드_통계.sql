-- =============================================
-- Author:		오원준
-- Create date: 2020.07.29
-- Description:	<Description,,>
-- =============================================

CREATE PROCEDURE [dbo].[P_계약_항목별업로드_통계]
	 @업로드시작일자	VARCHAR(8)
	,@업로드종료일자	VARCHAR(8)
	,@보험사코드		VARCHAR(20)
AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    
	SELECT 작업일자
		  ,업로드번호
		  ,COUNT(CASE WHEN 계약반영여부 ='Y' THEN 1 END ) AS 계약반영
		  ,COUNT(*) AS 처리건수
	FROM  계약_항목별업로드
	WHERE 작업일자 BETWEEN @업로드시작일자 AND @업로드종료일자
	AND	  보험사코드 LIKE @보험사코드 +'%'
	GROUP BY 업로드번호,작업일자
	ORDER BY 업로드번호 DESC

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
