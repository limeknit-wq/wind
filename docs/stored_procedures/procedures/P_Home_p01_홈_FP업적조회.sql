-- =============================================
-- Author:		S.H.J
-- Create date: 2016.10.11
-- Description:	일일리포트 FP용 조회

-- exec  P_Home_p01_홈_FP업적조회 '212434'
-- =============================================
CREATE PROCEDURE [dbo].[P_Home_p01_홈_FP업적조회]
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

 END
