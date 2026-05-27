-- =============================================
-- Author:		S.H.J
-- Create date: 2016.08.17
-- Description:	설계사 상세 정보

-- EXEC P_FPInformationS_설계사통합정보_설계사 '201188'
-- =============================================
CREATE PROCEDURE [dbo].[P_FPInformationS_설계사통합정보_설계사]
@사원코드 AS NVARCHAR(10)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT	HM.사원코드
	,		HM.사원명
	,		HM.소속조직명
	,		HM.직책
	,		HM.입사일자
	,		HM.퇴직일자
	,		HM.주민번호
	,		HM.휴대폰
	,		HM.이메일
	,		HM.현주소우편번호
	,		HM.현주소1+' '+HM.현주소2	AS 주소
	,		CM.우편번호					AS 사무실우편번호
	,		CM.주소						AS 사무실주소
	,		CM.전화번호					AS 사무실전화

	,		AI.은행코드
	,		AI.계좌번호
	,		AI.예금주

	FROM	사원마스터V					HM
			INNER JOIN 점포마스터		CM ON HM.점포코드 = CM.점포코드
			INNER JOIN 사원_계좌정보	AI ON HM.사원코드 = AI.사원코드 AND AI.계좌구분 = '01'
 	WHERE 	HM.사원코드 = @사원코드

END

