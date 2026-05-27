-- =============================================
-- Author:		S.H.J
-- Create date: 2016.10.24
-- Description:	추가정산 지급 규정 저장
-- =============================================
CREATE PROCEDURE [dbo].[P_AddCalculatePayRulePgm_추가정산지급규정_저장_M]
 @MOD				AS	NVARCHAR(1)
,@SEQNO				AS	NVARCHAR(10)
,@CD_DEPT			AS	NVARCHAR(10)
,@ACCITEMCODE		AS	NVARCHAR(10)
,@ACCITEMNAME		AS	NVARCHAR(30)
,@S_PAIDTIMES		AS	SMALLINT
,@E_PAIDTIMES		AS	SMALLINT
,@GROUP_TYPE		AS	NVARCHAR(10)
,@GROUP_AMT			AS	NVARCHAR(10)
,@GROUP_ISR			AS	NVARCHAR(10)
,@RETURN_YN			AS	NVARCHAR(1)
,@APPLY_YN			AS	NVARCHAR(1)

,@NO_REGIST			AS	NVARCHAR(10)

AS
BEGIN
	 
	SET NOCOUNT ON;

	IF @MOD = 'I'
		BEGIN
			INSERT INTO FAV4_USERDEFINE_PAY_CONFIG
					(	CD_DEPT
					,	ACCITEMCODE
					,	ACCITEMNAME
					,	S_PAIDTIMES
					,	E_PAIDTIMES
					,	GROUP_TYPE
					,	GROUP_AMT
					,	GROUP_ISR
					,	RETURN_YN
					,	APPLY_YN
					
					,	NO_REGIST
					,	DT_REGIST
					,	NO_MODIFY
					,	DT_MODIFY
					)
			VALUES	(	@CD_DEPT
					,	@ACCITEMCODE
					,	@ACCITEMNAME
					,	@S_PAIDTIMES
					,	@E_PAIDTIMES
					,	@GROUP_TYPE
					,	@GROUP_AMT
					,	@GROUP_ISR
					,	@RETURN_YN
					,	@APPLY_YN
					
					,	@NO_REGIST
					,	GETDATE()
					,	@NO_REGIST
					,	GETDATE()
					)
			;
		END

	ELSE IF @MOD = 'U'
		BEGIN
			UPDATE	FAV4_USERDEFINE_PAY_CONFIG
			SET		ACCITEMNAME		= @ACCITEMNAME
			,		S_PAIDTIMES		= @S_PAIDTIMES
			,		E_PAIDTIMES		= @E_PAIDTIMES
			,		GROUP_TYPE		= @GROUP_TYPE
			,		GROUP_AMT		= @GROUP_AMT
			,		GROUP_ISR		= @GROUP_ISR
			,		RETURN_YN		= @RETURN_YN
			,		APPLY_YN		= @APPLY_YN

			,		NO_MODIFY		= @NO_REGIST
			,		DT_MODIFY		= GETDATE()
			WHERE	SEQNO = @SEQNO
			AND		CD_DEPT = @CD_DEPT
			AND		ACCITEMCODE = @ACCITEMCODE
			;
		END

	ELSE IF  @MOD = 'D' 
		BEGIN
			--SUB 지급조견표 삭제
			DELETE
			FROM	FAV4_USERDEFINE_PAY_TABLE
			WHERE	MAIN_SEQNO = @SEQNO
			;
			--MAIN 수수료정의 삭제			
			DELETE
			FROM	FAV4_USERDEFINE_PAY_CONFIG
			WHERE	SEQNO = @SEQNO
			;
		END

     
END

