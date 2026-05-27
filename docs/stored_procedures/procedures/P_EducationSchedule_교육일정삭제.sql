-- =============================================
-- Author:		서정배
-- Create date: 2017-02-09
-- EXEC [dbo].[P_EducationSchedule_교육일정삭제] 2
-- =============================================
CREATE PROCEDURE [dbo].[P_EducationSchedule_교육일정삭제]
 @일련번호			AS	BIGINT

AS

DECLARE @MESSAGE    AS  NVARCHAR(200)

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

	DECLARE @교육신청카운트 INT	=	0

	SELECT 	@교육신청카운트 =	COUNT(*) FROM IS_교육신청 WHERE 일정_일련번호 = @일련번호

	IF @교육신청카운트 > 0
	BEGIN
		SET @MESSAGE = '등록된 교육신청이 있습니다.';
		RAISERROR(@MESSAGE, 16, -1);
		RETURN;
	END

	IF @교육신청카운트 = 0
	BEGIN
		DELETE FROM IS_교육일정
		WHERE 일련번호 = @일련번호
	END
END

