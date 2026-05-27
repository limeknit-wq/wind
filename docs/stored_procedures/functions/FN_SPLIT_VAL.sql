-- Type: SQL_SCALAR_FUNCTION

/*
SELECT dbo.[FN_SPLIT_VAL]('010-1111-2222','-', 0)
SELECT dbo.[FN_SPLIT_VAL]('010-1111-2222','-', 1)
SELECT dbo.[FN_SPLIT_VAL]('010-1111-2222','-', 2)

SELECT dbo.[FN_SPLIT_VAL]('010--','-', 0)
SELECT dbo.[FN_SPLIT_VAL]('010--','-', 1)
SELECT dbo.[FN_SPLIT_VAL]('010--','-', 2)

SELECT dbo.[FN_SPLIT_VAL]('02-432-2353','-', 0)
SELECT dbo.[FN_SPLIT_VAL]('02-432-2353','-', 1)
SELECT dbo.[FN_SPLIT_VAL]('02-432-2353','-', 2)
*/
CREATE FUNCTION [dbo].[FN_SPLIT_VAL]
(
	@리스트			VARCHAR(MAX)
	,@분리자		VARCHAR(10)
	,@찾는순서번호	INT
)
RETURNS VARCHAR(100)
AS
BEGIN
	DECLARE
		@시작위치		SMALLINT
		,@마지막위치	SMALLINT
		,@카운터		SMALLINT
		,@분리자크기	SMALLINT

		,@최종문자		VARCHAR(100)

	SET	@분리자크기	= LEN(@분리자)
 
	IF RIGHT(@리스트, @분리자크기) != @분리자
	BEGIN
		SET @리스트	= @리스트 + @분리자
	END

	SET	@리스트		= @분리자 + @리스트
	SET	@시작위치	= 1
	SET	@마지막위치	= CHARINDEX(@분리자, @리스트, @시작위치 + @분리자크기)
	SET @카운터		= 0

	WHILE(1 = 1)
	BEGIN
		SET	@시작위치	= CHARINDEX(@분리자, @리스트)
		SET	@마지막위치	= CHARINDEX(@분리자, @리스트, @시작위치 + @분리자크기)

		IF @카운터 = @찾는순서번호
		BEGIN
			IF @마지막위치 - @시작위치 - @분리자크기 < 0
			BEGIN
				SET @최종문자 = ''
			END
			ELSE
			BEGIN
				SET @최종문자 = SUBSTRING(@리스트, @시작위치 + @분리자크기, @마지막위치 - @시작위치 - @분리자크기)
			END
			
			BREAK;
		END

		SET	@리스트		= STUFF(@리스트, @시작위치, @분리자크기, '')
		SET	@카운터		= @카운터 + 1
	END

	RETURN @최종문자;
END