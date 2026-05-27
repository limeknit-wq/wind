

CREATE PROCEDURE [dbo].[P_SY_BranchRelationMapping_조회]
/*========================================================*/
-- 작성일	:	2016.06.07
-- 작성자	:	
-- 설명		:	도입부서 등록 조회
-- 변경이력	:
-- EXEC P_SY_BranchRelationMapping_조회 '', ''
/*========================================================*/
 @점포코드				AS	NVARCHAR(10)	=	''		--관리지사
,@수수료대상유무		AS	NVARCHAR(1)		=	''		--정산대상
AS
BEGIN
SET QUOTED_IDENTIFIER ON
Set NOCOUNT on

	SELECT	SY.NM_CODE								AS 지역				--지역
	,		AC.점포코드								AS 점포코드
	,		AC.점포명								AS 점포명

	,		AC.점포코드								AS 이전점포코드
	,		AC.점포명								AS 이전점포명
	,		ISNULL(AC.도입점포코드,AC.점포코드)		AS 이전도입점포코드
	
	,		AC.직할점포코드																				AS 본점코드
	,		(select top 1 X.점포명 from 점포마스터 X where AC.직할점포코드 = X.점포코드)				AS 본점
	,       ISNULL(AC.도입점포코드,AC.점포코드)															AS 도입점포코드    --	배출지사  김진숙 대리 요청 by csi 2011.12.08
	,		ISNULL((select top 1 X.점포명 from 점포마스터 X where AC.도입점포코드 = X.점포코드), '')	AS 도입점포명
	
	FROM	점포마스터					AC		--IS_ACCCOMPANY
			LEFT OUTER JOIN	SY_HRCODE	SY	ON	SY.CL_CODE = 'IS20' AND AC.지역코드 = SY.CD_CODE
	WHERE	1=1
	AND		(len(@점포코드)=0 OR AC.점포코드 = @점포코드)
	AND		(len(@수수료대상유무)=0 OR AC.수수료대상유무 = @수수료대상유무)
	AND		AC.과거점포코드 NOT IN ('AAAA','AAKG','AAKH','ECTA','ECTB','ECTC','ECTD','ECTE')
	--AND		AC.점포레벨 = '5'
	
	ORDER BY SY.NO_SORT, AC.순서1
	;

END


