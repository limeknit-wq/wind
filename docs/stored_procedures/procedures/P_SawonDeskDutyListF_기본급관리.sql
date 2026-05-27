-- =============================================
-- Author:		김정기
-- Create date: 2019.04.22
-- Description:	내근자관리_기본급관리TAB

-- =============================================
CREATE PROCEDURE [dbo].[P_SawonDeskDutyListF_기본급관리] 
	@구분			VARCHAR(1)		= ''
	, @사원코드		VARCHAR(10)		= ''
	, @기준년월		VARCHAR(6)		= ''
	, @기준급여		NUMERIC(18, 0)	= 0
	, @등록사원코드	VARCHAR(10)		= ''
AS
BEGIN
	
	SET NOCOUNT ON;

	IF @구분 = 'S'
	BEGIN
		SELECT	A.사원코드
				, B.사원명
				, B.본부명
				, B.지점명
				, B.입사일자
				, B.연차
				, B.직군코드
				, B.직책코드 AS 직책코드
				, B.직책 AS 직책명
				, A.기준년월
				, A.기준급여
		FROM	사원_내근_기본급관리 AS A (NOLOCK)
		INNER JOIN
				사원마스터V AS B (NOLOCK)
		ON		A.사원코드 = B.사원코드
		WHERE	A.사원코드 = @사원코드
		ORDER BY 기준년월 DESC
	END

	IF @구분 = 'I'
	BEGIN

		UPDATE	A
		SET		기준급여		= @기준급여
				, 수정사원코드	= @등록사원코드
				, 수정일자		= GETDATE()
		FROM	사원_내근_기본급관리 AS A (NOLOCK)
		WHERE	사원코드 = @사원코드
		AND		기준년월 = @기준년월

		IF @@ROWCOUNT <= 0
		BEGIN
			IF EXISTS ( SELECT	'X' 
						FROM	사원_내근_기본급관리 (NOLOCK)
						WHERE	사원코드 = @사원코드
						AND		기준년월 = @기준년월
			)BEGIN
						RAISERROR('이미 등록 된 급여입니다...',16, 1, '', '', '')
						RETURN;
			END

			INSERT INTO 사원_내근_기본급관리(
				사원코드, 기준년월, 기준급여, 등록사원코드, 등록일자, 수정사원코드, 수정일자
			)
			VALUES(
				@사원코드, @기준년월, @기준급여, @등록사원코드, GETDATE(), @등록사원코드, GETDATE()
			)
		END
	END

	IF @구분 = 'D'
	BEGIN
		DELETE	A
		FROM	사원_내근_기본급관리 AS A (NOLOCK)
		WHERE	사원코드 = @사원코드
		AND		기준년월 = @기준년월
	END
END
