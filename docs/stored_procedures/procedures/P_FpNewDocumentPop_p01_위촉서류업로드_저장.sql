-- =============================================
-- Author:		김진영
-- Create date: 2019/04/23
-- Description:	위촉서류 업로드 저장
-- SELECT * FROM 사원_위촉관련서류
-- SELECT * FROM 사원_위촉서류
-- =============================================
CREATE PROCEDURE [dbo].[P_FpNewDocumentPop_p01_위촉서류업로드_저장]
@MOD					AS VARCHAR(2)	=	''
, @점포코드				AS VARCHAR(10)	=	''
, @NOEMP				AS VARCHAR(10)	=	''
, @일련번호				AS BIGINT		=	0

, @FILE_NAME			AS VARCHAR(100)	  =	''
, @FILE_URL				AS VARCHAR(200)	  =	''
										
, @등록수정사번			AS VARCHAR(10)	  =	''


AS
BEGIN
	
	SET NOCOUNT ON;

    IF @MOD = 'IU'
		BEGIN
			IF NOT EXISTS	(
									SELECT	1
									FROM	사원_위촉서류
									WHERE	사원코드 = @NOEMP
									AND		일련번호 = @일련번호
							)
			
						INSERT INTO	사원_위촉서류(

									사원코드
									, 위촉서류명
									, 파일경로

									, 등록사원코드
									, 등록일자
									, 수정사원코드
									, 수정일자
									) 
			
							VALUES ( 
									@NOEMP
									, @FILE_NAME
									, @FILE_URL	
									
									, @등록수정사번
									, GETDATE()
									, @등록수정사번
									, GETDATE()
									)
				
					 ELSE
						UPDATE	사원_위촉서류

						SET		위촉서류명			= @FILE_NAME
						,		파일경로			= @FILE_URL
						
						,		수정사원코드		= @등록수정사번
						,		수정일자			= GETDATE()
			
						WHERE	일련번호			= @일련번호
		END

		

--		IF @MOD = 'D'
--			BEGIN
--				DELETE FROM 사원_위촉서류
--				WHERE		일련번호		= @일련번호
--			END

	
END

