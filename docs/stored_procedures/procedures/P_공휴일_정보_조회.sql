-- =============================================
-- Author:		서정배
-- Create date: 2017-01-25
-- Description:	공휴일정보조회
-- =============================================
CREATE PROCEDURE [dbo].[P_공휴일_정보_조회]
	-- Add the parameters for the stored procedure here
	@연도		char(4)	= ''
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	BEGIN
		SELECT	일자 AS date
		,		명칭 AS str
		FROM	공휴일_정보 (NOLOCK)
		WHERE	일자 LIKE @연도 +'%'
		ORDER BY 일자
		;
	END
    -- Insert statements for procedure here
END

