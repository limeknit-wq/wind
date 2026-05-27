-- =============================================
-- Author:		BSPARK
-- Create date: 2016.09.06
-- Description:	지급기준 환경 설정(본사) - 저장(월별K율)
-- =============================================
CREATE PROCEDURE [dbo].[P_PayStandardSetPgm_지급기준환경설정_본사_저장_D3]
@DT_REORG			AS	NVARCHAR(6)
,@ISRCORPCD			AS	NVARCHAR(10)
,@BOJONG_CODE		AS	NVARCHAR(10)
,@K_RATE			AS	NUMERIC(10, 4)
,@ISRCVT_RATE		AS	NUMERIC(10, 4)

,@NO_REGIST			AS	NVARCHAR(10)

AS
BEGIN
	
	SET NOCOUNT ON;

    IF NOT EXISTS	(
						SELECT	1
						FROM	FAV5_ISRBOJONG_KRATE
						WHERE	DT_REORG = @DT_REORG
						AND		ISRCORPCD = @ISRCORPCD
						AND		BOJONG_CODE = @BOJONG_CODE
						)
			BEGIN
				INSERT INTO FAV5_ISRBOJONG_KRATE
						(	DT_REORG
						,	ISRCORPCD
						,	BOJONG_CODE
						,	K_RATE
						,	ISRCVT_RATE

						,	NO_REGIST
						,	DT_REGIST
						,	NO_MODIFY
						,	DT_MODIFY
						)
				VALUES	(	@DT_REORG
						,	@ISRCORPCD
						,	@BOJONG_CODE
						,	@K_RATE / 100
						,	@ISRCVT_RATE / 100
				
						,	@NO_REGIST
						,	GETDATE()
						,	@NO_REGIST
						,	GETDATE()
						)
				;
			END
		ELSE
			BEGIN
				UPDATE	FAV5_ISRBOJONG_KRATE
				SET		K_RATE			= @K_RATE / 100
				,		ISRCVT_RATE		= @ISRCVT_RATE / 100

				,		NO_MODIFY		= @NO_REGIST
				,		DT_MODIFY		= GETDATE()
		
				WHERE	DT_REORG = @DT_REORG
				AND		ISRCORPCD = @ISRCORPCD
				AND		BOJONG_CODE = @BOJONG_CODE
				;
			END
END

