-- =============================================
-- Author:		오종민
-- Create date: 2018.02.12
-- Description:	사원 내근자 리스트 - 연차 생성
-- =============================================
CREATE PROCEDURE [dbo].[P_SawonDeskDutyListF_내근자리스트_연차생성](
	@연차기준년도	VARCHAR(4)	= ''
	, @사원코드		VARCHAR(10)	= ''
	, @연차			INT			= 0
	, @복리			INT			= 0
	, @등록사원코드	VARCHAR(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE
		@MSG		VARCHAR(200) = ''
		,@현재년도	VARCHAR(4) = ''

	SET @현재년도 = CONVERT(VARCHAR(4),GETDATE(),112)


	IF @현재년도 > @연차기준년도
	BEGIN
		SET @MSG = @연차기준년도+'년도는 지난해 데이터라 수정할 수 없습니다.'
		RAISERROR(@MSG,16, 1, '', '', '')
		RETURN
	END

	UPDATE	A
	SET		  연차			= @연차
			, 복리			= @복리
			, 수정사원코드	= @등록사원코드
			, 수정일자		= GETDATE()
	FROM	사원_휴가이력 AS A
	WHERE	대상년도 = @연차기준년도
	AND		사원코드 = @사원코드
	
	IF @@ROWCOUNT = 0
	BEGIN

		IF EXISTS (SELECT 'X' FROM 사원_휴가이력 WHERE 대상년도 = @연차기준년도 AND 사원코드 = @사원코드)
		BEGIN
			SET @MSG = @연차기준년도+'년도 연차 및 복리는 이미 생성되었습니다.'
			RAISERROR(@MSG,16, 1, '', '', '')
			RETURN
		END

		INSERT INTO 사원_휴가이력 (
			대상년도, 사원코드, 연차, 복리, 등록사원코드, 등록일자
		) VALUES (
			@연차기준년도, @사원코드, @연차, @복리, @등록사원코드, GETDATE()
		)
	END
END
