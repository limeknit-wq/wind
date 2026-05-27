

CREATE PROC [dbo].[P_FAPremiumCalculateV5_마감가능여부]
/*========================================================*/
-- 작성일	:	2016.09.19
-- 작성자	:	BSPARK
-- 설명		:	FP수수료 정산 V5 - 지사별 정산 마감 가능여부
-- 변경이력	:	
/*========================================================*/
 @업적년월		AS	NVARCHAR(6)
AS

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
			SELECT	'F'		AS ABL_CLOSE
			;
		END
	ELSE
		BEGIN
			SELECT	'T'		AS ABL_CLOSE
			;
		END

END

