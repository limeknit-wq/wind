

CREATE PROC [dbo].[P_FAPremiumCalculateV5_마감]
/*========================================================*/
-- 작성일	:	2016.11.09
-- 작성자	:	BSPARK
-- 설명		:	FP수수료 정산 V5 - 지사별 정산 마감
-- 변경이력	:
--	EXEC P_FAPremiumCalculateV5_마감 '201609','0000000285','T','120006'	
/*========================================================*/
 @업적년월		AS	NVARCHAR(6)
,@점포코드		AS	NVARCHAR(10)
,@마감여부		AS	NVARCHAR(10)

,@작업자		AS	NVARCHAR(10)			
AS

DECLARE @MESSAGE			AS  NVARCHAR(200)
;

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

	--마감전 가능 여부 체크
	IF NOT EXISTS	(
					SELECT	1
					FROM	FAV5_BATCH_AUTOEXEC
					WHERE	ACCYYMM = @업적년월
					AND		CD_PROC = 'B002'
					AND		DT_SCHEDULE <= CONVERT(VARCHAR(8),  GETDATE(), 112)
					)
	BEGIN
		SET @MESSAGE = '본사에서 아직 정산이 완료되지 않아 마감할 수 없습니다.';
		RAISERROR(@MESSAGE, 16, -1);
		RETURN;
	END


	IF EXISTS	(
				SELECT	1
				FROM	FAV5_ACCOUNT_CLOSE
				WHERE	ACCYYMM = @업적년월
				AND		CD_BRANCH = @점포코드
				)
		UPDATE	FAV5_ACCOUNT_CLOSE
		SET		YN_DISPLAY	= 'F'		--비활성화
		,		YN_ROWDATA	= 'F'		--비활성화
		,		YN_CLOSEBTN	= 'F'		--비활성화
		,		YN_CLOSE	= @마감여부
		
		,		NO_MODIFY	= @작업자
		,		DT_MODIFY	= GETDATE()
		WHERE	ACCYYMM = @업적년월
		AND		CD_BRANCH = @점포코드
		;
	ELSE
		INSERT INTO FAV5_ACCOUNT_CLOSE
				(	ACCYYMM
				,	CD_BRANCH
				,	YN_DISPLAY
				,	YN_ROWDATA
				,	YN_CLOSEBTN
				,	YN_CLOSE
				
				,	NO_REGIST
				,	DT_REGIST
				,	NO_MODIFY
				,	DT_MODIFY
				)
		VALUES	(	@업적년월
				,	@점포코드
				,	'F'
				,	'F'
				,	'F'
				,	@마감여부
				
				,	@작업자
				,	GETDATE()
				,	@작업자
				,	GETDATE()
				)
		;

END

