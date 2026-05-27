-- Type: SQL_SCALAR_FUNCTION




CREATE FUNCTION [dbo].[UFN_GET_NMDEPT]
/*========================================================
-- 작성일		: 2010.02.09
-- 작성자		: N.H
-- 최종수정일   : 
-- 최종수정자   : 
-- 설명			: 
==================================================== */ 
(
 @IN_CD_DEPT				AS      VARCHAR(10)
)
RETURNS VARCHAR(100)

AS

BEGIN

DECLARE @RTN_VAL		VARCHAR(100);

    SELECT	@RTN_VAL = NM_DEPT 
    FROM	OG_DEPT_MST
    WHERE	CD_DEPT = @IN_CD_DEPT
	;
    RETURN @RTN_VAL;

END

