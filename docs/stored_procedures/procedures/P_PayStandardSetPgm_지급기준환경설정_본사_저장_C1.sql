-- =============================================
-- Author:		S.H.J
-- Create date: 2016.04.07
-- Description:	지급기준 환경 설정(본사) - 정착지원 대상
-- =============================================
CREATE PROCEDURE [dbo].[P_PayStandardSetPgm_지급기준환경설정_본사_저장_C1]
@CD_DEPT		AS	NVARCHAR(10)
,@NO_EMP			AS	NVARCHAR(10)
,@PAY_YYMM			AS	NVARCHAR(6)
,@NC_NM_KORNAME		AS	NVARCHAR(30)
,@CD_PAYTYPE		AS	NVARCHAR(20)
,@PAY_MONTH			AS	NVARCHAR(10)

,@NO_REGIST			AS	NVARCHAR(10)

AS
BEGIN
	
	SET NOCOUNT ON;

    IF NOT EXISTS	(
						SELECT	1
						FROM	FAV5_NEWCOMER_PREMIUM
						WHERE	NC_CD_DEPT = @CD_DEPT
						AND		NC_NO_EMP = @NO_EMP
						AND		PAY_YYMM = @PAY_YYMM
						)
			BEGIN
				INSERT INTO FAV5_NEWCOMER_PREMIUM
						(	NC_CD_DEPT
						,	NC_NO_EMP
						,	PAY_YYMM
						,	NC_NM_KORNAME
						,	CD_PAYTYPE
						,	PAY_MONTH

						,	NO_REGIST
						,	DT_REGIST
						,	NO_MODIFY
						,	DT_MODIFY
						)
				VALUES	(	@CD_DEPT
						,	@NO_EMP
						,	@PAY_YYMM
						,	@NC_NM_KORNAME
						,	@CD_PAYTYPE
						,	@PAY_MONTH
				
						,	@NO_REGIST
						,	GETDATE()
						,	@NO_REGIST
						,	GETDATE()
						)
				END
	ELSE
			BEGIN
				UPDATE	FAV5_NEWCOMER_PREMIUM
				SET		NC_CD_DEPT		= @CD_DEPT
				,		NC_NO_EMP		= @NO_EMP
				,		PAY_YYMM		= @PAY_YYMM
				,		NC_NM_KORNAME	= @NC_NM_KORNAME
				,		CD_PAYTYPE		= @CD_PAYTYPE
				,		PAY_MONTH		= @PAY_MONTH

				,		NO_MODIFY		= @NO_REGIST
				,		DT_MODIFY		= GETDATE()
		
				WHERE	NC_CD_DEPT = @CD_DEPT
				AND		NC_NO_EMP = @NO_EMP
				AND		PAY_YYMM = @PAY_YYMM
				;
			END
END

