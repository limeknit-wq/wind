-- =============================================
-- Author:		오종민
-- Create date: 2019.04.26
-- Description:	회차별 유지율 조회

-- EXEC P_RoundKeepRatePer_회차별유지율_조회 '0000000445', '000285', '201902', '응당'
-- EXEC P_RoundKeepRatePer_회차별유지율_조회 '0000000001', '', '201903', '응당', 'N'
-- EXEC P_RoundKeepRatePer_회차별유지율_조회 '0000000001', '', '201903', '확정', 'N'
-- =============================================
CREATE PROCEDURE [dbo].[P_RoundKeepRatePer_회차별유지율_조회](
	@점포코드		VARCHAR(10)	= ''
	,@사원코드		VARCHAR(10)	= ''
	,@산출년월		VARCHAR(6)	= ''
	,@월마감기준	VARCHAR(10)	= '' -- 확정 / 응당
	,@멘티12차월	VARCHAR(1)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SET	@점포코드		= (CASE WHEN ISNULL(@점포코드, '') = '' THEN '0000000001' ELSE @점포코드 END)
	SET	@사원코드		= ISNULL(@사원코드, '')
	SET @멘티12차월		= (CASE WHEN ISNULL(@멘티12차월, '') = '' THEN 'N' ELSE @멘티12차월 END)

	-- 기존 인트라 기준으로 맞추기 위해 @산출년월 - 1
	SET	@산출년월		= CONVERT(VARCHAR(6), DATEADD(MONTH, -1, @산출년월 + '01'), 112)

	DECLARE
		@산출시작년월	VARCHAR(6)	= ''
		,@산출종료년월	VARCHAR(6)	= ''

	SET @산출시작년월	= CONVERT(VARCHAR(6), DATEADD(MONTH, -22, @산출년월 + '01'), 112)
	SET @산출종료년월	= CONVERT(VARCHAR(6), DATEADD(MONTH, -0, @산출년월 + '01'), 112)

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
		모집년월	VARCHAR(10)
		,유지구분	INT
		,모집고02	NUMERIC(18, 0)	DEFAULT 0
		,유지고02	NUMERIC(18, 0)	DEFAULT 0
		,유지율02	NUMERIC(18, 1)	DEFAULT 0.0
		,모집고03	NUMERIC(18, 0)	DEFAULT 0
		,유지고03	NUMERIC(18, 0)	DEFAULT 0
		,유지율03	NUMERIC(18, 1)	DEFAULT 0.0
		,모집고04	NUMERIC(18, 0)	DEFAULT 0
		,유지고04	NUMERIC(18, 0)	DEFAULT 0
		,유지율04	NUMERIC(18, 1)	DEFAULT 0.0
		,모집고05	NUMERIC(18, 0)	DEFAULT 0
		,유지고05	NUMERIC(18, 0)	DEFAULT 0
		,유지율05	NUMERIC(18, 1)	DEFAULT 0.0
		,모집고06	NUMERIC(18, 0)	DEFAULT 0
		,유지고06	NUMERIC(18, 0)	DEFAULT 0
		,유지율06	NUMERIC(18, 1)	DEFAULT 0.0
		,모집고07	NUMERIC(18, 0)	DEFAULT 0
		,유지고07	NUMERIC(18, 0)	DEFAULT 0
		,유지율07	NUMERIC(18, 1)	DEFAULT 0.0
		,모집고08	NUMERIC(18, 0)	DEFAULT 0
		,유지고08	NUMERIC(18, 0)	DEFAULT 0
		,유지율08	NUMERIC(18, 1)	DEFAULT 0.0
		,모집고09	NUMERIC(18, 0)	DEFAULT 0
		,유지고09	NUMERIC(18, 0)	DEFAULT 0
		,유지율09	NUMERIC(18, 1)	DEFAULT 0.0
		,모집고10	NUMERIC(18, 0)	DEFAULT 0
		,유지고10	NUMERIC(18, 0)	DEFAULT 0
		,유지율10	NUMERIC(18, 1)	DEFAULT 0.0
		,모집고11	NUMERIC(18, 0)	DEFAULT 0
		,유지고11	NUMERIC(18, 0)	DEFAULT 0
		,유지율11	NUMERIC(18, 1)	DEFAULT 0.0
		,모집고12	NUMERIC(18, 0)	DEFAULT 0
		,유지고12	NUMERIC(18, 0)	DEFAULT 0
		,유지율12	NUMERIC(18, 1)	DEFAULT 0.0
		,모집고13	NUMERIC(18, 0)	DEFAULT 0
		,유지고13	NUMERIC(18, 0)	DEFAULT 0
		,유지율13	NUMERIC(18, 1)	DEFAULT 0.0
		,모집고14	NUMERIC(18, 0)	DEFAULT 0
		,유지고14	NUMERIC(18, 0)	DEFAULT 0
		,유지율14	NUMERIC(18, 1)	DEFAULT 0.0
		,모집고15	NUMERIC(18, 0)	DEFAULT 0
		,유지고15	NUMERIC(18, 0)	DEFAULT 0
		,유지율15	NUMERIC(18, 1)	DEFAULT 0.0
		,모집고16	NUMERIC(18, 0)	DEFAULT 0
		,유지고16	NUMERIC(18, 0)	DEFAULT 0
		,유지율16	NUMERIC(18, 1)	DEFAULT 0.0
		,모집고17	NUMERIC(18, 0)	DEFAULT 0
		,유지고17	NUMERIC(18, 0)	DEFAULT 0
		,유지율17	NUMERIC(18, 1)	DEFAULT 0.0
		,모집고18	NUMERIC(18, 0)	DEFAULT 0
		,유지고18	NUMERIC(18, 0)	DEFAULT 0
		,유지율18	NUMERIC(18, 1)	DEFAULT 0.0
		,모집고19	NUMERIC(18, 0)	DEFAULT 0
		,유지고19	NUMERIC(18, 0)	DEFAULT 0
		,유지율19	NUMERIC(18, 1)	DEFAULT 0.0
		,모집고20	NUMERIC(18, 0)	DEFAULT 0
		,유지고20	NUMERIC(18, 0)	DEFAULT 0
		,유지율20	NUMERIC(18, 1)	DEFAULT 0.0
		,모집고21	NUMERIC(18, 0)	DEFAULT 0
		,유지고21	NUMERIC(18, 0)	DEFAULT 0
		,유지율21	NUMERIC(18, 1)	DEFAULT 0.0
		,모집고22	NUMERIC(18, 0)	DEFAULT 0
		,유지고22	NUMERIC(18, 0)	DEFAULT 0
		,유지율22	NUMERIC(18, 1)	DEFAULT 0.0
		,모집고23	NUMERIC(18, 0)	DEFAULT 0
		,유지고23	NUMERIC(18, 0)	DEFAULT 0
		,유지율23	NUMERIC(18, 1)	DEFAULT 0.0
		,모집고24	NUMERIC(18, 0)	DEFAULT 0
		,유지고24	NUMERIC(18, 0)	DEFAULT 0
		,유지율24	NUMERIC(18, 1)	DEFAULT 0.0
	)

	CREATE TABLE #보험사별_유지율(
		산출년월		VARCHAR(6)
		,사원코드		VARCHAR(10)
		,유지율구분		INT
		,모집고			FLOAT
		,유지고			FLOAT
	)

	-- 기초 데이터 생성
	DECLARE
		@회차	INT
		,@i		INT	= 0
		,@j		INT = 0

	SET @회차 = 23;
	SET @i = 1;

	WHILE @i <= @회차
	BEGIN
		INSERT INTO #유지율(모집년월, 유지구분)
		SELECT	CONVERT(VARCHAR(7), DATEADD(MONTH, -(CASE WHEN @월마감기준 = '응당' THEN @i ELSE @i + 1 END), @산출년월 + '01'), 102) AS 모집년월
				,@i

		SET @i = @i + 1
	END

	-- 대상 사원 집계
	SELECT	A.사원코드
			,ISNULL(A.사원구분, '') AS 사원구분
			,ISNULL(A.재직구분, '') AS 재직구분
			,A.직책코드_new AS 직책코드
			,dbo.UFN_GET_위촉차월수(A.사원코드, @산출년월 + '01') AS 위촉차월수
	INTO	#사원마스터
	FROM	사원마스터v AS A
	INNER JOIN
			F_ORG_TopDown(@점포코드) AS ORG
	ON		A.직상점포코드 = ORG.점포코드
	WHERE	(CASE WHEN @사원코드 = '' THEN '1' ELSE A.사원코드 END)
	=		(CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드 END)
	AND		ISNULL(A.본부, '') <> ''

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

	-- 대상 유지율 데이터 집계
	INSERT INTO #보험사별_유지율(산출년월, 사원코드, 유지율구분, 모집고, 유지고)
	SELECT	A.산출년월
			,A.사원코드
			,CONVERT(INT, SUBSTRING(A.유지율구분, 3, LEN(A.유지율구분))) AS 유지율구분
			,SUM(A.모집고) AS 모집고
			,SUM(A.유지고) AS 유지고
	FROM	계약_유지율_보험사항목별 AS A
	INNER JOIN
			#사원마스터 AS B
	ON		A.사원코드 = B.사원코드
	WHERE	A.유지율구분 LIKE @월마감기준 + '%'
	AND		A.산출년월 BETWEEN @산출시작년월 AND @산출종료년월
	AND		SUBSTRING(A.유지율구분, 3, LEN(A.유지율구분)) IN (
				'2','3','4','5','6','7','8','9','10'
				,'11','12','13','14','15','16','17','18','19'
				,'20','21','22','23','24'
			)
	GROUP BY A.산출년월, A.사원코드, A.유지율구분

	-- 유지 항목이 존재하지 않는 데이터는 삭제
	/*
	DELETE	A
	FROM	#유지율 AS A
	LEFT OUTER JOIN
			#보험사별_유지율 AS B
	ON		A.사원코드 = B.사원코드
	WHERE	ISNULL(B.사원코드, '') = ''
	*/

	-- UPDATE
	SET @i = 1
	SET @j = -1

	WHILE @i <= 24
	BEGIN
		UPDATE	X
		SET		모집고02	= ISNULL((SELECT SUM(모집고) FROM #보험사별_유지율 WHERE 산출년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, (@j + 0) + @i, @산출년월 + '01'), 112) AND 유지율구분 = 2), 0)
				,유지고02	= ISNULL((SELECT SUM(유지고) FROM #보험사별_유지율 WHERE 산출년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, (@j + 0) + @i, @산출년월 + '01'), 112) AND 유지율구분 = 2), 0)
				,모집고03	= ISNULL((SELECT SUM(모집고) FROM #보험사별_유지율 WHERE 산출년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, (@j + 1) + @i, @산출년월 + '01'), 112) AND 유지율구분 = 3), 0)
				,유지고03	= ISNULL((SELECT SUM(유지고) FROM #보험사별_유지율 WHERE 산출년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, (@j + 1) + @i, @산출년월 + '01'), 112) AND 유지율구분 = 3), 0)
				,모집고04	= ISNULL((SELECT SUM(모집고) FROM #보험사별_유지율 WHERE 산출년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, (@j + 2) + @i, @산출년월 + '01'), 112) AND 유지율구분 = 4), 0)
				,유지고04	= ISNULL((SELECT SUM(유지고) FROM #보험사별_유지율 WHERE 산출년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, (@j + 2) + @i, @산출년월 + '01'), 112) AND 유지율구분 = 4), 0)
				,모집고05	= ISNULL((SELECT SUM(모집고) FROM #보험사별_유지율 WHERE 산출년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, (@j + 3) + @i, @산출년월 + '01'), 112) AND 유지율구분 = 5), 0)
				,유지고05	= ISNULL((SELECT SUM(유지고) FROM #보험사별_유지율 WHERE 산출년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, (@j + 3) + @i, @산출년월 + '01'), 112) AND 유지율구분 = 5), 0)
				,모집고06	= ISNULL((SELECT SUM(모집고) FROM #보험사별_유지율 WHERE 산출년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, (@j + 4) + @i, @산출년월 + '01'), 112) AND 유지율구분 = 6), 0)
				,유지고06	= ISNULL((SELECT SUM(유지고) FROM #보험사별_유지율 WHERE 산출년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, (@j + 4) + @i, @산출년월 + '01'), 112) AND 유지율구분 = 6), 0)
				,모집고07	= ISNULL((SELECT SUM(모집고) FROM #보험사별_유지율 WHERE 산출년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, (@j + 5) + @i, @산출년월 + '01'), 112) AND 유지율구분 = 7), 0)
				,유지고07	= ISNULL((SELECT SUM(유지고) FROM #보험사별_유지율 WHERE 산출년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, (@j + 5) + @i, @산출년월 + '01'), 112) AND 유지율구분 = 7), 0)
				,모집고08	= ISNULL((SELECT SUM(모집고) FROM #보험사별_유지율 WHERE 산출년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, (@j + 6) + @i, @산출년월 + '01'), 112) AND 유지율구분 = 8), 0)
				,유지고08	= ISNULL((SELECT SUM(유지고) FROM #보험사별_유지율 WHERE 산출년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, (@j + 6) + @i, @산출년월 + '01'), 112) AND 유지율구분 = 8), 0)
				,모집고09	= ISNULL((SELECT SUM(모집고) FROM #보험사별_유지율 WHERE 산출년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, (@j + 7) + @i, @산출년월 + '01'), 112) AND 유지율구분 = 9), 0)
				,유지고09	= ISNULL((SELECT SUM(유지고) FROM #보험사별_유지율 WHERE 산출년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, (@j + 7) + @i, @산출년월 + '01'), 112) AND 유지율구분 = 9), 0)
				,모집고10	= ISNULL((SELECT SUM(모집고) FROM #보험사별_유지율 WHERE 산출년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, (@j + 8) + @i, @산출년월 + '01'), 112) AND 유지율구분 = 10), 0)
				,유지고10	= ISNULL((SELECT SUM(유지고) FROM #보험사별_유지율 WHERE 산출년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, (@j + 8) + @i, @산출년월 + '01'), 112) AND 유지율구분 = 10), 0)
				,모집고11	= ISNULL((SELECT SUM(모집고) FROM #보험사별_유지율 WHERE 산출년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, (@j + 9) + @i, @산출년월 + '01'), 112) AND 유지율구분 = 11), 0)
				,유지고11	= ISNULL((SELECT SUM(유지고) FROM #보험사별_유지율 WHERE 산출년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, (@j + 9) + @i, @산출년월 + '01'), 112) AND 유지율구분 = 11), 0)
				,모집고12	= ISNULL((SELECT SUM(모집고) FROM #보험사별_유지율 WHERE 산출년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, (@j + 10) + @i, @산출년월 + '01'), 112) AND 유지율구분 = 12), 0)
				,유지고12	= ISNULL((SELECT SUM(유지고) FROM #보험사별_유지율 WHERE 산출년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, (@j + 10) + @i, @산출년월 + '01'), 112) AND 유지율구분 = 12), 0)
				,모집고13	= ISNULL((SELECT SUM(모집고) FROM #보험사별_유지율 WHERE 산출년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, (@j + 11) + @i, @산출년월 + '01'), 112) AND 유지율구분 = 13), 0)
				,유지고13	= ISNULL((SELECT SUM(유지고) FROM #보험사별_유지율 WHERE 산출년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, (@j + 11) + @i, @산출년월 + '01'), 112) AND 유지율구분 = 13), 0)
				,모집고14	= ISNULL((SELECT SUM(모집고) FROM #보험사별_유지율 WHERE 산출년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, (@j + 12) + @i, @산출년월 + '01'), 112) AND 유지율구분 = 14), 0)
				,유지고14	= ISNULL((SELECT SUM(유지고) FROM #보험사별_유지율 WHERE 산출년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, (@j + 12) + @i, @산출년월 + '01'), 112) AND 유지율구분 = 14), 0)
				,모집고15	= ISNULL((SELECT SUM(모집고) FROM #보험사별_유지율 WHERE 산출년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, (@j + 13) + @i, @산출년월 + '01'), 112) AND 유지율구분 = 15), 0)
				,유지고15	= ISNULL((SELECT SUM(유지고) FROM #보험사별_유지율 WHERE 산출년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, (@j + 13) + @i, @산출년월 + '01'), 112) AND 유지율구분 = 15), 0)
				,모집고16	= ISNULL((SELECT SUM(모집고) FROM #보험사별_유지율 WHERE 산출년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, (@j + 14) + @i, @산출년월 + '01'), 112) AND 유지율구분 = 16), 0)
				,유지고16	= ISNULL((SELECT SUM(유지고) FROM #보험사별_유지율 WHERE 산출년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, (@j + 14) + @i, @산출년월 + '01'), 112) AND 유지율구분 = 16), 0)
				,모집고17	= ISNULL((SELECT SUM(모집고) FROM #보험사별_유지율 WHERE 산출년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, (@j + 15) + @i, @산출년월 + '01'), 112) AND 유지율구분 = 17), 0)
				,유지고17	= ISNULL((SELECT SUM(유지고) FROM #보험사별_유지율 WHERE 산출년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, (@j + 15) + @i, @산출년월 + '01'), 112) AND 유지율구분 = 17), 0)
				,모집고18	= ISNULL((SELECT SUM(모집고) FROM #보험사별_유지율 WHERE 산출년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, (@j + 16) + @i, @산출년월 + '01'), 112) AND 유지율구분 = 18), 0)
				,유지고18	= ISNULL((SELECT SUM(유지고) FROM #보험사별_유지율 WHERE 산출년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, (@j + 16) + @i, @산출년월 + '01'), 112) AND 유지율구분 = 18), 0)
				,모집고19	= ISNULL((SELECT SUM(모집고) FROM #보험사별_유지율 WHERE 산출년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, (@j + 17) + @i, @산출년월 + '01'), 112) AND 유지율구분 = 19), 0)
				,유지고19	= ISNULL((SELECT SUM(유지고) FROM #보험사별_유지율 WHERE 산출년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, (@j + 17) + @i, @산출년월 + '01'), 112) AND 유지율구분 = 19), 0)
				,모집고20	= ISNULL((SELECT SUM(모집고) FROM #보험사별_유지율 WHERE 산출년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, (@j + 18) + @i, @산출년월 + '01'), 112) AND 유지율구분 = 20), 0)
				,유지고20	= ISNULL((SELECT SUM(유지고) FROM #보험사별_유지율 WHERE 산출년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, (@j + 18) + @i, @산출년월 + '01'), 112) AND 유지율구분 = 20), 0)
				,모집고21	= ISNULL((SELECT SUM(모집고) FROM #보험사별_유지율 WHERE 산출년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, (@j + 19) + @i, @산출년월 + '01'), 112) AND 유지율구분 = 21), 0)
				,유지고21	= ISNULL((SELECT SUM(유지고) FROM #보험사별_유지율 WHERE 산출년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, (@j + 19) + @i, @산출년월 + '01'), 112) AND 유지율구분 = 21), 0)
				,모집고22	= ISNULL((SELECT SUM(모집고) FROM #보험사별_유지율 WHERE 산출년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, (@j + 20) + @i, @산출년월 + '01'), 112) AND 유지율구분 = 22), 0)
				,유지고22	= ISNULL((SELECT SUM(유지고) FROM #보험사별_유지율 WHERE 산출년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, (@j + 20) + @i, @산출년월 + '01'), 112) AND 유지율구분 = 22), 0)
				,모집고23	= ISNULL((SELECT SUM(모집고) FROM #보험사별_유지율 WHERE 산출년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, (@j + 21) + @i, @산출년월 + '01'), 112) AND 유지율구분 = 23), 0)
				,유지고23	= ISNULL((SELECT SUM(유지고) FROM #보험사별_유지율 WHERE 산출년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, (@j + 21) + @i, @산출년월 + '01'), 112) AND 유지율구분 = 23), 0)
				,모집고24	= ISNULL((SELECT SUM(모집고) FROM #보험사별_유지율 WHERE 산출년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, (@j + 22) + @i, @산출년월 + '01'), 112) AND 유지율구분 = 24), 0)
				,유지고24	= ISNULL((SELECT SUM(유지고) FROM #보험사별_유지율 WHERE 산출년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, (@j + 22) + @i, @산출년월 + '01'), 112) AND 유지율구분 = 24), 0)
		FROM	#유지율 AS X
		WHERE	유지구분 = @i
			
		SET @i = @i + 1
		SET @j = @j - 2
	END

	-- 각 유지율 UPDATE
	UPDATE	X
	SET		유지율02	= (CASE WHEN 모집고02 = 0 OR 유지고02 = 0 THEN 0 ELSE ROUND(((유지고02 / 1000) / (모집고02 / 1000)) * 100, 1, 1) END)
			,유지율03	= (CASE WHEN 모집고03 = 0 OR 유지고03 = 0 THEN 0 ELSE ROUND(((유지고03 / 1000) / (모집고03 / 1000)) * 100, 1, 1) END)
			,유지율04	= (CASE WHEN 모집고04 = 0 OR 유지고04 = 0 THEN 0 ELSE ROUND(((유지고04 / 1000) / (모집고04 / 1000)) * 100, 1, 1) END)
			,유지율05	= (CASE WHEN 모집고05 = 0 OR 유지고05 = 0 THEN 0 ELSE ROUND(((유지고05 / 1000) / (모집고05 / 1000)) * 100, 1, 1) END)
			,유지율06	= (CASE WHEN 모집고06 = 0 OR 유지고06 = 0 THEN 0 ELSE ROUND(((유지고06 / 1000) / (모집고06 / 1000)) * 100, 1, 1) END)
			,유지율07	= (CASE WHEN 모집고07 = 0 OR 유지고07 = 0 THEN 0 ELSE ROUND(((유지고07 / 1000) / (모집고07 / 1000)) * 100, 1, 1) END)
			,유지율08	= (CASE WHEN 모집고08 = 0 OR 유지고08 = 0 THEN 0 ELSE ROUND(((유지고08 / 1000) / (모집고08 / 1000)) * 100, 1, 1) END)
			,유지율09	= (CASE WHEN 모집고09 = 0 OR 유지고09 = 0 THEN 0 ELSE ROUND(((유지고09 / 1000) / (모집고09 / 1000)) * 100, 1, 1) END)
			,유지율10	= (CASE WHEN 모집고10 = 0 OR 유지고10 = 0 THEN 0 ELSE ROUND(((유지고10 / 1000) / (모집고10 / 1000)) * 100, 1, 1) END)
			,유지율11	= (CASE WHEN 모집고11 = 0 OR 유지고11 = 0 THEN 0 ELSE ROUND(((유지고11 / 1000) / (모집고11 / 1000)) * 100, 1, 1) END)
			,유지율12	= (CASE WHEN 모집고12 = 0 OR 유지고12 = 0 THEN 0 ELSE ROUND(((유지고12 / 1000) / (모집고12 / 1000)) * 100, 1, 1) END)
			,유지율13	= (CASE WHEN 모집고13 = 0 OR 유지고13 = 0 THEN 0 ELSE ROUND(((유지고13 / 1000) / (모집고13 / 1000)) * 100, 1, 1) END)
			,유지율14	= (CASE WHEN 모집고14 = 0 OR 유지고14 = 0 THEN 0 ELSE ROUND(((유지고14 / 1000) / (모집고14 / 1000)) * 100, 1, 1) END)
			,유지율15	= (CASE WHEN 모집고15 = 0 OR 유지고15 = 0 THEN 0 ELSE ROUND(((유지고15 / 1000) / (모집고15 / 1000)) * 100, 1, 1) END)
			,유지율16	= (CASE WHEN 모집고16 = 0 OR 유지고16 = 0 THEN 0 ELSE ROUND(((유지고16 / 1000) / (모집고16 / 1000)) * 100, 1, 1) END)
			,유지율17	= (CASE WHEN 모집고17 = 0 OR 유지고17 = 0 THEN 0 ELSE ROUND(((유지고17 / 1000) / (모집고17 / 1000)) * 100, 1, 1) END)
			,유지율18	= (CASE WHEN 모집고18 = 0 OR 유지고18 = 0 THEN 0 ELSE ROUND(((유지고18 / 1000) / (모집고18 / 1000)) * 100, 1, 1) END)
			,유지율19	= (CASE WHEN 모집고19 = 0 OR 유지고19 = 0 THEN 0 ELSE ROUND(((유지고19 / 1000) / (모집고19 / 1000)) * 100, 1, 1) END)
			,유지율20	= (CASE WHEN 모집고20 = 0 OR 유지고20 = 0 THEN 0 ELSE ROUND(((유지고20 / 1000) / (모집고20 / 1000)) * 100, 1, 1) END)
			,유지율21	= (CASE WHEN 모집고21 = 0 OR 유지고21 = 0 THEN 0 ELSE ROUND(((유지고21 / 1000) / (모집고21 / 1000)) * 100, 1, 1) END)
			,유지율22	= (CASE WHEN 모집고22 = 0 OR 유지고22 = 0 THEN 0 ELSE ROUND(((유지고22 / 1000) / (모집고22 / 1000)) * 100, 1, 1) END)
			,유지율23	= (CASE WHEN 모집고23 = 0 OR 유지고23 = 0 THEN 0 ELSE ROUND(((유지고23 / 1000) / (모집고23 / 1000)) * 100, 1, 1) END)
			,유지율24	= (CASE WHEN 모집고24 = 0 OR 유지고24 = 0 THEN 0 ELSE ROUND(((유지고24 / 1000) / (모집고24 / 1000)) * 100, 1, 1) END)
	FROM	#유지율 AS X

	-- 결과 산출
	SELECT	*
	FROM	#유지율
	ORDER BY 모집년월

	DROP TABLE #사원마스터;
	DROP TABLE #보험사별_유지율;
	DROP TABLE #유지율;

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
