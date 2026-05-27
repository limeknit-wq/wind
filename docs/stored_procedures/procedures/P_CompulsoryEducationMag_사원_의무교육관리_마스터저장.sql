-- =============================================
-- Author:		김진영
-- Create date: 2019/03/25
-- Description:	교육관리_마스터저장
-- SELECT * from 사원_의무교육관리_마스터
-- =============================================
CREATE PROCEDURE [dbo].[P_CompulsoryEducationMag_사원_의무교육관리_마스터저장]
@MOD					AS VARCHAR(2)	= ''
, @신청년도				AS VARCHAR(4)	=''
, @신청분기				AS VARCHAR(2)	=''
, @교육구분				AS VARCHAR(3)	=''
, @지점코드				AS VARCHAR(10)	=''

, @승인사원코드			AS VARCHAR(10)	=''
, @승인일자				AS VARCHAR(8)	=''
, @최종승인				AS VARCHAR(1)	=''
										
, @등록수정사번			AS VARCHAR(10)	=''


AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    IF @MOD = 'U'
		BEGIN
			IF NOT EXISTS	(
									SELECT	1
									FROM	사원_의무교육관리_마스터
									WHERE	신청년도 = @신청년도
									AND		신청분기 = @신청분기
									AND		지점코드 = @지점코드
									AND		교육구분 = @교육구분
							)
	
				INSERT INTO	사원_의무교육관리_마스터(
								신청년도
								, 신청분기
								, 교육구분
								, 승인사원코드
								, 지점코드

								, 최종승인	
								, 승인일자
					
								, 등록사원코드
								, 등록일자
								, 수정사원코드
								, 수정일자
							) 
	
					VALUES ( 
							  @신청년도
							, @신청분기
							, @교육구분
							, @승인사원코드
							, @지점코드
						
							, @최종승인	
							, @승인일자
	
							, @등록수정사번
							, GETDATE()
							, @등록수정사번
							, GETDATE()
							)
		 
			ELSE
				UPDATE	사원_의무교육관리_마스터

				SET		승인사원코드		= @승인사원코드
				,		승인일자			= @승인일자
				,		최종승인			= @최종승인

				,		수정사원코드		= @등록수정사번
				,		수정일자			= GETDATE()
			
				WHERE	신청년도			= @신청년도
				AND		신청분기			= @신청분기
				AND		지점코드			= @지점코드
				AND		교육구분			= @교육구분
		END

--	IF @MOD = 'D'
--		BEGIN
--			DELETE FROM 사원_교육관리_마스터
--			WHERE	신청년월			= @신청년월
--			AND		지점코드			= @지점코드
--			AND		교육구분			= @교육구분
--		END

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;	
END

