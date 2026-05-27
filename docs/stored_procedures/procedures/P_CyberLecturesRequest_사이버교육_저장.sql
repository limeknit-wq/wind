-- =============================================
-- Author:		S.H.J
-- Create date: 2016.06.09
-- Description:	사이버교육 신청
-- =============================================
CREATE PROCEDURE [dbo].[P_CyberLecturesRequest_사이버교육_저장]
@GBN					AS	NVARCHAR(2)		-- M: 교육일정리스트 , DT: 신청자명단 
, @MOD					AS	NVARCHAR(2)		-- IU: 추가,수정, D: 삭제

, @일련번호				AS BIGINT
, @보험사코드			AS NVARCHAR(10)
, @교육일자				AS NVARCHAR(8)
, @교육시작시간			AS NVARCHAR(4)
, @교육종료시간			AS NVARCHAR(4)
, @교육과정				AS NVARCHAR(250)
, @교육내용				AS NVARCHAR(500)
, @교육장소				AS NVARCHAR(100)
, @교육신청기간시작		AS NVARCHAR(8)
, @교육신청기간종료		AS NVARCHAR(8)
, @교육신청최대인원수	AS INT
, @신청대상자			AS NVARCHAR(50)

, @교육일정게시판IDX	AS BIGINT
, @사원코드				AS NVARCHAR(10)
, @연락처				AS NVARCHAR(15)
, @신청일자				AS NVARCHAR(8)
, @신청결과				AS NVARCHAR(1)
, @반영결과				AS NVARCHAR(1)
, @비고					AS NVARCHAR(100)

, @등록수정사번			AS NVARCHAR(10)

AS
BEGIN
	
	SET NOCOUNT ON;

	IF @GBN = 'M' -- 교육일정리스트
		BEGIN
			IF	@MOD = 'IU'
				BEGIN
					IF NOT EXISTS	(
										SELECT	1
										FROM	사원_사이버교육일정
										WHERE	일련번호 = @일련번호
									)
						INSERT INTO 사원_사이버교육일정
									(	
										보험사코드
										, 교육일자
										, 교육시작시간
										, 교육종료시간
										, 교육과정
										, 교육내용
										, 교육장소
										, 교육신청기간시작
										, 교육신청기간종료
										, 교육신청최대인원수
										, 신청대상자
										, 등록사원코드
										, 등록일자
										, 수정사원코드
										, 수정일자
									)
						
						VALUES		(	
										 @보험사코드
										, @교육일자
										, @교육시작시간
										, @교육종료시간
										, @교육과정
										, @교육내용
										, @교육장소
										, @교육신청기간시작
										, @교육신청기간종료
										, @교육신청최대인원수
										, @신청대상자

										, @등록수정사번
										, GETDATE()
										, @등록수정사번
										, GETDATE()
									)	
					ELSE
						UPDATE	사원_사이버교육일정
						
						SET		  보험사코드			= @보험사코드
								, 교육일자				= @교육일자
								, 교육시작시간			= @교육시작시간
								, 교육종료시간			= @교육종료시간
								, 교육과정				= @교육과정
								, 교육내용				= @교육내용
								, 교육장소				= @교육장소
								, 교육신청기간시작		= @교육신청기간시작
								, 교육신청기간종료		= @교육신청기간종료
								, 교육신청최대인원수	= @교육신청최대인원수
								, 신청대상자			= @신청대상자

								, 수정사원코드			= @등록수정사번
								, 수정일자				= GETDATE()

						WHERE	일련번호				= @일련번호	

				END

			ELSE IF @MOD = 'D'
				BEGIN
					DELETE FROM	사원_사이버교육일정
					WHERE		일련번호 = @일련번호

					DELETE FROM	사원_사이버교육신청자정보
					WHERE		교육일정게시판IDX = @일련번호
				END



		END

	ELSE  -- 교육일정리스트
		BEGIN
			IF	@MOD = 'IU'
				BEGIN
					IF NOT EXISTS	(
										SELECT	1
										FROM	사원_사이버교육신청자정보
										WHERE	일련번호 = @일련번호
									)
						INSERT INTO 사원_사이버교육신청자정보
									(	
										  교육일정게시판IDX
										, 사원코드
										, 연락처
										, 신청일자
										, 신청결과
										, 반영결과
										, 비고
										, 등록사원코드
										, 등록일자
										, 수정사원코드
										, 수정일자
									)
						
						VALUES		(	
										  @교육일정게시판IDX
										, @사원코드
										, @연락처
										, @신청일자
										, @신청결과
										, @반영결과
										, @비고

										, @등록수정사번
										, GETDATE()
										, @등록수정사번
										, GETDATE()
									)	
					ELSE
						UPDATE	사원_사이버교육신청자정보
						
						SET		  연락처			= @연락처
								, 신청결과			= @신청결과
								, 반영결과			= @반영결과
								, 비고				= @비고
								
								, 수정사원코드		= @등록수정사번
								, 수정일자			= GETDATE()

						WHERE	교육일정게시판IDX	= @교육일정게시판IDX
						AND		일련번호			= @일련번호

				END

			ELSE IF @MOD = 'D'
				BEGIN
					DELETE FROM	사원_사이버교육신청자정보
					WHERE		교육일정게시판IDX = @교육일정게시판IDX
					AND			일련번호		  = @일련번호
				END



		END

		
    


END

