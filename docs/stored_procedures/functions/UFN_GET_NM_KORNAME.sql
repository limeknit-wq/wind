-- Type: SQL_SCALAR_FUNCTION





CREATE FUNCTION [dbo].[UFN_GET_NM_KORNAME]
/*========================================================
-- 작성일		: 20010-01-12
-- 작성자		: N.H
-- 최종수정일   : 
-- 최종수정자   : 
-- 설명			: 사원번호로 이름가져옴
==================================================== */ 
(
 @IN_NO_EMP				AS      VARCHAR(20)
)
RETURNS VARCHAR(80)

AS

BEGIN

DECLARE @RTN_VAL		VARCHAR(100);

    SELECT	@RTN_VAL = 사원명 
    FROM	사원마스터
    WHERE	사원코드 = @IN_NO_EMP
	;

    RETURN @RTN_VAL;

END


















