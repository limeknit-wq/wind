-- =============================================
-- Author:		S.H.J
-- Create date: 2016.07.26
-- Description:	정산수수료 송금전 체크 - 저장
-- =============================================
CREATE PROCEDURE [dbo].[P_CalcPayCheck_정산수수료송금전체크_저장]
@ACCYYMM				AS NVARCHAR(6)
,@CD_DIVISION			AS NVARCHAR(10)
,@FP_SENDDATE			AS NVARCHAR(8)
,@BR_SENDDATE			AS NVARCHAR(8)

,@BR_HOLDOFFAMT		AS	NUMERIC(18, 0)    -- fp보류
,@BO_HOLDOFFAMT        as numeric(18,0)   -- 본사보류...
,@SD_BALANCE            as numeric(18,0)   -- 송금요청차감잔액

,@BR_ACCOUNTNUM			AS NVARCHAR(20)
,@BR_DEPOSITOR			AS NVARCHAR(30)
,@BR_BANKNM				AS NVARCHAR(30)
,@ETC_REMARK			AS NVARCHAR(50)

,@NO_REGIST				AS NVARCHAR(10) 
AS
BEGIN
	
	SET NOCOUNT ON; 

UPDATE 	FI_PREMIUM_ACCOUNT_CHECK
		SET		BR_HOLDOFFAMT	= @BR_HOLDOFFAMT
		,		BO_HOLDOFFAMT	= @BO_HOLDOFFAMT
		,		SD_BALANCE		= @SD_BALANCE

		,		FP_SENDDATE		= @FP_SENDDATE
		,		BR_SENDDATE		= @BR_SENDDATE

		,		BR_ACCOUNTNUM	= @BR_ACCOUNTNUM
		,		BR_DEPOSITOR	= @BR_DEPOSITOR
		,		BR_BANKNM		= @BR_BANKNM
		,		ETC_REMARK		= @ETC_REMARK

		,		NO_MODIFY		= @NO_REGIST  
		,		DT_MODIFY		= GETDATE() 
		WHERE	ACCYYMM = @ACCYYMM
		AND		CD_DIVISION = @CD_DIVISION

END
