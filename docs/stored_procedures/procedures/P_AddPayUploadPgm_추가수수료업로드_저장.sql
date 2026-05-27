-- =============================================
-- Author:		S.H.J
-- Create date: 2016.04.18
-- Description:	FP수수료정산(본사) - 추가수수료 업로드(본사) 저장
-- Modified detail : 2016.12.29 BSPARK 예, 아니오 처리추가

--	drop PROCEDURE P_AddPayUploadPgm_추가수수료업로드_저장

-- sp_tablespec FAV5_PREMIUM_ACCITEM_RESULT
-- =============================================
       --        'IU',     NULL,N'201701',N'0000000840',N'218783',N'곽도연',N'F9990',N'지원비',NULL,34716,N'과세',N'아니오',NULL,N'ADMIN'
 


CREATE PROCEDURE [dbo].[P_AddPayUploadPgm_추가수수료업로드_저장]
@MOD				AS	NVARCHAR(3)
,@SEQNO				AS	NVARCHAR(10)
,@ACCYYMM			AS	NVARCHAR(6)
,@CD_BRANCH			AS	NVARCHAR(10)
,@NO_EMP			AS	NVARCHAR(10)
,@NM_KORNAME		AS	NVARCHAR(30)

,@ACCITEMCODE		AS	NVARCHAR(10)
,@ACCITEMNAME		AS	NVARCHAR(30)

,@CVT_AMOUNT		AS	NUMERIC(18, 0)
,@PAY_AMOUNT		AS	NUMERIC(18, 0)

,@TAX_YN			AS	NVARCHAR(3)
,@DDT_YN			AS	NVARCHAR(3)
,@USE_YN			AS	NVARCHAR(1)

,@NO_REGIST			AS	NVARCHAR(10)

AS
BEGIN
	
	SET NOCOUNT ON;

	IF @TAX_YN IN ('예', '1')
	BEGIN
		 SET @TAX_YN = 'T'
	END
	ELSE IF @TAX_YN IN ('아니오', '0')
	BEGIN
		 SET @TAX_YN = 'F'
	END

	IF @DDT_YN IN ('예', '1')
	BEGIN
		 SET @DDT_YN = 'T'
	END
	ELSE IF @DDT_YN IN ('아니오', '0')
	BEGIN
		 SET @DDT_YN = 'F'
	END

	IF @MOD = 'IU'
		BEGIN
			   IF NOT EXISTS	( SELECT	1
								  FROM		FAV5_PREMIUM_ACCITEM_RESULT
								  WHERE		SEQNO = isnull(@SEQNO,0) )
			
						INSERT INTO	FAV5_PREMIUM_ACCITEM_RESULT( 
									 ACCYYMM
									, CD_BRANCH
									, NO_EMP
									, ACCITEMCODE
									, ACCITEMNAME
									, NM_KORNAME
			
									, REC_COUNT
			
									, CVT_AMOUNT
									, K_PREMIUM
									, PAY_RATE
			
									, CAL_AMOUNT
									, ADD_AMOUNT
									, PAY_AMOUNT
									, TAX_YN
									, DDT_YN
									, CONTRACT_LIST
									, USE_YN
			
									, NO_REGIST
									, DT_REGIST
									, NO_MODIFY
									, DT_MODIFY	
									) 
			
							VALUES ( 		
										@ACCYYMM
									,	@CD_BRANCH
									,	@NO_EMP
									,	@ACCITEMCODE
									,	@ACCITEMNAME
									,	RTRIM(LTRIM(@NM_KORNAME))
									
									,	0
									
									,	0 --@CVT_AMOUNT
									,	0
									,	0
									
									,	ISNULL(@PAY_AMOUNT,0)
									,	0
									,	ISNULL(@PAY_AMOUNT,0)
									,	ISNULL(@TAX_YN,'F')
									,	ISNULL(@DDT_YN,'F')
									,	''
									,	'T'
			
									,	@NO_REGIST
									,	GETDATE()
									,	@NO_REGIST
									,	GETDATE()
									)
				
					 ELSE
						UPDATE	FAV5_PREMIUM_ACCITEM_RESULT
						SET		ACCITEMNAME		= @ACCITEMNAME
			
						,		CVT_AMOUNT		= ISNULL(@PAY_AMOUNT,0)
						,		CAL_AMOUNT		= ISNULL(@PAY_AMOUNT,0)		--정산금액과 동일하게
						,		ADD_AMOUNT		= 0
						,		PAY_AMOUNT		= ISNULL(@PAY_AMOUNT,0)
						
						,		TAX_YN			= @TAX_YN
						,		DDT_YN			= @DDT_YN
						,		USE_YN			= isnull(@USE_YN,'T')
			
						,		NO_MODIFY		= @NO_REGIST
						,		DT_MODIFY		= GETDATE()
			
						WHERE	SEQNO = @SEQNO
		END

	IF @MOD = 'D'
		BEGIN
			DELETE FROM FAV5_PREMIUM_ACCITEM_RESULT
			WHERE		ACCYYMM		= @ACCYYMM
			AND			CD_BRANCH	= @CD_BRANCH
			AND			NO_EMP		= @NO_EMP
			AND			ACCITEMCODE = @ACCITEMCODE
			AND			SEQNO		= @SEQNO
		END


	--총액저장
	EXEC P_FAPremiumCalculateV5_M2_총액_저장 @ACCYYMM, @CD_BRANCH, @NO_EMP, @NO_REGIST

END
 


