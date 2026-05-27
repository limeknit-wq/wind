-- =============================================
-- Author:		S.H.J
-- Create date: 2016.10.24
-- Description:	지사별 사업계획 저장

-- EXEC P_BusinessPlanPgm_지사별사업계획_저장 '0000000001','2014'
-- =============================================
CREATE PROCEDURE [dbo].[P_BusinessPlanPgm_지사별사업계획_저장]
 @MOD				AS	NVARCHAR(1)
,@BIZ_YYYY			AS	NVARCHAR(4)
,@CD_DIVISION		AS	NVARCHAR(10)
,@BIZ_GUBUN			AS	NVARCHAR(10)
,@NM_DIVISION		AS	NVARCHAR(30)

,@PYEAR_AVG			AS	NUMERIC(18, 0)
,@MON_01			AS	NUMERIC(18, 0)
,@MON_02			AS	NUMERIC(18, 0)
,@MON_03			AS	NUMERIC(18, 0)
,@MON_04			AS	NUMERIC(18, 0)
,@MON_05			AS	NUMERIC(18, 0)
,@MON_06			AS	NUMERIC(18, 0)
,@MON_07			AS	NUMERIC(18, 0)
,@MON_08			AS	NUMERIC(18, 0)
,@MON_09			AS	NUMERIC(18, 0)
,@MON_10			AS	NUMERIC(18, 0)
,@MON_11			AS	NUMERIC(18, 0)
,@MON_12			AS	NUMERIC(18, 0)

,@NO_REGIST			AS	NVARCHAR(10)
AS
BEGIN
 
	SET NOCOUNT ON;
	 
	 IF @MOD = 'I'
	BEGIN
		INSERT INTO 통계_지사별사업계획
				(	BIZ_YYYY
				,	CD_DIVISION
				,	BIZ_GUBUN
				,	NM_DIVISION

				,	PYEAR_AVG
				,	MON_01
				,	MON_02
				,	MON_03
				,	MON_04
				,	MON_05
				,	MON_06
				,	MON_07
				,	MON_08
				,	MON_09
				,	MON_10
				,	MON_11
				,	MON_12
				
				,	NO_REGIST
				,	DT_REGIST
				,	NO_MODIFY
				,	DT_MODIFY
				)
		VALUES	(	@BIZ_YYYY
				,	@CD_DIVISION
				,	@BIZ_GUBUN
				,	@NM_DIVISION

				,	@PYEAR_AVG
				,	@MON_01
				,	@MON_02
				,	@MON_03
				,	@MON_04
				,	@MON_05
				,	@MON_06
				,	@MON_07
				,	@MON_08
				,	@MON_09
				,	@MON_10
				,	@MON_11
				,	@MON_12

				,	@NO_REGIST
				,	GETDATE()
				,	@NO_REGIST
				,	GETDATE()
				)
		;
	END

	ELSE IF @MOD = 'U'
	BEGIN
		UPDATE	통계_지사별사업계획
		SET		MON_01			= @MON_01
		,		MON_02			= @MON_02
		,		MON_03			= @MON_03
		,		MON_04			= @MON_04
		,		MON_05			= @MON_05
		,		MON_06			= @MON_06
		,		MON_07			= @MON_07
		,		MON_08			= @MON_08
		,		MON_09			= @MON_09
		,		MON_10			= @MON_10
		,		MON_11			= @MON_11
		,		MON_12			= @MON_12
		
		,		NO_MODIFY		= @NO_REGIST
		,		DT_MODIFY		= GETDATE()
		WHERE	BIZ_YYYY = @BIZ_YYYY
		AND		CD_DIVISION = @CD_DIVISION
		AND		BIZ_GUBUN = @BIZ_GUBUN
		;
	END

	ELSE IF  @MOD = 'D' 
	BEGIN
		DELETE
		FROM	통계_지사별사업계획
		WHERE	BIZ_YYYY = @BIZ_YYYY
		AND		CD_DIVISION = @CD_DIVISION
		AND		BIZ_GUBUN = @BIZ_GUBUN
		;
	END

END

