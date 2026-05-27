-- =============================================
-- Author:		김진영
-- Create date: 2019/04/23
-- Description:	위촉서류 업로드 저장
-- SELECT * FROM 사원_위촉관련서류
-- DELETE FROM 사원_위촉관련서류 where 위촉서류코드 = 'vis' or 위촉서류코드 = 'ima'
-- SELECT * FROM 사원_위촉서류
-- =============================================
CREATE PROCEDURE [dbo].[P_FpNewDocumentPop_p01_위촉서류업로드_체크_저장]
	@점포코드				AS VARCHAR(10)	=	''
	, @사원코드				AS VARCHAR(10)	=	''

	, @위촉서류코드			AS VARCHAR(3)	  =	''
	, @제출여부				AS VARCHAR(1)	  =	''						
	, @등록수정사번			AS VARCHAR(10)	  =	''
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

    BEGIN
		IF NOT EXISTS	(
								SELECT	1
								FROM	사원_위촉관련서류
								WHERE	사원코드 = @사원코드
								AND		위촉서류코드 = @위촉서류코드
						)
			
					INSERT INTO	사원_위촉관련서류(

								사원코드
								, 위촉서류코드
								, 제출여부

								, 등록사원코드
								, 등록일자
								, 수정사원코드
								, 수정일자
								) 
			
						VALUES ( 
								@사원코드
								, @위촉서류코드
								, @제출여부
									
								, @등록수정사번
								, GETDATE()
								, @등록수정사번
								, GETDATE()
								)
				
		ELSE
						UPDATE	사원_위촉관련서류

						SET		제출여부			= @제출여부
						
						,		수정사원코드		= @등록수정사번
						,		수정일자			= GETDATE()
			
						WHERE	사원코드			= @사원코드
						AND		위촉서류코드		= @위촉서류코드
	END
END
