-- =============================================
-- Author:		김진영
-- Create date: 2019.04.10
-- Description:	개인정보활용동의화면
-- SELECT * FROM 계약_개인정보동의서
-- SELECT * FROM 계약_개인정보동의_증권번호
-- DELETE FROM 계약_개인정보동의서
-- DELETE FROM 계약_개인정보동의_증권번호

-- EXEC P_PrivacyPolicyAgreement_개인정보동의서_조회 'M_MNT','99','130840'
-- =============================================
CREATE PROCEDURE [dbo].[P_PrivacyPolicyAgreement_개인정보동의서_디테일_조회]
@고객ID			AS BIGINT

AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SELECT	A.고객ID
	,		A.계약자구분
	,		A.증권번호
	,		A.고객구분
	,		A.동의서작성일
	,		A.보험계약관리동의
	,		A.금융상품소개동의
	,		A.전화
	,		A.문자
	,		A.이메일
	,		A.우편
	,		A.보유기간
	,		A.파일명
	,		A.파일경로
	,		SM.실보험료 AS 보험료
	,		SM.보험기간
	,		SM.모집사원코드
	,		SM.상품명
	,		SM.보험사코드 AS 보험사
	,		SM.계약일자 AS 계약일
	,		SM.계약자명
	,		LEFT(SM.계약자주민번호,6) AS 생년월일_계약자
	,		SM.주피보험자명 AS 피보험자명
	,		LEFT(SM.주피보험자주민번호,6) AS 생년월일_피보험자
	,		EM.사원명 AS 모집사원명
	,		EM.본부명
	,		EM.지점명
	,		A.일련번호
	,		0 AS CHK

	FROM 계약_개인정보동의_증권번호 A
	INNER JOIN 계약마스터V SM ON SM.증권번호 = A.증권번호
	INNER JOIN 사원마스터V EM ON SM.모집사원코드 = EM.사원코드
	WHERE 고객ID = @고객ID
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
