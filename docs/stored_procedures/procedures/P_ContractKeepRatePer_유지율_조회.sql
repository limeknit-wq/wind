-- =============================================
-- Author:		오종민
-- Create date: 2019.04.15
-- Description:	유지율(응당, 확정) 조회

-- EXEC P_ContractKeepRatePer_유지율_조회 '0000000001', '000349', '201906', '확정', 'N'
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractKeepRatePer_유지율_조회](
	@점포코드		VARCHAR(10)	= ''
	,@사원코드		VARCHAR(10)	= ''
	,@산출년월		VARCHAR(6)	= ''
	,@월마감기준	VARCHAR(10)	= '' -- 확정 / 응당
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
		,모집고0213		NUMERIC(18, 0)	DEFAULT 0
		,유지고0213		NUMERIC(18, 0)	DEFAULT 0
		,유지율0213		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고0713		NUMERIC(18, 0)	DEFAULT 0
		,유지고0713		NUMERIC(18, 0)	DEFAULT 0
		,유지율0713		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고0225		NUMERIC(18, 0)	DEFAULT 0
		,유지고0225		NUMERIC(18, 0)	DEFAULT 0
		,유지율0225		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고0225IQA	NUMERIC(18, 0)	DEFAULT 0
		,유지고0225IQA	NUMERIC(18, 0)	DEFAULT 0
		,유지율0225IQA	NUMERIC(18, 1)	DEFAULT 0.0
		,모집고02		NUMERIC(18, 0)	DEFAULT 0
		,유지고02		NUMERIC(18, 0)	DEFAULT 0
		,유지율02		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고03		NUMERIC(18, 0)	DEFAULT 0
		,유지고03		NUMERIC(18, 0)	DEFAULT 0
		,유지율03		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고04		NUMERIC(18, 0)	DEFAULT 0
		,유지고04		NUMERIC(18, 0)	DEFAULT 0
		,유지율04		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고05		NUMERIC(18, 0)	DEFAULT 0
		,유지고05		NUMERIC(18, 0)	DEFAULT 0
		,유지율05		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고06		NUMERIC(18, 0)	DEFAULT 0
		,유지고06		NUMERIC(18, 0)	DEFAULT 0
		,유지율06		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고07		NUMERIC(18, 0)	DEFAULT 0
		,유지고07		NUMERIC(18, 0)	DEFAULT 0
		,유지율07		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고08		NUMERIC(18, 0)	DEFAULT 0
		,유지고08		NUMERIC(18, 0)	DEFAULT 0
		,유지율08		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고09		NUMERIC(18, 0)	DEFAULT 0
		,유지고09		NUMERIC(18, 0)	DEFAULT 0
		,유지율09		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고10		NUMERIC(18, 0)	DEFAULT 0
		,유지고10		NUMERIC(18, 0)	DEFAULT 0
		,유지율10		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고11		NUMERIC(18, 0)	DEFAULT 0
		,유지고11		NUMERIC(18, 0)	DEFAULT 0
		,유지율11		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고12		NUMERIC(18, 0)	DEFAULT 0
		,유지고12		NUMERIC(18, 0)	DEFAULT 0
		,유지율12		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고13		NUMERIC(18, 0)	DEFAULT 0
		,유지고13		NUMERIC(18, 0)	DEFAULT 0
		,유지율13		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고14		NUMERIC(18, 0)	DEFAULT 0
		,유지고14		NUMERIC(18, 0)	DEFAULT 0
		,유지율14		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고15		NUMERIC(18, 0)	DEFAULT 0
		,유지고15		NUMERIC(18, 0)	DEFAULT 0
		,유지율15		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고16		NUMERIC(18, 0)	DEFAULT 0
		,유지고16		NUMERIC(18, 0)	DEFAULT 0
		,유지율16		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고17		NUMERIC(18, 0)	DEFAULT 0
		,유지고17		NUMERIC(18, 0)	DEFAULT 0
		,유지율17		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고18		NUMERIC(18, 0)	DEFAULT 0
		,유지고18		NUMERIC(18, 0)	DEFAULT 0
		,유지율18		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고19		NUMERIC(18, 0)	DEFAULT 0
		,유지고19		NUMERIC(18, 0)	DEFAULT 0
		,유지율19		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고20		NUMERIC(18, 0)	DEFAULT 0
		,유지고20		NUMERIC(18, 0)	DEFAULT 0
		,유지율20		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고21		NUMERIC(18, 0)	DEFAULT 0
		,유지고21		NUMERIC(18, 0)	DEFAULT 0
		,유지율21		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고22		NUMERIC(18, 0)	DEFAULT 0
		,유지고22		NUMERIC(18, 0)	DEFAULT 0
		,유지율22		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고23		NUMERIC(18, 0)	DEFAULT 0
		,유지고23		NUMERIC(18, 0)	DEFAULT 0
		,유지율23		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고24		NUMERIC(18, 0)	DEFAULT 0
		,유지고24		NUMERIC(18, 0)	DEFAULT 0
		,유지율24		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고25		NUMERIC(18, 0)	DEFAULT 0
		,유지고25		NUMERIC(18, 0)	DEFAULT 0
		,유지율25		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고35		NUMERIC(18, 0)	DEFAULT 0
		,유지고35		NUMERIC(18, 0)	DEFAULT 0
		,유지율35		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고37		NUMERIC(18, 0)	DEFAULT 0
		,유지고37		NUMERIC(18, 0)	DEFAULT 0
		,유지율37		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고49		NUMERIC(18, 0)	DEFAULT 0
		,유지고49		NUMERIC(18, 0)	DEFAULT 0
		,유지율49		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고61		NUMERIC(18, 0)	DEFAULT 0
		,유지고61		NUMERIC(18, 0)	DEFAULT 0
		,유지율61		NUMERIC(18, 1)	DEFAULT 0.0
		,순서3			NUMERIC(18, 0)	DEFAULT 0
		,순서4			NUMERIC(18, 0)	DEFAULT 0
	)

	CREATE TABLE #보험사별_유지율(
		사원코드	VARCHAR(10)
		,유지율구분	INT
		,모집고		FLOAT
		,유지고		FLOAT
		,직책코드  VARCHAR(10)
		,사원구분  VARCHAR(10)
		,재직구분  VARCHAR(10)
		,위촉차월수	INT
	)

	CREATE TABLE #보험사별_유지율_IQA(
		사원코드	   VARCHAR(10)
		,유지율구분	   INT
		,모집고		   FLOAT
		,유지고		   FLOAT
		,직책코드      VARCHAR(10)
		,사원구분      VARCHAR(10)
		,재직구분      VARCHAR(10)
		,위촉차월수	   INT
		,유지율구분명  VARCHAR(20)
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
			,dbo.UFN_GET_위촉차월수(A.사원코드, @산출년월 + '01') AS 위촉차월수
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

	-- 유지율 기초 데이터에 집계 대상 사원 재집계
	-----------------------------------------------------------------------//시작
	--1.확정/응당 및 확정2 ~ 25 자료 존재하는 FP 추가
	SELECT DISTINCT AA.사원코드
	  INTO #추가대상자선정
	  FROM 
	       (
	        SELECT	DISTINCT B.사원코드
	        FROM	계약_유지율_보험사항목별 AS B
	        WHERE	B.산출년월 = @산출년월
	        AND		B.유지율구분 LIKE @월마감기준 + '%'
	        AND		B.유지율구분 NOT LIKE '%~%'
	        AND		(CASE WHEN @사원코드 = '' THEN '1' ELSE B.사원코드 END)
	        =		(CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드 END)
	        UNION ALL
	        SELECT	DISTINCT B.사원코드
	        FROM	계약_유지율_보험사항목별 AS B
	        WHERE	B.산출년월 = @산출년월
	        AND		B.유지율구분 LIKE '확정%'
	        AND		B.유지율구분 NOT LIKE '%~%'
	        AND		(CASE WHEN @사원코드 = '' THEN '1' ELSE B.사원코드 END)
	        =		(CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드 END)
			) AA
    WHERE   NOT EXISTS(SELECT 'X' FROM #사원마스터 WHERE 사원코드 = AA.사원코드)

	--2.추가대상자 자료 저장
	INSERT INTO #사원마스터(본부, 지점, 팀, 본부명, 지점명, 팀명, 사원코드, 사원명
	                   ,사원구분, 재직구분, 재직상세, 재직상세명,직책코드, 직책명,위촉차월수
			           ,순서3, 순서4)
	SELECT	B.본부, B.지점, B.팀, B.본부명, B.지점명, B.팀명, B.사원코드, B.사원명
	        ,ISNULL(B.사원구분, '') AS 사원구분
			,ISNULL(B.재직구분, '') AS 재직구분
			,ISNULL(B.재직상세, '') AS 재직상세
	        ,DBO.UFN_GET_NMCODE('HU212', B.재직상세) AS 재직상세명
			,B.직책코드_new AS 직책코드
			,B.직책명_new   AS 직책명
			,dbo.UFN_GET_위촉차월수(A.사원코드, @산출년월 + '01') AS 위촉차월수			
			,ORG.순서3      AS 순서3
			,10             AS 순서4
	FROM	#추가대상자선정 A
            INNER JOIN 사원마스터V AS B   ON A.사원코드 = B.사원코드
			INNER JOIN #점포       AS ORG ON B.직상점포코드 = ORG.점포코드
	WHERE   ISNULL(B.본부, '') <> ''
	AND		(CASE WHEN @재직구분 = '' THEN '1' ELSE ISNULL(B.재직상세, '') END)
	=		(CASE WHEN @재직구분 = '' THEN '1' ELSE @재직구분 END)

    DROP TABLE #추가대상자선정;
	-----------------------------------------------------------------------//끝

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

	--1.재적인원수 기준 자료 저장
	-----------------------------------------------------------------------//시작	
	INSERT INTO #유지율(본부코드, 지점코드, 팀코드, 본부명, 지점명, 팀명, 사원코드, 사원명, 재직구분명, 직책명
			,순서3, 순서4)
	SELECT	본부, 지점, 팀, 본부명, 지점명, 팀명, 사원코드, 사원명, 재직상세명, 직책명
			,순서3, 순서4
	FROM	#사원마스터
	-----------------------------------------------------------------------//끝

	-- 전체 유지율 데이터 집계
	SELECT	CONVERT(INT, SUBSTRING(유지율구분, 3, LEN(유지율구분))) AS 유지율구분
			,SUM(모집고) AS 모집고
			,SUM(유지고) AS 유지고
	INTO	#유지율_전체
	FROM	계약_유지율_보험사항목별
	WHERE	산출년월 = @산출년월
	AND		유지율구분 LIKE @월마감기준 + '%'
	AND		유지율구분 NOT LIKE '%~%'
	GROUP BY 유지율구분

	-- 전체 유지율 데이터 집계
	SELECT	CONVERT(INT, SUBSTRING(유지율구분, 3, LEN(유지율구분))) AS 유지율구분
			,SUM(모집고) AS 모집고
			,SUM(유지고) AS 유지고
	INTO	#유지율IQA_전체
	FROM	계약_유지율_보험사항목별
	WHERE	산출년월 = @산출년월
	AND		유지율구분 LIKE '확정%'
	AND		유지율구분 NOT LIKE '%~%'
	GROUP BY 유지율구분

	-- 사원별 유지율 데이터 집계
	-----------------------------------------------------------------//시작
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
	AND		B.유지율구분 LIKE @월마감기준 + '%'
	AND		B.유지율구분 NOT LIKE '%~%'
	GROUP BY A.사원코드, B.유지율구분
	-----------------------------------------------------------------//끝

	-- 사원별 2~25회차 IQA 집계
	-----------------------------------------------------------------//시작
	INSERT INTO #보험사별_유지율_IQA(사원코드, 유지율구분, 모집고, 유지고, 유지율구분명)
	SELECT	A.사원코드
			,225 AS 유지율구분   --,CONVERT(INT, SUBSTRING(B.유지율구분, 3, LEN(B.유지율구분))) AS 유지율구분
			,SUM(B.모집고) AS 모집고
			,SUM(B.유지고) AS 유지고
			,MAX(LTRIM(RTRIM(B.유지율구분))) AS 유지율구분명
	FROM	#유지율 AS A
	INNER JOIN
			계약_유지율_보험사항목별 AS B
	ON		A.사원코드 = B.사원코드
	WHERE	B.산출년월 = @산출년월
	AND		LTRIM(RTRIM(B.유지율구분)) = '확정2~25'
	--AND		B.유지율구분 LIKE '확정%'
	--AND		B.유지율구분 NOT LIKE '%~%'
	GROUP BY A.사원코드

    --확정 2 ~ 25회차 자료 설정
	UPDATE	A
	SET		A.모집고0225IQA = ISNULL(B.모집고,0)
	       ,A.유지고0225IQA = ISNULL(B.유지고,0)
	FROM	#유지율 AS A
	        INNER JOIN	#보험사별_유지율_IQA AS B ON A.사원코드 = B.사원코드
	WHERE	ISNULL(B.사원코드, '') <> ''
	-----------------------------------------------------------------//끝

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
	SET		모집고0206		= ISNULL((SELECT SUM(모집고) FROM #보험사별_유지율 WHERE 유지율구분 BETWEEN 2 AND 6 AND 사원코드 = X.사원코드), 0)
			,유지고0206		= ISNULL((SELECT SUM(유지고) FROM #보험사별_유지율 WHERE 유지율구분 BETWEEN 2 AND 6 AND 사원코드 = X.사원코드), 0)
			,모집고0213		= ISNULL((SELECT SUM(모집고) FROM #보험사별_유지율 WHERE 유지율구분 BETWEEN 2 AND 13 AND 사원코드 = X.사원코드), 0)
			,유지고0213		= ISNULL((SELECT SUM(유지고) FROM #보험사별_유지율 WHERE 유지율구분 BETWEEN 2 AND 13 AND 사원코드 = X.사원코드), 0)
			,모집고0713		= ISNULL((SELECT SUM(모집고) FROM #보험사별_유지율 WHERE 유지율구분 BETWEEN 7 AND 13 AND 사원코드 = X.사원코드), 0)
			,유지고0713		= ISNULL((SELECT SUM(유지고) FROM #보험사별_유지율 WHERE 유지율구분 BETWEEN 7 AND 13 AND 사원코드 = X.사원코드), 0)
			,모집고0225		= ISNULL((SELECT SUM(모집고) FROM #보험사별_유지율 WHERE 유지율구분 BETWEEN 2 AND 25 AND 사원코드 = X.사원코드), 0)
			,유지고0225		= ISNULL((SELECT SUM(유지고) FROM #보험사별_유지율 WHERE 유지율구분 BETWEEN 2 AND 25 AND 사원코드 = X.사원코드), 0)
			--,모집고0225IQA	= ISNULL((SELECT SUM(모집고) FROM #보험사별_유지율_IQA WHERE 유지율구분 BETWEEN 2 AND 25 AND 사원코드 = X.사원코드), 0)
			--,유지고0225IQA	= ISNULL((SELECT SUM(유지고) FROM #보험사별_유지율_IQA WHERE 유지율구분 BETWEEN 2 AND 25 AND 사원코드 = X.사원코드), 0)
			,모집고02		= ISNULL((SELECT 모집고 FROM #보험사별_유지율 WHERE 유지율구분 = 2 AND 사원코드 = X.사원코드), 0)
			,유지고02		= ISNULL((SELECT 유지고 FROM #보험사별_유지율 WHERE 유지율구분 = 2 AND 사원코드 = X.사원코드), 0)
			,모집고03		= ISNULL((SELECT 모집고 FROM #보험사별_유지율 WHERE 유지율구분 = 3 AND 사원코드 = X.사원코드), 0)
			,유지고03		= ISNULL((SELECT 유지고 FROM #보험사별_유지율 WHERE 유지율구분 = 3 AND 사원코드 = X.사원코드), 0)
			,모집고04		= ISNULL((SELECT 모집고 FROM #보험사별_유지율 WHERE 유지율구분 = 4 AND 사원코드 = X.사원코드), 0)
			,유지고04		= ISNULL((SELECT 유지고 FROM #보험사별_유지율 WHERE 유지율구분 = 4 AND 사원코드 = X.사원코드), 0)
			,모집고05		= ISNULL((SELECT 모집고 FROM #보험사별_유지율 WHERE 유지율구분 = 5 AND 사원코드 = X.사원코드), 0)
			,유지고05		= ISNULL((SELECT 유지고 FROM #보험사별_유지율 WHERE 유지율구분 = 5 AND 사원코드 = X.사원코드), 0)
			,모집고06		= ISNULL((SELECT 모집고 FROM #보험사별_유지율 WHERE 유지율구분 = 6 AND 사원코드 = X.사원코드), 0)
			,유지고06		= ISNULL((SELECT 유지고 FROM #보험사별_유지율 WHERE 유지율구분 = 6 AND 사원코드 = X.사원코드), 0)
			,모집고07		= ISNULL((SELECT 모집고 FROM #보험사별_유지율 WHERE 유지율구분 = 7 AND 사원코드 = X.사원코드), 0)
			,유지고07		= ISNULL((SELECT 유지고 FROM #보험사별_유지율 WHERE 유지율구분 = 7 AND 사원코드 = X.사원코드), 0)
			,모집고08		= ISNULL((SELECT 모집고 FROM #보험사별_유지율 WHERE 유지율구분 = 8 AND 사원코드 = X.사원코드), 0)
			,유지고08		= ISNULL((SELECT 유지고 FROM #보험사별_유지율 WHERE 유지율구분 = 8 AND 사원코드 = X.사원코드), 0)
			,모집고09		= ISNULL((SELECT 모집고 FROM #보험사별_유지율 WHERE 유지율구분 = 9 AND 사원코드 = X.사원코드), 0)
			,유지고09		= ISNULL((SELECT 유지고 FROM #보험사별_유지율 WHERE 유지율구분 = 9 AND 사원코드 = X.사원코드), 0)
			,모집고10		= ISNULL((SELECT 모집고 FROM #보험사별_유지율 WHERE 유지율구분 = 10 AND 사원코드 = X.사원코드), 0)
			,유지고10		= ISNULL((SELECT 유지고 FROM #보험사별_유지율 WHERE 유지율구분 = 10 AND 사원코드 = X.사원코드), 0)
			,모집고11		= ISNULL((SELECT 모집고 FROM #보험사별_유지율 WHERE 유지율구분 = 11 AND 사원코드 = X.사원코드), 0)
			,유지고11		= ISNULL((SELECT 유지고 FROM #보험사별_유지율 WHERE 유지율구분 = 11 AND 사원코드 = X.사원코드), 0)
			,모집고12		= ISNULL((SELECT 모집고 FROM #보험사별_유지율 WHERE 유지율구분 = 12 AND 사원코드 = X.사원코드), 0)
			,유지고12		= ISNULL((SELECT 유지고 FROM #보험사별_유지율 WHERE 유지율구분 = 12 AND 사원코드 = X.사원코드), 0)
			,모집고13		= ISNULL((SELECT 모집고 FROM #보험사별_유지율 WHERE 유지율구분 = 13 AND 사원코드 = X.사원코드), 0)
			,유지고13		= ISNULL((SELECT 유지고 FROM #보험사별_유지율 WHERE 유지율구분 = 13 AND 사원코드 = X.사원코드), 0)
			,모집고14		= ISNULL((SELECT 모집고 FROM #보험사별_유지율 WHERE 유지율구분 = 14 AND 사원코드 = X.사원코드), 0)
			,유지고14		= ISNULL((SELECT 유지고 FROM #보험사별_유지율 WHERE 유지율구분 = 14 AND 사원코드 = X.사원코드), 0)
			,모집고15		= ISNULL((SELECT 모집고 FROM #보험사별_유지율 WHERE 유지율구분 = 15 AND 사원코드 = X.사원코드), 0)
			,유지고15		= ISNULL((SELECT 유지고 FROM #보험사별_유지율 WHERE 유지율구분 = 15 AND 사원코드 = X.사원코드), 0)
			,모집고16		= ISNULL((SELECT 모집고 FROM #보험사별_유지율 WHERE 유지율구분 = 16 AND 사원코드 = X.사원코드), 0)
			,유지고16		= ISNULL((SELECT 유지고 FROM #보험사별_유지율 WHERE 유지율구분 = 16 AND 사원코드 = X.사원코드), 0)
			,모집고17		= ISNULL((SELECT 모집고 FROM #보험사별_유지율 WHERE 유지율구분 = 17 AND 사원코드 = X.사원코드), 0)
			,유지고17		= ISNULL((SELECT 유지고 FROM #보험사별_유지율 WHERE 유지율구분 = 17 AND 사원코드 = X.사원코드), 0)
			,모집고18		= ISNULL((SELECT 모집고 FROM #보험사별_유지율 WHERE 유지율구분 = 18 AND 사원코드 = X.사원코드), 0)
			,유지고18		= ISNULL((SELECT 유지고 FROM #보험사별_유지율 WHERE 유지율구분 = 18 AND 사원코드 = X.사원코드), 0)
			,모집고19		= ISNULL((SELECT 모집고 FROM #보험사별_유지율 WHERE 유지율구분 = 19 AND 사원코드 = X.사원코드), 0)
			,유지고19		= ISNULL((SELECT 유지고 FROM #보험사별_유지율 WHERE 유지율구분 = 19 AND 사원코드 = X.사원코드), 0)
			,모집고20		= ISNULL((SELECT 모집고 FROM #보험사별_유지율 WHERE 유지율구분 = 20 AND 사원코드 = X.사원코드), 0)
			,유지고20		= ISNULL((SELECT 유지고 FROM #보험사별_유지율 WHERE 유지율구분 = 20 AND 사원코드 = X.사원코드), 0)
			,모집고21		= ISNULL((SELECT 모집고 FROM #보험사별_유지율 WHERE 유지율구분 = 21 AND 사원코드 = X.사원코드), 0)
			,유지고21		= ISNULL((SELECT 유지고 FROM #보험사별_유지율 WHERE 유지율구분 = 21 AND 사원코드 = X.사원코드), 0)
			,모집고22		= ISNULL((SELECT 모집고 FROM #보험사별_유지율 WHERE 유지율구분 = 22 AND 사원코드 = X.사원코드), 0)
			,유지고22		= ISNULL((SELECT 유지고 FROM #보험사별_유지율 WHERE 유지율구분 = 22 AND 사원코드 = X.사원코드), 0)
			,모집고23		= ISNULL((SELECT 모집고 FROM #보험사별_유지율 WHERE 유지율구분 = 23 AND 사원코드 = X.사원코드), 0)
			,유지고23		= ISNULL((SELECT 유지고 FROM #보험사별_유지율 WHERE 유지율구분 = 23 AND 사원코드 = X.사원코드), 0)
			,모집고24		= ISNULL((SELECT 모집고 FROM #보험사별_유지율 WHERE 유지율구분 = 24 AND 사원코드 = X.사원코드), 0)
			,유지고24		= ISNULL((SELECT 유지고 FROM #보험사별_유지율 WHERE 유지율구분 = 24 AND 사원코드 = X.사원코드), 0)
			,모집고25		= ISNULL((SELECT 모집고 FROM #보험사별_유지율 WHERE 유지율구분 = 25 AND 사원코드 = X.사원코드), 0)
			,유지고25		= ISNULL((SELECT 유지고 FROM #보험사별_유지율 WHERE 유지율구분 = 25 AND 사원코드 = X.사원코드), 0)
			,모집고35		= ISNULL((SELECT 모집고 FROM #보험사별_유지율 WHERE 유지율구분 = 35 AND 사원코드 = X.사원코드), 0)
			,유지고35		= ISNULL((SELECT 유지고 FROM #보험사별_유지율 WHERE 유지율구분 = 35 AND 사원코드 = X.사원코드), 0)
			,모집고37		= ISNULL((SELECT 모집고 FROM #보험사별_유지율 WHERE 유지율구분 = 37 AND 사원코드 = X.사원코드), 0)
			,유지고37		= ISNULL((SELECT 유지고 FROM #보험사별_유지율 WHERE 유지율구분 = 37 AND 사원코드 = X.사원코드), 0)
			,모집고49		= ISNULL((SELECT 모집고 FROM #보험사별_유지율 WHERE 유지율구분 = 49 AND 사원코드 = X.사원코드), 0)
			,유지고49		= ISNULL((SELECT 유지고 FROM #보험사별_유지율 WHERE 유지율구분 = 49 AND 사원코드 = X.사원코드), 0)
			,모집고61		= ISNULL((SELECT 모집고 FROM #보험사별_유지율 WHERE 유지율구분 = 61 AND 사원코드 = X.사원코드), 0)
			,유지고61		= ISNULL((SELECT 유지고 FROM #보험사별_유지율 WHERE 유지율구분 = 61 AND 사원코드 = X.사원코드), 0)
	FROM	#유지율 AS X

	-- 각 유지율 UPDATE
	UPDATE	X
	SET		유지율0206		= (CASE WHEN 모집고0206 = 0 OR 유지고0206 = 0 THEN 0 ELSE ROUND(((유지고0206 / 1000) / (모집고0206 / 1000)) * 100, 1, 1) END)
			,유지율0213		= (CASE WHEN 모집고0213 = 0 OR 유지고0213 = 0 THEN 0 ELSE ROUND(((유지고0213 / 1000) / (모집고0213 / 1000)) * 100, 1, 1) END)
			,유지율0713		= (CASE WHEN 모집고0713 = 0 OR 유지고0713 = 0 THEN 0 ELSE ROUND(((유지고0713 / 1000) / (모집고0713 / 1000)) * 100, 1, 1) END)
			,유지율0225		= (CASE WHEN 모집고0225 = 0 OR 유지고0225 = 0 THEN 0 ELSE ROUND(((유지고0225 / 1000) / (모집고0225 / 1000)) * 100, 1, 1) END)
			,유지율0225IQA	= (CASE WHEN 모집고0225IQA = 0 OR 유지고0225IQA = 0 THEN 0 ELSE ROUND(((유지고0225IQA / 1000) / (모집고0225IQA / 1000)) * 100, 1, 1) END)
			,유지율02		= (CASE WHEN 모집고02 = 0 OR 유지고02 = 0 THEN 0 ELSE ROUND(((유지고02 / 1000) / (모집고02 / 1000)) * 100, 1, 1) END)
			,유지율03		= (CASE WHEN 모집고03 = 0 OR 유지고03 = 0 THEN 0 ELSE ROUND(((유지고03 / 1000) / (모집고03 / 1000)) * 100, 1, 1) END)
			,유지율04		= (CASE WHEN 모집고04 = 0 OR 유지고04 = 0 THEN 0 ELSE ROUND(((유지고04 / 1000) / (모집고04 / 1000)) * 100, 1, 1) END)
			,유지율05		= (CASE WHEN 모집고05 = 0 OR 유지고05 = 0 THEN 0 ELSE ROUND(((유지고05 / 1000) / (모집고05 / 1000)) * 100, 1, 1) END)
			,유지율06		= (CASE WHEN 모집고06 = 0 OR 유지고06 = 0 THEN 0 ELSE ROUND(((유지고06 / 1000) / (모집고06 / 1000)) * 100, 1, 1) END)
			,유지율07		= (CASE WHEN 모집고07 = 0 OR 유지고07 = 0 THEN 0 ELSE ROUND(((유지고07 / 1000) / (모집고07 / 1000)) * 100, 1, 1) END)
			,유지율08		= (CASE WHEN 모집고08 = 0 OR 유지고08 = 0 THEN 0 ELSE ROUND(((유지고08 / 1000) / (모집고08 / 1000)) * 100, 1, 1) END)
			,유지율09		= (CASE WHEN 모집고09 = 0 OR 유지고09 = 0 THEN 0 ELSE ROUND(((유지고09 / 1000) / (모집고09 / 1000)) * 100, 1, 1) END)
			,유지율10		= (CASE WHEN 모집고10 = 0 OR 유지고10 = 0 THEN 0 ELSE ROUND(((유지고10 / 1000) / (모집고10 / 1000)) * 100, 1, 1) END)
			,유지율11		= (CASE WHEN 모집고11 = 0 OR 유지고11 = 0 THEN 0 ELSE ROUND(((유지고11 / 1000) / (모집고11 / 1000)) * 100, 1, 1) END)
			,유지율12		= (CASE WHEN 모집고12 = 0 OR 유지고12 = 0 THEN 0 ELSE ROUND(((유지고12 / 1000) / (모집고12 / 1000)) * 100, 1, 1) END)
			,유지율13		= (CASE WHEN 모집고13 = 0 OR 유지고13 = 0 THEN 0 ELSE ROUND(((유지고13 / 1000) / (모집고13 / 1000)) * 100, 1, 1) END)
			,유지율14		= (CASE WHEN 모집고14 = 0 OR 유지고14 = 0 THEN 0 ELSE ROUND(((유지고14 / 1000) / (모집고14 / 1000)) * 100, 1, 1) END)
			,유지율15		= (CASE WHEN 모집고15 = 0 OR 유지고15 = 0 THEN 0 ELSE ROUND(((유지고15 / 1000) / (모집고15 / 1000)) * 100, 1, 1) END)
			,유지율16		= (CASE WHEN 모집고16 = 0 OR 유지고16 = 0 THEN 0 ELSE ROUND(((유지고16 / 1000) / (모집고16 / 1000)) * 100, 1, 1) END)
			,유지율17		= (CASE WHEN 모집고17 = 0 OR 유지고17 = 0 THEN 0 ELSE ROUND(((유지고17 / 1000) / (모집고17 / 1000)) * 100, 1, 1) END)
			,유지율18		= (CASE WHEN 모집고18 = 0 OR 유지고18 = 0 THEN 0 ELSE ROUND(((유지고18 / 1000) / (모집고18 / 1000)) * 100, 1, 1) END)
			,유지율19		= (CASE WHEN 모집고19 = 0 OR 유지고19 = 0 THEN 0 ELSE ROUND(((유지고19 / 1000) / (모집고19 / 1000)) * 100, 1, 1) END)
			,유지율20		= (CASE WHEN 모집고20 = 0 OR 유지고20 = 0 THEN 0 ELSE ROUND(((유지고20 / 1000) / (모집고20 / 1000)) * 100, 1, 1) END)
			,유지율21		= (CASE WHEN 모집고21 = 0 OR 유지고21 = 0 THEN 0 ELSE ROUND(((유지고21 / 1000) / (모집고21 / 1000)) * 100, 1, 1) END)
			,유지율22		= (CASE WHEN 모집고22 = 0 OR 유지고22 = 0 THEN 0 ELSE ROUND(((유지고22 / 1000) / (모집고22 / 1000)) * 100, 1, 1) END)
			,유지율23		= (CASE WHEN 모집고23 = 0 OR 유지고23 = 0 THEN 0 ELSE ROUND(((유지고23 / 1000) / (모집고23 / 1000)) * 100, 1, 1) END)
			,유지율24		= (CASE WHEN 모집고24 = 0 OR 유지고24 = 0 THEN 0 ELSE ROUND(((유지고24 / 1000) / (모집고24 / 1000)) * 100, 1, 1) END)
			,유지율25		= (CASE WHEN 모집고25 = 0 OR 유지고25 = 0 THEN 0 ELSE ROUND(((유지고25 / 1000) / (모집고25 / 1000)) * 100, 1, 1) END)
			,유지율35		= (CASE WHEN 모집고35 = 0 OR 유지고35 = 0 THEN 0 ELSE ROUND(((유지고35 / 1000) / (모집고35 / 1000)) * 100, 1, 1) END)
			,유지율37		= (CASE WHEN 모집고37 = 0 OR 유지고37 = 0 THEN 0 ELSE ROUND(((유지고37 / 1000) / (모집고37 / 1000)) * 100, 1, 1) END)
			,유지율49		= (CASE WHEN 모집고49 = 0 OR 유지고49 = 0 THEN 0 ELSE ROUND(((유지고49 / 1000) / (모집고49 / 1000)) * 100, 1, 1) END)
			,유지율61		= (CASE WHEN 모집고61 = 0 OR 유지고61 = 0 THEN 0 ELSE ROUND(((유지고61 / 1000) / (모집고61 / 1000)) * 100, 1, 1) END)
	FROM	#유지율 AS X


	-- 전체 집계 (점포코드 검색 값만 무시한 전체 집계임..)
	SELECT	'' AS 본부코드, '' AS 지점코드, '' AS 팀코드, '회사전체' AS 본부명, '' AS 지점명, '' AS 팀명, '' AS 사원코드, '' AS 사원명
			,'' AS 재직구분명, '전체합계' AS 직책명
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 >= 2 AND 유지율구분 <= 6 THEN 모집고 ELSE 0 END))) AS 모집고0206
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 >= 2 AND 유지율구분 <= 6 THEN 유지고 ELSE 0 END))) AS 유지고0206
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0206
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 >= 2 AND 유지율구분 <= 13 THEN 모집고 ELSE 0 END))) AS 모집고0213
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 >= 2 AND 유지율구분 <= 13 THEN 유지고 ELSE 0 END))) AS 유지고0213
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0213
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 >= 7 AND 유지율구분 <= 13 THEN 모집고 ELSE 0 END))) AS 모집고0713
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 >= 7 AND 유지율구분 <= 13 THEN 유지고 ELSE 0 END))) AS 유지고0713
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0713
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 >= 2 AND 유지율구분 <= 25 THEN 모집고 ELSE 0 END))) AS 모집고0225
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 >= 2 AND 유지율구분 <= 25 THEN 유지고 ELSE 0 END))) AS 유지고0225
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0225
			,CONVERT(NUMERIC(18, 0), ISNULL((SELECT SUM(모집고) FROM #유지율IQA_전체 WHERE 유지율구분 BETWEEN 2 AND 25), 0)) AS 모집고0225IQA
			,CONVERT(NUMERIC(18, 0), ISNULL((SELECT SUM(유지고) FROM #유지율IQA_전체 WHERE 유지율구분 BETWEEN 2 AND 25), 0)) AS 유지고0225IQA
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0225IQA
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 2 THEN 모집고 ELSE 0 END))) AS 모집고02
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 2 THEN 유지고 ELSE 0 END))) AS 유지고02
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율02
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 3 THEN 모집고 ELSE 0 END))) AS 모집고03
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 3 THEN 유지고 ELSE 0 END))) AS 유지고03
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율03
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 4 THEN 모집고 ELSE 0 END))) AS 모집고04
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 4 THEN 유지고 ELSE 0 END))) AS 유지고04
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율04
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 5 THEN 모집고 ELSE 0 END))) AS 모집고05
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 5 THEN 유지고 ELSE 0 END))) AS 유지고05
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율05
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 6 THEN 모집고 ELSE 0 END))) AS 모집고06
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 6 THEN 유지고 ELSE 0 END))) AS 유지고06
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율06
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 7 THEN 모집고 ELSE 0 END))) AS 모집고07
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 7 THEN 유지고 ELSE 0 END))) AS 유지고07
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율07
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 8 THEN 모집고 ELSE 0 END))) AS 모집고08
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 8 THEN 유지고 ELSE 0 END))) AS 유지고08
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율08
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 9 THEN 모집고 ELSE 0 END))) AS 모집고09
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 9 THEN 유지고 ELSE 0 END))) AS 유지고09
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율09
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 10 THEN 모집고 ELSE 0 END))) AS 모집고10
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 10 THEN 유지고 ELSE 0 END))) AS 유지고10
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율10
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 11 THEN 모집고 ELSE 0 END))) AS 모집고11
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 11 THEN 유지고 ELSE 0 END))) AS 유지고11
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율11
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 12 THEN 모집고 ELSE 0 END))) AS 모집고12
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 12 THEN 유지고 ELSE 0 END))) AS 유지고12
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율12
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 13 THEN 모집고 ELSE 0 END))) AS 모집고13
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 13 THEN 유지고 ELSE 0 END))) AS 유지고13
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율13
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 14 THEN 모집고 ELSE 0 END))) AS 모집고14
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 14 THEN 유지고 ELSE 0 END))) AS 유지고14
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율14
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 15 THEN 모집고 ELSE 0 END))) AS 모집고15
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 15 THEN 유지고 ELSE 0 END))) AS 유지고15
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율15
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 16 THEN 모집고 ELSE 0 END))) AS 모집고16
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 16 THEN 유지고 ELSE 0 END))) AS 유지고16
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율16
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 17 THEN 모집고 ELSE 0 END))) AS 모집고17
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 17 THEN 유지고 ELSE 0 END))) AS 유지고17
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율17
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 18 THEN 모집고 ELSE 0 END))) AS 모집고18
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 18 THEN 유지고 ELSE 0 END))) AS 유지고18
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율18
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 19 THEN 모집고 ELSE 0 END))) AS 모집고19
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 19 THEN 유지고 ELSE 0 END))) AS 유지고19
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율19
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 20 THEN 모집고 ELSE 0 END))) AS 모집고20
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 20 THEN 유지고 ELSE 0 END))) AS 유지고20
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율20
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 21 THEN 모집고 ELSE 0 END))) AS 모집고21
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 21 THEN 유지고 ELSE 0 END))) AS 유지고21
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율21
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 22 THEN 모집고 ELSE 0 END))) AS 모집고22
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 22 THEN 유지고 ELSE 0 END))) AS 유지고22
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율22
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 23 THEN 모집고 ELSE 0 END))) AS 모집고23
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 23 THEN 유지고 ELSE 0 END))) AS 유지고23
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율23
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 24 THEN 모집고 ELSE 0 END))) AS 모집고24
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 24 THEN 유지고 ELSE 0 END))) AS 유지고24
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율24
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 25 THEN 모집고 ELSE 0 END))) AS 모집고25
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 25 THEN 유지고 ELSE 0 END))) AS 유지고25
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율25
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 35 THEN 모집고 ELSE 0 END))) AS 모집고35
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 35 THEN 유지고 ELSE 0 END))) AS 유지고35
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율35

			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 37 THEN 모집고 ELSE 0 END))) AS 모집고37
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 37 THEN 유지고 ELSE 0 END))) AS 유지고37
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율37

			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 49 THEN 모집고 ELSE 0 END))) AS 모집고49
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 49 THEN 유지고 ELSE 0 END))) AS 유지고49
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율49
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 61 THEN 모집고 ELSE 0 END))) AS 모집고61
			,CONVERT(NUMERIC(18, 0), SUM((CASE WHEN 유지율구분 = 61 THEN 유지고 ELSE 0 END))) AS 유지고61
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율61
			,1 AS 순서3, 0 AS 순서4
	INTO	#회사
	FROM	#유지율_전체

	-- 전체 유지율 UPDATE
	UPDATE	X
	SET		유지율0206		= (CASE WHEN 모집고0206 = 0 OR 유지고0206 = 0 THEN 0 ELSE ROUND(((유지고0206 / 1000) / (모집고0206 / 1000)) * 100, 1, 1) END)
			,유지율0213		= (CASE WHEN 모집고0213 = 0 OR 유지고0213 = 0 THEN 0 ELSE ROUND(((유지고0213 / 1000) / (모집고0213 / 1000)) * 100, 1, 1) END)
			,유지율0713		= (CASE WHEN 모집고0713 = 0 OR 유지고0713 = 0 THEN 0 ELSE ROUND(((유지고0713 / 1000) / (모집고0713 / 1000)) * 100, 1, 1) END)
			,유지율0225		= (CASE WHEN 모집고0225 = 0 OR 유지고0225 = 0 THEN 0 ELSE ROUND(((유지고0225 / 1000) / (모집고0225 / 1000)) * 100, 1, 1) END)
			,유지율0225IQA	= (CASE WHEN 모집고0225IQA = 0 OR 유지고0225IQA = 0 THEN 0 ELSE ROUND(((유지고0225IQA / 1000) / (모집고0225IQA / 1000)) * 100, 1, 1) END)
			,유지율02		= (CASE WHEN 모집고02 = 0 OR 유지고02 = 0 THEN 0 ELSE ROUND(((유지고02 / 1000) / (모집고02 / 1000)) * 100, 1, 1) END)
			,유지율03		= (CASE WHEN 모집고03 = 0 OR 유지고03 = 0 THEN 0 ELSE ROUND(((유지고03 / 1000) / (모집고03 / 1000)) * 100, 1, 1) END)
			,유지율04		= (CASE WHEN 모집고04 = 0 OR 유지고04 = 0 THEN 0 ELSE ROUND(((유지고04 / 1000) / (모집고04 / 1000)) * 100, 1, 1) END)
			,유지율05		= (CASE WHEN 모집고05 = 0 OR 유지고05 = 0 THEN 0 ELSE ROUND(((유지고05 / 1000) / (모집고05 / 1000)) * 100, 1, 1) END)
			,유지율06		= (CASE WHEN 모집고06 = 0 OR 유지고06 = 0 THEN 0 ELSE ROUND(((유지고06 / 1000) / (모집고06 / 1000)) * 100, 1, 1) END)
			,유지율07		= (CASE WHEN 모집고07 = 0 OR 유지고07 = 0 THEN 0 ELSE ROUND(((유지고07 / 1000) / (모집고07 / 1000)) * 100, 1, 1) END)
			,유지율08		= (CASE WHEN 모집고08 = 0 OR 유지고08 = 0 THEN 0 ELSE ROUND(((유지고08 / 1000) / (모집고08 / 1000)) * 100, 1, 1) END)
			,유지율09		= (CASE WHEN 모집고09 = 0 OR 유지고09 = 0 THEN 0 ELSE ROUND(((유지고09 / 1000) / (모집고09 / 1000)) * 100, 1, 1) END)
			,유지율10		= (CASE WHEN 모집고10 = 0 OR 유지고10 = 0 THEN 0 ELSE ROUND(((유지고10 / 1000) / (모집고10 / 1000)) * 100, 1, 1) END)
			,유지율11		= (CASE WHEN 모집고11 = 0 OR 유지고11 = 0 THEN 0 ELSE ROUND(((유지고11 / 1000) / (모집고11 / 1000)) * 100, 1, 1) END)
			,유지율12		= (CASE WHEN 모집고12 = 0 OR 유지고12 = 0 THEN 0 ELSE ROUND(((유지고12 / 1000) / (모집고12 / 1000)) * 100, 1, 1) END)
			,유지율13		= (CASE WHEN 모집고13 = 0 OR 유지고13 = 0 THEN 0 ELSE ROUND(((유지고13 / 1000) / (모집고13 / 1000)) * 100, 1, 1) END)
			,유지율14		= (CASE WHEN 모집고14 = 0 OR 유지고14 = 0 THEN 0 ELSE ROUND(((유지고14 / 1000) / (모집고14 / 1000)) * 100, 1, 1) END)
			,유지율15		= (CASE WHEN 모집고15 = 0 OR 유지고15 = 0 THEN 0 ELSE ROUND(((유지고15 / 1000) / (모집고15 / 1000)) * 100, 1, 1) END)
			,유지율16		= (CASE WHEN 모집고16 = 0 OR 유지고16 = 0 THEN 0 ELSE ROUND(((유지고16 / 1000) / (모집고16 / 1000)) * 100, 1, 1) END)
			,유지율17		= (CASE WHEN 모집고17 = 0 OR 유지고17 = 0 THEN 0 ELSE ROUND(((유지고17 / 1000) / (모집고17 / 1000)) * 100, 1, 1) END)
			,유지율18		= (CASE WHEN 모집고18 = 0 OR 유지고18 = 0 THEN 0 ELSE ROUND(((유지고18 / 1000) / (모집고18 / 1000)) * 100, 1, 1) END)
			,유지율19		= (CASE WHEN 모집고19 = 0 OR 유지고19 = 0 THEN 0 ELSE ROUND(((유지고19 / 1000) / (모집고19 / 1000)) * 100, 1, 1) END)
			,유지율20		= (CASE WHEN 모집고20 = 0 OR 유지고20 = 0 THEN 0 ELSE ROUND(((유지고20 / 1000) / (모집고20 / 1000)) * 100, 1, 1) END)
			,유지율21		= (CASE WHEN 모집고21 = 0 OR 유지고21 = 0 THEN 0 ELSE ROUND(((유지고21 / 1000) / (모집고21 / 1000)) * 100, 1, 1) END)
			,유지율22		= (CASE WHEN 모집고22 = 0 OR 유지고22 = 0 THEN 0 ELSE ROUND(((유지고22 / 1000) / (모집고22 / 1000)) * 100, 1, 1) END)
			,유지율23		= (CASE WHEN 모집고23 = 0 OR 유지고23 = 0 THEN 0 ELSE ROUND(((유지고23 / 1000) / (모집고23 / 1000)) * 100, 1, 1) END)
			,유지율24		= (CASE WHEN 모집고24 = 0 OR 유지고24 = 0 THEN 0 ELSE ROUND(((유지고24 / 1000) / (모집고24 / 1000)) * 100, 1, 1) END)
			,유지율25		= (CASE WHEN 모집고25 = 0 OR 유지고25 = 0 THEN 0 ELSE ROUND(((유지고25 / 1000) / (모집고25 / 1000)) * 100, 1, 1) END)
			,유지율35		= (CASE WHEN 모집고35 = 0 OR 유지고35 = 0 THEN 0 ELSE ROUND(((유지고35 / 1000) / (모집고35 / 1000)) * 100, 1, 1) END)
			,유지율37		= (CASE WHEN 모집고37 = 0 OR 유지고37 = 0 THEN 0 ELSE ROUND(((유지고37 / 1000) / (모집고37 / 1000)) * 100, 1, 1) END)
			,유지율49		= (CASE WHEN 모집고49 = 0 OR 유지고49 = 0 THEN 0 ELSE ROUND(((유지고49 / 1000) / (모집고49 / 1000)) * 100, 1, 1) END)
			,유지율61		= (CASE WHEN 모집고61 = 0 OR 유지고61 = 0 THEN 0 ELSE ROUND(((유지고61 / 1000) / (모집고61 / 1000)) * 100, 1, 1) END)
	FROM	#회사 AS X

	-- 본부별 집계
	SELECT	본부코드, '' AS 지점코드, '' AS 팀코드, 본부명, '' AS 지점명, '' AS 팀명, '' AS 사원코드, '' AS 사원명
			,'' AS 재직구분명, '본부합계' AS 직책명
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0206, 0))) AS 모집고0206
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0206, 0))) AS 유지고0206
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0206
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0213, 0))) AS 모집고0213
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0213, 0))) AS 유지고0213
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0213
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0713, 0))) AS 모집고0713
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0713, 0))) AS 유지고0713
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0713
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0225, 0))) AS 모집고0225
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0225, 0))) AS 유지고0225
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0225
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0225IQA, 0))) AS 모집고0225IQA
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0225IQA, 0))) AS 유지고0225IQA
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0225IQA
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고02, 0))) AS 모집고02
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고02, 0))) AS 유지고02
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율02
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고03, 0))) AS 모집고03
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고03, 0))) AS 유지고03
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율03
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고04, 0))) AS 모집고04
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고04, 0))) AS 유지고04
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율04
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고05, 0))) AS 모집고05
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고05, 0))) AS 유지고05
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율05
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고06, 0))) AS 모집고06
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고06, 0))) AS 유지고06
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율06
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고07, 0))) AS 모집고07
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고07, 0))) AS 유지고07
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율07
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고08, 0))) AS 모집고08
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고08, 0))) AS 유지고08
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율08
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고09, 0))) AS 모집고09
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고09, 0))) AS 유지고09
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율09
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고10, 0))) AS 모집고10
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고10, 0))) AS 유지고10
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율10
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고11, 0))) AS 모집고11
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고11, 0))) AS 유지고11
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율11
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고12, 0))) AS 모집고12
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고12, 0))) AS 유지고12
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율12
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고13, 0))) AS 모집고13
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고13, 0))) AS 유지고13
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율13
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고14, 0))) AS 모집고14
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고14, 0))) AS 유지고14
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율14
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고15, 0))) AS 모집고15
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고15, 0))) AS 유지고15
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율15
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고16, 0))) AS 모집고16
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고16, 0))) AS 유지고16
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율16
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고17, 0))) AS 모집고17
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고17, 0))) AS 유지고17
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율17
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고18, 0))) AS 모집고18
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고18, 0))) AS 유지고18
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율18
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고19, 0))) AS 모집고19
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고19, 0))) AS 유지고19
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율19
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고20, 0))) AS 모집고20
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고20, 0))) AS 유지고20
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율20
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고21, 0))) AS 모집고21
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고21, 0))) AS 유지고21
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율21
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고22, 0))) AS 모집고22
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고22, 0))) AS 유지고22
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율22
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고23, 0))) AS 모집고23
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고23, 0))) AS 유지고23
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율23
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고24, 0))) AS 모집고24
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고24, 0))) AS 유지고24
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율24
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고25, 0))) AS 모집고25
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고25, 0))) AS 유지고25
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율25
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고35, 0))) AS 모집고35
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고35, 0))) AS 유지고35
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율35
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고37, 0))) AS 모집고37
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고37, 0))) AS 유지고37
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율37
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고49, 0))) AS 모집고49
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고49, 0))) AS 유지고49
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율49
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고61, 0))) AS 모집고61
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고61, 0))) AS 유지고61
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율61
			,CONVERT(NUMERIC(18, 0), 0) AS 순서3, 1 AS 순서4
	INTO	#본부
	FROM	#유지율
	GROUP BY 본부코드, 본부명

	-- 본부 유지율 UPDATE
	UPDATE	X
	SET		유지율0206		= (CASE WHEN 모집고0206 = 0 OR 유지고0206 = 0 THEN 0 ELSE ROUND(((유지고0206 / 1000) / (모집고0206 / 1000)) * 100, 1, 1) END)
			,유지율0213		= (CASE WHEN 모집고0213 = 0 OR 유지고0213 = 0 THEN 0 ELSE ROUND(((유지고0213 / 1000) / (모집고0213 / 1000)) * 100, 1, 1) END)
			,유지율0713		= (CASE WHEN 모집고0713 = 0 OR 유지고0713 = 0 THEN 0 ELSE ROUND(((유지고0713 / 1000) / (모집고0713 / 1000)) * 100, 1, 1) END)
			,유지율0225		= (CASE WHEN 모집고0225 = 0 OR 유지고0225 = 0 THEN 0 ELSE ROUND(((유지고0225 / 1000) / (모집고0225 / 1000)) * 100, 1, 1) END)
			,유지율0225IQA	= (CASE WHEN 모집고0225IQA = 0 OR 유지고0225IQA = 0 THEN 0 ELSE ROUND(((유지고0225IQA / 1000) / (모집고0225IQA / 1000)) * 100, 1, 1) END)
			,유지율02		= (CASE WHEN 모집고02 = 0 OR 유지고02 = 0 THEN 0 ELSE ROUND(((유지고02 / 1000) / (모집고02 / 1000)) * 100, 1, 1) END)
			,유지율03		= (CASE WHEN 모집고03 = 0 OR 유지고03 = 0 THEN 0 ELSE ROUND(((유지고03 / 1000) / (모집고03 / 1000)) * 100, 1, 1) END)
			,유지율04		= (CASE WHEN 모집고04 = 0 OR 유지고04 = 0 THEN 0 ELSE ROUND(((유지고04 / 1000) / (모집고04 / 1000)) * 100, 1, 1) END)
			,유지율05		= (CASE WHEN 모집고05 = 0 OR 유지고05 = 0 THEN 0 ELSE ROUND(((유지고05 / 1000) / (모집고05 / 1000)) * 100, 1, 1) END)
			,유지율06		= (CASE WHEN 모집고06 = 0 OR 유지고06 = 0 THEN 0 ELSE ROUND(((유지고06 / 1000) / (모집고06 / 1000)) * 100, 1, 1) END)
			,유지율07		= (CASE WHEN 모집고07 = 0 OR 유지고07 = 0 THEN 0 ELSE ROUND(((유지고07 / 1000) / (모집고07 / 1000)) * 100, 1, 1) END)
			,유지율08		= (CASE WHEN 모집고08 = 0 OR 유지고08 = 0 THEN 0 ELSE ROUND(((유지고08 / 1000) / (모집고08 / 1000)) * 100, 1, 1) END)
			,유지율09		= (CASE WHEN 모집고09 = 0 OR 유지고09 = 0 THEN 0 ELSE ROUND(((유지고09 / 1000) / (모집고09 / 1000)) * 100, 1, 1) END)
			,유지율10		= (CASE WHEN 모집고10 = 0 OR 유지고10 = 0 THEN 0 ELSE ROUND(((유지고10 / 1000) / (모집고10 / 1000)) * 100, 1, 1) END)
			,유지율11		= (CASE WHEN 모집고11 = 0 OR 유지고11 = 0 THEN 0 ELSE ROUND(((유지고11 / 1000) / (모집고11 / 1000)) * 100, 1, 1) END)
			,유지율12		= (CASE WHEN 모집고12 = 0 OR 유지고12 = 0 THEN 0 ELSE ROUND(((유지고12 / 1000) / (모집고12 / 1000)) * 100, 1, 1) END)
			,유지율13		= (CASE WHEN 모집고13 = 0 OR 유지고13 = 0 THEN 0 ELSE ROUND(((유지고13 / 1000) / (모집고13 / 1000)) * 100, 1, 1) END)
			,유지율14		= (CASE WHEN 모집고14 = 0 OR 유지고14 = 0 THEN 0 ELSE ROUND(((유지고14 / 1000) / (모집고14 / 1000)) * 100, 1, 1) END)
			,유지율15		= (CASE WHEN 모집고15 = 0 OR 유지고15 = 0 THEN 0 ELSE ROUND(((유지고15 / 1000) / (모집고15 / 1000)) * 100, 1, 1) END)
			,유지율16		= (CASE WHEN 모집고16 = 0 OR 유지고16 = 0 THEN 0 ELSE ROUND(((유지고16 / 1000) / (모집고16 / 1000)) * 100, 1, 1) END)
			,유지율17		= (CASE WHEN 모집고17 = 0 OR 유지고17 = 0 THEN 0 ELSE ROUND(((유지고17 / 1000) / (모집고17 / 1000)) * 100, 1, 1) END)
			,유지율18		= (CASE WHEN 모집고18 = 0 OR 유지고18 = 0 THEN 0 ELSE ROUND(((유지고18 / 1000) / (모집고18 / 1000)) * 100, 1, 1) END)
			,유지율19		= (CASE WHEN 모집고19 = 0 OR 유지고19 = 0 THEN 0 ELSE ROUND(((유지고19 / 1000) / (모집고19 / 1000)) * 100, 1, 1) END)
			,유지율20		= (CASE WHEN 모집고20 = 0 OR 유지고20 = 0 THEN 0 ELSE ROUND(((유지고20 / 1000) / (모집고20 / 1000)) * 100, 1, 1) END)
			,유지율21		= (CASE WHEN 모집고21 = 0 OR 유지고21 = 0 THEN 0 ELSE ROUND(((유지고21 / 1000) / (모집고21 / 1000)) * 100, 1, 1) END)
			,유지율22		= (CASE WHEN 모집고22 = 0 OR 유지고22 = 0 THEN 0 ELSE ROUND(((유지고22 / 1000) / (모집고22 / 1000)) * 100, 1, 1) END)
			,유지율23		= (CASE WHEN 모집고23 = 0 OR 유지고23 = 0 THEN 0 ELSE ROUND(((유지고23 / 1000) / (모집고23 / 1000)) * 100, 1, 1) END)
			,유지율24		= (CASE WHEN 모집고24 = 0 OR 유지고24 = 0 THEN 0 ELSE ROUND(((유지고24 / 1000) / (모집고24 / 1000)) * 100, 1, 1) END)
			,유지율25		= (CASE WHEN 모집고25 = 0 OR 유지고25 = 0 THEN 0 ELSE ROUND(((유지고25 / 1000) / (모집고25 / 1000)) * 100, 1, 1) END)
			,유지율35		= (CASE WHEN 모집고35 = 0 OR 유지고35 = 0 THEN 0 ELSE ROUND(((유지고35 / 1000) / (모집고35 / 1000)) * 100, 1, 1) END)
			,유지율37		= (CASE WHEN 모집고37 = 0 OR 유지고37 = 0 THEN 0 ELSE ROUND(((유지고37 / 1000) / (모집고37 / 1000)) * 100, 1, 1) END)
			,유지율49		= (CASE WHEN 모집고49 = 0 OR 유지고49 = 0 THEN 0 ELSE ROUND(((유지고49 / 1000) / (모집고49 / 1000)) * 100, 1, 1) END)
			,유지율61		= (CASE WHEN 모집고61 = 0 OR 유지고61 = 0 THEN 0 ELSE ROUND(((유지고61 / 1000) / (모집고61 / 1000)) * 100, 1, 1) END)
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
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0213, 0))) AS 모집고0213
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0213, 0))) AS 유지고0213
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0213
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0713, 0))) AS 모집고0713
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0713, 0))) AS 유지고0713
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0713
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0225, 0))) AS 모집고0225
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0225, 0))) AS 유지고0225
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0225
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0225IQA, 0))) AS 모집고0225IQA
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0225IQA, 0))) AS 유지고0225IQA
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0225IQA
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고02, 0))) AS 모집고02
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고02, 0))) AS 유지고02
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율02
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고03, 0))) AS 모집고03
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고03, 0))) AS 유지고03
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율03
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고04, 0))) AS 모집고04
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고04, 0))) AS 유지고04
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율04
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고05, 0))) AS 모집고05
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고05, 0))) AS 유지고05
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율05
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고06, 0))) AS 모집고06
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고06, 0))) AS 유지고06
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율06
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고07, 0))) AS 모집고07
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고07, 0))) AS 유지고07
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율07
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고08, 0))) AS 모집고08
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고08, 0))) AS 유지고08
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율08
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고09, 0))) AS 모집고09
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고09, 0))) AS 유지고09
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율09
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고10, 0))) AS 모집고10
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고10, 0))) AS 유지고10
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율10
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고11, 0))) AS 모집고11
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고11, 0))) AS 유지고11
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율11
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고12, 0))) AS 모집고12
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고12, 0))) AS 유지고12
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율12
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고13, 0))) AS 모집고13
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고13, 0))) AS 유지고13
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율13
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고14, 0))) AS 모집고14
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고14, 0))) AS 유지고14
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율14
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고15, 0))) AS 모집고15
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고15, 0))) AS 유지고15
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율15
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고16, 0))) AS 모집고16
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고16, 0))) AS 유지고16
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율16
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고17, 0))) AS 모집고17
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고17, 0))) AS 유지고17
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율17
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고18, 0))) AS 모집고18
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고18, 0))) AS 유지고18
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율18
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고19, 0))) AS 모집고19
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고19, 0))) AS 유지고19
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율19
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고20, 0))) AS 모집고20
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고20, 0))) AS 유지고20
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율20
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고21, 0))) AS 모집고21
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고21, 0))) AS 유지고21
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율21
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고22, 0))) AS 모집고22
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고22, 0))) AS 유지고22
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율22
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고23, 0))) AS 모집고23
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고23, 0))) AS 유지고23
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율23
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고24, 0))) AS 모집고24
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고24, 0))) AS 유지고24
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율24
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고25, 0))) AS 모집고25
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고25, 0))) AS 유지고25
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율25
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고35, 0))) AS 모집고35
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고35, 0))) AS 유지고35
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율35
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고37, 0))) AS 모집고37
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고37, 0))) AS 유지고37
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율37
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고49, 0))) AS 모집고49
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고49, 0))) AS 유지고49
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율49
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고61, 0))) AS 모집고61
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고61, 0))) AS 유지고61
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율61
			,CONVERT(NUMERIC(18, 0), 0) AS 순서3, 2 AS 순서4
	INTO	#지점
	FROM	#유지율
	GROUP BY 본부코드, 본부명, 지점코드, 지점명

	-- 지점 유지율 UPDATE
	UPDATE	X
	SET		유지율0206		= (CASE WHEN 모집고0206 = 0 OR 유지고0206 = 0 THEN 0 ELSE ROUND(((유지고0206 / 1000) / (모집고0206 / 1000)) * 100, 1, 1) END)
			,유지율0213		= (CASE WHEN 모집고0213 = 0 OR 유지고0213 = 0 THEN 0 ELSE ROUND(((유지고0213 / 1000) / (모집고0213 / 1000)) * 100, 1, 1) END)
			,유지율0713		= (CASE WHEN 모집고0713 = 0 OR 유지고0713 = 0 THEN 0 ELSE ROUND(((유지고0713 / 1000) / (모집고0713 / 1000)) * 100, 1, 1) END)
			,유지율0225		= (CASE WHEN 모집고0225 = 0 OR 유지고0225 = 0 THEN 0 ELSE ROUND(((유지고0225 / 1000) / (모집고0225 / 1000)) * 100, 1, 1) END)
			,유지율0225IQA	= (CASE WHEN 모집고0225IQA = 0 OR 유지고0225IQA = 0 THEN 0 ELSE ROUND(((유지고0225IQA / 1000) / (모집고0225IQA / 1000)) * 100, 1, 1) END)
			,유지율02		= (CASE WHEN 모집고02 = 0 OR 유지고02 = 0 THEN 0 ELSE ROUND(((유지고02 / 1000) / (모집고02 / 1000)) * 100, 1, 1) END)
			,유지율03		= (CASE WHEN 모집고03 = 0 OR 유지고03 = 0 THEN 0 ELSE ROUND(((유지고03 / 1000) / (모집고03 / 1000)) * 100, 1, 1) END)
			,유지율04		= (CASE WHEN 모집고04 = 0 OR 유지고04 = 0 THEN 0 ELSE ROUND(((유지고04 / 1000) / (모집고04 / 1000)) * 100, 1, 1) END)
			,유지율05		= (CASE WHEN 모집고05 = 0 OR 유지고05 = 0 THEN 0 ELSE ROUND(((유지고05 / 1000) / (모집고05 / 1000)) * 100, 1, 1) END)
			,유지율06		= (CASE WHEN 모집고06 = 0 OR 유지고06 = 0 THEN 0 ELSE ROUND(((유지고06 / 1000) / (모집고06 / 1000)) * 100, 1, 1) END)
			,유지율07		= (CASE WHEN 모집고07 = 0 OR 유지고07 = 0 THEN 0 ELSE ROUND(((유지고07 / 1000) / (모집고07 / 1000)) * 100, 1, 1) END)
			,유지율08		= (CASE WHEN 모집고08 = 0 OR 유지고08 = 0 THEN 0 ELSE ROUND(((유지고08 / 1000) / (모집고08 / 1000)) * 100, 1, 1) END)
			,유지율09		= (CASE WHEN 모집고09 = 0 OR 유지고09 = 0 THEN 0 ELSE ROUND(((유지고09 / 1000) / (모집고09 / 1000)) * 100, 1, 1) END)
			,유지율10		= (CASE WHEN 모집고10 = 0 OR 유지고10 = 0 THEN 0 ELSE ROUND(((유지고10 / 1000) / (모집고10 / 1000)) * 100, 1, 1) END)
			,유지율11		= (CASE WHEN 모집고11 = 0 OR 유지고11 = 0 THEN 0 ELSE ROUND(((유지고11 / 1000) / (모집고11 / 1000)) * 100, 1, 1) END)
			,유지율12		= (CASE WHEN 모집고12 = 0 OR 유지고12 = 0 THEN 0 ELSE ROUND(((유지고12 / 1000) / (모집고12 / 1000)) * 100, 1, 1) END)
			,유지율13		= (CASE WHEN 모집고13 = 0 OR 유지고13 = 0 THEN 0 ELSE ROUND(((유지고13 / 1000) / (모집고13 / 1000)) * 100, 1, 1) END)
			,유지율14		= (CASE WHEN 모집고14 = 0 OR 유지고14 = 0 THEN 0 ELSE ROUND(((유지고14 / 1000) / (모집고14 / 1000)) * 100, 1, 1) END)
			,유지율15		= (CASE WHEN 모집고15 = 0 OR 유지고15 = 0 THEN 0 ELSE ROUND(((유지고15 / 1000) / (모집고15 / 1000)) * 100, 1, 1) END)
			,유지율16		= (CASE WHEN 모집고16 = 0 OR 유지고16 = 0 THEN 0 ELSE ROUND(((유지고16 / 1000) / (모집고16 / 1000)) * 100, 1, 1) END)
			,유지율17		= (CASE WHEN 모집고17 = 0 OR 유지고17 = 0 THEN 0 ELSE ROUND(((유지고17 / 1000) / (모집고17 / 1000)) * 100, 1, 1) END)
			,유지율18		= (CASE WHEN 모집고18 = 0 OR 유지고18 = 0 THEN 0 ELSE ROUND(((유지고18 / 1000) / (모집고18 / 1000)) * 100, 1, 1) END)
			,유지율19		= (CASE WHEN 모집고19 = 0 OR 유지고19 = 0 THEN 0 ELSE ROUND(((유지고19 / 1000) / (모집고19 / 1000)) * 100, 1, 1) END)
			,유지율20		= (CASE WHEN 모집고20 = 0 OR 유지고20 = 0 THEN 0 ELSE ROUND(((유지고20 / 1000) / (모집고20 / 1000)) * 100, 1, 1) END)
			,유지율21		= (CASE WHEN 모집고21 = 0 OR 유지고21 = 0 THEN 0 ELSE ROUND(((유지고21 / 1000) / (모집고21 / 1000)) * 100, 1, 1) END)
			,유지율22		= (CASE WHEN 모집고22 = 0 OR 유지고22 = 0 THEN 0 ELSE ROUND(((유지고22 / 1000) / (모집고22 / 1000)) * 100, 1, 1) END)
			,유지율23		= (CASE WHEN 모집고23 = 0 OR 유지고23 = 0 THEN 0 ELSE ROUND(((유지고23 / 1000) / (모집고23 / 1000)) * 100, 1, 1) END)
			,유지율24		= (CASE WHEN 모집고24 = 0 OR 유지고24 = 0 THEN 0 ELSE ROUND(((유지고24 / 1000) / (모집고24 / 1000)) * 100, 1, 1) END)
			,유지율25		= (CASE WHEN 모집고25 = 0 OR 유지고25 = 0 THEN 0 ELSE ROUND(((유지고25 / 1000) / (모집고25 / 1000)) * 100, 1, 1) END)
			,유지율35		= (CASE WHEN 모집고35 = 0 OR 유지고35 = 0 THEN 0 ELSE ROUND(((유지고35 / 1000) / (모집고35 / 1000)) * 100, 1, 1) END)
			,유지율37		= (CASE WHEN 모집고37 = 0 OR 유지고37 = 0 THEN 0 ELSE ROUND(((유지고37 / 1000) / (모집고37 / 1000)) * 100, 1, 1) END)
			,유지율49		= (CASE WHEN 모집고49 = 0 OR 유지고49 = 0 THEN 0 ELSE ROUND(((유지고49 / 1000) / (모집고49 / 1000)) * 100, 1, 1) END)
			,유지율61		= (CASE WHEN 모집고61 = 0 OR 유지고61 = 0 THEN 0 ELSE ROUND(((유지고61 / 1000) / (모집고61 / 1000)) * 100, 1, 1) END)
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
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0213, 0))) AS 모집고0213
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0213, 0))) AS 유지고0213
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0213
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0713, 0))) AS 모집고0713
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0713, 0))) AS 유지고0713
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0713
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0225, 0))) AS 모집고0225
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0225, 0))) AS 유지고0225
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0225
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고0225IQA, 0))) AS 모집고0225IQA
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고0225IQA, 0))) AS 유지고0225IQA
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율0225IQA
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고02, 0))) AS 모집고02
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고02, 0))) AS 유지고02
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율02
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고03, 0))) AS 모집고03
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고03, 0))) AS 유지고03
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율03
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고04, 0))) AS 모집고04
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고04, 0))) AS 유지고04
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율04
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고05, 0))) AS 모집고05
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고05, 0))) AS 유지고05
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율05
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고06, 0))) AS 모집고06
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고06, 0))) AS 유지고06
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율06
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고07, 0))) AS 모집고07
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고07, 0))) AS 유지고07
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율07
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고08, 0))) AS 모집고08
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고08, 0))) AS 유지고08
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율08
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고09, 0))) AS 모집고09
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고09, 0))) AS 유지고09
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율09
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고10, 0))) AS 모집고10
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고10, 0))) AS 유지고10
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율10
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고11, 0))) AS 모집고11
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고11, 0))) AS 유지고11
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율11
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고12, 0))) AS 모집고12
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고12, 0))) AS 유지고12
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율12
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고13, 0))) AS 모집고13
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고13, 0))) AS 유지고13
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율13
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고14, 0))) AS 모집고14
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고14, 0))) AS 유지고14
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율14
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고15, 0))) AS 모집고15
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고15, 0))) AS 유지고15
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율15
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고16, 0))) AS 모집고16
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고16, 0))) AS 유지고16
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율16
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고17, 0))) AS 모집고17
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고17, 0))) AS 유지고17
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율17
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고18, 0))) AS 모집고18
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고18, 0))) AS 유지고18
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율18
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고19, 0))) AS 모집고19
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고19, 0))) AS 유지고19
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율19
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고20, 0))) AS 모집고20
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고20, 0))) AS 유지고20
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율20
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고21, 0))) AS 모집고21
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고21, 0))) AS 유지고21
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율21
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고22, 0))) AS 모집고22
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고22, 0))) AS 유지고22
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율22
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고23, 0))) AS 모집고23
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고23, 0))) AS 유지고23
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율23
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고24, 0))) AS 모집고24
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고24, 0))) AS 유지고24
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율24
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고25, 0))) AS 모집고25
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고25, 0))) AS 유지고25
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율25
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고35, 0))) AS 모집고35
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고35, 0))) AS 유지고35
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율35
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고37, 0))) AS 모집고37
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고37, 0))) AS 유지고37
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율37
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고49, 0))) AS 모집고49
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고49, 0))) AS 유지고49
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율49
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(모집고61, 0))) AS 모집고61
			,CONVERT(NUMERIC(18, 0), SUM(ISNULL(유지고61, 0))) AS 유지고61
			,CONVERT(NUMERIC(18, 1), 0.0) AS 유지율61
			,CONVERT(NUMERIC(18, 0), 0) AS 순서3, 3 AS 순서4
	INTO	#팀
	FROM	#유지율
	GROUP BY 본부코드, 본부명, 지점코드, 지점명, 팀코드, 팀명

	-- 팀 유지율 UPDATE
	UPDATE	X
	SET		유지율0206		= (CASE WHEN 모집고0206 = 0 OR 유지고0206 = 0 THEN 0 ELSE ROUND(((유지고0206 / 1000) / (모집고0206 / 1000)) * 100, 1, 1) END)
			,유지율0213		= (CASE WHEN 모집고0213 = 0 OR 유지고0213 = 0 THEN 0 ELSE ROUND(((유지고0213 / 1000) / (모집고0213 / 1000)) * 100, 1, 1) END)
			,유지율0713		= (CASE WHEN 모집고0713 = 0 OR 유지고0713 = 0 THEN 0 ELSE ROUND(((유지고0713 / 1000) / (모집고0713 / 1000)) * 100, 1, 1) END)
			,유지율0225		= (CASE WHEN 모집고0225 = 0 OR 유지고0225 = 0 THEN 0 ELSE ROUND(((유지고0225 / 1000) / (모집고0225 / 1000)) * 100, 1, 1) END)
			,유지율0225IQA	= (CASE WHEN 모집고0225IQA = 0 OR 유지고0225IQA = 0 THEN 0 ELSE ROUND(((유지고0225IQA / 1000) / (모집고0225IQA / 1000)) * 100, 1, 1) END)
			,유지율02		= (CASE WHEN 모집고02 = 0 OR 유지고02 = 0 THEN 0 ELSE ROUND(((유지고02 / 1000) / (모집고02 / 1000)) * 100, 1, 1) END)
			,유지율03		= (CASE WHEN 모집고03 = 0 OR 유지고03 = 0 THEN 0 ELSE ROUND(((유지고03 / 1000) / (모집고03 / 1000)) * 100, 1, 1) END)
			,유지율04		= (CASE WHEN 모집고04 = 0 OR 유지고04 = 0 THEN 0 ELSE ROUND(((유지고04 / 1000) / (모집고04 / 1000)) * 100, 1, 1) END)
			,유지율05		= (CASE WHEN 모집고05 = 0 OR 유지고05 = 0 THEN 0 ELSE ROUND(((유지고05 / 1000) / (모집고05 / 1000)) * 100, 1, 1) END)
			,유지율06		= (CASE WHEN 모집고06 = 0 OR 유지고06 = 0 THEN 0 ELSE ROUND(((유지고06 / 1000) / (모집고06 / 1000)) * 100, 1, 1) END)
			,유지율07		= (CASE WHEN 모집고07 = 0 OR 유지고07 = 0 THEN 0 ELSE ROUND(((유지고07 / 1000) / (모집고07 / 1000)) * 100, 1, 1) END)
			,유지율08		= (CASE WHEN 모집고08 = 0 OR 유지고08 = 0 THEN 0 ELSE ROUND(((유지고08 / 1000) / (모집고08 / 1000)) * 100, 1, 1) END)
			,유지율09		= (CASE WHEN 모집고09 = 0 OR 유지고09 = 0 THEN 0 ELSE ROUND(((유지고09 / 1000) / (모집고09 / 1000)) * 100, 1, 1) END)
			,유지율10		= (CASE WHEN 모집고10 = 0 OR 유지고10 = 0 THEN 0 ELSE ROUND(((유지고10 / 1000) / (모집고10 / 1000)) * 100, 1, 1) END)
			,유지율11		= (CASE WHEN 모집고11 = 0 OR 유지고11 = 0 THEN 0 ELSE ROUND(((유지고11 / 1000) / (모집고11 / 1000)) * 100, 1, 1) END)
			,유지율12		= (CASE WHEN 모집고12 = 0 OR 유지고12 = 0 THEN 0 ELSE ROUND(((유지고12 / 1000) / (모집고12 / 1000)) * 100, 1, 1) END)
			,유지율13		= (CASE WHEN 모집고13 = 0 OR 유지고13 = 0 THEN 0 ELSE ROUND(((유지고13 / 1000) / (모집고13 / 1000)) * 100, 1, 1) END)
			,유지율14		= (CASE WHEN 모집고14 = 0 OR 유지고14 = 0 THEN 0 ELSE ROUND(((유지고14 / 1000) / (모집고14 / 1000)) * 100, 1, 1) END)
			,유지율15		= (CASE WHEN 모집고15 = 0 OR 유지고15 = 0 THEN 0 ELSE ROUND(((유지고15 / 1000) / (모집고15 / 1000)) * 100, 1, 1) END)
			,유지율16		= (CASE WHEN 모집고16 = 0 OR 유지고16 = 0 THEN 0 ELSE ROUND(((유지고16 / 1000) / (모집고16 / 1000)) * 100, 1, 1) END)
			,유지율17		= (CASE WHEN 모집고17 = 0 OR 유지고17 = 0 THEN 0 ELSE ROUND(((유지고17 / 1000) / (모집고17 / 1000)) * 100, 1, 1) END)
			,유지율18		= (CASE WHEN 모집고18 = 0 OR 유지고18 = 0 THEN 0 ELSE ROUND(((유지고18 / 1000) / (모집고18 / 1000)) * 100, 1, 1) END)
			,유지율19		= (CASE WHEN 모집고19 = 0 OR 유지고19 = 0 THEN 0 ELSE ROUND(((유지고19 / 1000) / (모집고19 / 1000)) * 100, 1, 1) END)
			,유지율20		= (CASE WHEN 모집고20 = 0 OR 유지고20 = 0 THEN 0 ELSE ROUND(((유지고20 / 1000) / (모집고20 / 1000)) * 100, 1, 1) END)
			,유지율21		= (CASE WHEN 모집고21 = 0 OR 유지고21 = 0 THEN 0 ELSE ROUND(((유지고21 / 1000) / (모집고21 / 1000)) * 100, 1, 1) END)
			,유지율22		= (CASE WHEN 모집고22 = 0 OR 유지고22 = 0 THEN 0 ELSE ROUND(((유지고22 / 1000) / (모집고22 / 1000)) * 100, 1, 1) END)
			,유지율23		= (CASE WHEN 모집고23 = 0 OR 유지고23 = 0 THEN 0 ELSE ROUND(((유지고23 / 1000) / (모집고23 / 1000)) * 100, 1, 1) END)
			,유지율24		= (CASE WHEN 모집고24 = 0 OR 유지고24 = 0 THEN 0 ELSE ROUND(((유지고24 / 1000) / (모집고24 / 1000)) * 100, 1, 1) END)
			,유지율25		= (CASE WHEN 모집고25 = 0 OR 유지고25 = 0 THEN 0 ELSE ROUND(((유지고25 / 1000) / (모집고25 / 1000)) * 100, 1, 1) END)
			,유지율35		= (CASE WHEN 모집고35 = 0 OR 유지고35 = 0 THEN 0 ELSE ROUND(((유지고35 / 1000) / (모집고35 / 1000)) * 100, 1, 1) END)
			,유지율37		= (CASE WHEN 모집고37 = 0 OR 유지고37 = 0 THEN 0 ELSE ROUND(((유지고37 / 1000) / (모집고37 / 1000)) * 100, 1, 1) END)
			,유지율49		= (CASE WHEN 모집고49 = 0 OR 유지고49 = 0 THEN 0 ELSE ROUND(((유지고49 / 1000) / (모집고49 / 1000)) * 100, 1, 1) END)
			,유지율61		= (CASE WHEN 모집고61 = 0 OR 유지고61 = 0 THEN 0 ELSE ROUND(((유지고61 / 1000) / (모집고61 / 1000)) * 100, 1, 1) END)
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

	DROP TABLE #보험사별_유지율_IQA;
	DROP TABLE #보험사별_유지율;
	DROP TABLE #유지율_전체;
	DROP TABLE #유지율IQA_전체;
	DROP TABLE #사원마스터;
	DROP TABLE #회사;
	DROP TABLE #본부;
	DROP TABLE #지점;
	DROP TABLE #팀;
	DROP TABLE #유지율;

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
