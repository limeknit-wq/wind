

CREATE PROC [dbo].[P_PayWithdrawDataCreationPgm_저장01]
/*========================================================*/
-- 작성일	:	2015.09.10
-- 작성자	:	OH.J.S
-- 수정자   :   IC,KIM
-- 설명		:	수수료 출금자료 생성 - 저장
-- 변경이력	:	
/*========================================================*/
 @MOD				AS	NVARCHAR(1)
,@ACCYYMM			AS	NVARCHAR(6)
,@CD_PAYTYPE		AS	NVARCHAR(10)  -- 타입 A:수수료, B:지사수상, C:FP시상, D:지역시상.
,@YN_SEND			AS	NVARCHAR(1)
,@CD_COMPANY		AS	NVARCHAR(10)  -- 점포코드..
,@ISRCORPCD			AS	NVARCHAR(10)
,@PAYCHASU			AS	NVARCHAR(3)
,@SEQNO				AS	NVARCHAR(10)
,@WIL_PAYMENT		AS	NUMERIC(18, 0)
,@PRE_OV_PAYMENT    AS  NUMERIC(18,0)
,@AFTER_OV_PAYMENT  AS  NUMERIC(18,0)

,@NO_REGIST			AS	NVARCHAR(10)
AS

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

	IF @MOD = 'I'
	BEGIN
		IF EXISTS	(
					SELECT	1
					FROM	IS_PAYINGOUT
					WHERE	SEQNO = @SEQNO
					)
			BEGIN
				UPDATE	IS_PREMIUM_WITHDRAW_ROWDATA
				SET		ACCYYMM			= @ACCYYMM
				,		CD_PAYTYPE		= @CD_PAYTYPE
				,		YN_SEND			= @YN_SEND
				,		CD_COMPANY		= @CD_COMPANY
				,		ISRCORPCD		= @ISRCORPCD
				,		PAYCHASU		= @PAYCHASU

				,		WIL_PAYMENT		= @WIL_PAYMENT
				,       PRE_OV_PAYMENT  = @PRE_OV_PAYMENT
				,       AFTER_OV_PAYMENT= @AFTER_OV_PAYMENT

				,		NO_MODIFY		= @NO_REGIST
				,		DT_MODIFY		= GETDATE()
				WHERE	SEQNO = @SEQNO
				;
			END
		ELSE
			BEGIN
				--신규 추가
				INSERT INTO IS_PREMIUM_WITHDRAW_ROWDATA
							(	ACCYYMM
							,	CD_PAYTYPE
							,	YN_SEND
							,	CD_COMPANY
							,	ISRCORPCD
							,	PAYCHASU
								
							,	WIL_PAYMENT
							,   PRE_OV_PAYMENT
							,   AFTER_OV_PAYMENT

							,	NO_REGIST		 
							,	DT_REGIST		
							,	NO_MODIFY		 
							,	DT_MODIFY	  
							)
					VALUES	(	@ACCYYMM
							,	@CD_PAYTYPE
							,	@YN_SEND
							,	@CD_COMPANY
							,	@ISRCORPCD
							,	@PAYCHASU
								
							,	@WIL_PAYMENT
							,   @PRE_OV_PAYMENT
							,   @AFTER_OV_PAYMENT

							,	@NO_REGIST
							,	GETDATE()   
							,	@NO_REGIST
							,	GETDATE()  
							)
				;
			END
	END

	ELSE IF @MOD = 'U'
	BEGIN
		UPDATE	IS_PREMIUM_WITHDRAW_ROWDATA
		SET		ACCYYMM			= @ACCYYMM
		,		CD_PAYTYPE		= @CD_PAYTYPE
		,		YN_SEND			= @YN_SEND
		,		CD_COMPANY		= @CD_COMPANY
		,		ISRCORPCD		= @ISRCORPCD
		,		PAYCHASU		= @PAYCHASU

		,		WIL_PAYMENT		= @WIL_PAYMENT
		,       PRE_OV_PAYMENT  = @PRE_OV_PAYMENT
		,       AFTER_OV_PAYMENT= @AFTER_OV_PAYMENT

		,		NO_MODIFY		= @NO_REGIST
		,		DT_MODIFY		= GETDATE()
		WHERE	SEQNO = @SEQNO
		;
	END

	ELSE IF @MOD = 'D'
	BEGIN
		--삭제
		DELETE
		FROM	IS_PREMIUM_WITHDRAW_ROWDATA
		WHERE	SEQNO = @SEQNO
		;
	END

END

