
-- =============================================
-- Author:		S.H.J
-- Create date: 2016.03.29
-- Description:	홍보물신청 마감
-- exec P_PR_RegPgm_홍보물신청_마감 'S','201604','A008001',NULL,'205541'
-- select * from IS_BROCHURE_CLOSE
-- drop PROCEDURE P_PR_RegPgm_홍보물신청_마감
-- =============================================

CREATE PROCEDURE [dbo].[P_PR_RegPgm_홍보물신청_마감]
@ACCYYMM			AS	NVARCHAR(6)
,@CD_BROCHURE		AS	NVARCHAR(10)
,@CLOSEYN			AS	NVARCHAR(1)
,@NO_REGIST			AS	NVARCHAR(10)

AS
BEGIN
	SET NOCOUNT ON;

			IF EXISTS	(
				SELECT	1
				FROM	IS_BROCHURE_CLOSE
				WHERE	ACCYYMM = @ACCYYMM
				AND		CD_BROCHURE = @CD_BROCHURE
				)
				BEGIN
					UPDATE	IS_BROCHURE_CLOSE
					SET		CLOSEYN = @CLOSEYN
					,		NO_MODIFY		= @NO_REGIST
					,		DT_MODIFY		= GETDATE()
					WHERE	ACCYYMM = @ACCYYMM
					AND		CD_BROCHURE = @CD_BROCHURE
					;
				END
				ELSE
				BEGIN
					--신규등록
					INSERT INTO IS_BROCHURE_CLOSE
							(	ACCYYMM
							,	CD_BROCHURE
							,	CLOSEYN

							,	NO_REGIST
							,	DT_REGIST
							,	NO_MODIFY
							,	DT_MODIFY
							)
					VALUES	(	@ACCYYMM
							,	@CD_BROCHURE
							,	@CLOSEYN

							,	@NO_REGIST
							,	GETDATE()
							,	@NO_REGIST
							,	GETDATE()
							)
				END
END

