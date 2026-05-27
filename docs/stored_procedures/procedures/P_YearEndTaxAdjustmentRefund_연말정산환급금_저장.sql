-- =============================================
-- Author:		S.H.J
-- Create date: 2016.07.12
-- Description:	연말정산환급금 조회
-- =============================================
CREATE PROCEDURE [dbo].[P_YearEndTaxAdjustmentRefund_연말정산환급금_저장]
 @MOD					AS	NVARCHAR(1)
,@년도					AS	NVARCHAR(4)
,@주민번호				AS	NVARCHAR(13)
,@사원번호				AS	NVARCHAR(10)
,@본부					AS	NVARCHAR(10)
,@지사					AS	NVARCHAR(10)
,@지점					AS	NVARCHAR(10)
,@사원명				AS	NVARCHAR(30)
,@직책코드				AS	NVARCHAR(10)
,@퇴직여부				AS	NVARCHAR(1)
,@환급세액소득세		AS	NUMERIC(18, 0)
,@환급세액지방소득세	AS	NUMERIC(18, 0)
,@공제요청액			AS	NUMERIC(18, 0)
,@수수료공제			AS	NUMERIC(18, 0)
,@최종송금액			AS	NUMERIC(18, 0)
,@계좌번호				AS	NVARCHAR(20)
,@은행코드				AS	NVARCHAR(10)
,@예금주				AS	NVARCHAR(30)
,@공제사유				AS	NVARCHAR(50)
,@송금상태				AS	NVARCHAR(10)

,@NO_REGIST				AS	NVARCHAR(10)


AS
BEGIN
	
	SET NOCOUNT ON;

	IF @MOD = 'I'
	BEGIN
		INSERT INTO FI_RETURN_TAX
				(	ACCYYYY
				,	NO_RES
				,	NO_EMP
				,	CD_REGION
				,	CD_DIVISION
				,	CD_BRANCH
				,	NM_KORNAME
				,   CD_JOBRES
				,	YN_RETIRE
				,	RTNTAX_SO
				,	RTNTAX_JI
				,	DEDUCT_AMT
				,	CHARGE_AMT
				,	SEND_AMOUNT
				,	ACCOUNTNUM
				,	BANKCODE
				,	DEPOSITOR
				,	DEDUCT_REASON
				,	ST_SEND
				
				,	NO_REGIST
				,	DT_REGIST
				,	NO_MODIFY
				,	DT_MODIFY
				)
		VALUES	(	
					@년도				
				,	@주민번호			
				,	@사원번호			
				,	@본부				
				,	@지사				
				,	@지점				
				,	@사원명			
				,	@직책코드			
				,	@퇴직여부			
				,	@환급세액소득세	
				,	@환급세액지방소득세
				,	@공제요청액		
				,	@수수료공제		
				,	@최종송금액		
				,	@계좌번호			
				,	@은행코드			
				,	@예금주			
				,	@공제사유			
				,	@송금상태	
						
				,	@NO_REGIST
				,	GETDATE()
				,	@NO_REGIST
				,	GETDATE()
				)
		;
	END

	ELSE IF @MOD = 'U'
	BEGIN
		UPDATE	FI_RETURN_TAX
		SET		CD_REGION		= @본부				
		,		CD_DIVISION		= @지사				
		,		CD_BRANCH		= @지점				
		,		NM_KORNAME		= @사원명
		
		,		CD_JOBRES		= @직책코드			
		,		YN_RETIRE		= @퇴직여부			
		,		RTNTAX_SO		= @환급세액소득세	
		,		RTNTAX_JI		= @환급세액지방소득세
		,		DEDUCT_AMT		= @공제요청액		
		,		CHARGE_AMT		= @수수료공제		
		,		SEND_AMOUNT		= @최종송금액		
		,		ACCOUNTNUM		= @계좌번호			
		,		BANKCODE		= @은행코드			
		,		DEPOSITOR		= @예금주			
		,		DEDUCT_REASON	= @공제사유			
		,		ST_SEND			= @송금상태	
								  
		,		NO_MODIFY		= @NO_REGIST
		,		DT_MODIFY		= GETDATE()

		WHERE	ACCYYYY = @년도
		AND		NO_RES = @주민번호
		AND		NO_EMP = @사원번호
		;
	END

	ELSE IF  @MOD = 'D' 
	BEGIN
		DELETE
		FROM	FI_RETURN_TAX
		WHERE	ACCYYYY = @년도
		AND		NO_RES = @주민번호
		AND		NO_EMP = @사원번호
		;
	END
   
END

