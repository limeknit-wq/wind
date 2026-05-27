-- =============================================
-- Author:		S.H.J
-- Create date: 2016.10.07
-- Description:	설문조사

-- EXEC P_QuestionInvestigation_설문조사 '1'
-- =============================================
CREATE PROCEDURE [dbo].[P_QuestionInvestigation_설문조사]
@대분류			INT
AS
BEGIN
	 
	SET NOCOUNT ON;
	
	-- 타이틀 
	SELECT	제목, 부제
	FROM	SY_설문관리
	WHERE	대분류 = @대분류
	AND		중분류 = 0
	AND		소분류 = 0
	;
 
	-- 설문 내용
	SELECT	대분류
	,		중분류
	,		소분류
	,		모드
	,		(CASE WHEN 모드 = '문항' THEN '0'+CONVERT(NVARCHAR(20),(ROW_NUMBER() OVER(PARTITION BY 대분류,모드 ORDER BY 중분류,순서))) ELSE CASE WHEN 보기타입 = '텍스트박스' THEN '' ELSE '0' END END) AS 문항번호
	,		(CASE WHEN 모드 = '문항' THEN 문항 ELSE CASE WHEN 보기타입 = '텍스트박스' THEN '' ELSE '　'+답변  END END) AS 문항보기
	,		보기타입 
	,		보기갯수
	,		직접입력여부
	,		점수
	,		순서
	
	FROM	SY_설문관리
	WHERE	대분류 = @대분류
	AND		중분류 <> 0

	ORDER BY 중분류 ,소분류, 순서
	;

END

