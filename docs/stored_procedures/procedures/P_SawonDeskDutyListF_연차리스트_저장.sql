-- =============================================
-- Author:		오종민
-- Create date: 2018.02.22
-- Description:	사원 내근자 리스트 - 연차 저장
-- =============================================
CREATE PROCEDURE P_SawonDeskDutyListF_연차리스트_저장(
	@구분			VARCHAR(1)	= ''
	, @사원코드		VARCHAR(10)	= ''
	, @연차년도		VARCHAR(4)	= ''
	, @연차사용일자	VARCHAR(8)	= ''
	, @연차구분		VARCHAR(1)	= ''
	, @등록사원코드	VARCHAR(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	IF @구분 = 'i'
	BEGIN
		UPDATE	A
		SET		수정사원코드	= @등록사원코드
		,		수정일자		= GETDATE()
		FROM	사원_연차관리 AS A
		WHERE	사원코드		= @사원코드
		AND		연차년도		= @연차년도
		AND		연차사용일자	= @연차사용일자
		AND		연차구분		= @연차구분

		IF @@ROWCOUNT = 0
		BEGIN
			INSERT INTO 사원_연차관리(사원코드, 연차년도, 연차사용일자, 연차구분, 등록사원코드, 수정사원코드)
			VALUES (@사원코드, @연차년도, @연차사용일자, @연차구분, @등록사원코드, @등록사원코드)
		END
	END

	IF @구분 = 'd'
	BEGIN
		DELETE	A
		FROM	사원_연차관리 AS A
		WHERE	사원코드		= @사원코드
		AND		연차년도		= @연차년도
		AND		연차사용일자	= @연차사용일자
		AND		연차구분		= @연차구분
	END
END
