-- =============================================
-- Author:		S.H.J
-- Create date: 2016.04.08
-- Description:	지급기준 환경 설정(본사) - 통장표시내용
-- =============================================
CREATE PROCEDURE [dbo].[P_PayStandardSetPgm_지급기준환경설정_본사_저장_D5]
@ACCYYMM			AS	NVARCHAR(6)
,@CD_DEPT			AS	NVARCHAR(10)
,@RECEIVER_MEMO		AS	NVARCHAR(9)

,@NO_REGIST			AS	NVARCHAR(10)

AS
BEGIN
	
	SET NOCOUNT ON;
	
	    IF NOT EXISTS	(
						SELECT	1
						FROM	FAV5_BANKBOOK_MEMO
						WHERE	ACCYYMM = @ACCYYMM
						AND		CD_DEPT = @CD_DEPT
						)
			BEGIN
				INSERT INTO FAV5_BANKBOOK_MEMO
						(	ACCYYMM
						,	CD_DEPT
						,	RECEIVER_MEMO

						,	NO_REGIST
						,	DT_REGIST
						,	NO_MODIFY
						,	DT_MODIFY
						)
				VALUES	(	@ACCYYMM
						,	@CD_DEPT
						,	@RECEIVER_MEMO
						
						,	@NO_REGIST
						,	GETDATE()
						,	@NO_REGIST
						,	GETDATE()
						)
				END
	ELSE
			BEGIN
				UPDATE	FAV5_BANKBOOK_MEMO
				SET		RECEIVER_MEMO	= @RECEIVER_MEMO
				
				,		NO_MODIFY		= @NO_REGIST
				,		DT_MODIFY		= GETDATE()
				WHERE	ACCYYMM = @ACCYYMM
				AND		CD_DEPT = @CD_DEPT
			END
    
END

