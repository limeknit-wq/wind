
/*
  -- 총수수료일괄1 삭제처리
*/
CREATE PROC [dbo].[P_PayWithdrawPgm_출금등록_일괄삭제]
 @ACCYYMM     VARCHAR(6) ='',
 @NO_REGIST   VARCHAR(10)=''
 AS
    SET NOCOUNT ON;

	BEGIN
		--삭제전 이력 등록
		INSERT INTO IS_PAYINGOUT_DEL
		(		ACCYYMM
		,		CD_COMPANY
		,		ISRCORPCD
		,		PAYCHASU
		,		CD_PAYTYPE
		
		,		NO_REGIST
		,		DT_REGIST
		)
		SELECT	ACCYYMM
		,		CD_COMPANY
		,		ISRCORPCD
		,		PAYCHASU
		,		CD_PAYTYPE
		
		,		@NO_REGIST
		,		GETDATE()
		FROM	IS_PAYINGOUT
		WHERE	ACCYYMM=@ACCYYMM and isrcorpcd='ISR000' and PAYCHASU=1   -- 총수수료일괄1 삭제처리  
		;

		--삭제
		DELETE
		FROM	IS_PAYINGOUT
		WHERE	ACCYYMM=@ACCYYMM and isrcorpcd='ISR000' and PAYCHASU=1   -- 총수수료일괄1 삭제처리  
		;
		
		--소득정산 지급총액 테이블의 송금처리 등록
		UPDATE	IS_INCOMETOTAL
		SET		SENDYN		= 'F'

		,		NO_MODIFY	= @NO_REGIST
		,		DT_MODIFY	= GETDATE()
		WHERE	ACCYYMM = @ACCYYMM
		-- AND		CD_COMPANY = @CD_COMPANY
		AND		ISRCORPCD = 'ISR000'
		;
	END

	 
