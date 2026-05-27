-- =============================================
-- Author:		BSPARK
-- Create date: 2016.08.25
-- Description:	지급기준 환경 설정(본사) 저장 _정산마감
-- =============================================
CREATE PROCEDURE [dbo].[P_PayStandardSetPgm_지급기준환경설정_본사_저장_A1] 
@ACCYYMM			AS	NVARCHAR(6)
,@CD_BRANCH			AS	NVARCHAR(10)
,@YN_DISPLAY		AS	NVARCHAR(1)
,@YN_ROWDATA		AS	NVARCHAR(1)
,@YN_CLOSEBTN		AS	NVARCHAR(1)
,@YN_CLOSE			AS	NVARCHAR(1)

,@NO_REGIST			AS	NVARCHAR(10)
AS
BEGIN

	SET NOCOUNT ON;

	
		IF NOT EXISTS ( 
						SELECT	1
						FROM	FAV5_ACCOUNT_CLOSE
						WHERE	ACCYYMM		= @ACCYYMM
						AND		CD_BRANCH = @CD_BRANCH )

			INSERT INTO FAV5_ACCOUNT_CLOSE
					(	ACCYYMM
					,	CD_BRANCH
					,	YN_DISPLAY
					,	YN_ROWDATA
					,	YN_CLOSEBTN
					,	YN_CLOSE

					,	NO_REGIST
					,	DT_REGIST
					,	NO_MODIFY
					,	DT_MODIFY
					)
			VALUES	(	@ACCYYMM
					,	@CD_BRANCH
					,	@YN_DISPLAY
					,	@YN_ROWDATA
					,	@YN_CLOSEBTN
					,	@YN_CLOSE
					
					,	@NO_REGIST
					,	GETDATE()
					,	@NO_REGIST
					,	GETDATE()
					)
				
		ELSE
			UPDATE	FAV5_ACCOUNT_CLOSE
			SET		YN_DISPLAY		= @YN_DISPLAY
			,		YN_ROWDATA		= @YN_ROWDATA
			,		YN_CLOSEBTN		= @YN_CLOSEBTN
			,		YN_CLOSE		= @YN_CLOSE

			,		NO_MODIFY		= @NO_REGIST
			,		DT_MODIFY		= GETDATE()
			WHERE	ACCYYMM = @ACCYYMM
			AND		CD_BRANCH = @CD_BRANCH

END

