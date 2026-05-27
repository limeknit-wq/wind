-- =============================================
-- Author:		김진영
-- Create date: 2019/02/27
-- Description:	FP제재이력_저장
-- SELECT * FROM 점포_임대료_마스터
-- EXEC P_StoreLeaseManagement_점포_임대료_마스터_저장 'IU', '0000000001', '','','','',0,0,0,'','','','',0,0,'','',0,0, 'N','',0,'','','ADMIN'
-- =============================================
CREATE PROCEDURE [dbo].[P_StoreLeaseManagement_점포_임대료_마스터_저장]
@MOD					AS VARCHAR(2)	  = ''
, @점포코드				AS VARCHAR(10)	  =	''
, @일련번호				AS BIGINT		  =	0				
, @건물명				AS VARCHAR(40)	  =	''				
, @계약시작일			AS VARCHAR(8)	  = ''				
, @계약종료일			AS VARCHAR(8)	  =	''
, @보증금				AS NUMERIC(13, 0) = 0				
, @임차료				AS NUMERIC(13, 0) = 0						    
, @정액관리비			AS NUMERIC(13, 0) = 0
			    				    
, @주소					AS VARCHAR(100)	  =	''				
															
, @채권보전				AS VARCHAR(20) = ''					
, @계약면적				AS NUMERIC(13, 2) = 0
, @전용면적				AS NUMERIC(13, 2) = 0							
, @비고					AS VARCHAR(200) = ''						    

, @대출유무				AS VARCHAR(1)  =	''	
, @대출일				AS VARCHAR(8)  =	''	
, @대출금				AS NUMERIC(13, 0) = 0
, @대출갱신일			AS VARCHAR(8)  =	''	
, @대출상환일			AS VARCHAR(8)  =	''	

, @임대인				AS VARCHAR(80)	= ''
, @첨부파일명			AS VARCHAR(150)	= ''
, @첨부파일경로			AS VARCHAR(150)	= ''
															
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
									WHERE	일련번호 = @일련번호
							)
			
						INSERT INTO	점포_임대료_마스터(

									점포코드			
									, 건물명			
									, 계약시작일		
									, 계약종료일		
									, 보증금			
									, 임차료			
									, 정액관리비		
											    	
									, 주소				
													
									, 채권보전			
									, 계약면적			
									, 전용면적			
									, 비고				
									
									, 대출유무			
									, 대출일			
									, 대출금			
									, 대출갱신일		
									, 대출상환일
									
									, 임대인
									, 첨부파일명		
									, 첨부파일경로	
									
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
									, @보증금			
									, @임차료			
									, @정액관리비		
											    	
									, @주소					
													
									, @채권보전			
									, @계약면적			
									, @전용면적			
									, @비고				
									
									, @대출유무			
									, @대출일			
									, @대출금			
									, @대출갱신일		
									, @대출상환일
									
									, @임대인
									, @첨부파일명		
									, @첨부파일경로	
									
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
						,		보증금				= @보증금		
						,		임차료				= @임차료		
						,		정액관리비			= @정액관리비	  
						,		주소				= @주소						
						,		채권보전			= @채권보전		
						,		계약면적			= @계약면적		
						,		전용면적			= @전용면적		
						,		비고				= @비고			

						,		대출유무			= @대출유무		
						,		대출일				= @대출일		
						,		대출금				= @대출금		
						,		대출갱신일			= @대출갱신일	
						,		대출상환일			= @대출상환일	

						,		임대인				= @임대인
						,		첨부파일명			= @첨부파일명
						,		첨부파일경로		= @첨부파일경로


						,		수정사원코드		= @등록수정사번
						,		수정일자			= GETDATE()
			
						WHERE	일련번호			= @일련번호
		END

	IF @MOD = 'D'
		BEGIN
			DELETE FROM 점포_임대료_마스터
			WHERE		일련번호		= @일련번호
		END

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END

