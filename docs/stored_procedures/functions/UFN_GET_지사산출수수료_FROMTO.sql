-- Type: SQL_INLINE_TABLE_VALUED_FUNCTION

 
CREATE FUNCTION [dbo].[UFN_GET_지사산출수수료_FROMTO]
/*========================================================*/
-- 작성일	:	2014.05.29
-- 작성자	:	OH.J.S
-- 설명		:	지사산출 수수료
-- 변경이력	:	
-- TAMS SELECT P.* FROM  DBO.[UFN_GET_BRANCH_PREMIUM_FROMTO]('20140101','20140131')	P
/*========================================================*/
(
 @CUR_MON_S				AS	NVARCHAR(8)
,@CUR_MON_E				AS	NVARCHAR(8)
)

RETURNS TABLE
AS
 
	RETURN

	--지사/지점별 산출 수수료
	SELECT	BR.점포코드							AS CD_DEPT

	,		SUM(CASE 
				WHEN LEFT(PO.ISRCORPCD, 3) = 'ISR'
				THEN PO.WIL_PAYMENT
				ELSE 0
				END)								AS PAY_AMOUNT
	,		SUM(CASE 
				WHEN LEFT(PO.ISRCORPCD, 4) = 'ISR1' 
				THEN PO.WIL_PAYMENT
				ELSE 0
				END)								AS LIF_AMT
	,		SUM(CASE 
				WHEN LEFT(PO.ISRCORPCD, 4) = 'ISR2' 
				THEN PO.WIL_PAYMENT
				ELSE 0
				END)								AS FIR_AMT
	FROM	IS_PAYINGOUT					PO
			LEFT OUTER JOIN 점포마스터		BR	ON	PO.CD_COMPANY = BR.점포코드
		--LEFT OUTER JOIN OG_DEPT			BR	ON	AC.CD_DEPT = BR.CD_DEPT

	WHERE	PO.ACCYYMM BETWEEN LEFT(@CUR_MON_S, 6) AND LEFT(@CUR_MON_E, 6)

	GROUP BY BR.점포코드


