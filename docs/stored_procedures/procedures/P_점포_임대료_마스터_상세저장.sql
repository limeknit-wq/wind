-- =============================================
-- Author:		김진영
-- Create date: 2019/02/27
-- Description:	FP제재이력_저장
-- SELECT * FROM 점포_임대료_마스터
-- =============================================
CREATE PROCEDURE [dbo].[P_점포_임대료_마스터_상세저장]
@MOD					AS VARCHAR(2)	  = ''
, @점포코드				AS VARCHAR(10)	  =	''
, @임대료일련번호		AS BIGINT		  =	0
, @건물명				AS VARCHAR(40)	  =	''
, @계약시작일			AS VARCHAR(8)  =	''
, @계약종료일			AS VARCHAR(8)	  =	''
, @전월세구분			AS VARCHAR(2)	  =	''
, @보증금				AS VARCHAR(20)  =	''
, @월세					AS VARCHAR(20)	  =	''
, @공유여부				AS VARCHAR(1)	  =	''
, @우편번호				AS VARCHAR(5)  =	''
, @주소					AS VARCHAR(100)	  =	''
, @세부주소				AS VARCHAR(100)	  =	''
										
, @등록수정사번			AS VARCHAR(10)	  =	''


AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	
    IF @MOD = 'IU'
		BEGIN
			IF NOT EXISTS	(
									SELECT	1
									FROM	점포_임대료_마스터
									WHERE	임대료_일련번호 = @임대료일련번호
							)
			
						INSERT INTO	점포_임대료_마스터(

									점포코드
									, 건물명		
									, 계약시작일	
									, 계약종료일	
									, 전월세구분	
									, 보증금		
									, 월세			
									, 공유여부		
									, 우편번호		
									, 주소			
									, 세부주소		
									
									, 등록사원코드
									, 등록일자
									, 수정사원코드
									, 수정일자
									) 
			
							VALUES ( 
									@점포코드
									, @건물명	
									, @계약시작일
									, @계약종료일
									, @전월세구분
									, @보증금	
									, @월세		
									, @공유여부	
									, @우편번호	
									, @주소		
									, @세부주소		
									
									, @등록수정사번
									, GETDATE()
									, @등록수정사번
									, GETDATE()
									)
				
					 ELSE
						UPDATE	점포_임대료_마스터

						SET		점포코드			= @점포코드
						,		건물명				= @건물명		
						,		계약시작일			= @계약시작일	
						,		계약종료일			= @계약종료일	
						,		전월세구분			= @전월세구분	
						,		보증금				= @보증금		
						,		월세				= @월세		
						,		공유여부			= @공유여부	
						,		우편번호			= @우편번호	
						,		주소				= @주소		
						,		세부주소			= @세부주소	
						
						,		수정사원코드		= @등록수정사번
						,		수정일자			= GETDATE()
			
						WHERE	임대료_일련번호			= @임대료일련번호
		END

	IF @MOD = 'D'
		BEGIN
			DELETE FROM 점포_임대료_마스터
			WHERE		임대료_일련번호		= @임대료일련번호
		END

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

	
END

