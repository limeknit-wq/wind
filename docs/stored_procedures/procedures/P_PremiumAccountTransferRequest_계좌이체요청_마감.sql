

CREATE PROC [dbo].[P_PremiumAccountTransferRequest_계좌이체요청_마감]
/*========================================================*/
-- 작성일	:	2016.10.11
-- 작성자	:	BSPARK
-- 설명		:	FP수수료 계좌이체 요청 마감.
-- 변경이력	:	
/*========================================================*/
 @ACCYYMM			AS	NVARCHAR(10)
,@CD_BRANCH			AS	NVARCHAR(10)

,@NO_REGIST			AS	NVARCHAR(10)			
AS

BEGIN

	IF EXISTS	(	
				SELECT	1
				FROM	FI_TRANSFER_CLOSE(nolock)
				WHERE	ACCYYMM		= @ACCYYMM		
				AND		CD_BRANCH	= @CD_BRANCH
				)
		BEGIN
			UPDATE	FI_TRANSFER_CLOSE
			SET		YN_CLOSE	= 'T'

			,		NO_MODIFY	= @NO_REGIST
			,		DT_MODIFY	= GETDATE()
			WHERE	ACCYYMM		= @ACCYYMM		
			AND		CD_BRANCH	= @CD_BRANCH
			;
		END
	ELSE
	BEGIN
		INSERT INTO FI_TRANSFER_CLOSE
				(	ACCYYMM
				,	CD_BRANCH
				,	YN_CLOSE

				,	NO_REGIST
				,	DT_REGIST
				,	NO_MODIFY
				,	DT_MODIFY
				)
		VALUES	(	@ACCYYMM
				,	@CD_BRANCH
				,	'T'

				,	@NO_REGIST
				,	GETDATE()
				,	@NO_REGIST
				,	GETDATE()
				)
		;
	END 

END

