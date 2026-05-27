

CREATE PROC [dbo].[P_FAPremiumCalculateV5_삭제_미완]
/*========================================================*/
-- 작성일	:	2017.03.23
-- 작성자	:	BSPARK
-- 설명		:	FP수수료 정산 V5 - 삭제(정산결과 클리어)
-- 변경이력	:	
-- EXEC USP_FAPremiumCalculateV5_Del01 '201001', '201163', 'ADMIN'
/*========================================================*/
@ACCYYMM			AS	NVARCHAR(6)
,@CD_BRANCH			AS	NVARCHAR(10)
,@NO_EMP			AS	NVARCHAR(10)
,@NO_REGIST			AS	NVARCHAR(10)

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
	
	--사용자정의 수수료
	IF EXISTS(		SELECT *
					FROM	FAV5_PREMIUM_ACCITEM_RESULT
					WHERE	ACCYYMM = @ACCYYMM
					AND		NO_EMP = @NO_EMP
					AND		LEFT(ACCITEMCODE, 3) <> 'F99'	)
	BEGIN
		
		INSERT INTO FAV5_삭제이력
		SELECT @ACCYYMM, @NO_EMP, 'FAV5_PREMIUM_ACCITEM_RESULT',@NO_REGIST,getdate()

		--사용자정의 수수료
		DELETE	
		FROM	FAV5_PREMIUM_ACCITEM_RESULT
		WHERE	ACCYYMM = @ACCYYMM
		AND		NO_EMP = @NO_EMP
		--2014.03.12 사용자정의 수수료 제외
		AND		LEFT(ACCITEMCODE, 3) <> 'F99'
	END

	--인별 수수료
	IF EXISTS(		SELECT *
					FROM	FAV5_PREMIUM_ACCITEM_RESULT
					WHERE	ACCYYMM = @ACCYYMM
					AND		NO_EMP = @NO_EMP
					AND		LEFT(ACCITEMCODE, 3) <> 'F99'	)
	BEGIN
		
		INSERT INTO FAV5_삭제이력
		SELECT @ACCYYMM, @NO_EMP, 'FAV5_PREMIUM_ACCITEM_RESULT',@NO_REGIST,getdate()

		--사용자정의 수수료
		DELETE	
		FROM	FAV5_PREMIUM_ACCITEM_RESULT
		WHERE	ACCYYMM = @ACCYYMM
		AND		NO_EMP = @NO_EMP
		--2014.03.12 사용자정의 수수료 제외
		AND		LEFT(ACCITEMCODE, 3) <> 'F99'
	END
	


	;

	--총액저장
	EXEC P_FAPremiumCalculateV5_M2_총액_저장 @ACCYYMM, @CD_BRANCH, @NO_EMP, 'ADMIN'

END

