-- =============================================
-- Author:		S.H.J
-- Create date: 2016.04.08
-- Description:	지급기준 환경 설정(본사) - 표준활동조건등록
-- =============================================
CREATE PROCEDURE [dbo].[P_PayStandardSetPgm_지급기준환경설정_본사_저장_IS893]
  @CD_DEPT		AS NVARCHAR(10)
, @CD_MULGUN	AS NVARCHAR(10)
, @조건1		AS NVARCHAR(10)
, @조건2		AS NVARCHAR(10)
, @비고			AS NVARCHAR(100)

, @등록사원코드 AS NVARCHAR(10)

AS
BEGIN
	
	SET NOCOUNT ON;
	
	    IF NOT EXISTS	(
						SELECT	1
						FROM	FAV5_STANDARD_ACTIVITY
						WHERE	점포코드 = @CD_DEPT
						AND		항목코드 = @CD_MULGUN
						)
			BEGIN
				INSERT INTO FAV5_STANDARD_ACTIVITY
						( 점포코드
						, 항목코드
						, 조건1
						, 조건2
						, 비고
						, 등록사원코드
						, 등록일자
						, 수정사원코드
						, 수정일자
						)
				VALUES	( @CD_DEPT
						, @CD_MULGUN
						, @조건1
						, @조건2
						, @비고
						
						, @등록사원코드
						,	GETDATE()
						, @등록사원코드
						,	GETDATE()
						)
				END
		ELSE
			BEGIN
				UPDATE	FAV5_STANDARD_ACTIVITY
				SET		조건1			= @조건1
				,		조건2			= @조건2
				,		비고			= @비고
				
				,		수정사원코드	= @등록사원코드
				,		수정일자		= GETDATE()

				WHERE	점포코드		= @CD_DEPT
				AND		항목코드		= @CD_MULGUN
			END
 
END

