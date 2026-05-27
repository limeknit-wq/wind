-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- EXEC [dbo].[P_EducationRequest_교육과정삭제] 2
-- =============================================
CREATE PROCEDURE [dbo].[P_EducationRequest_교육과정삭제]
 @일련번호			AS	BIGINT

AS

DECLARE @MESSAGE    AS  NVARCHAR(200)

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

	DECLARE @교육과정카운트 INT	=	0

	SELECT 	@교육과정카운트 =	COUNT(*) FROM IS_교육일정 WHERE 과정_일련번호 = @일련번호

	IF @교육과정카운트 > 0
	BEGIN
		SET @MESSAGE = '등록된 교육일정이 있습니다.';
		RAISERROR(@MESSAGE, 16, -1);
		RETURN;
	END

	IF @교육과정카운트 = 0
	BEGIN
		DELETE FROM IS_교육과정
		WHERE 일련번호 = @일련번호
	END
END

