-- Type: SQL_SCALAR_FUNCTION



create FUNCTION [dbo].[UFN_SY_조직권한]
/*========================================================
-- 작성일		: 2016-06-23
-- 작성자		: IC,Kim
-- 최종수정일   : 
-- 최종수정자   : 
-- 설명			: 
==================================================== */ 
(
 @IN_CL_CODE				AS      VARCHAR(10)
,@IN_CD_CODE				AS      VARCHAR(10)
)
RETURNS VARCHAR(100)

AS

BEGIN

DECLARE @RTN_VAL		VARCHAR(100);

    SELECT	@RTN_VAL = isnull(STR_RELATION2,'99') +'_'+ STR_RELATION1 
    FROM	SY_HRCODE
    WHERE	CL_CODE = @IN_CL_CODE
    AND		CD_CODE = @IN_CD_CODE
	;

    RETURN @RTN_VAL;

END

















