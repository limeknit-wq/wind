

CREATE PROC [dbo].[P_FAPremiumCalculateV5_송금가능여부]
/*========================================================*/
-- 작성일	:	2016.9.20
-- 작성자	:	BSPARK
-- 설명		:	FP수수료 정산 V5 - 지사별 정산 송금 가능여부
-- 변경이력	:	
/*========================================================*/
 @업적년월			AS	NVARCHAR(6)
,@점포코드			AS	NVARCHAR(10)
AS

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

	--마감전 가능 여부 체크
	IF NOT EXISTS	(
					SELECT	1
					FROM	FI_TRANSFER_CLOSE(NOLOCK)
					WHERE	ACCYYMM = @업적년월
					AND		CD_BRANCH = @점포코드
					AND		YN_CLOSE = 'F'
					)
		BEGIN
			SELECT	'F'		AS ABL_TRANS
			;
		END
	ELSE
		BEGIN
			SELECT	'T'		AS ABL_TRANS
			;
		END

END

