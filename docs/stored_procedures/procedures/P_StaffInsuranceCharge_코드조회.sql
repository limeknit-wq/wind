

create PROC [dbo].[P_StaffInsuranceCharge_코드조회]
/*========================================================*/
-- 작성일	:	2012.06.25
-- 작성자	:	OH.J.S
-- 설명		:	담당자별 담당 원수사 - 공통코드
-- 변경이력	:	
-- EXEC [USP_StaffInsuranceCharge_Sel00] 'admin' 
/*========================================================*/
AS

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

	--장기원수사, 자동차
	SELECT	CD_CODE
	,		NM_CODE
	,		NO_SORT
	FROM	SY_HRCODE
	WHERE	CL_CODE = 'IS01'
	AND		CD_CODE <> '*'
	AND		STR_RELATION4 = 'T'

	UNION ALL

	SELECT  'CAR'		AS CD_CODE
	,		'자동차'	AS NM_CODE
	,		996			AS NO_SORT
	ORDER BY NO_SORT
	;
	
END
