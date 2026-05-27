-- =============================================
-- Author:		S.H.J
-- Create date: 2016.03.29
-- Description:	홍보물신청 등록/조회 신청 및 수정
-- =============================================


CREATE PROCEDURE [dbo].[P_PR_RegPgm_홍보물신청등록_신청]
@MOD				AS  NVARCHAR(2)
,@ACCYYMM			AS	NVARCHAR(6)
,@CD_COMPANY		AS	NVARCHAR(10)
,@REQ_NO_EMP		AS	NVARCHAR(10)
,@CD_BROCHURE		AS	NVARCHAR(10)
,@SEQNO				AS	BIGINT

,@DT_REQUEST		AS	NVARCHAR(8)
,@NO_REQUEST		AS	NVARCHAR(10)
,@DT_RECEIVE		AS	NVARCHAR(8)
,@MEMO				AS	NVARCHAR(255)

,@NO_MODIFY			AS	NVARCHAR(10)

AS
BEGIN
	
	SET NOCOUNT ON;

	IF @MOD = 'IU'
		BEGIN
			IF NOT EXISTS	(
								SELECT	1
								FROM	IS_BROCHURE
								WHERE	SEQNO		=	@SEQNO

								)
					INSERT INTO IS_BROCHURE
							(	ACCYYMM
							,	CD_COMPANY
							,	REQ_NO_EMP
							,	CD_BROCHURE

							,	DT_REQUEST
							,	NO_REQUEST
							,	DT_SUBMIT
							,	DT_DELIVERY
							,	NO_DELIVERY
							,	DT_RECEIVE
							,	MEMO

							,	NO_REGIST
							,	DT_REGIST
							,	NO_MODIFY
							,	DT_MODIFY
							)
					VALUES	(	@ACCYYMM
							,	@CD_COMPANY
							,	@REQ_NO_EMP
							,	@CD_BROCHURE

							,	LEFT(REPLACE(CONVERT(NVARCHAR(20), GETDATE(), 121), '-', ''), 8)
							,	@NO_REQUEST
							,	NULL
							,	NULL
							,	NULL
							,	@DT_RECEIVE
							,	@MEMO

							,	@NO_MODIFY
							,	GETDATE()
							,	@NO_MODIFY
							,	GETDATE()
							)
			
				 ELSE

					UPDATE	IS_BROCHURE
					SET		CD_COMPANY		= @CD_COMPANY
					,		REQ_NO_EMP		= @REQ_NO_EMP

					,		DT_REQUEST		= @DT_REQUEST
					,		NO_REQUEST		= @NO_REQUEST
					,		DT_RECEIVE		= @DT_RECEIVE
					,		MEMO			= @MEMO

					,		NO_MODIFY		= @NO_MODIFY
					,		DT_MODIFY		= GETDATE()
					WHERE	SEQNO = @SEQNO
			END

	IF @MOD = 'D'
		BEGIN
			DELETE FROM IS_BROCHURE
			WHERE 
					SEQNO = @SEQNO
		END



END

