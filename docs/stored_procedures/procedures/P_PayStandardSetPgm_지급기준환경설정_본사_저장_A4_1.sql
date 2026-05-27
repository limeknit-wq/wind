-- =============================================
-- Author:		BSPARK
-- Create date: 2016.09.23
-- Description:	지급기준 환경 설정(본사) 저장 _지사별 수수료정의
-- EXEC P_PayStandardSetPgm_지급기준환경설정_본사_저장_A4_1 '1','F0101','99991231','120006'
-- =============================================
CREATE PROCEDURE [dbo].[P_PayStandardSetPgm_지급기준환경설정_본사_저장_A4_1] 
@RUNORDER			AS	INT
,@VER				AS  INT
,@ACCITEMCODE		AS	NVARCHAR(10)
,@EFFDATE			AS  NVARCHAR(8)

,@NO_REGIST			AS	NVARCHAR(10)
AS
BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

		UPDATE FAV5_ACCOUNT_ITEM_ORDER
		SET EFFDATE = convert(char(8),DATEADD(day,-1,getdate()),112)
		WHERE EFFDATE = '99991231'
		AND VER = @VER - 1


		INSERT INTO FAV5_ACCOUNT_ITEM_ORDER
				(	RUNORDER
				,	VER
				,	ACCITEMCODE
				,	EFFDATE
				
				,	NO_REGIST
				,	DT_REGIST
				,	NO_MODIFY
				,	DT_MODIFY
				)
				VALUES	(	@RUNORDER
						,	@VER
						,	@ACCITEMCODE
						,	@EFFDATE
				
						,	@NO_REGIST
						,	GETDATE()
						,	@NO_REGIST
						,	GETDATE()
						)

END

