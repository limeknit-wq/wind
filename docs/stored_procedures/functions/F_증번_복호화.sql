-- Type: SQL_SCALAR_FUNCTION
-- =============================================
-- Author:		오종민
-- Create date: 2019.04.02
-- Description:	증번 복호화

-- F_증번_복호화('ISR201', )
-- =============================================
CREATE FUNCTION F_증번_복호화
(
	@보험사코드	VARCHAR(10)
	,@문자		VARCHAR(100)
)
RETURNS VARCHAR(100)
AS
BEGIN
	DECLARE
		@i				INT	= 0
		,@문자자릿수	INT	= 0
		,@결과			VARCHAR(100)

	SET @i			= 1
	SET	@문자자릿수 = LEN(@문자)
	SET	@결과		= ''

	IF @보험사코드 = 'ISR201'
	BEGIN
		WHILE @i <= @문자자릿수
		BEGIN
			SET	@결과 = @결과 + CASE	SUBSTRING(@문자, @i, 1)	WHEN 'Q' THEN '1'
																WHEN 'W' THEN '2'
																WHEN 'E' THEN '3'
																WHEN 'R' THEN '4'
																WHEN 'T' THEN '5'
																WHEN 'Y' THEN '6'
																WHEN 'U' THEN '7'
																WHEN 'I' THEN '8'
																WHEN 'O' THEN '9'
																WHEN 'P' THEN '0'
																ELSE
																	SUBSTRING(@문자, @i, 1)
																END
			SET @i = @i + 1
		END
	END
	ELSE
	BEGIN
		SET @결과 = @문자
	END

	-- Return the result of the function
	RETURN @결과;
END
