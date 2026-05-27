-- =============================================
-- Author:		김진영
-- Create date: 2019.04.10
-- Description:	개인정보활용동의화면
-- SELECT * FROM 계약_개인정보동의서
-- SELECT * FROM 계약_개인정보동의_증권번호v
-- DELETE FROM 계약_개인정보동의서
-- DELETE FROM 계약_개인정보동의_증권번호
-- EXEC P_PrivacyPolicyAgreeMaturity_개인정보동의만기_조회 '0000000001','','','2'
-- =============================================
CREATE PROCEDURE [dbo].[P_PrivacyPolicyAgreeMaturity_개인정보동의만기_조회]
@점포코드		AS NVARCHAR(10)
, @사원코드		AS NVARCHAR(10)
, @재직상태		AS NVARCHAR(2)
, @조건월수		INT
--, @보험사코드	AS NVARCHAR(10)

AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SELECT	A.수금_본부명 AS 본부명
	,		A.수금_지점명 AS 지점명
	,		A.수금_사원명 AS 사원명
	,		A.수금사원코드 AS 사원코드
	,		A.증권번호
	,		A.보험사명 AS 보험사
	,		A.고객명
	,		A.동의서작성일
	,		A.보유기간
	,		A.동의만기일
	,		B.고객ID
	,		C.순서3

	FROM 계약_개인정보동의_증권번호v A
	inner join 계약_개인정보동의_증권번호 B on A.일련번호 = B.일련번호 
	inner join F_ORG_TopDown(@점포코드) as C on A.수금_직상점포 = C.점포코드

	WHERE LEFT(동의만기일,6) <= CONVERT(VARCHAR(6), DATEADD(MONTH,@조건월수,GETDATE()),112)
	AND LEFT(동의만기일,6) > CONVERT(VARCHAR(6), GETDATE(),112)
	AND A.수금사원코드 LIKE @사원코드 + '%'

	ORDER BY 순서3

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
