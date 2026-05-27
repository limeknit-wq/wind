-- =============================================
-- Author:		S.H.J
-- Create date: 2016.08.08
-- Description:	일정출석관리
-- =============================================
CREATE PROCEDURE [dbo].[P_MySchedule_일정출석관리_조회]
@사원번호 AS NVARCHAR(10)
,@년월 AS NVARCHAR(6)
--,@일정시간 AS NVARCHAR(4)
AS
BEGIN
	
	SET NOCOUNT ON;

	SELECT	  일정일자
			, 일정시간
			, 일정제목
			, 일정내용
	
	FROM	sy_일정출석관리
	
	WHERE	사원번호 = @사원번호
	AND		일정일자 LIKE @년월 +'%'


END

