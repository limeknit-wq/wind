-- =============================================
-- Author:		김진영
-- Create date: 2019/02/27
-- Description: 선택교육관리 마스터
-- SELECT * FROM 준법_교육과정관리
-- =============================================
CREATE PROCEDURE [dbo].[P_EduBoardRequest_선택교육관리_마스터_저장]
@MOD					AS VARCHAR(2)	  = ''
, @일련번호				AS BIGINT		  =	0
, @교육과정명			AS VARCHAR(3)	  =	''
, @교육유형				AS VARCHAR(3)	  =	''
, @교육대상				AS VARCHAR(3)  =	''
, @교육시작일			AS VARCHAR(8)	  =	''
, @교육종료일			AS VARCHAR(8)	  =	''
, @시작시간				AS VARCHAR(6)  =	''
, @종료시간				AS VARCHAR(6)	  =	''
, @교육시간				AS VARCHAR(3)	  =	''
, @교육강사				AS VARCHAR(30)  =	''
, @교육과정일련번호		AS BIGINT		  =	0
, @비고					AS VARCHAR(500) = ''
										
, @등록수정사번			AS VARCHAR(10)	  =	''

AS
BEGIN
	
	SET NOCOUNT ON;

    IF @MOD = 'IU'
		BEGIN
			IF NOT EXISTS	(
									SELECT	1
									FROM	준법_교육과정관리
									WHERE	일련번호 = @일련번호
							)
			
						INSERT INTO	준법_교육과정관리(

									교육과정명
									, 교육유형	
									, 교육대상	
									, 교육시작일
									, 교육종료일
									, 시작시간	
									, 종료시간	
									, 교육시간	
									, 교육강사
									, 비고

									, 등록사원코드
									, 등록일자
									, 수정사원코드
									, 수정일자
									) 
			
							VALUES ( 
									@교육과정명
									, @교육유형	
									, @교육대상	
									, @교육시작일
									, @교육종료일
									, @시작시간	
									, @종료시간	
									, @교육시간	
									, @교육강사
									, @비고	

									, @등록수정사번
									, GETDATE()
									, @등록수정사번
									, GETDATE()
									)
				
					 ELSE
						UPDATE	준법_교육과정관리

						SET		교육과정명			= @교육과정명
						,		교육유형			= @교육유형	
						,		교육대상			= @교육대상	
						,		교육시작일			= @교육시작일
						,		교육종료일			= @교육종료일
						,		시작시간			= @시작시간	
						,		종료시간			= @종료시간	
						,		교육시간			= @교육시간	
						,		교육강사			= @교육강사
						,		비고				= @비고
						
						,		수정사원코드		= @등록수정사번
						,		수정일자			= GETDATE()
			
						WHERE	일련번호			= @일련번호
		END

	IF @MOD = 'D'
		BEGIN
			DELETE FROM 준법_교육과정관리
			WHERE		일련번호		= @일련번호

			DELETE FROM 준법_교육과정이수자
			WHERE		일련번호		= @교육과정일련번호

		END

	
END

