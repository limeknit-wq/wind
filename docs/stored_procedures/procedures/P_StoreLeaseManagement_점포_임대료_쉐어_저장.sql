-- =============================================
-- Author:		김진영
-- Create date: 2019/03/07
-- Description:	임차관리화면 쉐어저장
-- SELECT * FROM 점포_임대료_마스터
-- SELECT * FROM 점포_임대료_쉐어
-- =============================================
CREATE PROCEDURE [dbo].[P_StoreLeaseManagement_점포_임대료_쉐어_저장]
@MOD					AS VARCHAR(2)	  = ''
, @쉐어점포코드			AS VARCHAR(10)	  =	''
, @임대료일련번호		AS BIGINT		  =	0
, @건물명				AS VARCHAR(40)	  =	''
, @쉐어계약시작일		AS VARCHAR(8)	  =''
, @쉐어계약종료일		AS VARCHAR(8)	  =	''
, @종료여부				AS VARCHAR(8)	  =	''
, @종료일자				AS VARCHAR(8)	  =''
, @담당자명				AS VARCHAR(50)	  =''
, @담당연락처			AS VARCHAR(50)	  =''
, @쉐어일련번호			INT
										
, @등록수정사번			AS VARCHAR(10)	  =	''


AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    IF @MOD = 'I'
		BEGIN
			IF NOT EXISTS	(
									SELECT	1
									FROM	점포_임대료_쉐어
									WHERE	임대료_일련번호 = @임대료일련번호
									AND		쉐어점포코드 = @쉐어점포코드
							)
			
						INSERT INTO	점포_임대료_쉐어(

									임대료_일련번호
									, 쉐어점포코드		
									, 쉐어계약시작일	
									, 쉐어계약종료일	
									, 담당자명	
									, 담당연락처	
									, 종료여부	
									, 종료일자
									, 쉐어_공유코드		
									
									, 등록사원코드
									, 등록일자
									, 수정사원코드
									, 수정일자
									) 
			
							VALUES ( 
									@임대료일련번호
									, @쉐어점포코드	
									, @쉐어계약시작일
									, @쉐어계약종료일
									, @담당자명	
									, @담당연락처	
									, @종료여부	
									, @종료일자		
									, @임대료일련번호

									, @등록수정사번
									, GETDATE()
									, @등록수정사번
									, GETDATE()
									);

									UPDATE 점포_임대료_마스터
									SET	쉐어_공유코드 = @임대료일련번호
									WHERE 점포코드 = @쉐어점포코드

					IF NOT EXISTS	(
							SELECT	1
							FROM	점포_임대료_쉐어 S
							INNER JOIN 점포_임대료_마스터 M ON S.쉐어점포코드 = M.점포코드
							WHERE M.임대료_일련번호 = @임대료일련번호
					)
					INSERT INTO 점포_임대료_쉐어(
						임대료_일련번호,
						쉐어점포코드,
						쉐어계약시작일,
						쉐어계약종료일
						, 담당자명	
						, 담당연락처	
						, 종료여부	
						, 종료일자
						, 쉐어_공유코드
					)
					SELECT 
					@임대료일련번호
					, 점포코드
					, @쉐어계약시작일
					, @쉐어계약종료일
					, @담당자명	
					, @담당연락처	
					, @종료여부	
					, @종료일자	
					, 임대료_일련번호
					FROM 점포_임대료_마스터
					WHERE 임대료_일련번호 = @임대료일련번호;

					UPDATE 점포_임대료_마스터
					SET	쉐어_공유코드 = @임대료일련번호
					WHERE 임대료_일련번호 = @임대료일련번호;
							
						
				
			END

	IF @MOD = 'U'
		BEGIN
				UPDATE	점포_임대료_쉐어

				SET		임대료_일련번호		= @임대료일련번호
				,		쉐어점포코드		= @쉐어점포코드	
				,		쉐어계약시작일		= @쉐어계약시작일
				,		쉐어계약종료일		= @쉐어계약종료일
				,		담당자명			= @담당자명	
				,		담당연락처			= @담당연락처	
				,		종료여부			= @종료여부	
				,		종료일자			= @종료일자
					
						
				,		수정사원코드		= @등록수정사번
				,		수정일자			= GETDATE()
			
				WHERE	쉐어_일련번호		= @쉐어일련번호
		END

	IF @MOD = 'D'
		BEGIN
			DELETE FROM 점포_임대료_쉐어
			WHERE		쉐어_일련번호 = @쉐어일련번호

			UPDATE 점포_임대료_마스터
			SET 쉐어_공유코드 = 0
			WHERE 점포코드 = @쉐어점포코드

		END

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

END

