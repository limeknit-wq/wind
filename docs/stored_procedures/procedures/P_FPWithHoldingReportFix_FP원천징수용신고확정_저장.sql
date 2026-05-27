-- =============================================
-- Author:		S.H.J
-- Create date: 2016.08.11
-- Description:	FP원천징수용 신고 확정- 저장
-- =============================================
CREATE PROCEDURE [dbo].[P_FPWithHoldingReportFix_FP원천징수용신고확정_저장]
@MOD				AS	NVARCHAR(1)
,@SEQNO				AS	NVARCHAR(10)
,@ACCYYMM			AS	NVARCHAR(6)
,@CD_COMPANY		AS	NVARCHAR(10)
,@NM_REGISTER		AS	NVARCHAR(50)
,@CD_BRANCH			AS	NVARCHAR(10)
,@NM_BRANCH			AS	NVARCHAR(50)

,@NO_EMP			AS	NVARCHAR(10)
,@NM_EMP			AS	NVARCHAR(30)
,@NO_RES			AS	NVARCHAR(20)
,@ADDRESS			AS	NVARCHAR(100)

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
					,	CD_COMPANY
					,	NM_REGISTER
					,	CD_BRANCH
					,	NM_BRANCH
					,	NO_EMP		
					,	NM_EMP		
					
					,	NO_RES		
					,	[ADDRESS]
					,	TOTALAMT
					,	FIX_AMOUNT

					,	ISR101AMT
					,	ISR102AMT
					,	ISR103AMT
					,	ISR104AMT
					,	ISR105AMT
					,	ISR106AMT
					,	ISR107AMT
					,	ISR108AMT
					,	ISR109AMT
					,	ISR110AMT
					,	ISR111AMT
					,	ISR112AMT
					,	ISR113AMT
					,	ISR114AMT
					,	ISR115AMT
					,	ISR116AMT

					,	ISR201AMT
					,	ISR202AMT
					,	ISR203AMT
					,	ISR204AMT
					,	ISR205AMT
					,	ISR206AMT
					,	ISR207AMT
					,	ISR208AMT
					,	ISR209AMT
					,	ISR210AMT
					,	ISR211AMT
					,	CARAMT 
					,	ISR997AMT

					,	ETC_MEMO
					
					,	NO_REGIST
					,	DT_REGIST
					,	NO_MODIFY
					,	DT_MODIFY
					)
			VALUES	(	@ACCYYMM
					,	@CD_COMPANY
					,	@NM_REGISTER
					,	@CD_BRANCH
					,	@NM_BRANCH
					,	@NO_EMP		
					,	@NM_EMP		

					,	@NO_RES		
					,	@ADDRESS	
					,	@TOTALAMT
					,	@FIX_AMOUNT

					,	0		--@ISR101AMT
					,	0		--@ISR102AMT
					,	0		--@ISR103AMT
					,	0		--@ISR104AMT
					,	0		--@ISR105AMT
					,	0		--@ISR106AMT
					,	0		--@ISR107AMT
					,	0		--@ISR108AMT
					,	0		--@ISR109AMT
					,	0		--@ISR110AMT
					,	0		--@ISR111AMT
					,	0		--@ISR112AMT
					,	0		--@ISR113AMT
					,	0		--@ISR114AMT
					,	0		--@ISR115AMT
					,	0		--@ISR116AMT

					,	0		--@ISR201AMT
					,	0		--@ISR202AMT
					,	0		--@ISR203AMT
					,	0		--@ISR204AMT
					,	0		--@ISR205AMT
					,	0		--@ISR206AMT
					,	0		--@ISR207AMT
					,	0		--@ISR208AMT
					,	0		--@ISR209AMT
					,	0		--@ISR210AMT
					,	0		--@ISR211AMT   
					,	0		--@CARAMT
					,	0		--@ISR997AMT   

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

			,		NO_EMP			= @NO_EMP
			,		NM_EMP			= @NM_EMP
			,		NO_RES			= @NO_RES
			,		[ADDRESS]		= @ADDRESS
			,		TOTALAMT		= @TOTALAMT
			,		FIX_AMOUNT		= @FIX_AMOUNT

			--,		ISR101AMT		= @ISR101AMT
			--,		ISR102AMT		= @ISR102AMT
			--,		ISR103AMT		= @ISR103AMT
			--,		ISR104AMT		= @ISR104AMT
			--,		ISR105AMT		= @ISR105AMT
			--,		ISR106AMT		= @ISR106AMT
			--,		ISR107AMT		= @ISR107AMT
			--,		ISR108AMT		= @ISR108AMT
			--,		ISR109AMT		= @ISR109AMT
			--,		ISR110AMT		= @ISR110AMT
			--,		ISR111AMT		= @ISR111AMT
			--,		ISR112AMT		= @ISR112AMT
			--,		ISR113AMT		= @ISR113AMT
			--,		ISR114AMT		= @ISR114AMT
			--,		ISR115AMT		= @ISR115AMT
			--,		ISR116AMT		= @ISR116AMT

			--,		ISR201AMT		= @ISR201AMT
			--,		ISR202AMT		= @ISR202AMT
			--,		ISR203AMT		= @ISR203AMT
			--,		ISR204AMT		= @ISR204AMT
			--,		ISR205AMT		= @ISR205AMT
			--,		ISR206AMT		= @ISR206AMT
			--,		ISR207AMT		= @ISR207AMT
			--,		ISR208AMT		= @ISR208AMT
			--,		ISR209AMT		= @ISR209AMT
			--,		ISR210AMT		= @ISR210AMT
			--,		ISR211AMT		= @ISR211AMT
			--,		CARAMT			= @CARAMT
			--,		ISR997AMT		= @ISR997AMT

			,		ETC_MEMO		= @ETC_MEMO
			
			,		NO_MODIFY		= @NO_REGIST
			,		DT_MODIFY		= GETDATE()
			WHERE	ACCYYMM		= @ACCYYMM
			AND		CD_COMPANY	= @CD_COMPANY
			AND		SEQNO		= CONVERT(BIGINT, @SEQNO)
			;
		END

	ELSE IF  @MOD = 'D' 
		BEGIN
			DELETE
			FROM	IS_WITHHOLDINGFILE
			WHERE	ACCYYMM		= @ACCYYMM
			AND		CD_COMPANY	= @CD_COMPANY
			AND		SEQNO		= CONVERT(BIGINT, @SEQNO)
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

