-- =============================================
-- Author:		S.H.J
-- Create date: 2017.01.11
-- Description:	개인정보 조회(삼성화재 재물설계요청 메일발송용)
-- 수정사항: 20170210 점포명 추가 BSPARK

-- EXEC P_SamsungFirePlanRequestMail_재물설계_사용인코드 '209349'
-- =============================================
CREATE PROCEDURE [dbo].[P_SamsungFirePlanRequestMail_재물설계_사용인코드]
@사원코드	AS VARCHAR(10)

AS
BEGIN
	
	SET NOCOUNT ON;

	SELECT	A.사원명		as 설계사명
	,		B.사용인코드	as 설계사코드
	,		A.휴대폰		as 휴대폰
	,		C.점포명		as 점포명
	FROM	사원마스터					A
			INNER JOIN 사원_사용인코드	B (NOLOCK) ON A.사원코드 = B.사원코드
			LEFT OUTER JOIN 점포마스터  C (NOLOCK) ON A.점포코드 = C.점포코드
	WHERE	B.보험사코드 = 'ISR210'
	AND		A.사원코드 = @사원코드
	AND		ISNULL(B.해촉일자,'') = '' 


END

