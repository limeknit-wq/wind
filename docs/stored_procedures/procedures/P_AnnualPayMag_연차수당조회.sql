-- =============================================
-- Author:		김정기
-- Create date: 2019.04.23
-- Description:	사원 연차수당 조회화면

-- exec P_AnnualPayMag_연차수당조회 N'2019',N'100',N'',N''
--select * from 사원_내근_연차수당관리 where 사원코드 = '000456'
-- =============================================
CREATE PROCEDURE [dbo].[P_AnnualPayMag_연차수당조회]
	@대상연차연도	VARCHAR(4)	= ''
--	, @직군			VARCHAR(2)	= ''
	, @재직구분		VARCHAR(3)	= ''
	, @사원코드		VARCHAR(10)	= ''
	, @형태			VARCHAR(2)	= ''
AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    DECLARE 
		@ONE_YEAR  VARCHAR(4)
		,@TWO_YEAR  VARCHAR(4)
		,@THREE_YEAR  VARCHAR(4)

	--SELECT @ONE_YEAR = CONVERT(VARCHAR(4), DATEADD(YEAR,-2,@대상연차연도),112)
	--SELECT @TWO_YEAR = CONVERT(VARCHAR(4), DATEADD(YEAR,-1,@대상연차연도),112)
	--SELECT @THREE_YEAR = @대상연차연도 -- @기준년월

	SELECT @ONE_YEAR = @대상연차연도 -- @기준년월
	SELECT @TWO_YEAR = CONVERT(VARCHAR(4), DATEADD(YEAR,-1,@대상연차연도),112)
	SELECT @THREE_YEAR = CONVERT(VARCHAR(4), DATEADD(YEAR,-2,@대상연차연도),112)

	-- DROP TABLE #TMP_상세
	CREATE TABLE #TMP_상세(
		사원코드			VARCHAR(10)
		,년도1				VARCHAR(4)
		,년도1_미사용일수	INT DEFAULT 0
		,년도1_지급액		NUMERIC(18,0) DEFAULT 0
		,년도2				VARCHAR(4)
		,년도2_미사용일수	INT DEFAULT 0
		,년도2_지급액		NUMERIC(18,0) DEFAULT 0
		,년도3				VARCHAR(4)
		,년도3_미사용일수	INT DEFAULT 0
		,년도3_지급액		NUMERIC(18,0) DEFAULT 0
	)
	 
	INSERT INTO #TMP_상세(사원코드, 년도1,년도1_미사용일수,년도1_지급액)
	SELECT 사원코드, 대상연차년도, 미사용일수, 지급액 
	FROM 사원_내근_연차수당관리
	WHERE 대상연차년도 = @ONE_YEAR

	INSERT INTO #TMP_상세(사원코드, 년도2,년도2_미사용일수,년도2_지급액)
	SELECT 사원코드, 대상연차년도, 미사용일수, 지급액 
	FROM 사원_내근_연차수당관리
	WHERE 대상연차년도 = @TWO_YEAR
	
	INSERT INTO #TMP_상세(사원코드, 년도3,년도3_미사용일수,년도3_지급액)
	SELECT 사원코드, 대상연차년도, 미사용일수, 지급액 
	FROM 사원_내근_연차수당관리
	WHERE 대상연차년도 = @THREE_YEAR

	SELECT	사원코드
			,MAX(년도1)              AS 년도1
			,SUM(년도1_미사용일수)   AS 년도1_미사용일수
			,SUM(년도1_지급액 )      AS 년도1_지급액
			,MAX(년도2   )           AS 년도2  
			,SUM(년도2_미사용일수)   AS 년도2_미사용일수
			,SUM(년도2_지급액  )     AS 년도2_지급액
			,MAX(년도3      )        AS 년도3
			,SUM(년도3_미사용일수)   AS 년도3_미사용일수
			,SUM(년도3_지급액   )    AS 년도3_지급액
	INTO #TMP_결과
	FROM #TMP_상세 
	GROUP BY 사원코드  

	SELECT	B.사업단명, B.본부명, B.지점명,B.센터명, B.팀명, A.사원코드, B.사원명
			, B.연차, B.입사일자, B.재직구분, B.재직구분명, D.형태, D.직군코드, B.직책코드, E.사용인코드, B.주민번호, D.정규직전환일
			,MAX(C.차기승진예상년월)	AS 승진예정일
			, ISNULL(A.년도1,'') AS 년도1, A.년도1_미사용일수, A.년도1_지급액
			, ISNULL(A.년도2,'') AS 년도2, A.년도2_미사용일수, A.년도2_지급액
			, ISNULL(A.년도3,'') AS 년도3, A.년도3_미사용일수, A.년도3_지급액
	FROM	#TMP_결과 AS A
	INNER JOIN
			사원마스터V AS B
	ON		A.사원코드 = B.사원코드
	--INNER JOIN
	--		F_ORG_TOPDOWN(@점포코드) AS DT
	--ON		B.직상점포코드 = DT.점포코드
	LEFT OUTER JOIN 
			사원_내근_승진대상자관리 AS C 
	ON		A.사원코드 = C.사원코드
	INNER JOIN
			사원_내근상세정보V AS D
	ON		A.사원코드 = D.사원코드
	LEFT OUTER JOIN 
			사원_사용인코드 AS E
	ON		A.사원코드 = E.사원코드
	--AND		E.보험사코드 = 'ISR112'
	AND		CONVERT(VARCHAR(8), GETDATE(),112) BETWEEN E.위촉일자 AND E.해촉일자
	WHERE	ISNULL(A.사원코드,'') LIKE @사원코드 + '%'
	--AND		ISNULL(D.직군코드,'') LIKE @직군 + '%'
	AND		ISNULL(B.재직구분,'') LIKE @재직구분 + '%'
	AND		ISNULL(D.형태	 ,'') LIKE @형태 + '%'	
	GROUP BY B.사업단명, B.본부명, B.지점명,B.센터명, B.팀명, A.사원코드, B.사원명
			,B.연차, B.입사일자, B.재직구분, B.재직구분명, D.형태, D.직군코드, B.직책코드, E.사용인코드, B.주민번호, D.정규직전환일
			, A.년도1, A.년도1_미사용일수, A.년도1_지급액
			, A.년도2, A.년도2_미사용일수, A.년도2_지급액
			, A.년도3, A.년도3_미사용일수, A.년도3_지급액

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
