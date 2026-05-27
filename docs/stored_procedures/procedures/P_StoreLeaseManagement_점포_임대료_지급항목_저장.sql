-- =============================================
-- Author:		김진영
-- Create date: 2019/02/27
-- Description:	F
-- SELECT * FROM 점포_임대료_지급항목
-- SELECT * FROM 점포_임대료_마스터
-- =============================================
CREATE PROCEDURE [dbo].[P_StoreLeaseManagement_점포_임대료_지급항목_저장]
@MOD					AS VARCHAR(2)	  = ''
, @점포코드				AS VARCHAR(10)	  =	''
, @임대료일련번호		AS VARCHAR(10)	  =	''
, @지급항목_코드		AS VARCHAR(2)	  = ''
, @지급항목_비용		AS NUMERIC(13,0)  = ''
, @지급항목_월납입일	AS VARCHAR(8)	  = ''
, @지급항목_실납입일	AS VARCHAR(8)	  = ''
, @지급항목_은행코드	AS VARCHAR(4)	  = ''	
, @지급항목_계좌번호	AS VARCHAR(30)	  = ''
, @지급항목_예금주		AS VARCHAR(50)	  = ''
, @지급항목_귀속월		AS VARCHAR(2)	  = ''
										
, @등록수정사번			AS VARCHAR(10)	  =	''


AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    IF @MOD = 'IU'
		BEGIN
			

			IF NOT EXISTS	(
									SELECT	1
									FROM	점포_임대료_지급항목
									WHERE	임대료_일련번호 = @임대료일련번호
									AND		지급항목_코드 = @지급항목_코드
							)
			
						INSERT INTO	점포_임대료_지급항목(

									임대료_일련번호
									, 지급항목_비용
									, 지급항목_코드
									, 지급항목_월납입일
									, 지급항목_실납입일
									, 지급항목_은행코드
									, 지급항목_계좌번호
									, 지급항목_예금주
									, 지급항목_귀속월	
									
									, 등록사원코드
									, 등록일자
									, 수정사원코드
									, 수정일자
									) 
			
							VALUES ( 
									@임대료일련번호
									, @지급항목_비용
									, @지급항목_코드
									, @지급항목_월납입일
									, @지급항목_실납입일
									, @지급항목_은행코드
									, @지급항목_계좌번호
									, @지급항목_예금주
									, @지급항목_귀속월
									
									, @등록수정사번
									, GETDATE()
									, @등록수정사번
									, GETDATE()
									)
				
					 ELSE
						UPDATE	점포_임대료_지급항목

						SET		
								지급항목_비용			= @지급항목_비용
						,		지급항목_월납입일		= @지급항목_월납입일
						,		지급항목_실납입일		= @지급항목_실납입일
						,		지급항목_은행코드		= @지급항목_은행코드
						,		지급항목_계좌번호		= @지급항목_계좌번호
						,		지급항목_예금주			= @지급항목_예금주	
						,		지급항목_귀속월			= @지급항목_귀속월

						,		수정사원코드			= @등록수정사번
						,		수정일자				= GETDATE()
			
						WHERE	임대료_일련번호			= @임대료일련번호
						AND		지급항목_코드			= @지급항목_코드
		END

	IF @MOD = 'D'
		BEGIN
			DELETE FROM 점포_임대료_지급항목
			WHERE		임대료_일련번호		= @임대료일련번호
			AND			지급항목_코드			= @지급항목_코드
		END

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END

