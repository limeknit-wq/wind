-- =============================================
-- Author:		김정기
-- Create date: 2019-04-02
-- Description:	QFP_선발관리_조회

-- =============================================
CREATE PROCEDURE [dbo].[P_QfpSelectionMag_QFP선발관리_조회]
	@점포코드			VARCHAR(10)	= ''	
	,@사원코드			VARCHAR(10)	= ''
	,@기준반기			VARCHAR(1)  = ''
	,@기준년도			VARCHAR(4) = ''
	,@대상여부			VARCHAR(1) = ''
	,@등록구분			VARCHAR(1) = ''
AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SELECT	A.기준년도
			, A.기준반기
			, B.본부명
			, B.지점명
			, B.권한명 AS 직책명
			, A.사원코드
			, B.사원명
			, A.위촉차월
			, A.월평균NMC
			, A.유지율
			, A.영윤위결과
			, A.QFP대상여부
			, A.등록구분
	FROM	사원_블루계약_QFP AS A (NOLOCK)
	INNER JOIN 
			사원마스터v AS B (NOLOCK) 
	ON		A.사원코드 = B.사원코드 
	INNER JOIN 
			F_ORG_TopDown(@점포코드) AS DT
	ON		B.직상점포코드 = DT.점포코드
	WHERE	A.사원코드 LIKE @사원코드 + '%'
	AND		A.기준년도 = @기준년도
	AND		A.기준반기 = @기준반기
	AND		A.QFP대상여부 LIKE @대상여부 + '%'
	AND		A.등록구분 LIKE @등록구분 + '%'
	ORDER BY A.기준반기, DT.순서3

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
