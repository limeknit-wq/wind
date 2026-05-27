

-- =============================================
-- Author: 김종진
-- Create date: 2017.03.02
-- Description:	시스템 현재일자

-- EXEC P_시스템일자
-- =============================================
CREATE PROCEDURE [dbo].[P_시스템일자]
AS
BEGIN
	SET NOCOUNT ON;

/*
	1 현재일자
	2 현재일자 시분 -- 로그인
	4 현재분
	5 년 ,월 ,일
	6 년월

	7 전일
	8 전월
	9 전년
*/

	DECLARE	
		@현재일자		 VARCHAR(8)
		,@현재일자시분초 VARCHAR(15)
		,@년			 VARCHAR(4)
		,@월			 VARCHAR(2)
		,@일			 VARCHAR(2)
		,@년월			 VARCHAR(6)
		,@전일			 VARCHAR(8)
		,@전월			 VARCHAR(6)
		,@전년			 VARCHAR(4)
		,@전년월		 VARCHAR(6)
		,@한달전일		 VARCHAR(8)
		,@말일			 VARCHAR(8)
		,@전월말일		 VARCHAR(8)
		,@익월			 VARCHAR(6)
		,@익월일		 VARCHAR(10)
		,@익일			 VARCHAR(10)
		,@이전월		 VARCHAR(6)
		,@이전월말일	 VARCHAR(8)

	SELECT
		@현재일자 = CONVERT(VARCHAR(8),GETDATE(),112)

	SELECT
		 @현재일자시분초 = @현재일자 + LEFT(CONVERT(VARCHAR(12),GETDATE(),114),2)
									 + SUBSTRING(CONVERT(VARCHAR(12),GETDATE(),114),4,2)
									 + SUBSTRING(CONVERT(VARCHAR(12),GETDATE(),114),7,2)
		,@년 = LEFT(@현재일자,4)
		,@월 = SUBSTRING(@현재일자,5,2)
		,@일 = RIGHT(@현재일자,2)
		,@년월 = LEFT(@현재일자,6)
		,@전일 = CONVERT(VARCHAR(8),DATEADD(DD,-1,@현재일자),112)
		,@전월 = CONVERT(VARCHAR(6),DATEADD(MM,-1,@현재일자),112)
		,@전년 = CONVERT(VARCHAR(4),DATEADD(YY,-1,@현재일자),112)
		,@전년월 = CONVERT(VARCHAR(6),DATEADD(YY,-1,@현재일자),112)
		,@한달전일 = CONVERT(VARCHAR(8),DATEADD(MM,-1,@현재일자),112)
		,@익일	= CONVERT(VARCHAR(8),DATEADD(DD,+1,@현재일자),112)
		,@익월 = CONVERT(VARCHAR(6),DATEADD(MM,+1,@현재일자),112)
		,@익월일 = CONVERT(VARCHAR(8),DATEADD(MM,+1,@현재일자),112)
		,@이전월 = CONVERT(VARCHAR(6),DATEADD(MM,-2,@현재일자),112)
		

	SELECT 
		@말일 = CONVERT(VARCHAR(8),DATEADD(DD,-1,@익월+'01'),112)
		,@전월말일 = CONVERT(VARCHAR(8),DATEADD(DD,-1,@년월+'01'),112)
		,@이전월말일 = CONVERT(VARCHAR(8),DATEADD(DD,-1,@전월+'01'),112)
	
	SELECT	
		@현재일자	AS 현재일자
		,@현재일자시분초 AS 현재일자시분초
		,@년 AS 년
		,@월 AS 월
		,@일 AS 일
		,@년월 AS 년월
		,@말일	AS 말일
		,@전일 AS 전일
		,@전월 AS 전월
		,@전년 AS 전년 
		,@전년월 AS 전년월
		,@한달전일 AS 한달전일
		,@전월말일 AS 전월말일
		,@익일 AS 익일
		,@익월 AS 익월
		,@익월일 AS 익월일
		,@이전월 AS 이전월
		,@이전월말일 AS 이전월말일
		


END

