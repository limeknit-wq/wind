-- =============================================
-- Author:		김진영
-- Create date: 2019.04.10
-- Description:	개인정보활용동의화면
-- SELECT * FROM 계약_개인정보동의서
-- SELECT * FROM 계약_개인정보동의_증권번호
--		 DELETE FROM 계약_개인정보동의서
--		 DELETE FROM 계약_개인정보동의_증권번호 
-- EXEC P_PrivacyPolicyAgreement_개인정보동의서_조회 '0000000001','','20000101', '99991231',''
-- =============================================
CREATE PROCEDURE [dbo].[P_PrivacyPolicyAgreement_개인정보동의서_조회]
@점포코드		AS NVARCHAR(10)
, @사원코드		AS NVARCHAR(10)
, @조회시작일	AS NVARCHAR(8)
, @조회종료일	AS NVARCHAR(8)
, @보험사코드	AS NVARCHAR(10)
, @계약자구분	AS NVARCHAR(1)

AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SELECT	B.일련번호
	,		A.고객ID
	,		A.고객명
	,		A.고객번호
	,		A.계약자구분
	,		D.증권번호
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
	,		M.계약일자
--	,		M2.사원명
--	,		M2.본부명
--	,		M2.지점명

	FROM 계약_개인정보동의서 A
	INNER JOIN (SELECT MAX(일련번호) 일련번호,고객ID FROM 계약_개인정보동의_증권번호 GROUP BY 고객ID) B ON A.고객ID = B.고객ID
	INNER JOIN 계약_개인정보동의_증권번호 D ON D.일련번호 = B.일련번호
	INNER JOIN 계약마스터V M ON M.증권번호 = D.증권번호 and M.보험사코드 = D.보험사
	INNER JOIN 사원마스터V M2 ON M.모집사원코드 = M2.사원코드
	inner join F_ORG_TopDown(@점포코드) as C on M2.직상점포코드 = C.점포코드
	WHERE M.모집사원코드 LIKE @사원코드 + '%'
	AND M.보험사코드 LIKE @보험사코드 + '%'
	AND M.계약일자 BETWEEN @조회시작일 AND @조회종료일
	AND A.계약자구분 LIKE @계약자구분 + '%'

	ORDER BY A.동의서작성일 DESC

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

END
