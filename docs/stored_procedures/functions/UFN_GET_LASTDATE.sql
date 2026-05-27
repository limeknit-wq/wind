-- Type: SQL_SCALAR_FUNCTION



CREATE FUNCTION [dbo].[UFN_GET_LASTDATE]
/*========================================================*/
-- 작성일		: 2016.06.22
-- 작성자		: 백성흠
-- 최종수정일   : 
-- 최종수정자   : 
-- 설명			: 마감년월을 입력받아서 마감년월의 마지막일자 리턴
/*========================================================*/
(
 @STR_YYMM	AS	VARCHAR(6)
)
RETURNS VARCHAR(8)

AS

BEGIN

	DECLARE @RTN_VAL		VARCHAR(8);

	IF ISDATE(@STR_YYMM+'01') = 1
		SET @RTN_VAL = CONVERT(VARCHAR(8),DATEADD(DAY,-1,DATEADD(MONTH,1,@STR_YYMM+'01')),112);

    RETURN @RTN_VAL;

END

















