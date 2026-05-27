-- =============================================
-- Author: 서정배
-- Create date: 2017-03-14
-- Description:	계좌 등록/변경 등록
-- exec P_FpAccountChange_iu 0, '219841', '12345', '01', '서정배', '1', '테스트', '1', '219841'
-- =============================================
CREATE PROCEDURE [dbo].[P_FpAccountChange_iu]
@IDX					AS BIGINT = 0
,@NO_EMP					AS	VARCHAR(10) = ''
,@ACCOUNT_NO			AS	NVARCHAR(20) = ''
,@BANK_CD				AS	NVARCHAR(30) = ''
,@ACCOUNT_OWNER_NM		AS	NVARCHAR(30) = ''
,@RELATION				AS	NVARCHAR(30) = ''
,@BIGO					AS	NVARCHAR(1000) = ''
,@STATUS_CD				AS  NVARCHAR(30) = ''
,@REG_NO_EMP			AS	NVARCHAR(10) = ''
, @OUT_IDX                BIGINT OUT          -- 등록된 글IDX 리턴
AS

DECLARE @시작일자   NVARCHAR(8)		= ''

BEGIN
	SET NOCOUNT ON;

	IF(ISNULL(@IDX, 0) = 0 )
	BEGIN
		INSERT INTO IS_FP_ACCOUNT_CHANGE (
			NO_EMP, ACCOUNT_NO, BANK_CD, ACCOUNT_OWNER_NM, RELATION, BIGO, REG_DATE, REG_NO_EMP, MOD_DATE, MOD_NO_EMP
		) VALUES (
			@NO_EMP, @ACCOUNT_NO, @BANK_CD, @ACCOUNT_OWNER_NM, @RELATION, @BIGO, GETDATE(), @REG_NO_EMP, GETDATE(), @REG_NO_EMP
		)

		-- SELECT @OUT_IDX = IDENT_CURRENT('IS_FP_ACCOUNT_CHANGE');
		SELECT @OUT_IDX = IDENT_CURRENT('IS_FP_ACCOUNT_CHANGE');
	END
	ELSE
	BEGIN
		UPDATE	IS_FP_ACCOUNT_CHANGE
		SET		NO_EMP				= @NO_EMP
		,		ACCOUNT_NO			= @ACCOUNT_NO
		,		BANK_CD				= @BANK_CD
		,		ACCOUNT_OWNER_NM	= @ACCOUNT_OWNER_NM
		,		RELATION			= @RELATION
		,		BIGO				= @BIGO
		,		MOD_DATE			= GETDATE()
		,		MOD_NO_EMP			= @REG_NO_EMP
		,		STATUS_CD			= @STATUS_CD
		WHERE	IDX					= @IDX

		SELECT @OUT_IDX = @IDX

		 IF(@STATUS_CD = '2')
		 BEGIN
			UPDATE		사원마스터$$
			SET			은행			= @BANK_CD
			,			계좌번호		= @ACCOUNT_NO
			,			예금주 			= @ACCOUNT_OWNER_NM
			,			수정사원코드	= @REG_NO_EMP
			,			수정일자		= GETDATE()
			WHERE		사원코드		= @NO_EMP

			SELECT @시작일자 = REPLACE(CONVERT(VARCHAR(10), GETDATE(), 121), '-', '')

			EXEC P_사원계좌변경이력	@NO_EMP, '01',	@시작일자, @BANK_CD, @ACCOUNT_NO, @ACCOUNT_OWNER_NM, @BIGO, @REG_NO_EMP
		 END
	END

	RETURN @OUT_IDX
END

/*
select 은행, 계좌번호, 예금주 , * from 사원마스터 where 사원코드 ='1710008'
select * from IS_FP_ACCOUNT_CHANGE where NO_EMP ='1710008'
*/