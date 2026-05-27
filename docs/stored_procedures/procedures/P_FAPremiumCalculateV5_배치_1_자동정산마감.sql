

CREATE PROC [dbo].[P_FAPremiumCalculateV5_배치_1_자동정산마감]
/*========================================================*/
-- 작성일	:	2016.10.25
-- 작성자	:	BSPARK
-- 설명		:	수수료 세부 지급기준 V5 - 스케쥴러의한 자동 정산 마감
-- 변경이력	:	
-- EXEC [USP_FAPremiumConfigurationV5_Batch03] '20130926','ADMIN'
/*========================================================*/
 @DT_SCHEDULE		AS	NVARCHAR(8)
,@작업자			AS	NVARCHAR(10)
AS

DECLARE	@업적년월		AS	NVARCHAR(6)
,		@S_PAIDTIMES	AS	SMALLINT
,		@E_PAIDTIMES	AS	SMALLINT
;

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

/****************************************************************************************************************************/
--배치 처리할 등록된 작업이 있는지 체크
	IF NOT EXISTS	(
					SELECT	1
					FROM	FAV5_BATCH_AUTOEXEC(nolock)
					WHERE	DT_SCHEDULE = @DT_SCHEDULE
					AND		CD_PROC = 'B005'			--FP통합V5 정산마감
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
	AND		CD_PROC = 'B005'
	;
	--작업할 업적년월
	SELECT	@업적년월		= ACCYYMM
	,		@S_PAIDTIMES	= S_PAIDTIMES
	,		@E_PAIDTIMES	= E_PAIDTIMES
	FROM	FAV5_BATCH_AUTOEXEC(nolock)
	WHERE	DT_SCHEDULE = @DT_SCHEDULE
	AND		CD_PROC = 'B005'
	;

/****************************************************************************************************************************/
--정산 지급타입 맵핑
	BEGIN
		UPDATE	FAV5_ACCOUNT_CLOSE
		SET		YN_CLOSE	= 'T'		--마감처리
		,		YN_CLOSEBTN	= 'F'		--마감버튼 비활성화
		,		YN_ROWDATA	= 'F'		--생성버튼 비활성화
		,		YN_DISPLAY	= 'F'		--정산버튼 비활성화

		,		NO_MODIFY	= @작업자
		,		DT_MODIFY	= GETDATE()
		WHERE	ACCYYMM = @업적년월
		;
	END
	
/****************************************************************************************************************************/
--배치 처리 종료 상태 등록
	UPDATE	FAV5_BATCH_AUTOEXEC
	SET		YN_SUCCESS	= 'T'
	,		E_WORK		= GETDATE()
	WHERE	DT_SCHEDULE = @DT_SCHEDULE
	AND		CD_PROC = 'B005'
	;
	
END

