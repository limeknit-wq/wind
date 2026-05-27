-- =============================================
-- Author:		오종민
-- Create date: 2019.04.26
-- Description:	응당 유지율

-- EXEC P_ApplicableKeepRatePer_응당유지율_조회 '0000000001', '', '201903', 'Y'
-- =============================================
CREATE PROCEDURE [dbo].[P_ApplicableKeepRatePer_응당유지율_조회](
	@점포코드		VARCHAR(10)	= ''
	,@사원코드		VARCHAR(10)	= ''
	,@산출년월		VARCHAR(6)	= ''
	,@멘티12차월	VARCHAR(1)	= ''
	,@재직구분		VARCHAR(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SET	@점포코드	= (CASE WHEN ISNULL(@점포코드, '') = '' THEN '0000000001' ELSE @점포코드 END)
	SET	@사원코드	= ISNULL(@사원코드, '')
	SET @멘티12차월	= (CASE WHEN ISNULL(@멘티12차월, '') = '' THEN 'N' ELSE @멘티12차월 END)
	SET @재직구분	= ISNULL(@재직구분, '')

	-- 기존 인트라 기준으로 맞추기 위해 @산출년월 - 1
	SET	@산출년월	= CONVERT(VARCHAR(6), DATEADD(MONTH, -1, @산출년월 + '01'), 112)

	DECLARE
		@본부코드	VARCHAR(10) = ''
		,@지점코드	VARCHAR(10) = ''
		,@팀코드	VARCHAR(10) = ''

	SELECT	@본부코드	= ISNULL(본부, '')
			,@지점코드	= ISNULL(지점, '')
			,@팀코드	= ISNULL(팀, '')
	FROM	F_ORG_TopDown(@점포코드)
	WHERE	점포코드 = @점포코드

	CREATE TABLE #유지율(
		본부코드		VARCHAR(10)
		,지점코드		VARCHAR(10)
		,팀코드			VARCHAR(10)
		,본부명			VARCHAR(50)
		,지점명			VARCHAR(50)
		,팀명			VARCHAR(50)
		,사원코드		VARCHAR(10)
		,사원명			VARCHAR(50)
		,재직구분명		VARCHAR(100)
		,직책명			VARCHAR(50)
		,모집고0206		NUMERIC(18, 0)	DEFAULT 0
		,유지고0206		NUMERIC(18, 0)	DEFAULT 0
		,유지율0206		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고0207		NUMERIC(18, 0)	DEFAULT 0
		,유지고0207		NUMERIC(18, 0)	DEFAULT 0
		,유지율0207		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고0208		NUMERIC(18, 0)	DEFAULT 0
		,유지고0208		NUMERIC(18, 0)	DEFAULT 0
		,유지율0208		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고0209		NUMERIC(18, 0)	DEFAULT 0
		,유지고0209		NUMERIC(18, 0)	DEFAULT 0
		,유지율0209		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고0210		NUMERIC(18, 0)	DEFAULT 0
		,유지고0210		NUMERIC(18, 0)	DEFAULT 0
		,유지율0210		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고0211		NUMERIC(18, 0)	DEFAULT 0
		,유지고0211		NUMERIC(18, 0)	DEFAULT 0
		,유지율0211		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고0212		NUMERIC(18, 0)	DEFAULT 0
		,유지고0212		NUMERIC(18, 0)	DEFAULT 0
		,유지율0212		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고0213		NUMERIC(18, 0)	DEFAULT 0
		,유지고0213		NUMERIC(18, 0)	DEFAULT 0
		,유지율0213		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고0214		NUMERIC(18, 0)	DEFAULT 0
		,유지고0214		NUMERIC(18, 0)	DEFAULT 0
		,유지율0214		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고0215		NUMERIC(18, 0)	DEFAULT 0
		,유지고0215		NUMERIC(18, 0)	DEFAULT 0
		,유지율0215		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고0216		NUMERIC(18, 0)	DEFAULT 0
		,유지고0216		NUMERIC(18, 0)	DEFAULT 0
		,유지율0216		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고0217		NUMERIC(18, 0)	DEFAULT 0
		,유지고0217		NUMERIC(18, 0)	DEFAULT 0
		,유지율0217		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고0218		NUMERIC(18, 0)	DEFAULT 0
		,유지고0218		NUMERIC(18, 0)	DEFAULT 0
		,유지율0218		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고0219		NUMERIC(18, 0)	DEFAULT 0
		,유지고0219		NUMERIC(18, 0)	DEFAULT 0
		,유지율0219		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고0220		NUMERIC(18, 0)	DEFAULT 0
		,유지고0220		NUMERIC(18, 0)	DEFAULT 0
		,유지율0220		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고0221		NUMERIC(18, 0)	DEFAULT 0
		,유지고0221		NUMERIC(18, 0)	DEFAULT 0
		,유지율0221		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고0222		NUMERIC(18, 0)	DEFAULT 0
		,유지고0222		NUMERIC(18, 0)	DEFAULT 0
		,유지율0222		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고0223		NUMERIC(18, 0)	DEFAULT 0
		,유지고0223		NUMERIC(18, 0)	DEFAULT 0
		,유지율0223		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고0224		NUMERIC(18, 0)	DEFAULT 0
		,유지고0224		NUMERIC(18, 0)	DEFAULT 0
		,유지율0224		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고0225		NUMERIC(18, 0)	DEFAULT 0
		,유지고0225		NUMERIC(18, 0)	DEFAULT 0
		,유지율0225		NUMERIC(18, 1)	DEFAULT 0.0
		,순서3			NUMERIC(18, 0)	DEFAULT 0
		,순서4			NUMERIC(18, 0)	DEFAULT 0
	)

	CREATE TABLE #보험사별_유지율(
		사원코드	VARCHAR(10)
		,유지율구분	INT
		,모집고		FLOAT
		,유지고		FLOAT
	)

	-- 점포 부분 집계
	SELECT	점포코드, 순서3
	INTO	#점포
	FROM	F_ORG_TopDown(@점포코드)
	ORDER BY 순서3

	-- 사원 기초 데이터 집계
	SELECT	A.본부
			,A.지점
			,A.팀
			,A.본부명
			,A.지점명
			,A.팀명
			,A.사원코드
			,A.사원명
			,ISNULL(A.사원구분, '') AS 사원구분
			,ISNULL(A.재직구분, '') AS 재직구분
			,ISNULL(A.재직상세, '') AS 재직상세
			,DBO.UFN_GET_NMCODE('HU212', A.재직상세) AS 재직상세명
			,A.직책코드_new AS 직책코드
			,A.직책명_new AS 직책명
			,dbo.UFN_GET_위촉차월수(A.사원코드,@산출년월 + '01') AS 위촉차월수
			,ORG.순서3
			,10 AS 순서4
	INTO	#사원마스터
	FROM	사원마스터v AS A
	INNER JOIN
			#점포 AS ORG
	ON		A.직상점포코드 = ORG.점포코드
	INNER JOIN
			DBO.F_재적기준(@점포코드, @산출년월) AS E
	ON		A.사원코드 = E.사원코드
	AND		E.집계대상 = 'Y'
	WHERE	ISNULL(A.본부, '') <> ''
	AND		(CASE WHEN @사원코드 = '' THEN '1' ELSE A.사원코드 END)
	=		(CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드 END)
	AND		(CASE WHEN @재직구분 = '' THEN '1' ELSE ISNULL(A.재직상세, '') END)
	=		(CASE WHEN @재직구분 = '' THEN '1' ELSE @재직구분 END)

	-- 2019.05.13 검색 조건에 멘티 12차월 이하인 사원만 보는 옵션 활성화 시..
	IF @멘티12차월 = 'Y'
	BEGIN
		DELETE	A
		FROM	#사원마스터 AS A
		WHERE	(
					직책코드 <> '00025'
					OR
					위촉차월수 > 12
					OR
					사원구분 <> '001'
					OR
					재직구분 <> '001'
				)
	END

	-- 유지율 기초 데이터에 집계 대상 사원 재집계
	INSERT INTO #유지율(본부코드, 지점코드, 팀코드, 본부명, 지점명, 팀명, 사원코드, 사원명, 재직구분명, 직책명
			,순서3, 순서4)
	SELECT	본부, 지점, 팀, 본부명, 지점명, 팀명, 사원코드, 사원명, 재직상세명, 직책명
			,순서3, 순서4
	FROM	#사원마스터

	-- 전체 유지율 데이터 집계
	SELECT	CONVERT(INT, SUBSTRING(유지율구분, 3, LEN(유지율구분))) AS 유지율구분
			,SUM(모집고) AS 모집고
			,SUM(유지고) AS 유지고
	INTO	#유지율_전체
	FROM	계약_유지율_보험사항목별
	WHERE	산출년월 = @산출년월
	AND		유지율구분 LIKE '응당%'
	AND		유지율구분 NOT LIKE '%~%'
	GROUP BY 유지율구분

	-- 대상 유지율 데이터 집계
	INSERT INTO #보험사별_유지율(사원코드, 유지율구분, 모집고, 유지고)
	SELECT	A.사원코드
			,CONVERT(INT, SUBSTRING(B.유지율구분, 3, LEN(B.유지율구분))) AS 유지율구분
			,SUM(B.모집고) AS 모집고
			,SUM(B.유지고) AS 유지고
	FROM	#유지율 AS A
	INNER JOIN
			계약_유지율_보험사항목별 AS B
	ON		A.사원코드 = B.사원코드
	WHERE	B.산출년월 = @산출년월
	AND		B.유지율구분 LIKE '응당%'
	AND		B.유지율구분 NOT LIKE '%~%'
	GROUP BY A.사원코드, B.유지율구분

	-- 유지 항목이 존재하지 않는 데이터는 삭제
	/*
	DELETE	A
	FROM	#유지율 AS A
	LEFT OUTER JOIN
			#보험사별_유지율 AS B
	ON		A.사원코드 = B.사원코드
	WHERE	ISNULL(B.사원코드, '') = ''
	*/

	-- 모집고, 유지고 UPDATE
	UPDATE	X
	SET		모집고0206	= ISNULL((SELECT SUM(모집고) FROM #보험사별_유지율 WHERE 유지율구분 BETWEEN 2 AND 6 AND 사원코드 = X.사원코드), 0)
			,유지고0206	= ISNULL((SELECT SUM(유지고) FROM #보험사별_유지율 WHERE 유지율구분 BETWEEN 2 AND 6 AND 사원코드 = X.사원코드), 0)
			,모집고0207	= ISNULL((SELECT SUM(모집고) FROM #보험사별_유지율 WHERE 유지율구분 BETWEEN 2 AND 7 AND 사원코드 = X.사원코드), 0)
			,유지고0207	= ISNULL((SELECT SUM(유지고) FROM #보험사별_유지율 WHERE 유지율구분 BETWEEN 2 AND 7 AND 사원코드 = X.사원코드), 0)
			,모집고0208	= ISNULL((SELECT SUM(모집고) FROM #보험사별_유지율 WHERE 유지율구분 BETWEEN 2 AND 8 AND 사원코드 = X.사원코드), 0)
			,유지고0208	= ISNULL((SELECT SUM(유지고) FROM #보험사별_유지율 WHERE 유지율구분 BETWEEN 2 AND 8 AND 사원코드 = X.사원코드), 0)
			,모집고0209	= ISNULL((SELECT SUM(모집고) FROM #보험사별_유지율 WHERE 유지율구분 BETWEEN 2 AND 9 AND 사원코드 = X.사원코드), 0)
			,유지고0209	= ISNULL((SELECT SUM(유지고) FROM #보험사별_유지율 WHERE 유지율구분 BETWEEN 2 AND 9 AND 사원코드 = X.사원코드), 0)
			,모집고0210	= ISNULL((SELECT SUM(모집고) FROM #보험사별_유지율 WHERE 유지율구분 BETWEEN 2 AND 10 AND 사원코드 = X.사원코드), 0)
			,유지고0210	= ISNULL((SELECT SUM(유지고) FROM #보험사별_유지율 WHERE 유지율구분 BETWEEN 2 AND 10 AND 사원코드 = X.사원코드), 0)
			,모집고0211	= ISNULL((SELECT SUM(모집고) FROM #보험사별_유지율 WHERE 유지율구분 BETWEEN 2 AND 11 AND 사원코드 = X.사원코드), 0)
			,유지고0211	= ISNULL((SELECT SUM(유지고) FROM #보험사별_유지율 WHERE 유지율구분 BETWEEN 2 AND 11 AND 사원코드 = X.사원코드), 0)
			,모집고0212	= ISNULL((SELECT SUM(모집고) FROM #보험사별_유지율 WHERE 유지율구분 BETWEEN 2 AND 12 AND 사원코드 = X.사원코드), 0)
			,유지고0212	= ISNULL((SELECT SUM(유지고) FROM #보험사별_유지율 WHERE 유지율구분 BETWEEN 2 AND 12 AND 사원코드 = X.사원코드), 0)
			,모집고0213 = ISNULL((SELECT SUM(모집고) FROM #보험사별_유지율 WHERE 유지율구분 BETWEEN 2 AND 13 AND 사원코드 = X.사원코드), 0)
			,유지고0213 = ISNULL((SELECT SUM(유지고) FROM #보험사별_유지율 WHERE 유지율구분 BETWEEN 2 AND 13 AND 사원코드 = X.사원코드), 0)
			,모집고0214 = ISNULL((SELECT SUM(모집고) FROM #보험사별_유지율 WHERE 유지율구분 BETWEEN 2 AND 14 AND 사원코드 = X.사원코드), 0)
			,유지고0214 = ISNULL((SELECT SUM(유지고) FROM #보험사별_유지율 WHERE 유지율구분 BETWEEN 2 AND 14 AND 사원코드 = X.사원코드), 0)
			,모집고0215 = ISNULL((SELECT SUM(모집고) FROM #보험사별_유지율 WHERE 유지율구분 BETWEEN 2 AND 15 AND 사원코드 = X.사원코드), 0)
			,유지고0215 = ISNULL((SELECT SUM(유지고) FROM #보험사별_유지율 WHERE 유지율구분 BETWEEN 2 AND 15 AND 사원코드 = X.사원코드), 0)
			,모집고0216 = ISNULL((SELECT SUM(모집고) FROM #보험사별_유지율 WHERE 유지율구분 BETWEEN 2 AND 16 AND 사원코드 = X.사원코드), 0)
			,유지고0216 = ISNULL((SELECT SUM(유지고) FROM #보험사별_유지율 WHERE 유지율구분 BETWEEN 2 AND 16 AND 사원코드 = X.사원코드), 0)
			,모집고0217 = ISNULL((SELECT SUM(모집고) FROM #보험사별_유지율 WHERE 유지율구분 BETWEEN 2 AND 17 AND 사원코드 = X.사원코드), 0)
			,유지고0217 = ISNULL((SELECT SUM(유지고) FROM #보험사별_유지율 WHERE 유지율구분 BETWEEN 2 AND 17 AND 사원코드 = X.사원코드), 0)
			,모집고0218 = ISNULL((SELECT SUM(모집고) FROM #보험사별_유지율 WHERE 유지율구분 BETWEEN 2 AND 18 AND 사원코드 = X.사원코드), 0)
			,유지고0218 = ISNULL((SELECT SUM(유지고) FROM #보험사별_유지율 WHERE 유지율구분 BETWEEN 2 AND 18 AND 사원코드 = X.사원코드), 0)
			,모집고0219 = ISNULL((SELECT SUM(모집고) FROM #보험사별_유지율 WHERE 유지율구분 BETWEEN 2 AND 19 AND 사원코드 = X.사원코드), 0)
			,유지고0219 = ISNULL((SELECT SUM(유지고) FROM #보험사별_유지율 WHERE 유지율구분 BETWEEN 2 AND 19 AND 사원코드 = X.사원코드), 0)
			,모집고0220 = ISNULL((SELECT SUM(모집고) FROM #보험사별_유지율 WHERE 유지율구분 BETWEEN 2 AND 20 AND 사원코드 = X.사원코드), 0)
			,유지고0220 = ISNULL((SELECT SUM(유지고) FROM #보험사별_유지율 WHERE 유지율구분 BETWEEN 2 AND 20 AND 사원코드 = X.사원코드), 0)
			,모집고0221 = ISNULL((SELECT SUM(모집고) FROM #보험사별_유지율 WHERE 유지율구분 BETWEEN 2 AND 21 AND 사원코드 = X.사원코드), 0)
			,유지고0221 = ISNULL((SELECT SUM(유지고) FROM #보험사별_유지율 WHERE 유지율구분 BETWEEN 2 AND 21 AND 사원코드 = X.사원코드), 0)
			,모집고0222 = ISNULL((SELECT SUM(모집고) FROM #보험사별_유지율 WHERE 유지율구분 BETWEEN 2 AND 22 AND 사원코드 = X.사원코드), 0)
			,유지고0222 = ISNULL((SELECT SUM(유지고) FROM #보험사별_유지율 WHERE 유지율구분 BETWEEN 2 AND 22 AND 사원코드 = X.사원코드), 0)
			,모집고0223 = ISNULL((SELECT SUM(모집고) FROM #보험사별_유지율 WHERE 유지율구분 BETWEEN 2 AND 23 AND 사원코드 = X.사원코드), 0)
			,유지고0223 = ISNULL((SELECT SUM(유지고) FROM #보험사별_유지율 WHERE 유지율구분 BETWEEN 2 AND 23 AND 사원코드 = X.사원코드), 0)
			,모집고0224 = ISNULL((SELECT SUM(모집고) FROM #보험사별_유지율 WHERE 유지율구분 BETWEEN 2 AND 24 AND 사원코드 = X.사원코드), 0)
			,유지고0224 = ISNULL((SELECT SUM(유지고) FROM #보험사별_유지율 WHERE 유지율구분 BETWEEN 2 AND 24 AND 사원코드 = X.사원코드), 0)
			,모집고0225 = ISNULL((SELECT SUM(모집고) FROM #보험사별_유지율 WHERE 유지율구분 BETWEEN 2 AND 25 AND 사원코드 = X.사원코드), 0)
			,유지고0225 = ISNULL((SELECT SUM(유지고) FROM #보험사별_유지율 WHERE 유지율구분 BETWEEN 2 AND 25 AND 사원코드 = X.사원코드), 0)
	FROM	#유지율 AS X

	-- 각 유지율 UPDATE
	UPDATE	X
	SET		유지율0206	= (CASE WHEN 모집고0206 = 0 OR 유지고0206 = 0 THEN 0 ELSE ROUND(((유지고0206 / 1000) / (모집고0206 / 1000)) * 100, 1, 1) END)
			,유지율0207	= (CASE WHEN 모집고0207 = 0 OR 유지고0207 = 0 THEN 0 ELSE ROUND(((유지고0207 / 1000) / (모집고0207 / 1000)) * 100, 1, 1) END)
			,유지율0208	= (CASE WHEN 모집고0208 = 0 OR 유지고0208 = 0 THEN 0 ELSE ROUND(((유지고0208 / 1000) / (모집고0208 / 1000)) * 100, 1, 1) END)
			,유지율0209	= (CASE WHEN 모집고0209 = 0 OR 유지고0209 = 0 THEN 0 ELSE ROUND(((유지고0209 / 1000) / (모집고0209 / 1000)) * 100, 1, 1) END)
			,유지율0210 = (CASE WHEN 모집고0210 = 0 OR 유지고0210 = 0 THEN 0 ELSE ROUND(((유지고0210 / 1000) / (모집고0210 / 1000)) * 100, 1, 1) END)
			,유지율0211 = (CASE WHEN 모집고0211 = 0 OR 유지고0211 = 0 THEN 0 ELSE ROUND(((유지고0211 / 1000) / (모집고0211 / 1000)) * 100, 1, 1) END)
			,유지율0212 = (CASE WHEN 모집고0212 = 0 OR 유지고0212 = 0 THEN 0 ELSE ROUND(((유지고0212 / 1000) / (모집고0212 / 1000)) * 100, 1, 1) END)
			,유지율0213 = (CASE WHEN 모집고0213 = 0 OR 유지고0213 = 0 THEN 0 ELSE ROUND(((유지고0213 / 1000) / (모집고0213 / 1000)) * 100, 1, 1) END)
			,유지율0214 = (CASE WHEN 모집고0214 = 0 OR 유지고0214 = 0 THEN 0 ELSE ROUND(((유지고0214 / 1000) / (모집고0214 / 1000)) * 100, 1, 1) END)
			,유지율0215 = (CASE WHEN 모집고0215 = 0 OR 유지고0215 = 0 THEN 0 ELSE ROUND(((유지고0215 / 1000) / (모집고0215 / 1000)) * 100, 1, 1) END)
			,유지율0216 = (CASE WHEN 모집고0216 = 0 OR 유지고0216 = 0 THEN 0 ELSE ROUND(((유지고0216 / 1000) / (모집고0216 / 1000)) * 100, 1, 1) END)
			,유지율0217 = (CASE WHEN 모집고0217 = 0 OR 유지고0217 = 0 THEN 0 ELSE ROUND(((유지고0217 / 1000) / (모집고0217 / 1000)) * 100, 1, 1) END)
			,유지율0218 = (CASE WHEN 모집고0218 = 0 OR 유지고0218 = 0 THEN 0 ELSE ROUND(((유지고0218 / 1000) / (모집고0218 / 1000)) * 100, 1, 1) END)
			,유지율0219 = (CASE WHEN 모집고0219 = 0 OR 유지고0219 = 0 THEN 0 ELSE ROUND(((유지고0219 / 1000) / (모집고0219 / 1000)) * 100, 1, 1) END)
			,유지율0220 = (CASE WHEN 모집고0220 = 0 OR 유지고0220 = 0 THEN 0 ELSE ROUND(((유지고0220 / 1000) / (모집고0220 / 1000)) * 100, 1, 1) END)
			,유지율0221 = (CASE WHEN 모집고0221 = 0 OR 유지고0221 = 0 THEN 0 ELSE ROUND(((유지고0221 / 1000) / (모집고0221 / 1000)) * 100, 1, 1) END)
			,유지율0222 = (CASE WHEN 모집고0222 = 0 OR 유지고0222 = 0 THEN 0 ELSE ROUND(((유지고0222 / 1000) / (모집고0222 / 1000)) * 100, 1, 1) END)
			,유지율0223 = (CASE WHEN 모집고0223 = 0 OR 유지고0223 = 0 THEN 0 ELSE ROUND(((유지고0223 / 1000) / (모집고0223 / 1000)) * 100, 1, 1) END)
			,유지율0224 = (CASE WHEN 모집고0224 = 0 OR 유지고0224 = 0 THEN 0 ELSE ROUND(((유지고0224 / 1000) / (모집고0224 / 1000)) * 100, 1, 1) END)
			,유지율0225 = (CASE WHEN 모집고0225 = 0 OR 유지고0225 = 0 THEN 0 ELSE ROUND(((유지고0225 / 1000) / (모집고0225 / 1000)) * 100, 1, 1) END)
	FROM	#유지율 AS X


	-- 전체 집계 (점포코드 검색 값만 무시한 전체 집계임..)
	SELECT	'' AS 본부코드, '' AS 지점코드, '' AS 팀코드, '회사전체' AS 본부명, '' AS 지점명, '' AS 팀명, '' AS 사원코드, '' AS 사원명
			,'' AS 재직구분명, '전체합계' AS 직책명
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL((CASE WHEN 유지율구분 >= 2 AND 유지율구분 <= 6 THEN 모집고 ELSE 0 END), 0))) AS 모집고0206
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL((CASE WHEN 유지율구분 >= 2 AND 유지율구분 <= 6 THEN 유지고 ELSE 0 END), 0))) AS 유지고0206
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0206
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL((CASE WHEN 유지율구분 >= 2 AND 유지율구분 <= 7 THEN 모집고 ELSE 0 END), 0))) AS 모집고0207
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL((CASE WHEN 유지율구분 >= 2 AND 유지율구분 <= 7 THEN 유지고 ELSE 0 END), 0))) AS 유지고0207
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0207
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL((CASE WHEN 유지율구분 >= 2 AND 유지율구분 <= 8 THEN 모집고 ELSE 0 END), 0))) AS 모집고0208
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL((CASE WHEN 유지율구분 >= 2 AND 유지율구분 <= 8 THEN 유지고 ELSE 0 END), 0))) AS 유지고0208
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0208
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL((CASE WHEN 유지율구분 >= 2 AND 유지율구분 <= 9 THEN 모집고 ELSE 0 END), 0))) AS 모집고0209
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL((CASE WHEN 유지율구분 >= 2 AND 유지율구분 <= 9 THEN 유지고 ELSE 0 END), 0))) AS 유지고0209
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0209
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL((CASE WHEN 유지율구분 >= 2 AND 유지율구분 <= 10 THEN 모집고 ELSE 0 END), 0))) AS 모집고0210
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL((CASE WHEN 유지율구분 >= 2 AND 유지율구분 <= 10 THEN 유지고 ELSE 0 END), 0))) AS 유지고0210
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0210
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL((CASE WHEN 유지율구분 >= 2 AND 유지율구분 <= 11 THEN 모집고 ELSE 0 END), 0))) AS 모집고0211
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL((CASE WHEN 유지율구분 >= 2 AND 유지율구분 <= 11 THEN 유지고 ELSE 0 END), 0))) AS 유지고0211
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0211
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL((CASE WHEN 유지율구분 >= 2 AND 유지율구분 <= 12 THEN 모집고 ELSE 0 END), 0))) AS 모집고0212
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL((CASE WHEN 유지율구분 >= 2 AND 유지율구분 <= 12 THEN 유지고 ELSE 0 END), 0))) AS 유지고0212
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0212
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL((CASE WHEN 유지율구분 >= 2 AND 유지율구분 <= 13 THEN 모집고 ELSE 0 END), 0))) AS 모집고0213
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL((CASE WHEN 유지율구분 >= 2 AND 유지율구분 <= 13 THEN 유지고 ELSE 0 END), 0))) AS 유지고0213
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0213
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL((CASE WHEN 유지율구분 >= 2 AND 유지율구분 <= 14 THEN 모집고 ELSE 0 END), 0))) AS 모집고0214
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL((CASE WHEN 유지율구분 >= 2 AND 유지율구분 <= 14 THEN 유지고 ELSE 0 END), 0))) AS 유지고0214
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0214
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL((CASE WHEN 유지율구분 >= 2 AND 유지율구분 <= 15 THEN 모집고 ELSE 0 END), 0))) AS 모집고0215
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL((CASE WHEN 유지율구분 >= 2 AND 유지율구분 <= 15 THEN 유지고 ELSE 0 END), 0))) AS 유지고0215
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0215
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL((CASE WHEN 유지율구분 >= 2 AND 유지율구분 <= 16 THEN 모집고 ELSE 0 END), 0))) AS 모집고0216
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL((CASE WHEN 유지율구분 >= 2 AND 유지율구분 <= 16 THEN 유지고 ELSE 0 END), 0))) AS 유지고0216
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0216
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL((CASE WHEN 유지율구분 >= 2 AND 유지율구분 <= 17 THEN 모집고 ELSE 0 END), 0))) AS 모집고0217
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL((CASE WHEN 유지율구분 >= 2 AND 유지율구분 <= 17 THEN 유지고 ELSE 0 END), 0))) AS 유지고0217
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0217
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL((CASE WHEN 유지율구분 >= 2 AND 유지율구분 <= 18 THEN 모집고 ELSE 0 END), 0))) AS 모집고0218
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL((CASE WHEN 유지율구분 >= 2 AND 유지율구분 <= 18 THEN 유지고 ELSE 0 END), 0))) AS 유지고0218
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0218
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL((CASE WHEN 유지율구분 >= 2 AND 유지율구분 <= 19 THEN 모집고 ELSE 0 END), 0))) AS 모집고0219
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL((CASE WHEN 유지율구분 >= 2 AND 유지율구분 <= 19 THEN 유지고 ELSE 0 END), 0))) AS 유지고0219
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0219
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL((CASE WHEN 유지율구분 >= 2 AND 유지율구분 <= 20 THEN 모집고 ELSE 0 END), 0))) AS 모집고0220
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL((CASE WHEN 유지율구분 >= 2 AND 유지율구분 <= 20 THEN 유지고 ELSE 0 END), 0))) AS 유지고0220
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0220
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL((CASE WHEN 유지율구분 >= 2 AND 유지율구분 <= 21 THEN 모집고 ELSE 0 END), 0))) AS 모집고0221
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL((CASE WHEN 유지율구분 >= 2 AND 유지율구분 <= 21 THEN 유지고 ELSE 0 END), 0))) AS 유지고0221
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0221
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL((CASE WHEN 유지율구분 >= 2 AND 유지율구분 <= 22 THEN 모집고 ELSE 0 END), 0))) AS 모집고0222
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL((CASE WHEN 유지율구분 >= 2 AND 유지율구분 <= 22 THEN 유지고 ELSE 0 END), 0))) AS 유지고0222
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0222
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL((CASE WHEN 유지율구분 >= 2 AND 유지율구분 <= 23 THEN 모집고 ELSE 0 END), 0))) AS 모집고0223
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL((CASE WHEN 유지율구분 >= 2 AND 유지율구분 <= 23 THEN 유지고 ELSE 0 END), 0))) AS 유지고0223
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0223
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL((CASE WHEN 유지율구분 >= 2 AND 유지율구분 <= 24 THEN 모집고 ELSE 0 END), 0))) AS 모집고0224
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL((CASE WHEN 유지율구분 >= 2 AND 유지율구분 <= 24 THEN 유지고 ELSE 0 END), 0))) AS 유지고0224
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0224
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL((CASE WHEN 유지율구분 >= 2 AND 유지율구분 <= 25 THEN 모집고 ELSE 0 END), 0))) AS 모집고0225
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL((CASE WHEN 유지율구분 >= 2 AND 유지율구분 <= 25 THEN 유지고 ELSE 0 END), 0))) AS 유지고0225
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0225
			,1 AS 순서3, 0 AS 순서4
	INTO	#회사
	FROM	#유지율_전체

	-- 전체 유지율 UPDATE
	UPDATE	X
	SET		유지율0206	= (CASE WHEN 모집고0206 = 0 OR 유지고0206 = 0 THEN 0 ELSE ROUND(((유지고0206 / 1000) / (모집고0206 / 1000)) * 100, 1, 1) END)
			,유지율0207	= (CASE WHEN 모집고0207 = 0 OR 유지고0207 = 0 THEN 0 ELSE ROUND(((유지고0207 / 1000) / (모집고0207 / 1000)) * 100, 1, 1) END)
			,유지율0208	= (CASE WHEN 모집고0208 = 0 OR 유지고0208 = 0 THEN 0 ELSE ROUND(((유지고0208 / 1000) / (모집고0208 / 1000)) * 100, 1, 1) END)
			,유지율0209	= (CASE WHEN 모집고0209 = 0 OR 유지고0209 = 0 THEN 0 ELSE ROUND(((유지고0209 / 1000) / (모집고0209 / 1000)) * 100, 1, 1) END)
			,유지율0210 = (CASE WHEN 모집고0210 = 0 OR 유지고0210 = 0 THEN 0 ELSE ROUND(((유지고0210 / 1000) / (모집고0210 / 1000)) * 100, 1, 1) END)
			,유지율0211 = (CASE WHEN 모집고0211 = 0 OR 유지고0211 = 0 THEN 0 ELSE ROUND(((유지고0211 / 1000) / (모집고0211 / 1000)) * 100, 1, 1) END)
			,유지율0212 = (CASE WHEN 모집고0212 = 0 OR 유지고0212 = 0 THEN 0 ELSE ROUND(((유지고0212 / 1000) / (모집고0212 / 1000)) * 100, 1, 1) END)
			,유지율0213 = (CASE WHEN 모집고0213 = 0 OR 유지고0213 = 0 THEN 0 ELSE ROUND(((유지고0213 / 1000) / (모집고0213 / 1000)) * 100, 1, 1) END)
			,유지율0214 = (CASE WHEN 모집고0214 = 0 OR 유지고0214 = 0 THEN 0 ELSE ROUND(((유지고0214 / 1000) / (모집고0214 / 1000)) * 100, 1, 1) END)
			,유지율0215 = (CASE WHEN 모집고0215 = 0 OR 유지고0215 = 0 THEN 0 ELSE ROUND(((유지고0215 / 1000) / (모집고0215 / 1000)) * 100, 1, 1) END)
			,유지율0216 = (CASE WHEN 모집고0216 = 0 OR 유지고0216 = 0 THEN 0 ELSE ROUND(((유지고0216 / 1000) / (모집고0216 / 1000)) * 100, 1, 1) END)
			,유지율0217 = (CASE WHEN 모집고0217 = 0 OR 유지고0217 = 0 THEN 0 ELSE ROUND(((유지고0217 / 1000) / (모집고0217 / 1000)) * 100, 1, 1) END)
			,유지율0218 = (CASE WHEN 모집고0218 = 0 OR 유지고0218 = 0 THEN 0 ELSE ROUND(((유지고0218 / 1000) / (모집고0218 / 1000)) * 100, 1, 1) END)
			,유지율0219 = (CASE WHEN 모집고0219 = 0 OR 유지고0219 = 0 THEN 0 ELSE ROUND(((유지고0219 / 1000) / (모집고0219 / 1000)) * 100, 1, 1) END)
			,유지율0220 = (CASE WHEN 모집고0220 = 0 OR 유지고0220 = 0 THEN 0 ELSE ROUND(((유지고0220 / 1000) / (모집고0220 / 1000)) * 100, 1, 1) END)
			,유지율0221 = (CASE WHEN 모집고0221 = 0 OR 유지고0221 = 0 THEN 0 ELSE ROUND(((유지고0221 / 1000) / (모집고0221 / 1000)) * 100, 1, 1) END)
			,유지율0222 = (CASE WHEN 모집고0222 = 0 OR 유지고0222 = 0 THEN 0 ELSE ROUND(((유지고0222 / 1000) / (모집고0222 / 1000)) * 100, 1, 1) END)
			,유지율0223 = (CASE WHEN 모집고0223 = 0 OR 유지고0223 = 0 THEN 0 ELSE ROUND(((유지고0223 / 1000) / (모집고0223 / 1000)) * 100, 1, 1) END)
			,유지율0224 = (CASE WHEN 모집고0224 = 0 OR 유지고0224 = 0 THEN 0 ELSE ROUND(((유지고0224 / 1000) / (모집고0224 / 1000)) * 100, 1, 1) END)
			,유지율0225 = (CASE WHEN 모집고0225 = 0 OR 유지고0225 = 0 THEN 0 ELSE ROUND(((유지고0225 / 1000) / (모집고0225 / 1000)) * 100, 1, 1) END)
	FROM	#회사 AS X

	-- 본부별 집계
	SELECT	본부코드, '' AS 지점코드, '' AS 팀코드, 본부명, '' AS 지점명, '' AS 팀명, '' AS 사원코드, '' AS 사원명
			,'' AS 재직구분명, '본부합계' AS 직책명
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0206, 0))) AS 모집고0206
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0206, 0))) AS 유지고0206
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0206
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0207, 0))) AS 모집고0207
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0207, 0))) AS 유지고0207
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0207
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0208, 0))) AS 모집고0208
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0208, 0))) AS 유지고0208
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0208
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0209, 0))) AS 모집고0209
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0209, 0))) AS 유지고0209
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0209
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0210, 0))) AS 모집고0210
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0210, 0))) AS 유지고0210
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0210
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0211, 0))) AS 모집고0211
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0211, 0))) AS 유지고0211
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0211
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0212, 0))) AS 모집고0212
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0212, 0))) AS 유지고0212
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0212
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0213, 0))) AS 모집고0213
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0213, 0))) AS 유지고0213
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0213
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0214, 0))) AS 모집고0214
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0214, 0))) AS 유지고0214
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0214
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0215, 0))) AS 모집고0215
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0215, 0))) AS 유지고0215
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0215
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0216, 0))) AS 모집고0216
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0216, 0))) AS 유지고0216
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0216
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0217, 0))) AS 모집고0217
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0217, 0))) AS 유지고0217
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0217
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0218, 0))) AS 모집고0218
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0218, 0))) AS 유지고0218
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0218
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0219, 0))) AS 모집고0219
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0219, 0))) AS 유지고0219
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0219
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0220, 0))) AS 모집고0220
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0220, 0))) AS 유지고0220
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0220
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0221, 0))) AS 모집고0221
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0221, 0))) AS 유지고0221
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0221
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0222, 0))) AS 모집고0222
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0222, 0))) AS 유지고0222
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0222
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0223, 0))) AS 모집고0223
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0223, 0))) AS 유지고0223
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0223
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0224, 0))) AS 모집고0224
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0224, 0))) AS 유지고0224
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0224
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0225, 0))) AS 모집고0225
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0225, 0))) AS 유지고0225
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0225
			,CONVERT(NUMERIC(18, 0), 0) AS 순서3, 1 AS 순서4
	INTO	#본부
	FROM	#유지율
	GROUP BY 본부코드, 본부명

	-- 본부 유지율 UPDATE
	UPDATE	X
	SET		유지율0206	= (CASE WHEN 모집고0206 = 0 OR 유지고0206 = 0 THEN 0 ELSE ROUND(((유지고0206 / 1000) / (모집고0206 / 1000)) * 100, 1, 1) END)
			,유지율0207	= (CASE WHEN 모집고0207 = 0 OR 유지고0207 = 0 THEN 0 ELSE ROUND(((유지고0207 / 1000) / (모집고0207 / 1000)) * 100, 1, 1) END)
			,유지율0208	= (CASE WHEN 모집고0208 = 0 OR 유지고0208 = 0 THEN 0 ELSE ROUND(((유지고0208 / 1000) / (모집고0208 / 1000)) * 100, 1, 1) END)
			,유지율0209	= (CASE WHEN 모집고0209 = 0 OR 유지고0209 = 0 THEN 0 ELSE ROUND(((유지고0209 / 1000) / (모집고0209 / 1000)) * 100, 1, 1) END)
			,유지율0210 = (CASE WHEN 모집고0210 = 0 OR 유지고0210 = 0 THEN 0 ELSE ROUND(((유지고0210 / 1000) / (모집고0210 / 1000)) * 100, 1, 1) END)
			,유지율0211 = (CASE WHEN 모집고0211 = 0 OR 유지고0211 = 0 THEN 0 ELSE ROUND(((유지고0211 / 1000) / (모집고0211 / 1000)) * 100, 1, 1) END)
			,유지율0212 = (CASE WHEN 모집고0212 = 0 OR 유지고0212 = 0 THEN 0 ELSE ROUND(((유지고0212 / 1000) / (모집고0212 / 1000)) * 100, 1, 1) END)
			,유지율0213 = (CASE WHEN 모집고0213 = 0 OR 유지고0213 = 0 THEN 0 ELSE ROUND(((유지고0213 / 1000) / (모집고0213 / 1000)) * 100, 1, 1) END)
			,유지율0214 = (CASE WHEN 모집고0214 = 0 OR 유지고0214 = 0 THEN 0 ELSE ROUND(((유지고0214 / 1000) / (모집고0214 / 1000)) * 100, 1, 1) END)
			,유지율0215 = (CASE WHEN 모집고0215 = 0 OR 유지고0215 = 0 THEN 0 ELSE ROUND(((유지고0215 / 1000) / (모집고0215 / 1000)) * 100, 1, 1) END)
			,유지율0216 = (CASE WHEN 모집고0216 = 0 OR 유지고0216 = 0 THEN 0 ELSE ROUND(((유지고0216 / 1000) / (모집고0216 / 1000)) * 100, 1, 1) END)
			,유지율0217 = (CASE WHEN 모집고0217 = 0 OR 유지고0217 = 0 THEN 0 ELSE ROUND(((유지고0217 / 1000) / (모집고0217 / 1000)) * 100, 1, 1) END)
			,유지율0218 = (CASE WHEN 모집고0218 = 0 OR 유지고0218 = 0 THEN 0 ELSE ROUND(((유지고0218 / 1000) / (모집고0218 / 1000)) * 100, 1, 1) END)
			,유지율0219 = (CASE WHEN 모집고0219 = 0 OR 유지고0219 = 0 THEN 0 ELSE ROUND(((유지고0219 / 1000) / (모집고0219 / 1000)) * 100, 1, 1) END)
			,유지율0220 = (CASE WHEN 모집고0220 = 0 OR 유지고0220 = 0 THEN 0 ELSE ROUND(((유지고0220 / 1000) / (모집고0220 / 1000)) * 100, 1, 1) END)
			,유지율0221 = (CASE WHEN 모집고0221 = 0 OR 유지고0221 = 0 THEN 0 ELSE ROUND(((유지고0221 / 1000) / (모집고0221 / 1000)) * 100, 1, 1) END)
			,유지율0222 = (CASE WHEN 모집고0222 = 0 OR 유지고0222 = 0 THEN 0 ELSE ROUND(((유지고0222 / 1000) / (모집고0222 / 1000)) * 100, 1, 1) END)
			,유지율0223 = (CASE WHEN 모집고0223 = 0 OR 유지고0223 = 0 THEN 0 ELSE ROUND(((유지고0223 / 1000) / (모집고0223 / 1000)) * 100, 1, 1) END)
			,유지율0224 = (CASE WHEN 모집고0224 = 0 OR 유지고0224 = 0 THEN 0 ELSE ROUND(((유지고0224 / 1000) / (모집고0224 / 1000)) * 100, 1, 1) END)
			,유지율0225 = (CASE WHEN 모집고0225 = 0 OR 유지고0225 = 0 THEN 0 ELSE ROUND(((유지고0225 / 1000) / (모집고0225 / 1000)) * 100, 1, 1) END)
	FROM	#본부 AS X

	-- 본부 순서 UPDATE
	UPDATE	A
	SET		순서3 = B.순서3
	FROM	#본부 AS A
	INNER JOIN
			#점포 AS B
	ON		A.본부코드 = B.점포코드

	-- 지점별 집계
	SELECT	본부코드, 지점코드, '' AS 팀코드, 본부명, 지점명, '' AS 팀명, '' AS 사원코드, '' AS 사원명
			,'' AS 재직구분명, '지점합계' AS 직책명
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0206, 0))) AS 모집고0206
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0206, 0))) AS 유지고0206
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0206
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0207, 0))) AS 모집고0207
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0207, 0))) AS 유지고0207
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0207
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0208, 0))) AS 모집고0208
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0208, 0))) AS 유지고0208
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0208
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0209, 0))) AS 모집고0209
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0209, 0))) AS 유지고0209
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0209
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0210, 0))) AS 모집고0210
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0210, 0))) AS 유지고0210
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0210
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0211, 0))) AS 모집고0211
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0211, 0))) AS 유지고0211
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0211
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0212, 0))) AS 모집고0212
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0212, 0))) AS 유지고0212
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0212
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0213, 0))) AS 모집고0213
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0213, 0))) AS 유지고0213
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0213
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0214, 0))) AS 모집고0214
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0214, 0))) AS 유지고0214
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0214
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0215, 0))) AS 모집고0215
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0215, 0))) AS 유지고0215
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0215
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0216, 0))) AS 모집고0216
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0216, 0))) AS 유지고0216
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0216
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0217, 0))) AS 모집고0217
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0217, 0))) AS 유지고0217
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0217
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0218, 0))) AS 모집고0218
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0218, 0))) AS 유지고0218
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0218
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0219, 0))) AS 모집고0219
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0219, 0))) AS 유지고0219
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0219
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0220, 0))) AS 모집고0220
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0220, 0))) AS 유지고0220
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0220
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0221, 0))) AS 모집고0221
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0221, 0))) AS 유지고0221
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0221
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0222, 0))) AS 모집고0222
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0222, 0))) AS 유지고0222
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0222
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0223, 0))) AS 모집고0223
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0223, 0))) AS 유지고0223
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0223
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0224, 0))) AS 모집고0224
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0224, 0))) AS 유지고0224
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0224
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0225, 0))) AS 모집고0225
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0225, 0))) AS 유지고0225
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0225
			,CONVERT(NUMERIC(18, 0), 0) AS 순서3, 2 AS 순서4
	INTO	#지점
	FROM	#유지율
	GROUP BY 본부코드, 본부명, 지점코드, 지점명

	-- 지점 유지율 UPDATE
	UPDATE	X
	SET		유지율0206	= (CASE WHEN 모집고0206 = 0 OR 유지고0206 = 0 THEN 0 ELSE ROUND(((유지고0206 / 1000) / (모집고0206 / 1000)) * 100, 1, 1) END)
			,유지율0207	= (CASE WHEN 모집고0207 = 0 OR 유지고0207 = 0 THEN 0 ELSE ROUND(((유지고0207 / 1000) / (모집고0207 / 1000)) * 100, 1, 1) END)
			,유지율0208	= (CASE WHEN 모집고0208 = 0 OR 유지고0208 = 0 THEN 0 ELSE ROUND(((유지고0208 / 1000) / (모집고0208 / 1000)) * 100, 1, 1) END)
			,유지율0209	= (CASE WHEN 모집고0209 = 0 OR 유지고0209 = 0 THEN 0 ELSE ROUND(((유지고0209 / 1000) / (모집고0209 / 1000)) * 100, 1, 1) END)
			,유지율0210 = (CASE WHEN 모집고0210 = 0 OR 유지고0210 = 0 THEN 0 ELSE ROUND(((유지고0210 / 1000) / (모집고0210 / 1000)) * 100, 1, 1) END)
			,유지율0211 = (CASE WHEN 모집고0211 = 0 OR 유지고0211 = 0 THEN 0 ELSE ROUND(((유지고0211 / 1000) / (모집고0211 / 1000)) * 100, 1, 1) END)
			,유지율0212 = (CASE WHEN 모집고0212 = 0 OR 유지고0212 = 0 THEN 0 ELSE ROUND(((유지고0212 / 1000) / (모집고0212 / 1000)) * 100, 1, 1) END)
			,유지율0213 = (CASE WHEN 모집고0213 = 0 OR 유지고0213 = 0 THEN 0 ELSE ROUND(((유지고0213 / 1000) / (모집고0213 / 1000)) * 100, 1, 1) END)
			,유지율0214 = (CASE WHEN 모집고0214 = 0 OR 유지고0214 = 0 THEN 0 ELSE ROUND(((유지고0214 / 1000) / (모집고0214 / 1000)) * 100, 1, 1) END)
			,유지율0215 = (CASE WHEN 모집고0215 = 0 OR 유지고0215 = 0 THEN 0 ELSE ROUND(((유지고0215 / 1000) / (모집고0215 / 1000)) * 100, 1, 1) END)
			,유지율0216 = (CASE WHEN 모집고0216 = 0 OR 유지고0216 = 0 THEN 0 ELSE ROUND(((유지고0216 / 1000) / (모집고0216 / 1000)) * 100, 1, 1) END)
			,유지율0217 = (CASE WHEN 모집고0217 = 0 OR 유지고0217 = 0 THEN 0 ELSE ROUND(((유지고0217 / 1000) / (모집고0217 / 1000)) * 100, 1, 1) END)
			,유지율0218 = (CASE WHEN 모집고0218 = 0 OR 유지고0218 = 0 THEN 0 ELSE ROUND(((유지고0218 / 1000) / (모집고0218 / 1000)) * 100, 1, 1) END)
			,유지율0219 = (CASE WHEN 모집고0219 = 0 OR 유지고0219 = 0 THEN 0 ELSE ROUND(((유지고0219 / 1000) / (모집고0219 / 1000)) * 100, 1, 1) END)
			,유지율0220 = (CASE WHEN 모집고0220 = 0 OR 유지고0220 = 0 THEN 0 ELSE ROUND(((유지고0220 / 1000) / (모집고0220 / 1000)) * 100, 1, 1) END)
			,유지율0221 = (CASE WHEN 모집고0221 = 0 OR 유지고0221 = 0 THEN 0 ELSE ROUND(((유지고0221 / 1000) / (모집고0221 / 1000)) * 100, 1, 1) END)
			,유지율0222 = (CASE WHEN 모집고0222 = 0 OR 유지고0222 = 0 THEN 0 ELSE ROUND(((유지고0222 / 1000) / (모집고0222 / 1000)) * 100, 1, 1) END)
			,유지율0223 = (CASE WHEN 모집고0223 = 0 OR 유지고0223 = 0 THEN 0 ELSE ROUND(((유지고0223 / 1000) / (모집고0223 / 1000)) * 100, 1, 1) END)
			,유지율0224 = (CASE WHEN 모집고0224 = 0 OR 유지고0224 = 0 THEN 0 ELSE ROUND(((유지고0224 / 1000) / (모집고0224 / 1000)) * 100, 1, 1) END)
			,유지율0225 = (CASE WHEN 모집고0225 = 0 OR 유지고0225 = 0 THEN 0 ELSE ROUND(((유지고0225 / 1000) / (모집고0225 / 1000)) * 100, 1, 1) END)
	FROM	#지점 AS X

	-- 지점 순서 UPDATE
	UPDATE	A
	SET		순서3 = B.순서3
	FROM	#지점 AS A
	INNER JOIN
			#점포 AS B
	ON		A.지점코드 = B.점포코드

	-- 팀별 집계
	SELECT	본부코드, 지점코드, 팀코드, 본부명, 지점명, 팀명, '' AS 사원코드, '' AS 사원명
			,'' AS 재직구분명, '팀합계' AS 직책명
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0206, 0))) AS 모집고0206
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0206, 0))) AS 유지고0206
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0206
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0207, 0))) AS 모집고0207
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0207, 0))) AS 유지고0207
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0207
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0208, 0))) AS 모집고0208
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0208, 0))) AS 유지고0208
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0208
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0209, 0))) AS 모집고0209
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0209, 0))) AS 유지고0209
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0209
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0210, 0))) AS 모집고0210
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0210, 0))) AS 유지고0210
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0210
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0211, 0))) AS 모집고0211
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0211, 0))) AS 유지고0211
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0211
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0212, 0))) AS 모집고0212
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0212, 0))) AS 유지고0212
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0212
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0213, 0))) AS 모집고0213
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0213, 0))) AS 유지고0213
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0213
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0214, 0))) AS 모집고0214
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0214, 0))) AS 유지고0214
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0214
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0215, 0))) AS 모집고0215
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0215, 0))) AS 유지고0215
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0215
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0216, 0))) AS 모집고0216
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0216, 0))) AS 유지고0216
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0216
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0217, 0))) AS 모집고0217
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0217, 0))) AS 유지고0217
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0217
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0218, 0))) AS 모집고0218
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0218, 0))) AS 유지고0218
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0218
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0219, 0))) AS 모집고0219
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0219, 0))) AS 유지고0219
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0219
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0220, 0))) AS 모집고0220
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0220, 0))) AS 유지고0220
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0220
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0221, 0))) AS 모집고0221
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0221, 0))) AS 유지고0221
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0221
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0222, 0))) AS 모집고0222
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0222, 0))) AS 유지고0222
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0222
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0223, 0))) AS 모집고0223
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0223, 0))) AS 유지고0223
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0223
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0224, 0))) AS 모집고0224
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0224, 0))) AS 유지고0224
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0224
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0225, 0))) AS 모집고0225
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0225, 0))) AS 유지고0225
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0225
			,CONVERT(NUMERIC(18, 0), 0) AS 순서3, 3 AS 순서4
	INTO	#팀
	FROM	#유지율
	GROUP BY 본부코드, 본부명, 지점코드, 지점명, 팀코드, 팀명

	-- 팀 유지율 UPDATE
	UPDATE	X
	SET		유지율0206	= (CASE WHEN 모집고0206 = 0 OR 유지고0206 = 0 THEN 0 ELSE ROUND(((유지고0206 / 1000) / (모집고0206 / 1000)) * 100, 1, 1) END)
			,유지율0207	= (CASE WHEN 모집고0207 = 0 OR 유지고0207 = 0 THEN 0 ELSE ROUND(((유지고0207 / 1000) / (모집고0207 / 1000)) * 100, 1, 1) END)
			,유지율0208	= (CASE WHEN 모집고0208 = 0 OR 유지고0208 = 0 THEN 0 ELSE ROUND(((유지고0208 / 1000) / (모집고0208 / 1000)) * 100, 1, 1) END)
			,유지율0209	= (CASE WHEN 모집고0209 = 0 OR 유지고0209 = 0 THEN 0 ELSE ROUND(((유지고0209 / 1000) / (모집고0209 / 1000)) * 100, 1, 1) END)
			,유지율0210 = (CASE WHEN 모집고0210 = 0 OR 유지고0210 = 0 THEN 0 ELSE ROUND(((유지고0210 / 1000) / (모집고0210 / 1000)) * 100, 1, 1) END)
			,유지율0211 = (CASE WHEN 모집고0211 = 0 OR 유지고0211 = 0 THEN 0 ELSE ROUND(((유지고0211 / 1000) / (모집고0211 / 1000)) * 100, 1, 1) END)
			,유지율0212 = (CASE WHEN 모집고0212 = 0 OR 유지고0212 = 0 THEN 0 ELSE ROUND(((유지고0212 / 1000) / (모집고0212 / 1000)) * 100, 1, 1) END)
			,유지율0213 = (CASE WHEN 모집고0213 = 0 OR 유지고0213 = 0 THEN 0 ELSE ROUND(((유지고0213 / 1000) / (모집고0213 / 1000)) * 100, 1, 1) END)
			,유지율0214 = (CASE WHEN 모집고0214 = 0 OR 유지고0214 = 0 THEN 0 ELSE ROUND(((유지고0214 / 1000) / (모집고0214 / 1000)) * 100, 1, 1) END)
			,유지율0215 = (CASE WHEN 모집고0215 = 0 OR 유지고0215 = 0 THEN 0 ELSE ROUND(((유지고0215 / 1000) / (모집고0215 / 1000)) * 100, 1, 1) END)
			,유지율0216 = (CASE WHEN 모집고0216 = 0 OR 유지고0216 = 0 THEN 0 ELSE ROUND(((유지고0216 / 1000) / (모집고0216 / 1000)) * 100, 1, 1) END)
			,유지율0217 = (CASE WHEN 모집고0217 = 0 OR 유지고0217 = 0 THEN 0 ELSE ROUND(((유지고0217 / 1000) / (모집고0217 / 1000)) * 100, 1, 1) END)
			,유지율0218 = (CASE WHEN 모집고0218 = 0 OR 유지고0218 = 0 THEN 0 ELSE ROUND(((유지고0218 / 1000) / (모집고0218 / 1000)) * 100, 1, 1) END)
			,유지율0219 = (CASE WHEN 모집고0219 = 0 OR 유지고0219 = 0 THEN 0 ELSE ROUND(((유지고0219 / 1000) / (모집고0219 / 1000)) * 100, 1, 1) END)
			,유지율0220 = (CASE WHEN 모집고0220 = 0 OR 유지고0220 = 0 THEN 0 ELSE ROUND(((유지고0220 / 1000) / (모집고0220 / 1000)) * 100, 1, 1) END)
			,유지율0221 = (CASE WHEN 모집고0221 = 0 OR 유지고0221 = 0 THEN 0 ELSE ROUND(((유지고0221 / 1000) / (모집고0221 / 1000)) * 100, 1, 1) END)
			,유지율0222 = (CASE WHEN 모집고0222 = 0 OR 유지고0222 = 0 THEN 0 ELSE ROUND(((유지고0222 / 1000) / (모집고0222 / 1000)) * 100, 1, 1) END)
			,유지율0223 = (CASE WHEN 모집고0223 = 0 OR 유지고0223 = 0 THEN 0 ELSE ROUND(((유지고0223 / 1000) / (모집고0223 / 1000)) * 100, 1, 1) END)
			,유지율0224 = (CASE WHEN 모집고0224 = 0 OR 유지고0224 = 0 THEN 0 ELSE ROUND(((유지고0224 / 1000) / (모집고0224 / 1000)) * 100, 1, 1) END)
			,유지율0225 = (CASE WHEN 모집고0225 = 0 OR 유지고0225 = 0 THEN 0 ELSE ROUND(((유지고0225 / 1000) / (모집고0225 / 1000)) * 100, 1, 1) END)
	FROM	#팀 AS X

	-- 팀 순서 UPDATE
	UPDATE	A
	SET		순서3 = B.순서3
	FROM	#팀 AS A
	INNER JOIN
			#점포 AS B
	ON		A.팀코드 = B.점포코드

	-- 결과출력
	SELECT	*
	FROM	(
				SELECT	*
				FROM	#회사
				UNION ALL
				SELECT	*
				FROM	#본부
				UNION ALL
				SELECT	*
				FROM	#지점
				UNION ALL
				SELECT	*
				FROM	#팀
				UNION ALL
				SELECT	*
				FROM	#유지율
				WHERE	ISNULL(본부코드,'') LIKE @본부코드 + '%'
				AND		ISNULL(지점코드,'') LIKE @지점코드 + '%'
				AND		ISNULL(팀코드,'') LIKE @팀코드 + '%'
			) AS A
	WHERE	순서3 <> 0
	ORDER BY 순서3, 순서4

	DROP TABLE #보험사별_유지율;
	DROP TABLE #사원마스터;
	DROP TABLE #회사;
	DROP TABLE #본부
	DROP TABLE #지점
	DROP TABLE #팀
	DROP TABLE #유지율;

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
