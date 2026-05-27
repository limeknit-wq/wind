-- =============================================
-- Author:		BSPARK
-- Create date: 2016.08.25
-- Description:	지급기준 환경 설정(본사) 저장 _배치
-- =============================================
CREATE PROCEDURE [dbo].[P_PayStandardSetPgm_지급기준환경설정_본사_저장_A2] 
@DT_SCHEDULE		AS	NVARCHAR(8)
,@CD_PROC			AS	NVARCHAR(10)
,@ACCYYMM			AS	NVARCHAR(6)

,@S_PAIDTIMES		AS	SMALLINT
,@E_PAIDTIMES		AS	SMALLINT

,@NO_REGIST			AS	NVARCHAR(10)
AS
BEGIN

	SET NOCOUNT ON;

	
		IF NOT EXISTS ( 
						SELECT	1
						FROM	FAV5_BATCH_AUTOEXEC
						WHERE	ACCYYMM	=	@ACCYYMM
						AND		CD_PROC =	@CD_PROC )

				INSERT INTO FAV5_BATCH_AUTOEXEC
					(	DT_SCHEDULE
					,	CD_PROC
					,	ACCYYMM
					,	S_PAIDTIMES
					,	E_PAIDTIMES
					,	S_WORK
					,	E_WORK
					,	YN_SUCCESS

					,	NO_REGIST
					,	DT_REGIST
					,	NO_MODIFY
					,	DT_MODIFY
					)
			VALUES	(	@DT_SCHEDULE
					,	@CD_PROC
					,	@ACCYYMM
					,	@S_PAIDTIMES
					,	@E_PAIDTIMES
					,	NULL
					,	NULL
					,	'R'
				
					,	@NO_REGIST
					,	GETDATE()
					,	@NO_REGIST
					,	GETDATE()
					)
				
		ELSE
			UPDATE	FAV5_BATCH_AUTOEXEC
			SET		ACCYYMM			= @ACCYYMM
			,		S_PAIDTIMES		= @S_PAIDTIMES
			,		E_PAIDTIMES		= @E_PAIDTIMES
		
			,		NO_MODIFY		= @NO_REGIST
			,		DT_MODIFY		= GETDATE()
			WHERE	DT_SCHEDULE = @DT_SCHEDULE
			AND		CD_PROC = @CD_PROC

END

