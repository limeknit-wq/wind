-- =============================================
-- Author:		S.H.J
-- Create date: 2016.10.06
-- Description:	설문조사관리 조회
-- =============================================
CREATE PROCEDURE [dbo].[P_QuestionMaster_설문조사관리_조회]
@MOD		AS NVARCHAR(2)
, @대분류	AS INT
, @중분류	AS INT

, @제목		AS NVARCHAR(500)

 
AS
BEGIN
	 
	SET NOCOUNT ON;
	
	IF @MOD = 'M' -- 대분류
	BEGIN
		SELECT	대분류
		,		중분류
		,		소분류
		,		모드
		,		제목
		,		부제
		,		문항
		,		답변
		,		보기타입
		,		보기갯수
		,		직접입력여부
		,		점수
		,		시작일자
		,		종료일자
		,		순서
		,		사용여부
 
		FROM	SY_설문관리

		WHERE	중분류		= '0'
		AND		소분류		= '0'
		AND		제목		LIKE '%'+@제목+'%'

		ORDER BY 시작일자, 종료일자
	END

	ELSE IF @MOD = 'MD' -- 중분류 & 답변리스트
	BEGIN
		-- 중분류
		SELECT	대분류
		,		중분류
		,		소분류
		,		모드
		,		제목
		,		부제
		,		문항
		,		답변
		,		보기타입
		,		보기갯수
		,		직접입력여부
		,		점수
		,		시작일자
		,		종료일자
		,		순서
		,		사용여부
 
		FROM	SY_설문관리
 
		WHERE	대분류 = @대분류
		AND		중분류 <> '0'
		AND		소분류 = '0'
		;
 

	END

	ELSE IF @MOD = 'DT' -- 소분류
	BEGIN
		SELECT	대분류
		,		중분류
		,		소분류
		,		모드
		,		제목
		,		부제
		,		문항
		,		답변
		,		보기타입
		,		보기갯수
		,		직접입력여부
		,		점수
		,		시작일자
		,		종료일자
		,		순서
		,		사용여부
 
		FROM	SY_설문관리

		WHERE	대분류 = @대분류
		AND		중분류 = @중분류
		AND		소분류 <> '0'

	END
 
	 
END

