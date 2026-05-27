-- =============================================
-- Author:      김진영
-- Create date: 2018/10/16
-- Description: 내근사원 관리 - 인사이동

-- SELECT * FROM 사원_내근_인사이동
-- INSERT INTO 사원_내근_인사이동(사원코드 ,인사발령일자 ,내용 ,발령전 ,발령후 ,비고 ,등록사원코드 ,등록일자)VALUES('admin' ,'관리자' ,'test' ,'test' ,'test','test' ,'관리자' ,GETDATE())
-- EXEC P_사원_내근_승급상훈_조회 '41248'>
-- =============================================
CREATE PROCEDURE [dbo].[P_내근사원_인사이동_저장]
	@구분			VARCHAR(10) = '' -- I:등록,U:수정,D:삭제
    ,@사원코드		VARCHAR(10) = ''
    ,@인사발령일자	VARCHAR(8) = ''
    ,@내용			VARCHAR(100) = ''
    ,@발령전		VARCHAR(50) = ''
    ,@발령후		VARCHAR(50) = ''
    ,@비고			VARCHAR(300) = ''
    ,@등록수정사번		VARCHAR(10) = ''
	,@등록수정일자		VARCHAR(12) = ''
AS
BEGIN
	SET NOCOUNT ON;

	IF @구분 = 'IU'
		BEGIN
		IF NOT EXISTS	(
						SELECT	1
						FROM	사원_내근_인사이동
						WHERE	사원코드 = @사원코드
					)
			
		INSERT INTO	사원_내근_인사이동( 
					사원코드		
					, 인사발령일자	
					, 내용			
					, 발령전		
					, 발령후		
					, 비고

					, 등록사원코드
					, 등록일자
					, 수정사원코드
					, 수정일자
					) 
			
				VALUES ( 		
						@사원코드		
						, @인사발령일자	
						, @내용			
						, @발령전		
						, @발령후		
						, @비고

						, @등록수정사번
						, GETDATE()
						, @등록수정사번
						, GETDATE()
						)
				
		ELSE
			UPDATE	사원_내근_인사이동

			SET		사원코드			= @사원코드
			,		인사발령일자		= @인사발령일자
			,		내용				= @내용
			,		발령전				= @발령전		
			,		발령후				= @발령후
			,		비고				= @비고

			,		수정사원코드		= @등록수정사번
			,		수정일자			= GETDATE()
			
			WHERE	사원코드			= @사원코드
	END

	IF @구분 = 'D'
	BEGIN
		DELETE FROM 사원_내근_인사이동
		WHERE		사원코드			= @사원코드
	END
END
