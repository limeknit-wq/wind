-- =============================================
-- Author:		김정기
-- Create date: 2019.05.02
-- Description:	내근 급여(본인) 조회

-- exec P_EmployeeSalaryPersonalPgm_내근급여_조회 '201711', '201711', '150410002'
-- =============================================
CREATE PROCEDURE [dbo].[P_EmployeeSalaryPersonalPgm_내근급여_조회](
	@지급시작년월	VARCHAR(8)	= ''
	, @지급종료년월	VARCHAR(8)	= ''
	, @사원코드		VARCHAR(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SELECT	A.지급년월
			, SUM(A.기본지급합계) AS 기본지급합계
			, SUM(A.공제합계) AS 공제합계
			, SUM(A.차인지급액) AS 차인지급액
			, '' AS 상세보기
	FROM	사원_근로자급여 AS A (NOLOCK)
	INNER JOIN 사원마스터V AS B (NOLOCK) ON A.사원코드 = B.사원코드
	WHERE	A.지급년월 BETWEEN @지급시작년월 AND @지급종료년월
	AND		A.사원코드 = @사원코드

	group by 지급년월

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
