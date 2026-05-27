-- =============================================
-- Author:		S.H.J
-- Create date: 2016.07.25
-- Description:	더존코드 저장
-- =============================================
CREATE PROCEDURE [dbo].[P_FPWithHoldingTheZoneCode_더존코드_저장]
@MOD			AS NVARCHAR(2)
, @NO_RES		AS NVARCHAR(13)
, @DZ_CODE		AS NVARCHAR(13)
, @NM_EMP		AS NVARCHAR(50)

, @NO_REGIST	AS NVARCHAR(10)
AS
BEGIN
	
	SET NOCOUNT ON;

   IF @MOD = 'IU' 
	BEGIN
		IF EXISTS	(
					SELECT	1
					FROM	IS_DZEMPCODE
					WHERE	NO_RES = @NO_RES
					)
			UPDATE	IS_DZEMPCODE
			SET		DZ_CODE			= @DZ_CODE
			,		NM_EMP			= @NM_EMP

			,		NO_MODIFY		= @NO_REGIST
			,		DT_MODIFY		= GETDATE()
			WHERE	NO_RES = @NO_RES
			;
		ELSE			
			INSERT INTO IS_DZEMPCODE
					(	NO_RES
					,	DZ_CODE
					,	NM_EMP
					
					,	NO_REGIST
					,	DT_REGIST
					,	NO_MODIFY
					,	DT_MODIFY
					)
			VALUES	(	@NO_RES
					,	@DZ_CODE
					,	@NM_EMP

					,	@NO_REGIST
					,	GETDATE()
					,	@NO_REGIST
					,	GETDATE()
					)
			;
		END

	ELSE IF  @MOD = 'D' 
	BEGIN
		DELETE
		FROM	IS_DZEMPCODE
		WHERE	NO_RES = @NO_RES
		;
	END
END

