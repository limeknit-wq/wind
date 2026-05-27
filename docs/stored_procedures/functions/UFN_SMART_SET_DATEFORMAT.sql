-- Type: SQL_SCALAR_FUNCTION

 



create FUNCTION [dbo].[UFN_SMART_SET_DATEFORMAT]
/*========================================================
-- 작성일		: 2010.11.03
-- 작성자		: HA
-- 최종수정일   : 
-- 최종수정자   : 
-- 설명			: 
SELECT UFN_SMART_SET_DATEFORMAT '20100101', '/'
==================================================== */ 
(
 @DATE_VALUE	AS	VARCHAR(10)
,@DATE_GUBUN	AS	VARCHAR(1)
)
RETURNS VARCHAR(10)

AS

BEGIN

DECLARE @RTN_VAL		VARCHAR(10);
DECLARE	@LEN			INT;
DECLARE	@DATE_VALUE_TMP	VARCHAR(10);

	    
	SET	@DATE_VALUE_TMP	=	REPLACE(REPLACE(@DATE_VALUE, '-', ''), '/', '')

	SET	@LEN			=	LEN(@DATE_VALUE_TMP)

	IF	@LEN = 4
	BEGIN
		SET @RTN_VAL = LEFT(@DATE_VALUE_TMP, 4)
	END

	ELSE IF	@LEN = 6
	BEGIN
		SET @RTN_VAL = LEFT(@DATE_VALUE_TMP, 4) + @DATE_GUBUN + RIGHT(@DATE_VALUE_TMP, 2)
	END

	ELSE IF	@LEN = 8
	BEGIN
		SET @RTN_VAL = SUBSTRING(@DATE_VALUE_TMP, 1, 4) + @DATE_GUBUN + SUBSTRING(@DATE_VALUE_TMP, 5, 2) + @DATE_GUBUN + SUBSTRING(@DATE_VALUE_TMP, 7, 2)
	END
	ELSE
	BEGIN
		SET @RTN_VAL = @DATE_VALUE_TMP
	END

    RETURN @RTN_VAL;

END





















