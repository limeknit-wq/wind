-- =============================================
-- Author:		S.H.J
-- Create date: 2016.08.04
-- Description:	FP원천징수 신고

-- EXEC P_FPWithholdingTaxReport_FP원천징수신고_조회'0000000211','201507',''
-- =============================================
CREATE PROCEDURE [dbo].[P_FPWithholdingTaxReport_FP원천징수신고_조회]
@점포코드		AS NVARCHAR(10)
, @업적년월		AS NVARCHAR(6)
, @사원코드		AS NVARCHAR(10)
AS
BEGIN

	SET NOCOUNT ON;


		SELECT  SP.ACCYYMM
		,		SP.NO_EMP
		,		SP.NM_KORNAME
		,		SP.ADD_AMOUNT
		,		SP.GOD_AMOUNT

		,		SP.CD_BRANCH
		--,		CD.본부명
		--,		CD.지사명
		,		CD.지점명

		,		CASE WHEN ISNULL(SP.NO_RES,'')='' THEN HU.주민번호 ELSE SP.NO_RES END NO_RES 

		,		SP.ACC_AMOUNT
		,		SP.ACC_TAX
		,		SP.ADD_NOTAX
		,		SP.SND_AMOUNT
		
		,		SP.ADD_TAX

		,		SP.BRGOD_AMOUNT
		,		SP.BRGOD_TAX

		-- 위험충당금
		,       SP.RISKSUF_AMOUNT
		,       SP.RISKSUF_TAX 

		,		SP.ACC_AMOUNT
			+	SP.ADD_AMOUNT		AS SND_TOTAL

		
		,		SP.GOD_TAX

		,		SP.TOT_AMOUNT

		,		SP.BIGODESC

		,		ISNULL(SD.YN_CLOSE, 'F')	AS SD_CLOSE
		,		ISNULL(WH.YN_CLOSE, 'T')	AS WH_CLOSE

		FROM	FAV5_PREMIUM_SECOND_PAY			SP
				INNER JOIN F_ORG_TopDown(@점포코드) CD ON SP.CD_BRANCH = CD.점포코드
				LEFT OUTER JOIN 사원마스터 HU ON HU.사원코드=SP.NO_EMP

				--계좌이체 마감정보
				LEFT OUTER JOIN (
								SELECT	ACCYYMM
								,		CD_BRANCH
								,		YN_CLOSE
								FROM	FI_TRANSFER_CLOSE
								WHERE	ACCYYMM = @업적년월
								)				SD	ON	SP.ACCYYMM = SD.ACCYYMM AND SP.CD_BRANCH = SD.CD_BRANCH
				--원천징수신고 마감정보
				LEFT OUTER JOIN (
								SELECT	ACCYYMM
								,		CD_BRANCH
								,		YN_CLOSE
								FROM	FI_WITHHOLDING_CLOSE
								WHERE	ACCYYMM = @업적년월
								)				WH	ON	SP.ACCYYMM = WH.ACCYYMM AND SP.CD_BRANCH = WH.CD_BRANCH

		WHERE	SP.ACCYYMM = @업적년월
			
		AND		SP.NO_EMP LIKE	@사원코드 +'%'

		ORDER BY CD.순서3, SP.NM_KORNAME

END

 

