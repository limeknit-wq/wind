-- =============================================
-- Author:		 
-- Create date: 2022.08.27
-- Description:	교육과정 _재적인원 저장
-- =============================================
create PROCEDURE [dbo].[P_점포_교육결과_재적인원_저장]
  @구분			AS VARCHAR(1)	= ''
, @교육번호		AS BIGINT		= 0
, @점포코드		AS VARCHAR(10)	= ''
, @재적인원		AS INT			= 0 
, @사원코드		AS VARCHAR(10)	= '' 
, @등록사원코드 AS VARCHAR(10)  = ''

AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	 
	
	IF @구분 = 'U'
	BEGIN
		 
		UPDATE	A
		SET		  재적인원		= @재적인원 
				, 수정사원코드	= @등록사원코드
				, 수정일자		= GETDATE()
		FROM	점포_교육결과 A
		WHERE	교육번호 = @교육번호
		AND		점포코드 = @점포코드
		AND		사원코드 = @사원코드
 

	END
	 

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;


END
