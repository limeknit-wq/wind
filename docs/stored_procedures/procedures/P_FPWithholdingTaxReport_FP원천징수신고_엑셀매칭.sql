-- =============================================
-- Author:		S.H.J
-- Create date: 2016.08.04
-- Description:	FP원천징수 신고

-- TAMS 프로시저 USP_FAPremiumSecondeCalculateV5_Sel02
-- =============================================
CREATE PROCEDURE [dbo].[P_FPWithholdingTaxReport_FP원천징수신고_엑셀매칭]
@업적년월		AS NVARCHAR(6)
, @사원코드		AS NVARCHAR(10)
AS
BEGIN
	
	SET NOCOUNT ON;

	IF EXISTS	(
					SELECT	1
					FROM	FAV5_PREMIUM_SECOND_PAY
					WHERE	ACCYYMM = @업적년월
					AND		NO_EMP = @사원코드
					)
		BEGIN
			--추가분의 존재하는 경우
			SELECT	CM.점포코드		
			,		CM.점포명

			,		SP.NO_EMP											AS 사원코드
			,		SP.NM_KORNAME										AS 사원명
			,		SP.NO_RES											AS 주민번호

			,		ISNULL(SP.ACC_AMOUNT, 0)							AS ACC_AMOUNT
			,		ISNULL(SP.ACC_TAX, 0)								AS ACC_TAX
			,		ISNULL(SP.ADD_NOTAX, 0)								AS ADD_NOTAX
			,		ISNULL(SP.SND_AMOUNT, 0)							AS SND_AMOUNT
			,       isnull(SP.BRGOD_AMOUNT,0)                           as BRGOD_AMOUNT
			,       isnull(SP.BRGOD_TAX,0)                              as BRGOD_TAX

			FROM	FAV5_PREMIUM_SECOND_PAY		SP
					LEFT OUTER JOIN 점포마스터	CM	ON	SP.CD_BRANCH = CM.점포코드
				
			WHERE	SP.ACCYYMM = @업적년월 
			AND		SP.NO_EMP = @사원코드
			;
		END
	ELSE
		BEGIN
			SELECT	CM.점포코드		
			,		CM.점포명

			,		HU.사원코드
			,		HU.사원명
			,		ISNULL(CONVERT(nvarchar,HU.주민번호), '')	AS 주민번호

			,		SUM(PT.ASSESSMENT)							AS ACC_AMOUNT
			,		SUM(PT.TAX_AMOUNT)							AS ACC_TAX
			,		SUM(PT.FREE_TOTAL)							AS ADD_NOTAX
			,		SUM(TF.TRANSFER_AMT)						AS SND_AMOUNT
			,       0                           as BRGOD_AMOUNT
			,       0                              as BRGOD_TAX

			FROM	사원마스터									HU
					LEFT OUTER JOIN	FI_FPPREMIUM_TRANSFER		TF	ON	TF.ACCYYMM = @업적년월 AND HU.사원코드 = TF.NO_EMP
					LEFT OUTER JOIN	FAV5_PREMIUM_PERSON_TOTAL	PT	ON	PT.ACCYYMM = @업적년월 AND HU.사원코드 = PT.NO_EMP
					LEFT OUTER JOIN 점포마스터					CM	ON	HU.지점 = CM.점포코드
					
				
			WHERE	HU.사원코드 = @사원코드
			GROUP BY CM.점포코드, CM.점포명, HU.사원코드, HU.사원명, ISNULL(CONVERT(nvarchar,HU.주민번호), '')
			;
		END
  
END

