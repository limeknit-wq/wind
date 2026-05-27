

CREATE PROC [dbo].[P_FAPremiumLongShortInsDataV5_당월환수부활제외]
/*========================================================*/
-- 작성일	:	2016.09.30
-- 작성자	:	BSPARK
-- 설명		:	FP 정산자료 불러오기 - 당월 환수, 부활 동시 발생건 대상에서 제외 처리
-- 변경이력	:	
-- EXEC USP_FAPremiumLongShortInsDataV5_Batch03 '201502','ADMIN'

/*========================================================*/
 @업적년월			AS	NVARCHAR(6)

,@NO_REGIST			AS	NVARCHAR(10)
AS

DECLARE @MESSAGE		AS  NVARCHAR(200)
;

BEGIN
--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;

	----마감 여부 체크
	--IF EXISTS	(
	--			SELECT	1
	--			FROM	FAV5_ACCOUNT_CLOSE
	--			WHERE	ACCYYMM = @ACCYYMM
	--			AND		CD_BRANCH = @CD_BRANCH
	--			AND		YN_CLOSE = 'T'
	--			AND		YN_ROWDATA = 'F'
	--			)
	--	BEGIN
	--		SET @MESSAGE = '이미 마감되었거나 자료생성 기능이 활성화되지 않아 자료를 생성할 수 없습니다.';
	--		RAISERROR(@MESSAGE, 16, -1);
	--		RETURN;
	--	END

	--환수건
	--SELECT	RT.ACCYYMM
	--,		RT.CONTACTNO
	--,		RT.YN_TARGET
	UPDATE	RT
	SET		RT.YN_TARGET = 'F'
	FROM	FAV5_PREMIUM_RETURNDATA_LONGSHORT				RT
			INNER JOIN FAV5_PREMIUM_REPAYDATA_LONGSHORT		RP	ON	RT.ACCYYMM = RP.ACCYYMM AND RT.CONTACTNO = RP.CONTACTNO
	WHERE	RT.ACCYYMM = @업적년월
	AND		RT.LONGSHORT_GB = 'S01'		--장기만
	AND		RT.YN_TARGET = 'T'
	;

	--부활건
	--SELECT	RP.ACCYYMM
	--,		RP.CONTACTNO
	--,		RP.YN_TARGET
	UPDATE	RP
	SET		RP.YN_TARGET = 'F'
	FROM	FAV5_PREMIUM_REPAYDATA_LONGSHORT				RP
			INNER JOIN FAV5_PREMIUM_RETURNDATA_LONGSHORT	RT	ON	RP.ACCYYMM = RT.ACCYYMM AND RP.CONTACTNO = RT.CONTACTNO
	WHERE	RP.ACCYYMM = @업적년월
	AND		RP.LONGSHORT_GB = 'S01'		--장기만
	AND		RP.YN_TARGET = 'T'
	;

END

