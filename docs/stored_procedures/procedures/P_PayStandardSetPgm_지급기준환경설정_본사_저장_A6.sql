-- =============================================
-- Author:		BSPARK
-- Create date: 2016.10.25
-- Description:	수수료 세부 지급기준 - 저장(정산대상점포)
-- =============================================
CREATE PROCEDURE [dbo].[P_PayStandardSetPgm_지급기준환경설정_본사_저장_A6] 
 @CD_DEPT			AS	NVARCHAR(10)
,@YN_ACCOUNT		AS	NVARCHAR(1)
,@YN_ACCOUNT_V4		AS  NVARCHAR(1)
,@YN_BATCH		AS	NVARCHAR(1)
,@YN_BATCH_V4		AS  NVARCHAR(1)

,@NO_REGIST			AS	NVARCHAR(10)
AS 

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

	IF NOT EXISTS	(
						SELECT	1
						FROM	FAV5_ACCOUNT_BRANCH_CONFIG
						WHERE	CD_DEPT = @CD_DEPT
						)
			BEGIN
				INSERT INTO FAV5_ACCOUNT_BRANCH_CONFIG
						(	CD_DEPT
						,	YN_ACCOUNT
						,	YN_ACCOUNT_V4
						,	YN_BATCH
						,	YN_BATCH_V4

						,	NO_REGIST
						,	DT_REGIST
						,	NO_MODIFY
						,	DT_MODIFY
						)
				VALUES	(	@CD_DEPT
						,	@YN_ACCOUNT
						,	@YN_ACCOUNT_V4
						,	@YN_BATCH
						,	@YN_BATCH_V4
				
						,	@NO_REGIST
						,	GETDATE()
						,	@NO_REGIST
						,	GETDATE()
						)
				;
			END
		ELSE
			BEGIN
				UPDATE	FAV5_ACCOUNT_BRANCH_CONFIG
				SET		YN_ACCOUNT		= @YN_ACCOUNT
				,		YN_ACCOUNT_V4	= @YN_ACCOUNT_V4
				,		YN_BATCH		= @YN_BATCH
				,		YN_BATCH_V4		= @YN_BATCH_V4
				,		NO_MODIFY		= @NO_REGIST
				,		DT_MODIFY		= GETDATE()
		
				WHERE	CD_DEPT = @CD_DEPT
				;
			END

END

