-- =============================================
-- Author:		S.H.J
-- Create date: 2016.04.07
-- Description:	지급기준 환경 설정(본사) - 도입양성 대상
-- DROP PROCEDURE P_PayStandardSetPgm_지급기준환경설정_본사_저장_C2
-- =============================================
CREATE PROCEDURE [dbo].[P_PayStandardSetPgm_지급기준환경설정_본사_저장_C2]
@grd				AS	NVARCHAR(2)
,@CD_DEPT			AS	NVARCHAR(10)
,@NO_EMP			AS	NVARCHAR(10)

,@DP_NM_KORNAME		AS	NVARCHAR(30)

,@NC_CD_DEPT		NVARCHAR(10)
,@NC_NO_EMP			NVARCHAR(10)
,@PAY_YYMM			NVARCHAR(6)
,@CD_PAYTYPE		NVARCHAR(10)
,@PAY_MONTH			NVARCHAR(10)

,@NO_REGIST			AS	NVARCHAR(10)



AS
BEGIN
	
	SET NOCOUNT ON;

	IF @grd = 'M'
		BEGIN
			IF NOT EXISTS	(
								SELECT	1
								FROM	FAV5_INTRODUCT_MASTER
								WHERE	DP_CD_DEPT = @CD_DEPT
								AND		DP_NO_EMP = @NO_EMP
								)
		
					INSERT INTO FAV5_INTRODUCT_MASTER
							(	DP_CD_DEPT
							,	DP_NO_EMP
							,	DP_NM_KORNAME
							
							,	NO_REGIST
							,	DT_REGIST
							,	NO_MODIFY
							,	DT_MODIFY
							)
					VALUES	(	@CD_DEPT
							,	@NO_EMP
							,	@DP_NM_KORNAME
							
							,	@NO_REGIST
							,	GETDATE()
							,	@NO_REGIST
							,	GETDATE()
							)

			ELSE
					UPDATE	FAV5_INTRODUCT_MASTER
					SET		DP_NM_KORNAME = @DP_NM_KORNAME
					
					,		NO_MODIFY	= @NO_REGIST
					,		DT_MODIFY	= GETDATE()
					
					WHERE	DP_CD_DEPT = @CD_DEPT
					AND		DP_NO_EMP = @NO_EMP
					
		
			END

	IF @grd = 'DT'
		BEGIN
			IF NOT EXISTS	(
						SELECT	1
						FROM	FAV5_INTRODUCT_PREMIUM
						WHERE	DP_CD_DEPT	= @CD_DEPT
						AND		DP_NO_EMP	= @NO_EMP
						AND		NC_CD_DEPT	= @NC_CD_DEPT
						AND		NC_NO_EMP	= @NC_NO_EMP
						AND		PAY_YYMM	= @PAY_YYMM
						)
			

				INSERT INTO FAV5_INTRODUCT_PREMIUM
						(	DP_CD_DEPT
						,	DP_NO_EMP
						,	NC_CD_DEPT
						,	NC_NO_EMP
						,	PAY_YYMM
						,	CD_PAYTYPE
						,	PAY_MONTH
				
						,	NO_REGIST
						,	DT_REGIST
						,	NO_MODIFY
						,	DT_MODIFY
						)
				VALUES	(	@CD_DEPT
						,	@NO_EMP
						,	@NC_CD_DEPT
						,	@NC_NO_EMP
						,	@PAY_YYMM
						,	@CD_PAYTYPE
						,	@PAY_MONTH
				
						,	@NO_REGIST
						,	GETDATE()
						,	@NO_REGIST
						,	GETDATE()
						)
			ELSE
				UPDATE	FAV5_INTRODUCT_PREMIUM
				SET		CD_PAYTYPE	= @CD_PAYTYPE
				,		PAY_MONTH	= @PAY_MONTH
		
				,		NO_MODIFY	= @NO_REGIST
				,		DT_MODIFY	= GETDATE()
		
				WHERE	DP_CD_DEPT	= @CD_DEPT
				AND		DP_NO_EMP	= @NO_EMP
				AND		NC_CD_DEPT	= @NC_CD_DEPT
				AND		NC_NO_EMP	= @NC_NO_EMP
				AND		PAY_YYMM	= @PAY_YYMM
				
		END
		
END

