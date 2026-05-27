

CREATE PROC [dbo].[P_SyAccountMst_저장]
/*========================================================*/
-- 작성일	:	2009.08.17
-- 작성자	:	OH.J.S
-- 설명		:	계좌정보관리 화면의 리스트 저장
-- 변경이력	:	
/*========================================================*/
 @MOD					AS	NVARCHAR(1)=''

,@ACCOUNTNUM			AS	NVARCHAR(20)=''
,@BANKNM				AS	NVARCHAR(30)=''
,@DEPOSITOR				AS	NVARCHAR(30)=''
,@OPENDT				AS	NVARCHAR(8)=''
,@CLOSEDT				AS	NVARCHAR(8)=''
,@BIGO					AS	NVARCHAR(50)=''
,@YN_USE				AS	NVARCHAR(1)=''

,@NO_MODIFY				AS	NVARCHAR(10)=''

AS


BEGIN
SET QUOTED_IDENTIFIER ON
Set NOCOUNT on

DECLARE @YN_RETIRE	AS	NVARCHAR(1);


	IF @MOD = 'I' 
		BEGIN
			-- --
			UPDATE 점포_계좌마스터
			SET		BANKNM		= @BANKNM
			,		DEPOSITOR	= @DEPOSITOR
			,		OPENDT		= @OPENDT
			,		CLOSEDT		= @CLOSEDT
			,		BIGO		= @BIGO
			,		YN_USE		= @YN_USE

			,		NO_MODIFY	= @NO_MODIFY
			,		DT_MODIFY	= GETDATE()

			WHERE  ACCOUNTNUM = @ACCOUNTNUM
			;
			--신규등록
			IF (@@ROWCOUNT = 0)
			BEGIN
			INSERT INTO 점포_계좌마스터
					(	ACCOUNTNUM
					,	BANKNM
					,	DEPOSITOR
					,	OPENDT
					,	CLOSEDT
					,	BIGO
					,	YN_USE

					,	NO_REGIST
					,	DT_REGIST
					,	NO_MODIFY
					,	DT_MODIFY
					)
			VALUES	(	@ACCOUNTNUM
					,	@BANKNM
					,	@DEPOSITOR
					,	@OPENDT
					,	@CLOSEDT
					,	@BIGO
					,	@YN_USE

					,	@NO_MODIFY
					,	GETDATE()
					,	@NO_MODIFY
					,	GETDATE()
					)
			END
		END
/*
	ELSE IF @MOD = 'U'
		BEGIN
			UPDATE IS_ACCOUNTMASTER
			SET		BANKNM		= @BANKNM
			,		DEPOSITOR	= @DEPOSITOR
			,		OPENDT		= @OPENDT
			,		CLOSEDT		= @CLOSEDT
			,		BIGO		= @BIGO
			,		YN_USE		= @YN_USE

			,		NO_MODIFY	= @NO_MODIFY
			,		DT_MODIFY	= GETDATE()

			WHERE  ACCOUNTNUM = @ACCOUNTNUM
			;
		END
*/
	ELSE IF @MOD = 'D'
		BEGIN
			DELETE
			FROM	점포_계좌마스터
			WHERE	ACCOUNTNUM = @ACCOUNTNUM
			;
		END
END


