-- =============================================
-- Author:		S.H.J
-- Create date: 2016.04.07
-- Description:	지급기준 환경 설정(본사) - 보종별 기본타입
-- EXEC P_PayStandardSetPgm_지급기준환경설정_본사_저장_D1 'ISR101','생종','1111','2222','0000000350','213918'
-- =============================================
CREATE PROCEDURE [dbo].[P_PayStandardSetPgm_지급기준환경설정_본사_저장_D1]
@ACCYYMM			AS  NVARCHAR(6)
,@ISRCORPCD			AS	NVARCHAR(10)
,@BOJONG_CODE		AS	NVARCHAR(10)
,@CD_PAYTYPE		AS	NVARCHAR(20)
,@CD_DIVTYPE		AS	NVARCHAR(20)
,@CD_DEPT			AS	NVARCHAR(10) = ''
,@본부코드			AS	NVARCHAR(10) = ''
,@지사코드			AS	NVARCHAR(10) = ''
,@지점코드			AS	NVARCHAR(10) = ''
,@NO_REGIST			AS	NVARCHAR(10)

AS
BEGIN
	
	SET NOCOUNT ON;

    IF NOT EXISTS	(
						SELECT	1
						FROM	FAV5_DEFAULT_PAYTYPE
						WHERE	ACCYYMM = @ACCYYMM
						AND		ISRCORPCD = @ISRCORPCD
						AND		BOJONG_CODE = @BOJONG_CODE
						AND		CD_DEPT	= @CD_DEPT
						)
			BEGIN
				INSERT INTO FAV5_DEFAULT_PAYTYPE
						(	ACCYYMM
						,	CD_DEPT
						,	ISRCORPCD
						,	BOJONG_CODE
						,	CD_PAYTYPE
						,	CD_DIVTYPE
						,	본부코드 
						,	지사코드
						,	지점코드 
						,	NO_REGIST
						,	DT_REGIST
						,	NO_MODIFY
						,	DT_MODIFY
						)
				VALUES	(	@ACCYYMM
						,	@CD_DEPT
						,	@ISRCORPCD
						,	@BOJONG_CODE
						,	@CD_PAYTYPE
						,	@CD_DIVTYPE
						,	@본부코드 
						,	@지사코드 
						,	@지점코드 
						,	@NO_REGIST
						,	GETDATE()
						,	@NO_REGIST
						,	GETDATE()
						)
				END
	ELSE
			BEGIN
				UPDATE	FAV5_DEFAULT_PAYTYPE
				SET		CD_PAYTYPE		= @CD_PAYTYPE
				,		CD_DIVTYPE		= @CD_DIVTYPE
				
				,		NO_MODIFY	= @NO_REGIST
				,		DT_MODIFY	= GETDATE()
				WHERE	ACCYYMM = @ACCYYMM
				AND		ISRCORPCD = @ISRCORPCD
				AND		BOJONG_CODE = @BOJONG_CODE
				AND		CD_DEPT		= @CD_DEPT
			END
END

