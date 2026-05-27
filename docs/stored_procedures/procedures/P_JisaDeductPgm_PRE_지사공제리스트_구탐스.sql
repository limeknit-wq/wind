
 
CREATE PROC [dbo].[P_JisaDeductPgm_PRE_지사공제리스트_구탐스]
/*========================================================*/
-- 작성일	:	2015.09.18
-- 작성자	:	OH.J.S 
-- 설명		:	지사공제내역 - 조회
-- 변경이력	:		
-- SELECT * FROM OG_DEPT WHERE NM_DEPT LIKE '%부천%'
-- EXEC P_JisaDeductPgm_PRE_지사공제리스트_구탐스 '201611','0000000001' 
/*========================================================*/
 @업적년월			AS	NVARCHAR(6)
,@점포코드			AS	NVARCHAR(10)
 
AS

BEGIN
 
SET NOCOUNT ON

	--신고자료
	SELECT	DD.ACCYYMM			
	,		DD.CD_DEPT			
	,		CD.점포명			AS NM_BRANCH

	,		DD.EXCEL_DEPTNM		

	,		DEDUCT_F01
	,		DEDUCT_F02
	,		DEDUCT_F03
	,		DEDUCT_F04
	,		DEDUCT_F05
	,		DEDUCT_F06
	,		DEDUCT_F07
	,		DEDUCT_F08
	,		DEDUCT_F09
	,		DEDUCT_F10
	,		DEDUCT_F11
	,		DEDUCT_F16
	,		DEDUCT_F17
	,		DEDUCT_F18
	,		DEDUCT_F19
	,		DEDUCT_F20
	,		DEDUCT_F12
	,		DEDUCT_F13
	,		DEDUCT_F14
	,		DEDUCT_F21
	,		DEDUCT_F22
	,		DEDUCT_F23
	,		DEDUCT_F24
	,		DEDUCT_F25
	,		DEDUCT_F15

	,		DD.BIGO_REMARK

	FROM	BR_BRANCH_DEDUCT				DD
			INNER JOIN F_ORG_TopDown(@점포코드)	CD ON DD.CD_DEPT = CD.점포코드

	WHERE	DD.ACCYYMM = @업적년월
 
	ORDER BY CD.순서3
	;
	 
END

