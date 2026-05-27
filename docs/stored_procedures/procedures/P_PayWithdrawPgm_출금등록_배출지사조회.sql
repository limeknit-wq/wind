
create PROC [dbo].[P_PayWithdrawPgm_출금등록_배출지사조회]
/*========================================================*/
-- 작성일	:	2016.11.11
-- 작성자	:	OH.J.S
-- 설명		:	수수료 출금등록 Ver2 - 조회(배출지사)
-- 변경이력	:	
-- EXEC USP_PremiumWithdrawWithDeduct_Sel04 '201609', 'SSAO'
/*========================================================*/
 @ACCYYMM			AS	NVARCHAR(6) = ''
,@CD_COMPANY		AS	NVARCHAR(10) =''
,@CD_PAYTYPE		AS	NVARCHAR(10) =''
,@PAYCHASU			AS	NVARCHAR(3)  =''
AS

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

	--
	SELECT	AA.ACCYYMM 
	,		OC.점포명			AS NM_OUT_COMPANY 
	,		OD.점포명			AS NM_COMPANY
	,		AA.RECRUITAMOUNT
	FROM	(
			SELECT	AA.ACCYYMM
			,		CASE WHEN AA.CD_OUT_COMPANY <> AA.CD_COMPANY
					THEN OC.점포코드
					ELSE ''
					END								AS CD_OUT_COMPANY
			,		AA.CD_COMPANY
			,		AA.RECRUITAMOUNT
			FROM	IS_PAYINGOUT					AA
					LEFT OUTER JOIN 점포마스터	OC	ON	AA.CD_OUT_COMPANY = OC.점포코드
	
			WHERE	AA.ACCYYMM = @ACCYYMM
			AND		AA.CD_PAYTYPE = @CD_PAYTYPE
			AND		AA.PAYCHASU = @PAYCHASU
			)	AA
			LEFT OUTER JOIN 점포마스터	OC	ON	AA.CD_OUT_COMPANY = OC.점포코드
			LEFT OUTER JOIN 점포마스터	OD	ON	AA.CD_COMPANY = OD.점포코드

	WHERE	AA.CD_OUT_COMPANY = @CD_COMPANY
	;

END
