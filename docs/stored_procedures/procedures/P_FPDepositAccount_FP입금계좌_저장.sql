-- =============================================
-- Author:		S.H.J
-- Create date: 2016.06.23
-- Description:	FP입금계좌관리 저장
-- =============================================
CREATE PROCEDURE [dbo].[P_FPDepositAccount_FP입금계좌_저장]
 @NO_EMP			AS NVARCHAR(10)
, @ACCOUNTNUM		AS NVARCHAR(20)
, @BANKNM			AS NVARCHAR(30)
, @DEPOSITOR		AS NVARCHAR(30)
, @ACCTARGETYN		AS NVARCHAR(1)
, @DIVTARGETYN		AS NVARCHAR(1)
, @STANDARDYN		AS NVARCHAR(1)

, @NO_REGIST		AS NVARCHAR(10)

AS
BEGIN
	
	SET NOCOUNT ON;

    -- 계좌정보
	IF EXISTS	(
				SELECT	1
				FROM	FI_FP_ACCOUNT
				WHERE	NO_EMP = @NO_EMP
				)
		BEGIN
			UPDATE	FI_FP_ACCOUNT
			
			SET		ACCOUNTNUM		= @ACCOUNTNUM
			,		BANKNM			= @BANKNM
			,		DEPOSITOR		= @DEPOSITOR
			,		ACCTARGETYN		= @ACCTARGETYN
			,		DIVTARGETYN		= @DIVTARGETYN
			,		STANDARDYN		= @STANDARDYN

			,		NO_MODIFY		= @NO_REGIST
			,		DT_MODIFY		= GETDATE()
			
			WHERE	NO_EMP			= @NO_EMP
			;
		END

	-- 계좌정보
	IF EXISTS	(
				SELECT	1
				FROM	사원_계좌정보
				WHERE	사원코드 = @NO_EMP
				AND		convert(varchar(8),getdate(),112) between 시작일자 and 종료일자
				)
		BEGIN
			UPDATE	사원_계좌정보
			SET		은행코드		= @BANKNM
			,		계좌번호		= @ACCOUNTNUM
			,		예금주			= @DEPOSITOR

			,		수정사원코드	= @NO_REGIST
			,		수정일자		= GETDATE()

			WHERE	계좌구분		= '01'
			AND		사원코드		= @NO_EMP
			AND		convert(varchar(8),getdate(),112) between 시작일자 and 종료일자
			
			;
		END
	
	-- 계좌정보
	IF EXISTS	(
				SELECT	1
				FROM	사원마스터
				WHERE	사원코드 = @NO_EMP
				)
		BEGIN
			UPDATE	사원마스터
			SET		
			 		정산대상		= @ACCTARGETYN
			,		분급대상여부	= @DIVTARGETYN
			,		활동여부		= @STANDARDYN

			,		수정사원코드	= @NO_REGIST
			,		수정일자		= GETDATE()

			WHERE	사원코드		= @NO_EMP
			
			;
		END
END

