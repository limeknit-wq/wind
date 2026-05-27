-- =============================================
-- Author:		김정기
-- Create date: 2019.04.23
-- Description:	직원관리_기본급관리_조회

-- exec P_NormalManagement_기본급관리_조회 '201904','','','',''

-- select * From 사원_내근상세정보V where 사원코드 = '000001'
-- =============================================
CREATE PROCEDURE [dbo].[P_NormalManagement_기본급관리_조회] 
	@점포코드			VARCHAR(10)	= ''
	, @기간구분			VARCHAR(20)	= ''
	, @시작년월			VARCHAR(6)	= ''
	, @종료년월			VARCHAR(6)	= ''
	, @직군				VARCHAR(2)	= ''
	, @재직구분			VARCHAR(2)	= ''
	, @사원코드			VARCHAR(10)	= ''
	, @형태				VARCHAR(2)	= ''
	, @사원명			VARCHAR(50)	= ''
AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
		
	SELECT	A.사원코드
			, B.사원명
			, B.사업단명
			, B.본부명
			, B.지점명
			, B.센터명
			, B.팀명
			, B.입사일자
			, B.연차
			, B.직군코드
			, B.직책코드 AS 직책코드
			, B.직책 AS 직책명
			, A.기준년월
			, A.기준급여
	FROM	사원_내근_기본급관리 AS A (NOLOCK)
	INNER JOIN
			사원마스터V AS B (NOLOCK)
	ON		A.사원코드 = B.사원코드
	INNER JOIN
			 F_ORG_TopDown(@점포코드) AS DT
	ON		B.직상점포코드 = DT.점포코드
	LEFT OUTER JOIN 
			사원_내근상세정보V AS D (NOLOCK)
	ON		A.사원코드 = D.사원코드
	--LEFT OUTER JOIN 
	--		사원_사용인코드 AS E (NOLOCK)
	--ON		A.사원코드 = E.사원코드
	--AND		E.보험사코드 = 'ISR112'
	--AND		CONVERT(VARCHAR(8), GETDATE(),112) BETWEEN E.위촉일자 AND E.해촉일자
	WHERE	CASE WHEN @기간구분 = '입사기간' THEN B.입사일자 ELSE A.기준년월 END  BETWEEN @시작년월 AND @종료년월
	AND		ISNULL(A.사원코드,'') LIKE @사원코드 + '%'
	AND		ISNULL(B.사원명,'')	  LIKE @사원명 + '%'
	AND		ISNULL(D.직군코드,'') LIKE @직군 + '%'
	AND		ISNULL(B.재직구분,'') LIKE @재직구분 + '%'
	AND		ISNULL(D.형태,'')	  LIKE @형태 + '%'	
	ORDER BY 기준년월 DESC , 순서3


	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;


END
