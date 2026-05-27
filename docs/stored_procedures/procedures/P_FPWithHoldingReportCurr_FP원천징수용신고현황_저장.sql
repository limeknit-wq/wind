-- =============================================
-- Author:		S.H.J
-- Create date: 2016.08.11
-- Description:	FP원천징수용 신고 현황 저장

-- 
-- =============================================
CREATE PROCEDURE [dbo].[P_FPWithHoldingReportCurr_FP원천징수용신고현황_저장]
 @MOD				AS	NVARCHAR(1)
,@SEQNO				AS	NVARCHAR(10)
,@ACCYYMM			AS	NVARCHAR(6)
,@CD_COMPANY		AS	NVARCHAR(10)
,@NM_REGISTER		AS	NVARCHAR(50)
,@CD_BRANCH			AS	NVARCHAR(10)
,@NM_BRANCH			AS	NVARCHAR(50)

,@NM_EMP			AS	NVARCHAR(30)
,@NO_RES			AS	NVARCHAR(20)
,@ADDRESS			AS	NVARCHAR(100)

,@RISKSUF_AMOUNT    AS	NUMERIC(18,0)
,@TOTALAMT			AS	NUMERIC(18,0)
,@FIX_AMOUNT		AS	NUMERIC(18,0)
 
,@DZ_CODE			AS	NVARCHAR(10)
,@ETC_MEMO			AS	NVARCHAR(50)

,@NO_REGIST			AS	NVARCHAR(10)
AS
BEGIN
	
	SET NOCOUNT ON;

	IF @MOD = 'I'
		BEGIN
			INSERT INTO IS_WITHHOLDINGFILE
					(	ACCYYMM
					,	NM_EMP		
					,	CD_COMPANY
					,	NM_REGISTER
					,	CD_BRANCH
					,	NM_BRANCH
					
					,	NO_RES		
					,	[ADDRESS]
					,   RISKSUF_AMOUNT
					,	TOTALAMT
					,	FIX_AMOUNT

					 
					 
					,	ETC_MEMO
					
					,	NO_REGIST
					,	DT_REGIST
					,	NO_MODIFY
					,	DT_MODIFY
					)
			VALUES	(	@ACCYYMM
					,	@NM_EMP		
					,	@CD_COMPANY
					,	@NM_REGISTER
					,	@CD_BRANCH
					,	@NM_BRANCH

					,	@NO_RES		
					,	@ADDRESS
					,   @RISKSUF_AMOUNT	
					,	@TOTALAMT
					,	@FIX_AMOUNT

					 
					,	@ETC_MEMO

					,	@NO_REGIST
					,	GETDATE()
					,	@NO_REGIST
					,	GETDATE()
					)
			;
		END

	ELSE IF @MOD = 'U'
		BEGIN

			UPDATE	IS_WITHHOLDINGFILE
			SET		CD_BRANCH		= @CD_BRANCH
			,		NM_BRANCH		= @NM_BRANCH

			,		NM_EMP			= @NM_EMP
			,		NO_RES			= @NO_RES
			,		[ADDRESS]		= @ADDRESS
			,       RISKSUF_AMOUNT  = @RISKSUF_AMOUNT
			,		TOTALAMT		= @TOTALAMT
			,		FIX_AMOUNT		= @FIX_AMOUNT

		 
			,		ETC_MEMO		= @ETC_MEMO
			
			,		NO_MODIFY		= @NO_REGIST
			,		DT_MODIFY		= GETDATE()
			WHERE	SEQNO		= CONVERT(BIGINT, @SEQNO)
			AND		ACCYYMM		= @ACCYYMM
			AND		CD_COMPANY	= @CD_COMPANY
			;
		END

	ELSE IF  @MOD = 'D' 
		BEGIN
			DELETE
			FROM	IS_WITHHOLDINGFILE
			WHERE	SEQNO		= CONVERT(BIGINT, @SEQNO)
			AND		ACCYYMM		= @ACCYYMM
			AND		CD_COMPANY	= @CD_COMPANY
			;
		END

	--더존코드 등록
	IF @DZ_CODE <> '' AND @NO_RES <> ''
	BEGIN
		IF NOT EXISTS	( 
					SELECT	1
					FROM	IS_DZEMPCODE
					WHERE	NO_RES = @NO_RES
					)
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

END

