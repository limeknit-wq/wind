

CREATE PROC [dbo].[P_FAPremiumCalculateV5_배치_0_자동정산]
/*========================================================*/
-- 작성일	:	2016.10.25
-- 작성자	:	BSPARK
-- 설명		:	FP수수료 정산 V5 - 스케쥴러의한 자동 정산
-- 변경이력	:	
-- EXEC USP_FAPremiumCalculateV5_Batch00 '20151022', 'ADMIN'
-- EXEC USP_FAPremiumCalculateV5_Batch01 '201509','A300000','A301000','A301008',''	,'ADMIN'
-- EXEC USP_FAPremiumCalculateV5_Batch01 '201509','','','',''	,'ADMIN'
/*========================================================*/
 @DT_SCHEDULE		AS	NVARCHAR(8)
,@작업자			AS	NVARCHAR(10)
AS
SET ANSI_WARNINGS OFF

DECLARE	@업적년월		AS	NVARCHAR(6)
,		@S_PAIDTIMES	AS	SMALLINT
,		@E_PAIDTIMES	AS	SMALLINT
;

BEGIN
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;


/****************************************************************************************************************************/
--배치 처리할 등록된 작업이 있는지 체크
	IF NOT EXISTS	(
					SELECT	1
					FROM	FAV5_BATCH_AUTOEXEC
					WHERE	DT_SCHEDULE = @DT_SCHEDULE
					AND		CD_PROC = 'B002'			--FP통합V5 수수료산출
					)
	BEGIN
		RETURN;
	END
	
/****************************************************************************************************************************/
--배치 처리 시작 상태 등록
	UPDATE	FAV5_BATCH_AUTOEXEC
	SET		YN_SUCCESS	= 'F'
	,		S_WORK		= GETDATE()
	WHERE	DT_SCHEDULE = @DT_SCHEDULE
	AND		CD_PROC = 'B002'
	;
	--작업할 업적년월
	SELECT	@업적년월		= ACCYYMM
	,		@S_PAIDTIMES	= S_PAIDTIMES
	,		@E_PAIDTIMES	= E_PAIDTIMES
	FROM	FAV5_BATCH_AUTOEXEC (nolock)
	WHERE	DT_SCHEDULE = @DT_SCHEDULE
	AND		CD_PROC = 'B002'
	;
	
/****************************************************************************************************************************/
--정산 지급타입 맵핑
	BEGIN
		EXEC P_FAPremiumCalculateV5_일괄생성 @업적년월, '0000000001', '', @작업자;
	END

--V4정산자료 본사로 전송가능상태 업데이트
	BEGIN
		IF EXISTS	(
					SELECT	*
					FROM	FAV5_ACCFINISH_STATUS(nolock)
					WHERE	ACCYYMM = @업적년월
					AND		DT_SCHEDULE = @DT_SCHEDULE
					)
			UPDATE	FAV5_ACCFINISH_STATUS
			SET		YN_STATUS = 'T'
			WHERE	ACCYYMM = @업적년월
			AND		DT_SCHEDULE = @DT_SCHEDULE
			;
		--ELSE
		--BEGIN
		--	IF NOT EXISTS	(
		--					SELECT	*
		--					FROM	FAV5_ACCFINISH_STATUS
		--					WHERE	ACCYYMM = @업적년월
		--					)
		--		INSERT INTO FAV5_ACCFINISH_STATUS
		--				(	ACCYYMM
		--				,	DT_SCHEDULE
		--				,	YN_STATUS

		--				,	NO_REGIST
		--				,	DT_REGIST
		--				,	NO_MODIFY
		--				,	DT_MODIFY
		--				)
		--		VALUES	(	@업적년월
		--				,	@DT_SCHEDULE
		--				,	'T'

		--				,	@작업자
		--				,	GETDATE()
		--				,	@작업자
		--				,	GETDATE()
		--				)
		--		;
		--END
	END
/****************************************************************************************************************************/
--배치 처리 종료 상태 등록
	UPDATE	FAV5_BATCH_AUTOEXEC
	SET		YN_SUCCESS	= 'T'
	,		E_WORK		= GETDATE()
	WHERE	DT_SCHEDULE = @DT_SCHEDULE
	AND		CD_PROC = 'B002'
	;

END

