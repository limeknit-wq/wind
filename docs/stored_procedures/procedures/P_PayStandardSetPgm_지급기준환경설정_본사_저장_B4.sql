-- =============================================
-- Author:		S.H.J
-- Create date: 2016.04.07
-- Description:	지급기준 환경 설정(본사) 저장 _자동차 지급율
-- =============================================
CREATE PROCEDURE [dbo].[P_PayStandardSetPgm_지급기준환경설정_본사_저장_B4]
@CD_DEPT		AS NVARCHAR(10)
,@ISRCORPCD		AS NVARCHAR(10)
,@CD_MULGUN		AS NVARCHAR(10)
,@PAY_RATE1		AS NUMERIC(10, 4)
,@PAY_RATE2		AS NUMERIC(10, 4)

,@NO_REGIST		AS NVARCHAR(10)

AS
BEGIN
	
	SET NOCOUNT ON;

	IF NOT EXISTS ( 
					SELECT	1
					FROM	FAV5_CAR_PAY_RATE
					WHERE	CD_DEPT		= @CD_DEPT
					AND		ISRCORPCD	= @ISRCORPCD
					AND		CD_MULGUN	= @CD_MULGUN )

		INSERT INTO FAV5_CAR_PAY_RATE
				(	CD_DEPT
				,	ISRCORPCD
				,	CD_MULGUN
		
				,	PAY_RATE1
				,	PAY_RATE2
		
				,	NO_REGIST
				,	DT_REGIST
				,	NO_MODIFY
				,	DT_MODIFY
				)
		VALUES	(	@CD_DEPT
				,	@ISRCORPCD
				,	@CD_MULGUN
		
				,	@PAY_RATE1 / 100
				,	@PAY_RATE2 / 100
				
				,	@NO_REGIST
				,	GETDATE()
				,	@NO_REGIST
				,	GETDATE()
				)
	ELSE
		UPDATE	FAV5_CAR_PAY_RATE
		SET		PAY_RATE1	= @PAY_RATE1 / 100
		,		PAY_RATE2	= @PAY_RATE2 / 100
		
		,		NO_MODIFY	= @NO_REGIST
		,		DT_MODIFY	= GETDATE()
		
		WHERE	CD_DEPT = @CD_DEPT
		AND		ISRCORPCD = @ISRCORPCD
		AND		CD_MULGUN = @CD_MULGUN
		
END

