-- =============================================
-- Author:		김정기
-- Create date: 2019.10.16
-- Description:	입사서류 업로드 저장

-- =============================================
CREATE PROCEDURE [dbo].[P_FpNewDocumentPop_executives_p01_입사서류업로드_체크_저장]
	@점포코드				AS VARCHAR(10)	=	''
	, @사원코드				AS VARCHAR(10)	=	''
	, @입사서류코드			AS VARCHAR(3)	  =	''
	, @제출여부				AS VARCHAR(1)	  =	''						
	, @등록수정사번			AS VARCHAR(10)	  =	''
AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    
	IF NOT EXISTS(SELECT 1 FROM	사원_입사관련서류 WHERE	사원코드 = @사원코드 AND 입사서류코드 = @입사서류코드)
	BEGIN
		INSERT INTO	사원_입사관련서류(
			사원코드, 입사서류코드, 제출여부, 등록사원코드, 등록일자, 수정사원코드, 수정일자) 
		VALUES (
			@사원코드, @입사서류코드, @제출여부, @등록수정사번, GETDATE(), @등록수정사번, GETDATE()
							)
			
	END ELSE
	BEGIN
		UPDATE	사원_입사관련서류
		SET		제출여부			= @제출여부
				,수정사원코드		= @등록수정사번
				,수정일자			= GETDATE()
		WHERE	사원코드			= @사원코드
		AND		입사서류코드		= @입사서류코드
	END
	

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END


