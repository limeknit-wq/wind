-- =============================================
-- Author:		김진영
-- Create date: 2019/02/27
-- Description: 선택교육관리 마스터
-- SELECT * FROM 준법_교육과정이수자
-- DELETE FROM 준법_교육과정이수자
-- =============================================
CREATE PROCEDURE [dbo].[P_EduBoardRequest_선택교육관리_디테일_저장]
@MOD					AS VARCHAR(2)	  = ''
, @일련번호				AS BIGINT		  =	0
, @교육과정일련번호		AS BIGINT		  =	0
, @사원코드				AS VARCHAR(10)
, @교육이수여부			AS VARCHAR(1)
, @이수확인파일명		AS VARCHAR(100)
, @이수확인파일경로		AS VARCHAR(200)
										
, @등록수정사번			AS VARCHAR(10)	  =	''

AS
BEGIN
	
	SET NOCOUNT ON;

    IF @MOD = 'IU'
		BEGIN
			IF NOT EXISTS	(
									SELECT	1
									FROM	준법_교육과정이수자
									WHERE	일련번호 = @일련번호
							)
			
						INSERT INTO	준법_교육과정이수자(

									교육과정일련번호	
									,사원코드			
									,교육이수여부		
									,이수확인파일명	
									,이수확인파일경로	

									, 등록사원코드
									, 등록일자
									, 수정사원코드
									, 수정일자
									) 
			
							VALUES ( 
									@교육과정일련번호	
									, @사원코드			
									, @교육이수여부		
									, @이수확인파일명	
									, @이수확인파일경로	

									, @등록수정사번
									, GETDATE()
									, @등록수정사번
									, GETDATE()
									)
				
					 ELSE
						UPDATE	준법_교육과정이수자

						SET		교육이수여부		= @교육이수여부
						,		이수확인파일명		= @이수확인파일명
						,		이수확인파일경로	= @이수확인파일경로

						,		수정사원코드		= @등록수정사번
						,		수정일자			= GETDATE()
			
						WHERE	일련번호			= @일련번호
		END

	IF @MOD = 'D'
		BEGIN
			DELETE FROM 준법_교육과정이수자
			WHERE		일련번호		= @일련번호

		END

	
END

