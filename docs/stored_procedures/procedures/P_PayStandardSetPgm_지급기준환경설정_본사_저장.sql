-- =============================================
-- Author:		S.H.J
-- Create date: 2016.03.18
-- Description:	지급기준 환경 설정(본사) 저장
-- =============================================
CREATE PROCEDURE [dbo].[P_PayStandardSetPgm_지급기준환경설정_본사_저장] 
@gbn				AS	NVARCHAR(1)
,@ACCYYMM			AS	NVARCHAR(6)
,@DT_SCHEDULE		AS	NVARCHAR(8)
,@YN_STATUS			AS	NVARCHAR(1)
,@ACC_SCHEDULE		AS	NVARCHAR(8)

,@NO_REGIST			AS	NVARCHAR(10)
AS
BEGIN

	SET NOCOUNT ON;

	if @gbn = 'A3' -- 정산및마감 예정일
	begin
		IF NOT EXISTS ( 
						SELECT	1
						FROM	FAV5_ACCFINISH_STATUS
						WHERE	ACCYYMM	=	@ACCYYMM )

			INSERT INTO FAV5_ACCFINISH_STATUS(
						ACCYYMM, DT_SCHEDULE, YN_STATUS, ACC_SCHEDULE
						, NO_REGIST, DT_REGIST,	NO_MODIFY, DT_MODIFY)
				VALUES	(@ACCYYMM, @DT_SCHEDULE,@YN_STATUS,	@ACC_SCHEDULE
						, @NO_REGIST, GETDATE(), @NO_REGIST, GETDATE())
				
		ELSE
			UPDATE	FAV5_ACCFINISH_STATUS
			SET		DT_SCHEDULE		= @DT_SCHEDULE
			,		YN_STATUS		= @YN_STATUS
			,		ACC_SCHEDULE	= @ACC_SCHEDULE
			
			,		NO_MODIFY		= @NO_REGIST
			,		DT_MODIFY		= GETDATE()
			WHERE	ACCYYMM = @ACCYYMM
	end
END

