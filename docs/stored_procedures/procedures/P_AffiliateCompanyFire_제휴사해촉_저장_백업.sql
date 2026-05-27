-- =============================================
-- Author:		김정기
-- Create date: 2019-10-23
-- Description:	제휴사해촉신청서 저장
-- =============================================
Create PROCEDURE [dbo].[P_AffiliateCompanyFire_제휴사해촉_저장_백업]
	@구분						VARCHAR(1)	= 'I'
	, @해촉보험사처리_일련번호	INT			= 0
	, @해촉일련번호				INT			= 0
	, @해촉사원코드				VARCHAR(10)	= ''
	, @보험사코드				VARCHAR(10)	= ''
	, @보험사처리여부			VARCHAR(1)	= ''
	, @처리일자					VARCHAR(8)	= ''
	, @등록구분					VARCHAR(2)	= ''
	, @보험사최종해촉일			VARCHAR(10)	= ''
	, @등록사원코드				VARCHAR(10)	= ''
AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	

	IF @구분 = 'U'
	BEGIN
		
		IF EXISTS ( SELECT	'X' 
					FROM	사원_해촉자관리_보험사처리이력
					WHERE	해촉보험사처리_일련번호 = @해촉보험사처리_일련번호
					AND		해촉일련번호 = @해촉일련번호
					AND		해촉사원코드 = @해촉사원코드
					AND		보험사코드 = @보험사코드
					AND		보험사처리여부 = 'Y'
		)BEGIN
			RAISERROR('보험사 처리 여부가 완료된 것은 수정할 수 없습니다.',16, 1, '', '', '')
			RETURN;
		END

		UPDATE	A
		SET		보험사처리여부		= @보험사처리여부
				, 처리일자			= @처리일자
				, 보험사_최종해촉일 = @보험사최종해촉일
				, 등록구분			= @등록구분
				, 수정사원코드		= @등록사원코드
				, 수정일자			= GETDATE()
		FROM	사원_해촉자관리_보험사처리이력 AS A
		WHERE	해촉보험사처리_일련번호 = @해촉보험사처리_일련번호
		AND		해촉일련번호 = @해촉일련번호
		AND		해촉사원코드 = @해촉사원코드
		AND		보험사코드 = @보험사코드

		IF @보험사처리여부 = 'Y'
		BEGIN
			UPDATE	A
			SET		보험사처리여부	= 'Y'
					, 처리일자		= CONVERT(VARCHAR(8),GETDATE(),112)
					, 수정사원코드	= @등록사원코드
					, 수정일자		= GETDATE()
			FROM	사원_해촉자관리_보험사처리이력 AS A
			WHERE	해촉보험사처리_일련번호 = @해촉보험사처리_일련번호
			AND		해촉일련번호 = @해촉일련번호
			AND		해촉사원코드 = @해촉사원코드
			AND		보험사코드 = @보험사코드
		END

	END -- END OF IF @구분 : 'U'

	IF @구분 = 'I'
	BEGIN

		INSERT INTO 사원_해촉자관리_보험사처리이력(
			해촉일련번호, 해촉사원코드, 보험사코드, 보험사처리여부, 처리일자, 등록구분, 보험사_최종해촉일, 등록사원코드, 등록일자
		)
		VALUES(
			@해촉일련번호, @해촉사원코드, @보험사코드, @보험사처리여부, @처리일자, @등록구분, @보험사최종해촉일, @등록사원코드, GETDATE()
		)
		
	END -- END OF IF @구분 : 'I'

	IF @구분 = 'D'
	BEGIN

		IF EXISTS ( SELECT	'X' 
					FROM	사원_해촉자관리_보험사처리이력
					WHERE	해촉보험사처리_일련번호 = @해촉보험사처리_일련번호
					AND		해촉일련번호 = @해촉일련번호
					AND		해촉사원코드 = @해촉사원코드
					AND		보험사코드 = @보험사코드
					AND		보험사처리여부 = 'Y'
		)BEGIN
			RAISERROR('보험사 처리 여부가 완료된 것은 삭제할 수 없습니다.',16, 1, '', '', '')
			RETURN;
		END

		DELETE	A
		FROM	사원_해촉자관리_보험사처리이력 AS A
		WHERE	해촉보험사처리_일련번호 = @해촉보험사처리_일련번호
		AND		해촉일련번호 = @해촉일련번호
		AND		해촉사원코드 = @해촉사원코드
		AND		보험사코드 = @보험사코드
    END

    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

END
