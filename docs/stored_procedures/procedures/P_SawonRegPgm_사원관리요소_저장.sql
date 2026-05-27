-- =============================================
-- Author:		김진영
-- Create date: 2019/04/30
-- Description:	기타관리 저장
-- SELECT * FROM 사원_기타관리요소
-- =============================================
CREATE PROCEDURE [dbo].[P_SawonRegPgm_사원관리요소_저장]
@조회구분			    AS varchar(1) = ''
, @MOD					AS VARCHAR(2)	=	''
, @점포코드				AS VARCHAR(10)	=	''
, @사원코드				AS VARCHAR(10)	=	''
, @일련번호				AS BIGINT		=	0

, @구분코드				AS VARCHAR(10)	=	''
, @Fact1				AS VARCHAR(100)	=	''
, @Fact2				AS VARCHAR(200)	=	''
, @Fact3				AS VARCHAR(10)	=	''
, @Fact4				AS VARCHAR(10)	=	''
, @Fact5				AS VARCHAR(500)	=	''
, @순서					AS INT			=	0

, @등록수정사번			AS VARCHAR(10)	=	''


AS
BEGIN
	
	SET NOCOUNT ON;
	IF (@조회구분 = 'A') --기타관리요소
		
		IF @MOD = 'IU'
			BEGIN
				IF NOT EXISTS	(
										SELECT	1
										FROM	사원_기타관리요소
										WHERE	일련번호 = @일련번호
								)
			
							INSERT INTO	사원_기타관리요소(

										사원코드
										, 구분코드	
										, Fact1	
										, Fact2	
										, Fact3	
										, Fact4	
										, Fact5	
										, 순서

										, 등록사원코드
										, 등록일자
										, 수정사원코드
										, 수정일자
										) 
			
								VALUES ( 
										@사원코드
										, @구분코드	
										, @Fact1	
										, @Fact2	
										, @Fact3	
										, @Fact4	
										, @Fact5	
										, @순서	
																		
										, @등록수정사번
										, GETDATE()
										, @등록수정사번
										, GETDATE()
										)
				
							ELSE
							UPDATE	사원_기타관리요소

							SET		구분코드			= @구분코드
							,		Fact1				= @Fact1	
							,		Fact2				= @Fact2	
							,		Fact3				= @Fact3	
							,		Fact4				= @Fact4	
							,		Fact5				= @Fact5	
							,		순서				= @순서	

							,		수정사원코드		= @등록수정사번
							,		수정일자			= GETDATE()
			
							WHERE	일련번호			= @일련번호
							AND		사원코드			= @사원코드
			END

		

			IF @MOD = 'D'
				BEGIN
					DELETE FROM 사원_기타관리요소
					WHERE		일련번호		= @일련번호
				END
	
	IF (@조회구분 = 'B')   -- 수수료 요소
		IF @MOD = 'IU'
			BEGIN
				IF NOT EXISTS	(
										SELECT	1
										FROM	사원_수수료계산요소
										WHERE	일련번호 = @일련번호
								)
			
							INSERT INTO	사원_수수료계산요소(

										사원코드
										, 구분코드	
										, Fact1	
										, Fact2	
										, Fact3	
										, Fact4	
										, Fact5	
										, 순서

										, 등록사원코드
										, 등록일자
										, 수정사원코드
										, 수정일자
										) 
			
								VALUES ( 
										@사원코드
										, @구분코드	
										, @Fact1	
										, @Fact2	
										, @Fact3	
										, @Fact4	
										, @Fact5	
										, @순서	
																		
										, @등록수정사번
										, GETDATE()
										, @등록수정사번
										, GETDATE()
										)
				
							ELSE
							UPDATE	사원_수수료계산요소

							SET		구분코드			= @구분코드
							,		Fact1				= @Fact1	
							,		Fact2				= @Fact2	
							,		Fact3				= @Fact3	
							,		Fact4				= @Fact4	
							,		Fact5				= @Fact5	
							,		순서				= @순서	

							,		수정사원코드		= @등록수정사번
							,		수정일자			= GETDATE()
			
							WHERE	일련번호			= @일련번호
							AND		사원코드			= @사원코드
			END
			
		

			IF @MOD = 'D'
				BEGIN
					DELETE FROM 사원_수수료계산요소
					WHERE		일련번호		= @일련번호
				END
		
END

