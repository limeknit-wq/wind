-- =============================================
-- Author:		S.H.J	
-- Create date:	2016.10.07	
-- Description:	설문조사 관리 저장
-- =============================================
CREATE PROCEDURE [dbo].[P_QuestionMaster_설문조사관리_저장]
@MOD				AS NVARCHAR(1)
, @GBN				AS NVARCHAR(2)		-- M: 제목, MD: 문항, DT: 보기
, @대분류			AS INT
, @중분류			AS INT
, @소분류			AS INT
, @모드				AS NVARCHAR(50)
, @제목				AS NVARCHAR(500)
, @부제				AS NVARCHAR(500)
, @문항				AS NVARCHAR(500)
, @답변				AS NVARCHAR(500)
, @보기타입			AS NVARCHAR(50)
, @보기갯수			AS INT
, @직접입력여부		AS INT
, @점수				AS INT
, @시작일자			AS NVARCHAR(8)
, @종료일자			AS NVARCHAR(8)
, @순서				AS INT
, @사용여부			AS INT

, @등록사원코드		AS NVARCHAR(10)
 
 
AS
BEGIN
 
	SET NOCOUNT ON;

    IF @MOD = 'I'
	BEGIN
		-- 새 관리번호 생성
		IF		@GBN = 'M'	SET @대분류 = (SELECT ISNULL(MAX(대분류),0)+1 AS 코드 FROM SY_설문관리);
		ELSE IF @GBN = 'MD' SET @중분류 = (SELECT ISNULL(MAX(중분류),0)+1 AS 코드 FROM SY_설문관리);
		ELSE IF @GBN = 'DT' SET @소분류 = (SELECT ISNULL(MAX(소분류),0)+1 AS 코드 FROM SY_설문관리);
 
		INSERT INTO SY_설문관리
					( 대분류
					, 중분류
					, 소분류
					, 모드
					, 제목
					, 부제
					, 문항
					, 답변
					, 보기타입
					, 보기갯수
					, 직접입력여부
					, 점수
					, 시작일자
					, 종료일자
					, 순서
					, 사용여부
					, 등록사원코드
					, 등록일자
					, 수정사원코드
					, 수정일자
					)
		VALUES		(
					  @대분류
					, @중분류
					, @소분류
					, @모드
					, @제목
					, @부제
					, @문항
					, @답변
					, @보기타입
					, @보기갯수
					, @직접입력여부
					, @점수
					, @시작일자
					, @종료일자
					, @순서
					, @사용여부
					, @등록사원코드
					, GETDATE()
					, @등록사원코드
					, GETDATE()
					)

	END

	ELSE IF @MOD = 'U'
	BEGIN
		UPDATE	SY_설문관리
		SET		제목			= @제목
		,		부제			= @부제
		,		문항			= @문항
		,		답변			= @답변
		,		보기타입		= @보기타입
		,		보기갯수		= @보기갯수
		,		직접입력여부	= @직접입력여부
		,		점수			= @점수
		,		시작일자		= @시작일자
		,		종료일자		= @종료일자
		,		순서			= @순서
		,		사용여부		= @사용여부
 
		,		수정사원코드	= @등록사원코드
		,		수정일자		= GETDATE()

		WHERE	대분류			= @대분류
		AND		중분류			= @중분류
		AND		소분류			= @소분류
	END

	ELSE IF @MOD = 'D'
	BEGIN
		IF @GBN = 'M'
		BEGIN
			DELETE FROM	SY_설문관리
			WHERE		대분류		= @대분류
		END	

		ELSE IF @GBN = 'MD'
		BEGIN
			DELETE FROM	SY_설문관리
			WHERE		대분류		= @대분류
			AND			중분류		= @중분류
		END	
		
		ELSE IF @GBN = 'DT'
		BEGIN
			DELETE FROM	SY_설문관리
			WHERE		대분류		= @대분류
			AND			중분류		= @중분류
			AND			소분류		= @소분류
		END		
	END
END

