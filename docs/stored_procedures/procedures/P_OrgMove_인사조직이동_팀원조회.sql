-- =============================================
-- Author:		S.H.J
-- Create date: 2016.05.11
-- Description:	인사조직이동 - 변경전 팀원 조회
-- EXEC P_OrgMove_인사조직이동_팀원조회 '0000002109','',''
-- =============================================
CREATE PROCEDURE [dbo].[P_OrgMove_인사조직이동_팀원조회]
 @CD_DEPT				AS	NVARCHAR(10) ='' 
,@CD_JOBRES				AS	NVARCHAR(10) =''
,@YN_RETIRE				AS	NVARCHAR(1) =''
,@업적년월              as  nvarchar(6) =''
AS
BEGIN 
	SET NOCOUNT ON;

	if (@YN_RETIRE ='T')
	   SET @YN_RETIRE = ''

	SELECT	'0'					AS 선택
	,		HU.사원코드
	,		HU.사원명
	--,		HU. --YN_MOVETARKET --부서(조직)이동대상
	,		HU.직책
	,		HU.입사일자
	,		HU.퇴직여부	-- YN_RETIRE
	,		HU.퇴직일자	--DT_RETIRE
	,       HU.직상점포코드  현재조직코드

	
	FROM	 
			사원마스터v							HU 
			--INNER JOIN F_ORG_TopDown_과거시점조직연동(@CD_DEPT,@업적년월)	A	ON	HU.직상점포코드 = A.점포코드


	WHERE HU.직상점포코드 = @CD_DEPT
	--	HU.직책코드 LIKE @CD_JOBRES+'%'
	AND		HU.퇴직여부 LIKE @YN_RETIRE+'%'
				 
	ORDER BY HU.사원코드

END 
