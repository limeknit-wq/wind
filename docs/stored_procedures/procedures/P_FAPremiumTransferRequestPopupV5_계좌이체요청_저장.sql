

CREATE PROC [dbo].[P_FAPremiumTransferRequestPopupV5_계좌이체요청_저장]
/*========================================================*/
-- 작성일	:	2016.09.20
-- 작성자	:	BSPARK
-- 설명		:	FP수수료 계좌이체 요청 - 저장
-- 변경이력	:	
-- EXEC P_FAPremiumTransferRequestPopupV5_계좌이체요청_저장 '201609','0000000011','0000000211','0000000285','201016','서복순','35602164223','신한','서복순','2580358','TEST','TEST','F','T','ADMIN'
/*========================================================*/
 @ACCYYMM			AS	NVARCHAR(6)
,@CD_REGION			AS	NVARCHAR(10)	=	''
,@CD_DIVISION		AS	NVARCHAR(10)	=	''
,@CD_BRANCH			AS	NVARCHAR(10)
,@NO_EMP			AS	NVARCHAR(10)
,@NM_KORNAME		AS	NVARCHAR(30)

,@ACCOUNTNUM		AS	NVARCHAR(20)
,@BANKNAME			AS	NVARCHAR(30)
,@DEPOSITOR			AS	NVARCHAR(30)
,@TRANSFER_AMT		AS	NUMERIC(18, 0)

,@SENDER_MEMO		AS	NVARCHAR(50)
,@RECEIVE_MEMO		AS	NVARCHAR(50)
,@YN_RETIRE			AS	NVARCHAR(1)		=	''
,@YN_SEND			AS	NVARCHAR(1)

,@NO_REGIST			AS	NVARCHAR(10)
AS 

DECLARE @COUNT		AS  INT
,		@MSG		AS  NVARCHAR(200);

BEGIN
SET QUOTED_IDENTIFIER ON
--SET NOCOUNT ON

	-- 기 송금처리가 완료된 FP인지 체크
	SELECT	@COUNT = COUNT(*) 
    FROM	FI_FPPREMIUM_TRANSFER 
    WHERE	ACCYYMM = @ACCYYMM
	AND		CD_DEPT = @CD_BRANCH
	AND		NO_EMP = @NO_EMP
	AND		YN_SEND = @YN_SEND
	;

	IF @COUNT > 0
	BEGIN 
		SET @MSG = '[' + @NM_KORNAME +  '] 은 이미 송금처리가 끝나 송금을 요청하실 수 없습니다.';

		RAISERROR(@MSG,16,-1)             
		RETURN       
	END

	IF @YN_SEND = '0'
	BEGIN
		SET @YN_SEND = 'F';
	END
	ELSE IF @YN_SEND = '1'
	BEGIN
		SET @YN_SEND = 'T';
	END

	IF @YN_SEND = 'T'
		BEGIN
		IF EXISTS	(
						SELECT	1
						FROM	FI_FPPREMIUM_TRANSFER
						WHERE	ACCYYMM = @ACCYYMM
						AND		CD_DEPT = @CD_BRANCH
						AND		NO_EMP = @NO_EMP
						)
			BEGIN
				DELETE
				FROM	FI_FPPREMIUM_TRANSFER
				WHERE	ACCYYMM = @ACCYYMM
				AND		CD_DEPT = @CD_BRANCH
				AND		NO_EMP = @NO_EMP
				;
			END

			INSERT INTO FI_FPPREMIUM_TRANSFER
						(	ACCYYMM
						,	CD_DEPT
						,	NO_EMP
						,	NM_KORNAME
						,	ACCOUNTNUM
						,	BANKNAME
						,	DEPOSITOR
						,	TRANSFER_AMT
						,	BONSAHOLD_AMT
						,	PAY_AMOUNT
						,	SENDER_MEMO
						,	RECEIVE_MEMO
						,	YN_SEND
				
						,	NO_REGIST
						,	DT_REGIST
						,	NO_MODIFY
						,	DT_MODIFY
						)
				VALUES	(	@ACCYYMM
						,	@CD_BRANCH
						,	@NO_EMP
						,	@NM_KORNAME
						,	@ACCOUNTNUM
						,	@BANKNAME
						,	@DEPOSITOR
						,	@TRANSFER_AMT
						,	0
						,	@TRANSFER_AMT		--PAY_AMOUNT
						,	@SENDER_MEMO
						,	@RECEIVE_MEMO
						,	'F'

						,	@NO_REGIST
						,	GETDATE()
						,	@NO_REGIST
						,	GETDATE()
						)
				;

		END
END

