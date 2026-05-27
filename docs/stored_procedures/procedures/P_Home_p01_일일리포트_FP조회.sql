-- =============================================
-- Author:		S.H.J
-- Create date: 2016.10.11
-- Description:	일일리포트 FP용 조회

-- exec P_Home_p01_일일리포트_FP조회 '206788'
-- =============================================
CREATE PROCEDURE [dbo].[P_Home_p01_일일리포트_FP조회]
@사원코드	AS VARCHAR(10)
 
AS
DECLARE	@DATE_S		AS	NVARCHAR(8)
,		@DATE_E		AS	NVARCHAR(8)

BEGIN
	 
	SET NOCOUNT ON;
	--SET ANSI_WARNINGS OFF; -- '경고: 집계 또는 다른 SET 작업에 의해 Null 값이 제거되었습니다.' 처리


	/************************************************************************************************************************************************************************************
	  0.집계성 테이블
	*************************************************************************************************************************************************************************************/
	CREATE TABLE #TAMP_신계약실적(  

		  생보_건수				INT				DEFAULT 0
		, 생보_금액				NUMERIC(18, 0)	DEFAULT 0
		, 손보_건수				INT				DEFAULT 0
		, 손보_금액				NUMERIC(18, 0)	DEFAULT 0
		, 일반화재_건수			INT				DEFAULT 0
		, 일반화재_금액			NUMERIC(18, 0)	DEFAULT 0
		, 자동차_건수			INT				DEFAULT 0
		, 자동차_금액			NUMERIC(18, 0)	DEFAULT 0

		, 매칭					VARCHAR(1)
		 
		)
	CREATE TABLE #TAMP_자동차(  

		  자동차_건수				INT				DEFAULT 0
		, 자동차_금액				NUMERIC(18, 0)	DEFAULT 0
		 
		, 매칭						VARCHAR(1)
		 
		)
	
	CREATE TABLE #TAMP_일반화재(  

		  일반화재_건수				INT				DEFAULT 0
		, 일반화재_금액				NUMERIC(18, 0)	DEFAULT 0
		 
		, 매칭						VARCHAR(1)
		 
		)

	CREATE TABLE #TAMP_월(  
		
		년도			VARCHAR(4)
		, 월			VARCHAR(2)
 
		)

	/************************************************************************************************************************************************************************************
	  1. 전일 신계약 실적
	*************************************************************************************************************************************************************************************/
	
	-- 01.신계약 차트 ===================================================================================================================================================================
	
		SET	@DATE_S = CONVERT(VARCHAR(4), DATEADD(YYYY,-1,GETDATE()), 112)	-- 전년
		SET	@DATE_E = CONVERT(VARCHAR(4), GETDATE(), 112)					-- 올해

		INSERT INTO #TAMP_월 --DROP TABLE #TAMP_월 DROP TABLE #TAMP_리쿠르팅
		VALUES		(@DATE_S,'01'),(@DATE_S,'02'),(@DATE_S,'03'),(@DATE_S,'04'),(@DATE_S,'05'),(@DATE_S,'06'),(@DATE_S,'07'),(@DATE_S,'08'),(@DATE_S,'09'),(@DATE_S,'10'),(@DATE_S,'11'),(@DATE_S,'12')
					,(@DATE_E,'01'),(@DATE_E,'02'),(@DATE_E,'03'),(@DATE_E,'04'),(@DATE_E,'05'),(@DATE_E,'06'),(@DATE_E,'07'),(@DATE_E,'08'),(@DATE_E,'09'),(@DATE_E,'10'),(@DATE_E,'11'),(@DATE_E,'12')

		SELECT 월, COUNT(*) as 계약건수
		INTO	#TAMP_자동차계약
		FROM (	SELECT	LEFT(A.계약일자,6) AS 월,  a.보험사코드, a.증권번호, a.계약일자
				FROM	계약_장기신계약업로드	a WITH(NOLOCK)
					 	INNER JOIN 사원마스터v	b ON A.모집인사원코드 = B.사원코드 
				WHERE	LEFT(A.계약일자,4) BETWEEN  @DATE_S AND @DATE_E
				AND		B.사원코드 = @사원코드
				
				UNION ALL
				SELECT	LEFT(A.계약일자,6) AS 월,  a.보험사코드, a.증권번호, a.계약일자
				FROM	계약_일반계약업로드			A
						INNER JOIN 사원마스터v		B ON A.모집인사원코드 = B.사원코드 
				WHERE	LEFT(A.계약일자,4) BETWEEN  @DATE_S AND @DATE_E
				AND		B.사원코드 = @사원코드
			 
				UNION ALL
				SELECT	LEFT(A.보험개시일자,6) AS 월, a.보험사코드, a.증권번호, a.보험개시일자
				FROM	계약_자동차신계약업로드		A
						INNER JOIN 사원마스터v				B ON A.모집사원코드 = B.사원코드
				WHERE	LEFT(A.보험개시일자,4) BETWEEN  @DATE_S AND @DATE_E
				AND		B.사원코드 = @사원코드
		
		)DD

		GROUP BY 월 


		-- 차트 최종 결과
		SELECT	(CASE WHEN a.년도 = @DATE_S THEN '전년' ELSE '당해' END ) AS 구분
				, a.월
				, B.계약건수	as 인원
		FROM	#TAMP_월 A
				LEFT OUTER JOIN #TAMP_자동차계약 B ON A.년도 = LEFT(B.월,4) and A.월 = SUBSTRING(B.월,5,2)
		GROUP BY A.년도, A.월, B.계약건수 
		ORDER BY A.년도, A.월, B.계약건수
 
	-- 02.신계약 건수, 금액 =============================================================================================================================================================
		
		SET	@DATE_S = CONVERT(VARCHAR(6), GETDATE(), 112)+'01'				-- 당월 1일
		SET	@DATE_E = CONVERT(VARCHAR(8), GETDATE(), 112)					-- 당일

		-- 생보,손보 건수, 금액

		-- 신계약 실적 집계
		INSERT INTO #TAMP_신계약실적
		SELECT  ISNULL(COUNT(DISTINCT(CASE WHEN LEFT(A.보험사코드,4) = 'ISR1' THEN A.증권번호 ELSE NULL END)), 0) AS 생보건수  
		,		SUM(CASE WHEN LEFT(A.보험사코드,4) = 'ISR1' THEN ISNULL(A.원보험료,0) ELSE 0 END) AS 생보_금액
		,		ISNULL(COUNT(DISTINCT(CASE WHEN LEFT(A.보험사코드,4) = 'ISR2' THEN A.증권번호 ELSE NULL END)), 0) AS 손보건수
	 	,		SUM(CASE WHEN LEFT(A.보험사코드,4) = 'ISR2' THEN ISNULL(A.원보험료,0) ELSE 0 END) AS 손보_금액

		,		0	AS 일반화재_건수
		,		0	AS 일반화재_금액

		,		0	AS 자동차_건수
		,		0	AS 자동차_금액

		,		'A' AS 매칭

		FROM	계약_장기신계약업로드 a WITH(NOLOCK)
				INNER JOIN 사원마스터v b ON A.모집인사원코드 = B.사원코드
		WHERE	A.계약일자 BETWEEN  @DATE_S AND @DATE_E
		AND		B.사원코드 = @사원코드

		-- 일반화재 건수, 금액
		INSERT INTO #TAMP_일반화재
		SELECT	ISNULL(COUNT(*),0)				AS 일반화재_건수  
		,		SUM(ISNULL(A.원보험료,0))	    AS 일반화재_금액

		,		'A' AS 매칭

		FROM	계약_일반계약업로드 a WITH(NOLOCK)
				INNER JOIN 사원마스터v b ON A.모집인사원코드 = B.사원코드
		WHERE	A.계약일자 BETWEEN  @DATE_S AND @DATE_E
		AND		B.사원코드 = @사원코드


		-- 자동차 건수, 금액
		INSERT INTO #TAMP_자동차
		SELECT	COUNT(*) AS 자동차_건수, SUM(A.보험료) AS 자동차_금액 , 'A' AS 매칭
		FROM	계약_자동차신계약업로드		A
				INNER JOIN 사원마스터v				B ON A.모집사원코드 = B.사원코드
		WHERE	A.보험개시일자 BETWEEN  @DATE_S AND @DATE_E
		AND		B.사원코드 = @사원코드

		-- 자동차 건수 셋팅
		UPDATE	A
		SET		A.일반화재_건수 = C.일반화재_건수
		,		A.일반화재_금액 = C.일반화재_금액
		,		A.자동차_건수	= B.자동차_건수
		,		A.자동차_금액	= B.자동차_금액 

		FROM	#TAMP_신계약실적	A
		INNER JOIN #TAMP_자동차		B ON A.매칭 = B.매칭
		INNER JOIN #TAMP_일반화재	C ON A.매칭 = C.매칭

	-- 02.최종 쿼리 =====================================================================================================================================================================

		SELECT	ISNULL(생보_건수,0)			AS 생보_건수
				, ISNULL(생보_금액,0)		AS 생보_금액
				, ISNULL(손보_건수,0)		AS 손보_건수
				, ISNULL(손보_금액,0)		AS 손보_금액
				, ISNULL(일반화재_건수,0)	AS 일반화재_건수
				, ISNULL(일반화재_금액,0)	AS 일반화재_금액
				, ISNULL(자동차_건수,0)		AS 자동차_건수
				, ISNULL(자동차_금액,0)		AS 자동차_금액
 

		FROM	#TAMP_신계약실적


	/************************************************************************************************************************************************************************************
	  2. 수금 연체건 조회 (최근 2개월치이상 넘어갈 경우) -- 2개월: 연체, 3개월: 실효
	*************************************************************************************************************************************************************************************/

	SELECT  '생보' AS 구분, B.보험사명, A.증권번호, B.계약일자, B.상품명, B.계약자명, B.원보험료, A.최종납입월도, B.최종납입일 

	FROM	계약마스터_연체v		A
			INNER JOIN 계약마스터V	B (NOLOCK) ON A.보험사코드 = B.보험사코드 AND A.증권번호 = B.증권번호
		 
	WHERE	LEFT(A.보험사코드,4) = 'ISR1'  
	AND		B.수금사원코드 = @사원코드

	UNION ALL

	SELECT  '손보' AS 구분, B.보험사명, A.증권번호, B.계약일자, B.상품명, B.계약자명, B.원보험료, A.최종납입월도, B.최종납입일

	FROM	계약마스터_연체v		A
			INNER JOIN 계약마스터V	B (NOLOCK) ON A.보험사코드 = B.보험사코드 AND A.증권번호 = B.증권번호
		 
	WHERE	LEFT(A.보험사코드,4) = 'ISR2'  
	AND		B.수금사원코드 = @사원코드


	/************************************************************************************************************************************************************************************
	  3. 자동차 만기리스트 (향후 3개월이내)
	*************************************************************************************************************************************************************************************/

	SELECT	보험사명,증권번호,상품명,계약일자,보험개시일자,보험종기일자,차량번호,계약자,피보험자,보험료,모집사원코드
	
	FROM	계약마스터_자동차2V (NOLOCK)

	WHERE	보험종기일자 BETWEEN convert(varchar(8),getdate(),112) AND convert(varchar(8),dateadd(m,+3,getdate()),112) -- 향후3개월 
	AND		모집사원코드 = @사원코드

	 
END

