-- =============================================
-- Author:		S.H.J
-- Create date: 2016.11.10
-- Description:	입사신청 입사신청자 중복체크

-- EXEC P_EmploymentApplicationPgm_입사신청_중복체크 '6005142531712'
-- =============================================
CREATE PROCEDURE [dbo].[P_EmploymentApplicationPgm_입사신청_중복체크]
@주민번호		AS NVARCHAR(13)

AS
BEGIN
	 
	SET NOCOUNT ON;
	
	-- 주민번호 중복체크 안함...임시처리
	--set @주민번호 = '000';  -- 임시로 조회안되게 처리...
	
	select top 1 사원코드,사원명,직책코드, 지사, 지점   from 사원마스터v where 주민번호 = @주민번호 and 퇴직여부 not in ('T')


	/*  입사신청서에 이미 등록되어 있는지 체크하는거
	SELECT	EA.일련번호
	,		EA.신청일자
	,		CM.점포명								AS 입사자소속지점 
	,		EA.입사자성명
	,		EA.입사자주민번호앞+EA.입사자주민번호뒤 AS 주민번호
	,		SY.NM_CODE								AS 처리상태 

	FROM	사원_입사신청서요청			EA
			LEFT OUTER JOIN 점포마스터	CM	ON EA.입사자소속지점코드 = CM.점포코드
			LEFT OUTER JOIN SY_HRCODE	SY	ON SY.CL_CODE = 'SY35' AND SY.CD_CODE = EA.처리상태

	WHERE	ISNULL(EA.입사자발급사원번호,'') = ''
	AND		EA.입사자주민번호앞+EA.입사자주민번호뒤 = @주민번호
	AND		EA.처리상태 <> '04'
	AND		EA.논리삭제여부 = 'F'
	*/
END

