

CREATE PROC [dbo].[P_FAPremiumCalculateV4_배치]
/*========================================================*/
-- 작성일	:	2016.10.25
-- 작성자	:	BSPARK
-- 설명		:	FP수수료 정산 V4 - 스케쥴러의한 자동 정산
-- 변경이력	:	2013.12.09	OH.J.S
--				수수료산출 위탁신청 지사를 조사해 자동산출 처리
--
-- EXEC USP_FAPremiumCalculateV4_Batch00 '20161031', 'ADMIN'
-- EXEC P_FAPremiumCalculateV4_배치 '20161031','BATCH'
/*========================================================*/
 @DT_SCHEDULE		AS	NVARCHAR(8)
,@작업자			AS	NVARCHAR(10)
AS

DECLARE	@업적년월		AS	NVARCHAR(6)
,		@S_PAIDTIMES	AS	SMALLINT
,		@E_PAIDTIMES	AS	SMALLINT
,		@CUR_CD_BRANCH	AS	NVARCHAR(10)
,		@CUR_NO_EMP		AS	NVARCHAR(10)
;

BEGIN
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;

/****************************************************************************************************************************/
-- CD_PROC = 'B007' FP통합V4 수수료산출(지점단위)
/****************************************************************************************************************************/

/****************************************************************************************************************************/
--배치 처리할 등록된 작업이 있는지 체크
	IF NOT EXISTS	(
					SELECT	1
					FROM	FAV5_BATCH_AUTOEXEC
					WHERE	DT_SCHEDULE = @DT_SCHEDULE
					AND		CD_PROC = 'B007'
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
	AND		CD_PROC = 'B007'
	;
	--작업할 업적년월
	SELECT	@업적년월		= ACCYYMM
	,		@S_PAIDTIMES	= S_PAIDTIMES
	,		@E_PAIDTIMES	= E_PAIDTIMES
	FROM	FAV5_BATCH_AUTOEXEC
	WHERE	DT_SCHEDULE = @DT_SCHEDULE
	AND		CD_PROC = 'B007'
	;

/****************************************************************************************************************************/
--대상지사
	DECLARE BRANCH_CUR1 CURSOR FOR	(	
								SELECT	CD_DEPT
								FROM	FAV5_ACCOUNT_BRANCH_CONFIG
								WHERE	YN_ACCOUNT_V4 = 'T'
								)
	OPEN  BRANCH_CUR1
	FETCH NEXT FROM BRANCH_CUR1 INTO @CUR_CD_BRANCH
	WHILE (@@FETCH_STATUS = 0)
	BEGIN
		/*******************************************************************************************/
		--대상FP 1차정산
		DECLARE NO_EMP_CUR1 CURSOR FOR	(	
										SELECT	사원코드
										FROM	사원마스터_시점별V
										WHERE	1=1
										AND		정산대상 = 'T'
										AND		점포코드 = @CUR_CD_BRANCH
										AND		@업적년월 BETWEEN LEFT(시작년월,6) AND LEFT(종료년월,6)
										)
		OPEN  NO_EMP_CUR1
		FETCH NEXT FROM NO_EMP_CUR1 INTO @CUR_NO_EMP
		WHILE (@@FETCH_STATUS = 0)
		BEGIN
			--작업할 소속코드가 없는 경우 다음처리
			IF ISNULL(@CUR_NO_EMP, '') = ''
				GOTO NEXTPROC1;

			--1차 정산
			EXEC P_FAPremiumCalculateV5_일괄생성_지사 @업적년월, @CUR_CD_BRANCH, @CUR_NO_EMP, '1', @작업자;

NEXTPROC1:			
			FETCH NEXT FROM NO_EMP_CUR1 INTO @CUR_NO_EMP
		END
		CLOSE  NO_EMP_CUR1
		DEALLOCATE  NO_EMP_CUR1
		/*******************************************************************************************/
				
		/*******************************************************************************************/
		--대상FP 2차정산
		DECLARE NO_EMP_CUR2 CURSOR FOR	(	
										SELECT	사원코드
										FROM	사원마스터_시점별V
										WHERE	1=1
										AND		정산대상 = 'T'
										AND		점포코드 = @CUR_CD_BRANCH
										AND		@업적년월 BETWEEN LEFT(시작년월,6) AND LEFT(종료년월,6)
										)
		OPEN  NO_EMP_CUR2
		FETCH NEXT FROM NO_EMP_CUR2 INTO @CUR_NO_EMP
		WHILE (@@FETCH_STATUS = 0)
		BEGIN
			--작업할 소속코드가 없는 경우 다음처리
			IF ISNULL(@CUR_NO_EMP, '') = ''
				GOTO NEXTPROC2;

			--2차 정산
			EXEC P_FAPremiumCalculateV5_일괄생성_지사 @업적년월, @CUR_CD_BRANCH, @CUR_NO_EMP, '2', @작업자;

NEXTPROC2:			
			FETCH NEXT FROM NO_EMP_CUR2 INTO @CUR_NO_EMP
		END
		CLOSE  NO_EMP_CUR2
		DEALLOCATE  NO_EMP_CUR2
		/*******************************************************************************************/
		
		FETCH NEXT FROM BRANCH_CUR1 INTO @CUR_CD_BRANCH
	END
	CLOSE  BRANCH_CUR1
	DEALLOCATE  BRANCH_CUR1



/****************************************************************************************************************************/
--배치 처리 종료 상태 등록
	UPDATE	FAV5_BATCH_AUTOEXEC
	SET		YN_SUCCESS	= 'T'
	,		E_WORK		= GETDATE()
	WHERE	DT_SCHEDULE = @DT_SCHEDULE
	AND		CD_PROC = 'B007'
	;

END



