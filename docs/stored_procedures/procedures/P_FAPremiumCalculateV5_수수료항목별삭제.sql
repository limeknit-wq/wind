

CREATE PROC [dbo].[P_FAPremiumCalculateV5_수수료항목별삭제]
/*========================================================*/
-- 작성일	:	2016.09.28
-- 작성자	:	BSPARK
-- 설명		:	FP수수료 정산 V5 - 수수료항목별(수수료정산처리) 저장(삭제)
-- 변경이력	:	
-- (KTAMS) USP_FAPremiumCalculateV5_Save02_P0
/*========================================================*/
@SEQNO				AS	BIGINT
,@ACCYYMM			AS	NVARCHAR(6)
,@CD_BRANCH			AS	NVARCHAR(10)
,@NO_EMP			AS	NVARCHAR(10)
,@ACCITEMCODE		AS	NVARCHAR(10)

AS

DECLARE @MESSAGE			AS  NVARCHAR(200)
,		@CD_JOBRES			AS	NVARCHAR(10)
;

BEGIN
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

	--마감 여부 체크
	IF EXISTS	(
				SELECT	1
				FROM	FAV5_ACCOUNT_CLOSE
				WHERE	ACCYYMM = @ACCYYMM
				AND		CD_BRANCH = @CD_BRANCH
				AND		YN_CLOSE = 'T'
				--AND		YN_DISPLAY = 'F'
				)
		BEGIN
			SET @MESSAGE = '이미 마감되었거나 정산 기능이 활성화되지 않아 저장할 수 없습니다.';
			RAISERROR(@MESSAGE, 16, -1);
			RETURN;
		END

	DELETE
	FROM	FAV5_PREMIUM_ACCITEM_RESULT
	--2015.03.24 일련번호로만 WHERE조건해야 함
	--2015.10.22 PK 조건으로
	WHERE	ACCYYMM = @ACCYYMM
	AND		CD_BRANCH = @CD_BRANCH
	AND		NO_EMP = @NO_EMP
	AND		ACCITEMCODE = @ACCITEMCODE
	AND		SEQNO = @SEQNO
	;

	--총액저장
	EXEC P_FAPremiumCalculateV5_M2_총액_저장 @ACCYYMM, @CD_BRANCH, @NO_EMP, 'ADMIN'

END

