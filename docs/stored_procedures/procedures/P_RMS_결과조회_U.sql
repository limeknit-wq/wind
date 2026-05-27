-- =============================================
-- Author:		오원준
-- Create date: 2020.07.20
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE P_RMS_결과조회_U
	 @적용월	VARCHAR(10)
	,@사원코드	VARCHAR(20)
	,@평가등급  VARCHAR(20)
AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	UPDATE A
	SET	   A.평가등급 = @평가등급
	FROM   RMS_산출결과 A
	WHERE  A.적용월 = @적용월
	AND	   A.사원코드 = @사원코드

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED
END
