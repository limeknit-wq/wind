-- =============================================
-- Author:		오종민
-- Create date: 2019.02.13
-- Description:	개인정보동의이력

-- EXEC P_ContractPersonalAgree_조회 '100349'
-- =============================================
CREATE PROCEDURE P_ContractPersonalAgree_조회(
	@계약코드	INT = 0
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SELECT	회사코드,계약코드,개인아이디,개인구분,친권자관계,친권자명
			,개인정보제공동의여부,개인정보수집이용동의여부,가입권유전화,가입권유SMS,가입권유메일,가입권유우편
			,정보제공신청일자,DATEADD(YEAR, CONVERT(INT, 정보제공신청기간), CONVERT(DATE, 정보제공신청일자)) AS 정보제공종료일자
			,정보제공신청기간
	FROM	계약마스터_개인정보동의이력
	WHERE	계약코드 = @계약코드
	ORDER BY 등록일자 DESC

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
