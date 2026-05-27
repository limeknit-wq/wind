-- Type: SQL_SCALAR_FUNCTION



CREATE FUNCTION [dbo].[UFN_LPAD]
/*========================================================*/ 
-- 작성일  : 2009-03-17
-- 작성자  : 안상미 
-- 최종수정일   : 
-- 최종수정자   : 
-- 설명   : LPAD
/*==================================================== */ 
(
@STR						AS		VARCHAR(8000)
,@NOFCHARS					AS		INT
,@FILLCHAR					AS		VARCHAR(8000)=''
)
RETURNS VARCHAR(2000)

AS

BEGIN
	
	RETURN
		CASE	WHEN LEN(@STR) >= @NOFCHARS THEN SUBSTRING(@STR,1,@NOFCHARS)
			ELSE	SUBSTRING(REPLICATE(@FILLCHAR,@NOFCHARS),1,@NOFCHARS - LEN(@STR)) + @STR
		END

END

















