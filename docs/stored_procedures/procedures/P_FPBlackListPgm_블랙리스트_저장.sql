-- =============================================
-- Author:		S.H.J
-- Create date: 2016.06.03
-- Description:	블랙리스트 등록 - 저장
-- =============================================
CREATE PROCEDURE [dbo].[P_FPBlackListPgm_블랙리스트_저장]
@MOD				AS NVARCHAR(2)	= 'I'
, @일련번호			AS BIGINT		
, @주민등록번호		AS NVARCHAR(13) = ''
, @사원번호			AS NVARCHAR(10) = ''
, @성명				AS VARCHAR(50)  = ''
, @사건사고구분		AS NVARCHAR(10) = ''
, @사건사고내용		AS NVARCHAR(500) = ''
, @조치내용			AS NVARCHAR(500) = ''

, @등록수정사번		AS NVARCHAR(10) = ''



AS
BEGIN

	SET NOCOUNT ON;

    IF @MOD = 'IU'
		BEGIN
		 IF NOT EXISTS	(
							SELECT	1
							FROM	사원_블랙_사고자리스트
							WHERE	일련번호 = @일련번호
									)
			
						INSERT INTO	사원_블랙_사고자리스트( 
									  주민등록번호
									, 사원번호
									, 성명
									, 사건사고구분
									, 사건사고내용
									, 조치내용
									, 등록자ID
									, 등록일자
									, 수정자ID
									, 수정일자
									) 
			
							VALUES ( 		
									  ISNULL(@주민등록번호,'')
									, ISNULL(@사원번호,'')
									, @성명
									, ISNULL(@사건사고구분,'')
									, ISNULL(@사건사고내용,'')
									, ISNULL(@조치내용,'')
			
									, @등록수정사번
									, GETDATE()
									, @등록수정사번
									, GETDATE()
									)
				
					 ELSE
						UPDATE	사원_블랙_사고자리스트
						SET		주민등록번호	= @주민등록번호
						,		사원번호		= @사원번호
						,		성명			= @성명
						,		사건사고구분	= @사건사고구분
						,		사건사고내용	= @사건사고내용
						,		조치내용		= @조치내용

						,		수정자ID		= @등록수정사번
						,		수정일자		= GETDATE()
			
						WHERE	일련번호		= @일련번호
		END

	ELSE IF @MOD = 'D'
		BEGIN
			DELETE FROM 사원_블랙_사고자리스트
			WHERE		일련번호		= @일련번호
		END
    
END

