-- Type: SQL_SCALAR_FUNCTION
-- =============================================
-- Author:		김정기
-- Create date: 2020.04.06
-- Description:	재직기간 연수

--	select F_재직기간_연수구하기('YY','20191201','20200101')
--	select dbo.[F_재직기간_연수구하기]('YY','20191201','20200101')
--	select dbo.[F_재직기간_연수구하기]('MM','20191201','20200101')
-- =============================================
Create FUNCTION [dbo].[F_재직기간_년월구하기]
(
	@년월구분	varchar(2) = ''
	,@입사일자	varchar(8) = ''
	,@퇴직일자	varchar(8) = ''
)
RETURNS varchar(8)
AS
BEGIN
	DECLARE
		 @재직기간년		INT = 0
		,@재직기간월		INT = 0
		,@입사년			INT = 0
		,@입사월			INT = 0
		,@퇴직년			INT = 0
		,@퇴직월			INT = 0
		,@returnVal			INT = 0

	set @퇴직일자 = CASE WHEN ISNULL(@퇴직일자,'') = '' THEN CONVERT(VARCHAR(8),GETDATE(),112) ELSE ISNULL(@퇴직일자,'') END
		

	SELECT @입사년 = CONVERT(INT,LEFT(@입사일자,4))
	SELECT @입사월 = CONVERT(INT,SUBSTRING(@입사일자,5,2))

	SELECT @퇴직년 = CONVERT(INT,LEFT(@퇴직일자,4))
	SELECT @퇴직월 = CONVERT(INT,SUBSTRING(@퇴직일자,5,2))

	IF (@퇴직월 - @입사월) >= 0
	BEGIN
		SET @재직기간년 = @퇴직년 - @입사년
		SET @재직기간월 = @퇴직월 - @입사월
	END ELSE
	BEGIN
		SET @재직기간년 = @퇴직년 - @입사년 -1
		SET @재직기간월 = 12 - @입사월 + @퇴직월
	END

	IF @년월구분 = 'YY'
	BEGIN
		set @returnVal = @재직기간년
	END ELSE
	BEGIN
		set @returnVal = @재직기간월
	END

	RETURN @returnVal
END

