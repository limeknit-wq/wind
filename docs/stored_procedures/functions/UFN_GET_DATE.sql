-- Type: SQL_SCALAR_FUNCTION



create FUNCTION [dbo].[UFN_GET_DATE]
/*========================================================*/
-- 작성일		: 2009-03-23
-- 작성자		: OH.J.S
-- 최종수정일   : 
-- 최종수정자   : 
-- 설명			: 
/*========================================================*/
(
 @STR_DATE		AS	NVARCHAR(8)
)
RETURNS VARCHAR(10)

AS

BEGIN

	DECLARE @RTN_VAL		VARCHAR(10);

	IF LEN(@STR_DATE) = 8 
		SET @RTN_VAL = SUBSTRING(@STR_DATE,1,4) + '-' + SUBSTRING(@STR_DATE,5,2)+ '-' + SUBSTRING(@STR_DATE,7,2);

    RETURN @RTN_VAL;

END

















