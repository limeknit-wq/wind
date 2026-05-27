-- =============================================
-- Author:		김정기
-- Create date: 2019.12.03
-- Description:	사원_내근_휴직관리TAB

-- exec P_SawonDeskDutyListF_휴직관리 's',N'M000016',NULL,NULL,NULL,N'admin'
-- =============================================
CREATE PROCEDURE [dbo].[P_SawonDeskDutyListF_휴직관리] 
	@구분			VARCHAR(1)	 = ''
	, @사원코드		VARCHAR(10)	 = ''
	, @휴직시작일자	VARCHAR(10)	 = ''
	, @휴직종료일자	VARCHAR(10)	 = ''
	, @휴직사유		VARCHAR(300) = ''
	, @등록사원코드	VARCHAR(10)	 = ''
AS
BEGIN
	
	SET NOCOUNT ON;

	IF @구분 = 'S'
	BEGIN
		SELECT	A.사원코드
				, B.사원명
				, A.휴직시작일자
				, A.휴직종료일자
				, A.휴직사유
		FROM	사원_내근_휴직관리 AS A (NOLOCK)
		INNER JOIN
				사원마스터V AS B (NOLOCK)
		ON		A.사원코드 = B.사원코드
		WHERE	A.사원코드 = @사원코드
		ORDER BY 휴직시작일자 DESC
	END

	IF @구분 = 'I'
	BEGIN

		UPDATE	A
		SET		휴직사유		= @휴직사유
				, 수정사원코드	= @등록사원코드
				, 수정일자		= GETDATE()
		FROM	사원_내근_휴직관리 AS A (NOLOCK)
		WHERE	사원코드 = @사원코드
		AND		휴직시작일자 = @휴직시작일자
		AND		휴직종료일자 = @휴직종료일자

		IF @@ROWCOUNT <= 0
		BEGIN
			IF EXISTS ( SELECT	'X' 
						FROM	사원_내근_휴직관리 (NOLOCK)
						WHERE	사원코드 = @사원코드
						AND		휴직시작일자 = @휴직시작일자
						AND		휴직종료일자 = @휴직종료일자
			)BEGIN
						RAISERROR('이미 등록 된 휴직기간입니다...',16, 1, '', '', '')
						RETURN;
			END

			INSERT INTO 사원_내근_휴직관리(
				사원코드, 휴직시작일자, 휴직종료일자, 휴직사유, 등록사원코드, 등록일자
			)
			VALUES(
				@사원코드, @휴직시작일자, @휴직종료일자, @휴직사유, @등록사원코드, GETDATE()
			)
		END
	END

	IF @구분 = 'D'
	BEGIN
		DELETE	A
		FROM	사원_내근_휴직관리 AS A (NOLOCK)
		WHERE	사원코드 = @사원코드
		AND		휴직시작일자 = @휴직시작일자
		AND		휴직종료일자 = @휴직종료일자
	END
END
