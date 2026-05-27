
-- =============================================
-- Author:		S.H.J
-- Create date: 2016.03.30
-- Description:	지사운영경비 요청 - 경비 신청 내역 저장

-- drop PROCEDURE P_JisaOperCostReqPgm_지사운영경비요청_저장
-- =============================================
CREATE PROCEDURE [dbo].[P_JisaOperCostReqPgm_지사운영경비요청_저장]
@MOD				AS  NVARCHAR(2)
,@SEQNO				AS	NVARCHAR(10)
,@APP_DATE			AS	NVARCHAR(8)
,@PAYCHASU			AS	SMALLINT
,@CD_COMPANY		AS	NVARCHAR(10)

,@APP_NO_EMP		AS	NVARCHAR(10)
,@APP_NM_KORNAME	AS	NVARCHAR(30)

,@APP_AMOUNT		AS	NUMERIC(18, 0)
,@APP_STATUS		AS	NVARCHAR(10)
,@APP_BIGO			AS	NVARCHAR(100)

,@ACCOUNTNUM		AS	NVARCHAR(20)
,@DEPOSITOR			AS	NVARCHAR(30)
,@BANKNM			AS	NVARCHAR(30)

,@NO_REGIST			AS	NVARCHAR(10)

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	 

	IF @MOD = 'IU'
	BEGIN

		IF NOT EXISTS	(
							SELECT	1
							FROM	FI_EXPENSE_COST_APPLY
							WHERE	SEQNO		=	@SEQNO
							)

				INSERT INTO FI_EXPENSE_COST_APPLY
					(	APP_DATE
					,   CD_BRANCH
					,	CD_COMPANY	
					,	PAYCHASU
					,	APP_NO_EMP
					,	APP_NM_KORNAME
					,	APP_AMOUNT
					,	APP_STATUS
					,	APP_BIGO

					,	ACCOUNTNUM
					,	DEPOSITOR
					,	BANKNM					

					,	NO_REGIST
					,	DT_REGIST
					,	NO_MODIFY
					,	DT_MODIFY
					)
			VALUES	(	@APP_DATE
					,	@CD_COMPANY
					,	@CD_COMPANY
					,	@PAYCHASU
					,	@APP_NO_EMP
					,	@APP_NM_KORNAME
					,	@APP_AMOUNT
					,	@APP_STATUS
					,	@APP_BIGO

					,	@ACCOUNTNUM
					,	@DEPOSITOR
					,	@BANKNM					

					,	@NO_REGIST
					,	GETDATE()
					,	@NO_REGIST
					,	GETDATE()
					)
		
			 ELSE
				UPDATE	FI_EXPENSE_COST_APPLY
				SET		APP_AMOUNT		= @APP_AMOUNT
				,		APP_STATUS		= @APP_STATUS
				,		APP_BIGO		= @APP_BIGO
				
				,		ACCOUNTNUM		= @ACCOUNTNUM
				,		DEPOSITOR		= @DEPOSITOR
				,		BANKNM			= @BANKNM
				
				,		NO_MODIFY		= @NO_REGIST
				,		DT_MODIFY		= GETDATE()
				WHERE	SEQNO = @SEQNO
	END

	ELSE IF @MOD = 'D'
	BEGIN
		DELETE FROM FI_EXPENSE_COST_APPLY
		WHERE	SEQNO = @SEQNO
	END
END

