

CREATE PROC [dbo].[P_FPInComeCalcDataPgm_갱신건제외]
/*========================================================*/
-- 작성일	:	2016.09.29
-- 작성자	:	BSPARK
-- 설명		:	FP 정산자료 불러오기 - 저장 (갱신건 제외하기)
-- 변경이력	:	
/*========================================================*/
 @업적년월			AS	NVARCHAR(6)
--,@CD_BRANCH			AS	NVARCHAR(10)

,@작업자			AS	NVARCHAR(10)
AS

DECLARE	@MESSAGE	AS	NVARCHAR(100)
;

BEGIN
--활성화시 저장시 느려짐
--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;

	----마감 여부 체크
	--IF EXISTS	(
	--			SELECT	1
	--			FROM	FAV5_ACCOUNT_CLOSE
	--			WHERE	ACCYYMM = @업적년월
	--			AND		CD_BRANCH = @CD_BRANCH
	--			AND		YN_CLOSE = 'T'
	--			)
	--	BEGIN
	--		SET @MESSAGE = '이미 마감되어 자료를 저장할 수 없습니다.';
	--		RAISERROR(@MESSAGE, 16, -1);
	--		RETURN;
	--	END

	
	--SELECT	*
	--FROM	FAV5_PREMIUM_PAYDATA_LONGSHORT
	
	UPDATE	FAV5_PREMIUM_PAYDATA_LONGSHORT
	SET		YN_TARGET = 'F'
	,		NO_MODIFY = @작업자
	,		DT_MODIFY = getdate()
	WHERE	ACCYYMM = @업적년월
	AND		YN_TARGET = 'T'
	AND		NEXT_TIMES - PAIDTIMES > 11		-- 2017.03.22 도래회차 - 회차 가 12회차 이상 제외
	--AND		(
	--		(NEXT_TIMES = 13 AND PAIDTIMES = 1)
	--	OR	(NEXT_TIMES = 14 AND PAIDTIMES = 1)
	--	OR	(NEXT_TIMES = 14 AND PAIDTIMES = 2)
	--	OR	(NEXT_TIMES = 15 AND PAIDTIMES = 1)
	--	OR	(NEXT_TIMES = 15 AND PAIDTIMES = 2)
	--	OR	(NEXT_TIMES = 15 AND PAIDTIMES = 3)
	--	OR	(NEXT_TIMES = 16 AND PAIDTIMES = 1)
	--	OR	(NEXT_TIMES = 16 AND PAIDTIMES = 2)
	--	OR	(NEXT_TIMES = 16 AND PAIDTIMES = 3)
	--	OR	(NEXT_TIMES = 16 AND PAIDTIMES = 4)
	--	OR	(NEXT_TIMES = 17 AND PAIDTIMES = 1)
	--	OR	(NEXT_TIMES = 17 AND PAIDTIMES = 2)
	--	OR	(NEXT_TIMES = 17 AND PAIDTIMES = 3)
	--	OR	(NEXT_TIMES = 17 AND PAIDTIMES = 4)
	--	OR	(NEXT_TIMES = 17 AND PAIDTIMES = 5)
	--	OR	(NEXT_TIMES = 25 AND PAIDTIMES = 1)
	--	OR	(NEXT_TIMES = 26 AND PAIDTIMES = 1)
	--	OR	(NEXT_TIMES = 26 AND PAIDTIMES = 2)
	--	OR	(NEXT_TIMES = 27 AND PAIDTIMES = 1)
	--	OR	(NEXT_TIMES = 27 AND PAIDTIMES = 2)
	--	OR	(NEXT_TIMES = 27 AND PAIDTIMES = 3)
	--	OR	(NEXT_TIMES = 28 AND PAIDTIMES = 1)
	--	OR	(NEXT_TIMES = 28 AND PAIDTIMES = 2)
	--	OR	(NEXT_TIMES = 28 AND PAIDTIMES = 3)
	--	OR	(NEXT_TIMES = 28 AND PAIDTIMES = 4)
	--		)
			
END

