-- =============================================
-- Author:		S.H.J
-- Create date: 2016.07.18
-- Description:	FP수수료 송금액 및 원천세 신고/ 입보

-- EXEC P_FPPayRemittanceWithholdingTax_FP수수료송금액및원천세신고 '0000000001','201507',''
-- =============================================
CREATE PROCEDURE [dbo].[P_FPPayRemittanceWithholdingTax_FP수수료송금액및원천세신고]
@점포코드		AS NVARCHAR(10)
, @업적년월		AS NVARCHAR(6)
, @사원코드		AS NVARCHAR(10)
AS
BEGIN
	
	SET NOCOUNT ON;

	--FP수수료 송금액 및 원천세 신고/ 입보 인별 리스트
	SELECT  CD.본부명			
	,		CD.지사명			
	,		CD.지점명			
	
	,		SP.ACCYYMM
	,		SP.NO_EMP
	,		SP.NM_KORNAME
	,		SP.NO_RES

	,		SP.ACC_AMOUNT
	,		SP.ACC_TAX
	,		SP.ADD_NOTAX
	,		SP.SND_AMOUNT

	,		SP.ADD_AMOUNT
	,		SP.ADD_TAX

	,		SP.ACC_AMOUNT +	SP.ADD_AMOUNT		AS SND_TOTAL

	,		(CASE WHEN IB.NO_EMP IS NULL THEN '아니오' ELSE '예' END)				AS YN_IPBO
	,		(CASE WHEN IB.NO_EMP IS NULL THEN 0 ELSE IB.ADMISSION_FEE END)	AS ADMISSION_FEE

	FROM	FAV5_PREMIUM_SECOND_PAY			SP
			LEFT OUTER JOIN	(--입고
							SELECT	CD_BRANCH
							,		NO_EMP
							,		SUM(ADMISSION_FEE)		AS ADMISSION_FEE

							FROM	FP_SURETYINS_EVAL_SUBSCRIP
							WHERE	EVAL_STATUS = 'S02'		--완료건만
							AND		@업적년월 BETWEEN LEFT(INSUR_START, 6) AND LEFT(INSUR_END, 6)
							GROUP BY CD_BRANCH, NO_EMP
							)				IB	ON	SP.CD_BRANCH = IB.CD_BRANCH AND SP.NO_EMP = IB.NO_EMP
			INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드, @업적년월) CD ON SP.CD_BRANCH = CD.점포코드
	

	WHERE	SP.ACCYYMM = @업적년월
	
	AND		SP.NO_EMP LIKE @사원코드 +'%'

	ORDER BY CD.순서3, SP.NM_KORNAME

END

