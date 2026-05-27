-- =============================================
-- Author:		김정기
-- Create date: 2019-12-03
-- Description:	보험사소속이동신청 마스터 저장
-- =============================================
CREATE PROCEDURE [dbo].[P_boheomsaOrgMove_보험사소속이동_MST_저장]
	@구분				VARCHAR(1)	 = ''	
	, @신청일련번호		INT			 = 0 
	, @신청년월			VARCHAR(6)	 = ''
	, @보험사코드		VARCHAR(10)	 = ''
	, @신청차수			INT			 = 0
	, @마감여부			VARCHAR(1)	 = ''
	, @마감사원코드		VARCHAR(10)	 = ''
	, @비고				VARCHAR(300) = ''
	, @등록사원코드		VARCHAR(10)	 = ''
AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	IF @구분 = 'U'
	BEGIN
		
		IF EXISTS ( SELECT	'X' 
					FROM	사원_보험사소속이동
					WHERE	신청일련번호 = @신청일련번호
					AND		신청년월	 = @신청년월
					AND		보험사코드	 = @보험사코드
					AND		신청차수	 = @신청차수
					ANd		마감여부	 = 'Y'
		)BEGIN
			RAISERROR('마감된 데이터 입니다. [수정불가]',16, 1, '', '', '')
			RETURN;
		END

		UPDATE	A
		SET		마감여부		= @마감여부
				, 비고			= @비고
				, 수정사원코드	= @등록사원코드
				, 수정일자		= GETDATE()
		FROM	사원_보험사소속이동 AS A
		WHERE	신청일련번호 = @신청일련번호
		AND		신청년월	 = @신청년월
		AND		보험사코드	 = @보험사코드
		AND		신청차수	 = @신청차수

		IF @마감여부 = 'Y'
		BEGIN
			UPDATE	A
			SET		마감여부		= 'Y'
					, 비고			= @비고
					, 마감사원코드	= @등록사원코드
					, 수정사원코드	= @등록사원코드
					, 수정일자		= GETDATE()
			FROM	사원_보험사소속이동 AS A
			WHERE	신청일련번호 = @신청일련번호
			AND		신청년월	 = @신청년월
			AND		보험사코드	 = @보험사코드
			AND		신청차수	 = @신청차수	
		END

	END

	IF @구분 = 'I'
	BEGIN			
		
		INSERT INTO 사원_보험사소속이동(
			신청년월, 보험사코드, 신청차수, 마감여부, 마감사원코드, 비고, 등록사원코드, 등록일자
		)
		VALUES(
			@신청년월, @보험사코드, @신청차수, @마감여부, @마감사원코드, @비고, @등록사원코드, GETDATE()
		)

	END

	IF @구분 = 'D'
	BEGIN		
		IF EXISTS ( SELECT	'X' 
					FROM	사원_보험사소속이동
					WHERE	신청일련번호 = @신청일련번호
					AND		신청년월	 = @신청년월
					AND		보험사코드	 = @보험사코드
					AND		신청차수	 = @신청차수
					ANd		마감여부	 = 'Y'
		)BEGIN
			RAISERROR('마감된 데이터 입니다. [삭제불가]',16, 1, '', '', '')
			RETURN;
		END
		
		DELETE	A
		FROM	사원_보험사소속이동 AS A
		WHERE	신청일련번호 = @신청일련번호
		AND		신청년월	 = @신청년월
		AND		보험사코드	 = @보험사코드
		AND		신청차수	 = @신청차수

	END


    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
