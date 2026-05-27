-- Type: SQL_SCALAR_FUNCTION


CREATE FUNCTION [dbo].[UFN_GET_VALUE_F3015_PREMIUM_SUM_V5]
/*========================================================*/
-- 작성일	:	2016.07.29
-- 작성자	:	BSPARK
-- 설명		:	표준FP수수료 지급액 계산(환수용)
-- 변경이력	:	
-- SELECT DBO.UFN_GET_VALUE_F3015_PREMIUM_SUM_V5('201401',1000000,1000)
-- SELECT DBO.UFN_GET_VALUE_F3015_PREMIUM_SUM_V5('201401',1000000,1000)
/*========================================================*/
(
 @개편년월			AS	NVARCHAR(6)			--개편년월
,@금액범위_총액			AS	NUMERIC(18, 0)		--금액범위 총액
,@K성적_합계			AS	NUMERIC(18, 0)		--K성적 합계
)
RETURNS NUMERIC(18,0)
AS
BEGIN

DECLARE	@PAY_AMOUNT		AS	NUMERIC(18,0)		
;

	--표준FP수수료
	IF EXISTS	(
				SELECT	1
				FROM	FAV5_STANDARD_PAYRATE
				WHERE	KAPPLY_YYMM = @개편년월
				AND		ISNULL(@금액범위_총액, 0) BETWEEN S_AMOUNT AND E_AMOUNT
				)
					
		SELECT	TOP	1
				@PAY_AMOUNT	=	CASE ISNULL(OPER_FIELD1, '')
								WHEN '+' THEN
												CASE ISNULL(OPER_FIELD2, '')
												WHEN '+' THEN (ISNULL(@K성적_합계, 0) + ISNULL(OPER_VALUE1, 0)) + ISNULL(OPER_VALUE2, 0)
												WHEN '-' THEN (ISNULL(@K성적_합계, 0) + ISNULL(OPER_VALUE1, 0)) - ISNULL(OPER_VALUE2, 0)
												WHEN 'X' THEN FLOOR((ISNULL(@K성적_합계, 0) + ISNULL(OPER_VALUE1, 0)) * ISNULL(OPER_VALUE2, 0))
												WHEN '/' THEN FLOOR((ISNULL(@K성적_합계, 0) + ISNULL(OPER_VALUE1, 0)) / ISNULL(OPER_VALUE2, 0))
												ELSE ISNULL(@K성적_합계, 0) + ISNULL(OPER_VALUE1, 0)
												END
								WHEN '-' THEN
												CASE ISNULL(OPER_FIELD2, '')
												WHEN '+' THEN (ISNULL(@K성적_합계, 0) - ISNULL(OPER_VALUE1, 0)) + ISNULL(OPER_VALUE2, 0)
												WHEN '-' THEN (ISNULL(@K성적_합계, 0) - ISNULL(OPER_VALUE1, 0)) - ISNULL(OPER_VALUE2, 0)
												WHEN 'X' THEN FLOOR((ISNULL(@K성적_합계, 0) - ISNULL(OPER_VALUE1, 0)) * ISNULL(OPER_VALUE2, 0))
												WHEN '/' THEN FLOOR((ISNULL(@K성적_합계, 0) - ISNULL(OPER_VALUE1, 0)) / ISNULL(OPER_VALUE2, 0))
												ELSE ISNULL(@K성적_합계, 0) - ISNULL(OPER_VALUE1, 0)
												END
								WHEN 'X' THEN
												CASE ISNULL(OPER_FIELD2, '')
												WHEN '+' THEN (FLOOR(ISNULL(@K성적_합계, 0) * ISNULL(OPER_VALUE1, 0))) + ISNULL(OPER_VALUE2, 0)
												WHEN '-' THEN (FLOOR(ISNULL(@K성적_합계, 0) * ISNULL(OPER_VALUE1, 0))) - ISNULL(OPER_VALUE2, 0)
												WHEN 'X' THEN FLOOR((ISNULL(@K성적_합계, 0) * ISNULL(OPER_VALUE1, 0)) * ISNULL(OPER_VALUE2, 0))
												WHEN '/' THEN FLOOR((ISNULL(@K성적_합계, 0) * ISNULL(OPER_VALUE1, 0)) / ISNULL(OPER_VALUE2, 0))
												ELSE FLOOR(ISNULL(@K성적_합계, 0) * ISNULL(OPER_VALUE1, 0))
												END
								WHEN '/' THEN
												CASE ISNULL(OPER_FIELD2, '')
												WHEN '+' THEN (FLOOR(ISNULL(@K성적_합계, 0) / ISNULL(OPER_VALUE1, 0))) + ISNULL(OPER_VALUE2, 0)
												WHEN '-' THEN (FLOOR(ISNULL(@K성적_합계, 0) / ISNULL(OPER_VALUE1, 0))) - ISNULL(OPER_VALUE2, 0)
												WHEN 'X' THEN FLOOR((ISNULL(@K성적_합계, 0) / ISNULL(OPER_VALUE1, 0)) * ISNULL(OPER_VALUE2, 0))
												WHEN '/' THEN FLOOR((ISNULL(@K성적_합계, 0) / ISNULL(OPER_VALUE1, 0)) / ISNULL(OPER_VALUE2, 0))
												ELSE FLOOR(ISNULL(@K성적_합계, 0) / ISNULL(OPER_VALUE1, 0))
												END
								ELSE ISNULL(@K성적_합계, 0)
								END

		FROM	FAV5_STANDARD_PAYRATE
		WHERE	KAPPLY_YYMM = @개편년월
		AND		ISNULL(@금액범위_총액, 0) BETWEEN S_AMOUNT AND E_AMOUNT
		;
	ELSE
		SET @PAY_AMOUNT = 0;
		
	--리턴값
	SET @PAY_AMOUNT = ISNULL(@PAY_AMOUNT, 0);
						
	RETURN @PAY_AMOUNT;
	
END

