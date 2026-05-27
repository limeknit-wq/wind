-- =============================================
-- Author:		김진영
-- Create date: 20190607
-- Description:	SELECT * FROM 계약_개인정보동의서
-- =============================================
CREATE PROCEDURE [dbo].[P_PrivacyPolicyAgreement_개인정보동의서_삭제]
	@고객ID			AS BIGINT
,	@일련번호		AS BIGINT
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

--	DELETE FROM 계약_개인정보동의서
--	WHERE 고객ID = @고객ID

	DELETE FROM 계약_개인정보동의_증권번호
	WHERE 일련번호 = @일련번호

	UPDATE 계약_개인정보동의서
	SET 보험계약관리동의 = B.보험계약관리동의
	, 금융상품소개동의 = B.금융상품소개동의
	, 동의서작성일 = B.동의서작성일
	, 파일명 = B.파일명
	, 파일경로 = B.파일경로
	FROM (
			SELECT	A.동의서작성일
			,		A.보험계약관리동의
			,		A.금융상품소개동의
			,		A.파일명
			,		A.파일경로
			,		A.일련번호
			FROM 계약_개인정보동의_증권번호 A
			INNER JOIN (SELECT MAX(일련번호) 일련번호,고객ID FROM 계약_개인정보동의_증권번호 GROUP BY 고객ID) B ON A.일련번호 = B.일련번호
			WHERE B.고객ID = @고객ID
	) B
	WHERE 고객ID = @고객ID
END
