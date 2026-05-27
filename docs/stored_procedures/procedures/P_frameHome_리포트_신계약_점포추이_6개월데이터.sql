-- =============================================
-- Author:		S.H.J
-- Create date: 2016.12.28
-- Description:	메인 차트 - 신계약, 점포추이 전일자 6개월치 일괄 생성
-- EXEC P_frameHome_리포트_신계약_점포추이_6개월데이터
-- =============================================
CREATE PROCEDURE [dbo].[P_frameHome_리포트_신계약_점포추이_6개월데이터]
 
AS
DECLARE	@당일		AS VARCHAR(8)
,		@당월		AS VARCHAR(6)
,		@1개월전	AS VARCHAR(6)
,		@2개월전	AS VARCHAR(6)
,		@3개월전	AS VARCHAR(6)
,		@4개월전	AS VARCHAR(6)
,		@5개월전	AS VARCHAR(6)

BEGIN
	 
	SET NOCOUNT ON;
	
	DELETE FROM 리포트_점포추이6개월데이터
	DELETE FROM 리포트_신계약6개월데이터

	SET @당일		=	(CONVERT(NVARCHAR(8),GETDATE(), 112))						 
	SET @당월		=	LEFT(@당일,6)								 
	SET @1개월전	=	CONVERT(NVARCHAR(6), DATEADD(MM, -1, CAST(@당일 AS DATETIME)), 112)
	SET @2개월전	=	CONVERT(NVARCHAR(6), DATEADD(MM, -2, CAST(@당일 AS DATETIME)), 112)
	SET @3개월전	=	CONVERT(NVARCHAR(6), DATEADD(MM, -3, CAST(@당일 AS DATETIME)), 112)
	SET @4개월전	=	CONVERT(NVARCHAR(6), DATEADD(MM, -4, CAST(@당일 AS DATETIME)), 112)
	SET @5개월전	=	CONVERT(NVARCHAR(6), DATEADD(MM, -5, CAST(@당일 AS DATETIME)), 112)
	 
	/****************************************************************************************************************************************************************************
	 0.테이블
	****************************************************************************************************************************************************************************/

	CREATE TABLE #TEMP_재적(  
		점포코드		VARCHAR(10)	
		, 년월			VARCHAR(6)	
		, 재적			INT DEFAULT 0
	)

	CREATE TABLE #TEMP_장기(  
		점포코드				VARCHAR(10)
		, 년월					VARCHAR(6)	
		, 월납P					NUMERIC(18, 0) DEFAULT 0
		, 유실적				NUMERIC(18, 0) DEFAULT 0
	)

	/****************************************************************************************************************************************************************************
	 1.신계약
	****************************************************************************************************************************************************************************/
	SELECT	B.지점
	,		A.보험사코드				AS 보험사		 
	,		ISNULL(SUM(A.월납P),0)		AS 금액	
				 
	INTO	#TEMP_신계약_기본자료

	FROM	계약_장기신계약업로드		A WITH(NOLOCK)
			INNER JOIN 사원마스터		B ON A.모집인사원코드 = B.사원코드
	WHERE	A.접수상태 = '접수'
	AND		A.계약일자 BETWEEN @5개월전+'01' AND @당일
	AND		A.납입방법 = '월납'
	GROUP BY B.지점, A.보험사코드

	-- 장기(생보) 금액
	INSERT INTO 리포트_신계약6개월데이터
	SELECT	지점	
	,		'장기(생보)'			AS 항목				
	,		ISNULL(SUM(금액),0)		AS 금액
	,		1
	,		GETDATE()
	FROM	#TEMP_신계약_기본자료
	WHERE	LEFT(보험사,4) = 'ISR1' 
	GROUP BY 지점

	-- 장기(손보) 금액
	INSERT INTO 리포트_신계약6개월데이터
	SELECT	지점
	,		'장기(손보)'			AS 항목	
	,		ISNULL(SUM(금액),0)		AS 금액
	,		2
	,		GETDATE()
	FROM	#TEMP_신계약_기본자료
	WHERE	LEFT(보험사,4) = 'ISR2' 
	GROUP BY 지점

	-- 장기(손보) 금액
	INSERT INTO 리포트_신계약6개월데이터
	SELECT	지점
	,		'장기계'				AS 항목	
	,		ISNULL(SUM(금액),0)		AS 금액
	,		3
	,		GETDATE()
	FROM	#TEMP_신계약_기본자료
	GROUP BY 지점

	-- 자동차 금액
	INSERT INTO 리포트_신계약6개월데이터
	SELECT	B.지점	
	,		'자동차'				AS 항목
	,		ISNULL(SUM(A.보험료),0)	AS 금액
	,		4
	,		GETDATE()
	FROM	계약_자동차신계약업로드				A  WITH(NOLOCK)
			INNER JOIN 사원마스터				B ON A.모집사원코드 = B.사원코드
	WHERE	A.영수일자 BETWEEN @5개월전+'01' AND @당일
	GROUP BY B.지점

	-- 일반화재 금액
	INSERT INTO 리포트_신계약6개월데이터
	SELECT	B.지점	
	,		'일반'						AS 항목
	,		ISNULL(SUM(A.원보험료),0)	AS 일반화재_금액
	,		5
	,		GETDATE()
	FROM	계약_일반계약업로드 a WITH(NOLOCK)
			INNER JOIN 사원마스터 b ON A.모집인사원코드 = B.사원코드
	WHERE	A.영수일자 BETWEEN @5개월전+'01' AND @당일
	AND		A.접수상태 = '접수'
	AND		A.납입주기 = '월납'
	GROUP BY B.지점

	/****************************************************************************************************************************************************************************
	 2.재적
	****************************************************************************************************************************************************************************/
	-- 당월
	INSERT INTO #TEMP_재적
	SELECT	점포코드, @당월, COUNT(*) 
	FROM	F_재적기준_사용인코드_전체기준(@당일) as j
	GROUP BY 점포코드
 
	-- 1개월전
	INSERT INTO #TEMP_재적
	SELECT	점포코드, @1개월전, COUNT(*)
	FROM	F_재적기준_사용인코드_전체기준(@1개월전+'31') as j
	GROUP BY 점포코드

	-- 2개월전
	INSERT INTO #TEMP_재적
	SELECT	점포코드, @2개월전, COUNT(*)
	FROM	F_재적기준_사용인코드_전체기준(@2개월전+'31') as j
	GROUP BY 점포코드

	-- 3개월전
	INSERT INTO #TEMP_재적
	SELECT	점포코드, @3개월전, COUNT(*)
	FROM	F_재적기준_사용인코드_전체기준(@3개월전+'31') as j
	GROUP BY 점포코드

	-- 4개월전
	INSERT INTO #TEMP_재적
	SELECT	점포코드, @4개월전, COUNT(*)
	FROM	F_재적기준_사용인코드_전체기준(@4개월전+'31') as j
	GROUP BY 점포코드

	-- 5개월전
	INSERT INTO #TEMP_재적
	SELECT	점포코드, @5개월전, COUNT(*)
	FROM	F_재적기준_사용인코드_전체기준(@5개월전+'31') as j
	GROUP BY 점포코드
	
	
	INSERT INTO 리포트_점포추이6개월데이터
	SELECT  '재적'
	,		점포코드
	,		년월	
	,		ISNULL(SUM(재적),0) 
	,		GETDATE()
	FROM	#TEMP_재적
	GROUP BY 점포코드, 년월

	/****************************************************************************************************************************************************************************
	 3.장기
	****************************************************************************************************************************************************************************/
			 
	SELECT	J.지점, J.계약월, ISNULL(SUM(J.월납P),0) AS 월납P, ISNULL(SUM(J.유실적건수),0) AS 유실적건수
	INTO	#TEMP_임시자료_장기  
	FROM	dbo.F_계약_유실적_장기_월별(@5개월전+'01',@당일,'접수') J 
	WHERE	ISNULL(지점,'') <> ''
	GROUP BY J.지점, J.계약월 

	SET @당월		=	CONVERT(NVARCHAR(6), DATEADD(MM, -1, CAST(@당일 AS DATETIME)), 112)		-- 전월		
	SET @1개월전	=	CONVERT(NVARCHAR(6), DATEADD(MM, -2, CAST(@당일 AS DATETIME)), 112)
	SET @2개월전	=	CONVERT(NVARCHAR(6), DATEADD(MM, -3, CAST(@당일 AS DATETIME)), 112)
	SET @3개월전	=	CONVERT(NVARCHAR(6), DATEADD(MM, -4, CAST(@당일 AS DATETIME)), 112)
	SET @4개월전	=	CONVERT(NVARCHAR(6), DATEADD(MM, -5, CAST(@당일 AS DATETIME)), 112)
	SET @5개월전	=	CONVERT(NVARCHAR(6), DATEADD(MM, -6, CAST(@당일 AS DATETIME)), 112)


	INSERT INTO 리포트_점포추이6개월데이터
	SELECT	'업적'
	,		지점	
	,		계약월
	,		월납P
	,		GETDATE()
	FROM	#TEMP_임시자료_장기
	--GROUP BY 지점, 계약월
	ORDER BY 지점

	INSERT INTO 리포트_점포추이6개월데이터
	SELECT	'유실적'
	,		지점	
	,		계약월
	,		유실적건수 
	,		GETDATE()
	FROM	#TEMP_임시자료_장기
	--GROUP BY 지점, 계약월
	ORDER BY 지점

	-- SELECT * FROM 리포트_신계약6개월데이터
	-- SELECT * FROM 리포트_점포추이6개월데이터
 
	-- EXEC P_frameHome_리포트_신계약_점포추이_6개월데이터

	


END

