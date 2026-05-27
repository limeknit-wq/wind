-- =============================================
-- Author:		오종민
-- Create date: 2017.11.27
-- Description:	RMS 조직별 잔존리스크

-- EXEC P_RMS_조직별잔존리스크 '201711', '', '', 'ADMIN'

-- EXEC P_RMS_조직별잔존리스크 '202004',NULL,'','admin'

--	select	CD_ORG_AUTHORITY ,* 
--	FROM	SY_SYSUSER AS A (NOLOCK) 
--	INNER JOIN
--			사원마스터v AS B
--	ON		A.ID_USER = B.사원코드
--	WHERE CD_ORG_AUTHORITY = '06'
--	AND		b.재직구분명 IN ('재직','위촉')
-- =============================================
CREATE PROCEDURE [dbo].[P_RMS_조직별잔존리스크](
	  @적용년월	VARCHAR(6)	= ''
	, @점포코드	VARCHAR(10)	= ''
	, @평가등급	VARCHAR(20)	= ''
	, @조회사원	VARCHAR(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE
		@n권한			VARCHAR(10)	= ''
		, @n사업단코드	VARCHAR(10) = ''
		, @n본부코드	VARCHAR(10) = ''
		, @n지점코드	VARCHAR(10) = ''
		, @n센터코드	VARCHAR(10) = ''
		, @n팀코드		VARCHAR(10) = ''

	SELECT	@점포코드		= CASE WHEN ISNULL(@점포코드, '') = '' THEN '0000000000' ELSE @점포코드 END
	SELECT	@평가등급		= ISNULL(@평가등급, '')

	SELECT	@n권한			= CD_ORG_AUTHORITY FROM SY_SYSUSER (NOLOCK) WHERE NO_EMP = @조회사원

	SELECT	  @n사업단코드		= ISNULL(사업단, '')
	        , @n본부코드		= ISNULL(본부, '')			
			, @n지점코드	    = ISNULL(지점, '')
			, @n센터코드	    = ISNULL(센터, '')
			, @n팀코드		    = ISNULL(팀, '')
	FROM	F_ORG_TopDown_현시점(@점포코드)
	WHERE	점포코드 = @점포코드


	CREATE TABLE #점포(
		점포코드	VARCHAR(10)
		, 순서3		NUMERIC(18, 0)
	)
	
	-- 점포 부분 집계
	INSERT INTO #점포(점포코드, 순서3)
	SELECT	점포코드, 순서3
	FROM	F_ORG_TopDown_현시점(@점포코드)
	ORDER BY 순서3

	-- RMS 산출 집계
	SELECT	  B.사업단명					AS 사업단명
			, B.본부명					    AS 본부명 
			, ISNULL(B.지점명, '')			AS 지점명
			, ISNULL(B.센터명, '')			AS 센터명
			, ISNULL(B.팀명, '')			AS 팀명

			, B.사업단						AS 사업단
			, B.본부						AS 본부 
			, ISNULL(B.지점, '')			AS 지점
			, ISNULL(B.센터, '')			AS 센터
			, ISNULL(B.팀, '')				AS 팀
			, B.직상점포코드				AS 직상점포코드
			, B.사원코드					AS 사원코드
			, B.사원명						AS 사원명
			, A.잔존리스크					AS 잔존리스크
			, CONVERT(NUMERIC(18, 0), 0)	AS 순서3
			, 10							AS 순서4
	INTO	#RMS_산출결과
	FROM	RMS_산출결과 AS A (nolock)
			LEFT OUTER JOIN 사원마스터V AS B (nolock)
			ON A.사원코드 = B.사원코드
	WHERE	적용월 = @적용년월
	AND		CASE WHEN @평가등급 = '' THEN '1' ELSE A.평가등급	END
	=		CASE WHEN @평가등급 = '' THEN '1' ELSE @평가등급	END

	-- 순서 UPDATE
	UPDATE	A
	SET		순서3 = B.순서3
	FROM	#RMS_산출결과 AS A
			INNER JOIN #점포 AS B
			ON A.직상점포코드 = B.점포코드


	-- 회사계
	-- DROP TABLE #회사
	SELECT	'회사계' AS 사업단명, '' AS 본부명, '' AS 지점명, '' AS 센터명, '' AS 팀명
			, '' 사업단, '' AS 본부, '' AS 지점, '' AS 센터, '' AS 팀
			, '' AS 직상점포코드, '' AS 사원코드, '' AS 사원명
			, CONVERT(NUMERIC(18, 0), SUM(ISNULL(잔존리스크, 0))) AS 잔존리스크
			, CONVERT(NUMERIC(18, 0), 0) AS 순서3, 0 AS 순서4
	INTO	#회사
	FROM	#RMS_산출결과

	-- 사업단별
	-- DROP TABLE #사업단
	SELECT	 사업단명, '' 본부명,  '' AS 지점명, '' AS 센터명, '' AS 팀명
			,사업단, '' AS 본부, '' AS 지점, '' AS 센터, '' AS 팀
			, '' AS 직상점포코드, '' AS 사원코드, '' AS 사원명
			, CONVERT(NUMERIC(18, 0), SUM(ISNULL(잔존리스크, 0))) AS 잔존리스크
			, CONVERT(NUMERIC(18, 0), 0) AS 순서3, 1 AS 순서4
	INTO	#사업단
	FROM	#RMS_산출결과
	WHERE	사업단 LIKE @n사업단코드 + '%'
	GROUP BY 사업단명, 사업단

	UPDATE	A
	SET		순서3 = B.순서3
	FROM	#사업단 AS A
			INNER JOIN #점포 AS B
			ON A.사업단 = B.점포코드

	-- 본부별
	-- DROP TABLE #본부
	SELECT	 사업단명,  본부명,  '' AS 지점명, '' AS 센터명, '' AS 팀명
			,사업단,    본부, '' AS 지점, '' AS 센터, '' AS 팀
			, '' AS 직상점포코드, '' AS 사원코드, '' AS 사원명
			, CONVERT(NUMERIC(18, 0), SUM(ISNULL(잔존리스크, 0))) AS 잔존리스크
			, CONVERT(NUMERIC(18, 0), 0) AS 순서3, 1 AS 순서4
	INTO	#본부
	FROM	#RMS_산출결과
	WHERE	본부 LIKE @n본부코드 + '%'
	GROUP BY 사업단명, 사업단, 본부명, 본부 

	UPDATE	A
	SET		순서3 = B.순서3
	FROM	#본부 AS A
			INNER JOIN #점포 AS B
			ON A.본부 = B.점포코드
 
	-- 지점별
	-- DROP TABLE #지점
	SELECT	사업단명,  본부명,  지점명, '' AS 센터명, '' AS 팀명
			,사업단,    본부,  지점, '' AS 센터, '' AS 팀
			, '' AS 직상점포코드, '' AS 사원코드, '' AS 사원명
			, CONVERT(NUMERIC(18, 0), SUM(ISNULL(잔존리스크, 0))) AS 잔존리스크
			, CONVERT(NUMERIC(18, 0), 0) AS 순서3, 3 AS 순서4
	INTO	#지점
	FROM	#RMS_산출결과
	WHERE	지점 LIKE @n지점코드 + '%'
	GROUP BY 사업단명, 본부명,지점명, 사업단, 본부, 지점

	UPDATE	A
	SET		순서3 = B.순서3
	FROM	#지점 AS A
			INNER JOIN #점포 AS B
			ON A.지점 = B.점포코드

	-- 센터별
	-- DROP TABLE #센터
	SELECT	사업단명,  본부명,  지점명, 센터명, '' AS 팀명
			,사업단,    본부,  지점,  센터, '' AS 팀
			, '' AS 직상점포코드, '' AS 사원코드, '' AS 사원명
			, CONVERT(NUMERIC(18, 0), SUM(ISNULL(잔존리스크, 0))) AS 잔존리스크
			, CONVERT(NUMERIC(18, 0), 0) AS 순서3, 3 AS 순서4
	INTO	#센터
	FROM	#RMS_산출결과
	WHERE	센터 LIKE @n센터코드 + '%'
	GROUP BY 사업단명, 본부명,지점명,센터명, 사업단, 본부, 지점,센터

	UPDATE	A
	SET		순서3 = B.순서3
	FROM	#센터 AS A
			INNER JOIN #점포 AS B
			ON A.센터 = B.점포코드

	-- 팀별
	-- DROP TABLE #팀
	SELECT	사업단명,  본부명,  지점명, 센터명,  팀명
			,사업단,    본부,  지점,  센터, 팀
			, '' AS 직상점포코드, '' AS 사원코드, '' AS 사원명
			, CONVERT(NUMERIC(18, 0), SUM(ISNULL(잔존리스크, 0))) AS 잔존리스크
			, CONVERT(NUMERIC(18, 0), 0) AS 순서3, 4 AS 순서4
	INTO	#팀
	FROM	#RMS_산출결과
	WHERE	팀 LIKE @n팀코드 + '%'
	GROUP BY 사업단명, 본부명,지점명,센터명,팀명, 사업단, 본부, 지점,센터,팀

	UPDATE	A
	SET		순서3 = B.순서3
	FROM	#팀 AS A
			INNER JOIN #점포 AS B
			ON A.팀 = B.점포코드


	-- 최종결과
	IF @n권한 <> '06'
	BEGIN
		SELECT	*, '1' AS sup_사업단,'1' AS sup_본부, '1' AS sup_지점, '1' AS sup_센터, '1' AS sup_팀
		FROM	(
		            SELECT	*
					FROM	#사업단

					UNION

					SELECT	*
					FROM	#본부

					UNION 

					SELECT	*
					FROM	#지점

					UNION

					SELECT	*
					FROM	#센터

					UNION

					SELECT	*
					FROM	#팀

					UNION

					SELECT	*
					FROM	#회사

					UNION

					SELECT	*
					FROM	#RMS_산출결과
					WHERE	사업단 LIKE @n사업단코드 + '%'
					and     본부 LIKE @n본부코드 + '%'
					AND		지점 LIKE @n지점코드 + '%'
					AND		센터 LIKE @n센터코드 + '%'
					AND		팀 LIKE @n팀코드 + '%'
				) AS AA
		WHERE	NOT (순서3 = 0 AND 사업단명 <> '회사계')
		ORDER BY 순서3, 순서4
	END

	IF @n권한 = '06'
	BEGIN
		SELECT	*, '1' AS sup_본부, '1' AS sup_지사, '1' AS sup_지점, '1' AS sup_팀
		FROM	(
					SELECT	*
					FROM	#팀
					WHERE	사업단 LIKE @n사업단코드 + '%'
					and     본부 LIKE @n본부코드 + '%'
					AND		지점 LIKE @n지점코드 + '%'
					AND		센터 LIKE @n센터코드 + '%'
					AND		팀 LIKE @n팀코드 + '%'

					UNION

					SELECT	*
					FROM	#RMS_산출결과
					WHERE	사업단 LIKE @n사업단코드 + '%'
					and     본부 LIKE @n본부코드 + '%'
					AND		지점 LIKE @n지점코드 + '%'
					AND		센터 LIKE @n센터코드 + '%'
					AND		팀 LIKE @n팀코드 + '%'
				) AS AA
		WHERE	NOT (순서3 = 0 AND 사업단명 <> '회사계')
		ORDER BY 순서3, 순서4
	END
END
