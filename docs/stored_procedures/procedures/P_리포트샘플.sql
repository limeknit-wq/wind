-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[P_리포트샘플]

AS
BEGIN
	
	SET NOCOUNT ON;

    SELECT  TOP 100 사원코드, 사원명
	FROM	사원마스터 

END

