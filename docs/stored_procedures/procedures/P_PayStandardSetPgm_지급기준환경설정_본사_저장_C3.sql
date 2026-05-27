-- =============================================
-- Author:		S.H.J
-- Create date: 2016.04.07
-- Description:	지급기준 환경 설정(본사) - 신입 및 도입 수수료 지급율
-- =============================================
CREATE PROCEDURE [dbo].[P_PayStandardSetPgm_지급기준환경설정_본사_저장_C3]
@CD_DEPT			AS	NVARCHAR(10)
,@CD_PAYTYPE		AS	NVARCHAR(20)

,@RATE01			AS	NUMERIC(10, 4)
,@RATE02			AS	NUMERIC(10, 4)
,@RATE03			AS	NUMERIC(10, 4)
,@RATE04			AS	NUMERIC(10, 4)
,@RATE05			AS	NUMERIC(10, 4)
,@RATE06			AS	NUMERIC(10, 4)
,@RATE07			AS	NUMERIC(10, 4)
,@RATE08			AS	NUMERIC(10, 4)
,@RATE09			AS	NUMERIC(10, 4)
,@RATE10			AS	NUMERIC(10, 4)
,@RATE11			AS	NUMERIC(10, 4)
,@RATE12			AS	NUMERIC(10, 4)
,@NM_PAYTYPE		AS	NVARCHAR(100)

,@NO_REGIST			AS	NVARCHAR(10)

AS
BEGIN
	
	SET NOCOUNT ON;

    IF NOT EXISTS	(
						SELECT	1
						FROM	FAV5_INTRO_NEWCOMER_PAY_TABLE
						WHERE	CD_DEPT		= @CD_DEPT
						AND		CD_PAYTYPE	= @CD_PAYTYPE
						)
			BEGIN
				INSERT INTO FAV5_INTRO_NEWCOMER_PAY_TABLE
						(	CD_DEPT
						,	CD_PAYTYPE

						,	RATE01
						,	RATE02
						,	RATE03
						,	RATE04
						,	RATE05
						,	RATE06
						,	RATE07
						,	RATE08
						,	RATE09
						,	RATE10
						,	RATE11
						,	RATE12
						,	NM_PAYTYPE
						
						,	NO_REGIST
						,	DT_REGIST
						,	NO_MODIFY
						,	DT_MODIFY
						)
				VALUES	(	@CD_DEPT
						,	@CD_PAYTYPE

						,	@RATE01 / 100
						,	@RATE02 / 100
						,	@RATE03 / 100
						,	@RATE04 / 100
						,	@RATE05 / 100
						,	@RATE06 / 100
						,	@RATE07 / 100
						,	@RATE08 / 100
						,	@RATE09 / 100
						,	@RATE10 / 100
						,	@RATE11 / 100
						,	@RATE12 / 100
						,	@NM_PAYTYPE
						
						,	@NO_REGIST
						,	GETDATE()
						,	@NO_REGIST
						,	GETDATE()
						)
				END
	ELSE
			BEGIN
				UPDATE	FAV5_INTRO_NEWCOMER_PAY_TABLE
				SET		RATE01		= @RATE01 / 100
				,		RATE02		= @RATE02 / 100
				,		RATE03		= @RATE03 / 100
				,		RATE04		= @RATE04 / 100
				,		RATE05		= @RATE05 / 100
				,		RATE06		= @RATE06 / 100
				,		RATE07		= @RATE07 / 100
				,		RATE08		= @RATE08 / 100
				,		RATE09		= @RATE09 / 100
				,		RATE10		= @RATE10 / 100
				,		RATE11		= @RATE11 / 100
				,		RATE12		= @RATE12 / 100
				,		NM_PAYTYPE	= @NM_PAYTYPE
				
				,		NO_MODIFY	= @NO_REGIST
				,		DT_MODIFY	= GETDATE()

				WHERE	CD_DEPT = @CD_DEPT
				AND		CD_PAYTYPE = @CD_PAYTYPE
			END
END

