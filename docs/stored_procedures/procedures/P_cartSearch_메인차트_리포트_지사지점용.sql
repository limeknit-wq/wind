-- =============================================
-- Author:		S.H.J
-- Create date: 2016.12.28
-- Description:	메인 차트 조회 (지사/지점용)

-- EXEC [P_cartSearch_메인차트_리포트_지사지점용] '0000000210'
-- =============================================
CREATE PROCEDURE [dbo].[P_cartSearch_메인차트_리포트_지사지점용]
@점포코드	VARCHAR(10)

AS
DECLARE	@DATE		AS VARCHAR(8)

BEGIN

	SET NOCOUNT ON;

	/****************************************************************************************************************************************************************************
	 0.테이블
	****************************************************************************************************************************************************************************/
	CREATE TABLE #TAMP_신계약실적(  
	항목			VARCHAR(10)		 
	, 금액			NUMERIC(18, 0)	DEFAULT 0 
	)

	CREATE TABLE #TAMP_월(  
	항목			VARCHAR(10)
	,년월			VARCHAR(6)
	)

	-- DROP TABLE #TAMP_항목
	CREATE TABLE #TAMP_항목(  
	항목			VARCHAR(10)	
	,순서			INT		 
	)
	
	/****************************************************************************************************************************************************************************
	 1.지사업적
	****************************************************************************************************************************************************************************/
	INSERT INTO #TAMP_항목 
	VALUES ('장기(생보)',1),('장기(손보)',2),('장기계',3),('자동차',4),('일반',5)

	SELECT	A.항목, ISNULL(SUM(A.금액),0) AS 금액, MAX(A.순서) AS 순서
	INTO	#TEMP_최종결과_지사업적
	FROM	리포트_신계약6개월데이터 A
			INNER JOIN F_ORG_TopDown_현시점(@점포코드) B ON A.점포코드 = B.점포코드
	GROUP BY A.항목
  
	SELECT  A.항목 AS 본부명, ISNULL(B.금액,0) AS 계약건수
	FROM	#TAMP_항목								A
			LEFT OUTER JOIN #TEMP_최종결과_지사업적 B ON A.항목 = B.항목
	ORDER BY ISNULL(B.순서,A.순서)
	
	/****************************************************************************************************************************************************************************
	 2.지사 접수 업적추이
	****************************************************************************************************************************************************************************/
  
	INSERT INTO #TAMP_월 --DROP TABLE #TAMP_월 
	VALUES		('업적',CONVERT(NVARCHAR(6), GETDATE(), 112))
				,('업적',CONVERT(NVARCHAR(6), DATEADD(MM, -1, GETDATE()), 112))
				,('업적',CONVERT(NVARCHAR(6), DATEADD(MM, -2, GETDATE()), 112))
				,('업적',CONVERT(NVARCHAR(6), DATEADD(MM, -3, GETDATE()), 112))
				,('업적',CONVERT(NVARCHAR(6), DATEADD(MM, -4, GETDATE()), 112))
				,('업적',CONVERT(NVARCHAR(6), DATEADD(MM, -5, GETDATE()), 112))
				,('유실적',CONVERT(NVARCHAR(6), GETDATE(), 112))
				,('유실적',CONVERT(NVARCHAR(6), DATEADD(MM, -1, GETDATE()), 112))
				,('유실적',CONVERT(NVARCHAR(6), DATEADD(MM, -2, GETDATE()), 112))
				,('유실적',CONVERT(NVARCHAR(6), DATEADD(MM, -3, GETDATE()), 112))
				,('유실적',CONVERT(NVARCHAR(6), DATEADD(MM, -4, GETDATE()), 112))
				,('유실적',CONVERT(NVARCHAR(6), DATEADD(MM, -5, GETDATE()), 112))
				,('재적',CONVERT(NVARCHAR(6), GETDATE(), 112))
				,('재적',CONVERT(NVARCHAR(6), DATEADD(MM, -1, GETDATE()), 112))
				,('재적',CONVERT(NVARCHAR(6), DATEADD(MM, -2, GETDATE()), 112))
				,('재적',CONVERT(NVARCHAR(6), DATEADD(MM, -3, GETDATE()), 112))
				,('재적',CONVERT(NVARCHAR(6), DATEADD(MM, -4, GETDATE()), 112))
				,('재적',CONVERT(NVARCHAR(6), DATEADD(MM, -5, GETDATE()), 112))
	
	-- SELECT * FROM #TAMP_월

	SELECT  A.항목, A.년월, ISNULL(SUM(A.값),0) AS 값
	INTO	#TEMP_최종결과
	FROM	리포트_점포추이6개월데이터 A  
			INNER JOIN F_ORG_TopDown_현시점(@점포코드) B ON A.점포코드 = B.점포코드
	GROUP BY A.항목, A.년월

	-- 최종쿼리
	SELECT  A.항목, A.년월, ISNULL(B.값,0) AS 값
	FROM	#TAMP_월						A
			LEFT OUTER JOIN #TEMP_최종결과	B ON A.항목 = B.항목 AND A.년월 = B.년월
	ORDER BY 년월, 항목

	 -- EXEC [P_cartSearch_메인차트_리포트_지사지점용] '0000000211'
	 
END

