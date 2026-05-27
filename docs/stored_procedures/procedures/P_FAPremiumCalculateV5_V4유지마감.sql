

CREATE PROC [dbo].[P_FAPremiumCalculateV5_V4유지마감]
/*========================================================*/
-- 작성일	:	2016.10.19
-- 작성자	:	BSPARK
-- 설명		:	FP수수료 정산 - V5로 유지자료만 이관 후 마감
-- 변경이력	:	

-- EXEC P_FAPremiumCalculateV5_V4유지마감 '201609','0000000001','T','BATCH'
/*========================================================*/
 @업적년월		AS	NVARCHAR(6)
,@점포코드		AS	NVARCHAR(10)
,@마감여부		AS	NVARCHAR(10)

,@작업자		AS	NVARCHAR(10)			
AS

DECLARE @MESSAGE			AS  NVARCHAR(200)
;

BEGIN
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;

	IF @점포코드 = '' OR @점포코드 = '%'
		BEGIN
			SET @MESSAGE = '지점정보가 없습니다. 지점을 선택한 후 마감하세요.';
			RAISERROR(@MESSAGE, 16, -1);
			RETURN;
		END

	--마감 여부 체크
	IF EXISTS	(
				SELECT	1
				FROM	FAV4_ACCOUNT_CLOSE(nolock)
				WHERE	ACCYYMM = @업적년월
				AND		CD_BRANCH = @점포코드
				)
				UPDATE	FAV4_ACCOUNT_CLOSE 
				SET		YN_CLOSE	= @마감여부
		
				,		NO_MODIFY	= @작업자
				,		DT_MODIFY	= GETDATE()
				WHERE	ACCYYMM = @업적년월
				AND		CD_BRANCH = @점포코드
				;
	ELSE
		INSERT INTO FAV4_ACCOUNT_CLOSE
				(	ACCYYMM
				,	CD_BRANCH
				,	YN_DISPLAY
				,	YN_ROWDATA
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
				,	@마감여부
				
				,	@작업자
				,	GETDATE()
				,	@작업자
				,	GETDATE()
				)
		;

	--유지분만 이동한 경우로 V5에서 최종 마감해야 함
	----계좌이체 마감
	--IF EXISTS	(
	--			SELECT	1
	--			FROM	FI_TRANSFER_CLOSE
	--			WHERE	ACCYYMM = @업적년월
	--			AND		CD_BRANCH = @점포코드
	--			)
	--	UPDATE	FI_TRANSFER_CLOSE
	--	SET		YN_CLOSE	= @마감여부
		
	--	,		NO_MODIFY	= @작업자
	--	,		DT_MODIFY	= GETDATE()
	--	WHERE	ACCYYMM = @업적년월
	--	AND		CD_BRANCH = @점포코드
	--	;
	--ELSE
	--	INSERT INTO FI_TRANSFER_CLOSE
	--			(	ACCYYMM
	--			,	CD_BRANCH
	--			,	YN_CLOSE
				
	--			,	NO_REGIST
	--			,	DT_REGIST
	--			,	NO_MODIFY
	--			,	DT_MODIFY
	--			)
	--	VALUES	(	@업적년월
	--			,	@점포코드
	--			,	@마감여부
				
	--			,	@작업자
	--			,	GETDATE()
	--			,	@작업자
	--			,	GETDATE()
	--			)
	--	;
	
	--V5에 V4 유지수수료 산출결과 반영	
	IF @마감여부 = 'T' AND @점포코드 <> '' AND @점포코드 <> '%'
	BEGIN
		EXEC P_FAPremiumCalculateV5_V4유지마감_V5이관 @업적년월, @점포코드, @작업자;
	END
	
END



