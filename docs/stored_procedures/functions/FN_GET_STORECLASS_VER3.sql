-- Type: SQL_SCALAR_FUNCTION


CREATE FUNCTION [dbo].[FN_GET_STORECLASS_VER3]
/*========================================================*/ 
-- 작성일자	:	2016.05.30
-- 작성자	:	
-- 설명		:	심사지사 점포등급 검색
-- 변경내용	:	평가항목이 3개
/*========================================================*/ 
(
 @BR_GRAND		AS	NVARCHAR(10)
,@UAMOUNT		AS	NUMERIC(18,0)
,@MAMOUNT		AS	NUMERIC(18,0)
,@SAMOUNT		AS	NUMERIC(18,0)
)
RETURNS NUMERIC(18,0) 

AS

BEGIN

DECLARE	@RETURN_VALUE		AS	NUMERIC(18,0)	--정산필드 합계
;
	SELECT	@RETURN_VALUE = RG.UAMOUNT + RG.MAMOUNT + RG.SAMOUNT
	FROM	(
			SELECT	CD_CODE
			,		NO_SORT
			,		UAMOUNT	=	CASE WHEN CAST(STR_RELATION1 AS INT) <= @UAMOUNT			THEN 1 ELSE 0 END
			,		MAMOUNT	=	CASE WHEN CAST(STR_RELATION2 AS INT) <= @MAMOUNT			THEN 1 ELSE 0 END
			,		SAMOUNT	=	CASE WHEN CAST(STR_RELATION3 AS INT) <= @SAMOUNT			THEN 1 ELSE 0 END
			FROM	SY_HRCODE
			WHERE	CL_CODE = 'IS65'
			AND		CD_CODE = @BR_GRAND
			)	RG

    RETURN @RETURN_VALUE;

END

