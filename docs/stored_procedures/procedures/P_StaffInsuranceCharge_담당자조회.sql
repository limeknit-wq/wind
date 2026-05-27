 

CREATE proc [dbo].[P_StaffInsuranceCharge_담당자조회]
-- 작성일	:	2016.06.02
-- 작성자	:	IC,Kim
-- 설명		:	담당자별 담당 원수사 - 조회(수수료정의)
-- 변경이력	:	
-- EXEC [dbo].[USP_StaffInsuranceCharge_Sel01] '','',''
/*========================================================*/
 @사원코드			AS	NVARCHAR(10) =''
,@사원명		AS	NVARCHAR(30) =''

AS

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON
   
    if(@사원코드 is null) set @사원코드 = ''
	if(@사원명 is null) set @사원명 = ''

	--수수료정의
	SELECT	FA.사원코드
	,		HU.사원명
	,		FA.보험사코드
	,		FA.담당업무

	FROM	SY_보험사별업무담당자			FA
			LEFT OUTER JOIN 사원마스터	HU	ON	FA.사원코드 = HU.사원코드
	WHERE	1=1
	AND		( CASE WHEN @사원코드 = '' OR @사원코드 = '%' THEN '1' ELSE FA.사원코드 END )
		=	( CASE WHEN @사원코드 = '' OR @사원코드 = '%' THEN '1' ELSE @사원코드 END )

	AND		( CASE WHEN @사원명 = '' OR @사원명 = '%' THEN '1' ELSE HU.사원명 END )
		=	( CASE WHEN @사원명 = '' OR @사원명 = '%' THEN '1' ELSE @사원명 END )
		
	ORDER BY FA.사원코드
	;

END 
