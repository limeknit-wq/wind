-- Type: SQL_SCALAR_FUNCTION



CREATE FUNCTION [dbo].[FN_RATE_REAL2]
/*========================================================*/
-- 작성일		: 2010-10-22
-- 작성자		: OH.J.S
-- 최종수정일   : 
-- 최종수정자   : 
-- 설명			: 
/*========================================================*/
(
  @numerator		AS	BIGINT	--	분자
, @denominator		AS	BIGINT	--	분모
)
RETURNS REAL

AS
BEGIN

DECLARE
	@REAL_NUM0	REAL
,	@REAL_NUM1	REAL
,	@RTN_VAL	REAL;

SET	@REAL_NUM0	=	ISNULL(@numerator,0)
SET	@REAL_NUM1	=	ISNULL(@denominator,0);

IF	@REAL_NUM1	=	0
	IF	@REAL_NUM0	=	0
		SET	@RTN_VAL =	0;
	ELSE	
		SET	@RTN_VAL =	1;
ELSE	
	SET @RTN_VAL =	@REAL_NUM0 / @REAL_NUM1;

RETURN @RTN_VAL;

END


