-- =============================================
-- Author:		S.H.J
-- Create date: 2016.08.18
-- Description:	FP정산 VS 원천세 비교

-- exec  [P_FPPayVSWithHoldingCompare_FP정산VS원천세비교 ] '0000000001','201507',''
-- =============================================
CREATE PROCEDURE [dbo].[P_FPPayVSWithHoldingCompare_FP정산VS원천세비교]
@점포코드		AS NVARCHAR(10)
, @업적년월		AS NVARCHAR(6)
, @사원코드		AS NVARCHAR(10)

AS
BEGIN
	 
	SET NOCOUNT ON;

	--인별 수수료 총액
	SELECT	@업적년월						AS 업적년월
	,		AA.점포코드						
	,		AA.점포명						
	,		AA.사원코드
	,		AA.사원명

	,		ISNULL(MM.ASSESSMENT, 0)		AS 정산세전총액
	,		ISNULL(NN.FIX_AMOUNT, 0)		AS 원천세확정액
	,		ISNULL(NN.FIX_AMOUNT, 0)
		-	ISNULL(MM.ASSESSMENT, 0)		AS 잔액


	FROM	(
			SELECT	HU.사원코드
			,		HU.사원명
			,		HU.점포코드
		    ,		CD.점포명
			,		CD.순서3
			FROM	사원마스터 				HU
					 
					LEFT OUTER JOIN (
								--2016.08.09
								SELECT	주민번호
								,		사원코드
								,		MAX(직책코드)									AS 직책코드
								FROM	사원마스터
								GROUP BY 주민번호, 사원코드
								HAVING COUNT(주민번호) = 1
								)								HD	ON	HU.주민번호 = HD.주민번호 AND HU.사원코드 = HD.사원코드
					INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) CD  ON HU.점포코드 = CD.점포코드
			WHERE	1=1
			AND		HU.정산대상 = 'T'
			AND		HU.사원코드 LIKE @사원코드 +'%'
				
			) AA
			LEFT OUTER JOIN	(--총액
							SELECT	PD.NO_EMP
							,		SUM(PD.PAY_TOTAL)				AS PAY_TOTAL
							,		SUM(PD.ADD_TOTAL)				AS ADD_TOTAL
							,		SUM(PD.ASSESSMENT)				AS ASSESSMENT
							,		SUM(PD.TAX_AMOUNT)				AS TAX_AMOUNT
							,		SUM(PD.FREE_TOTAL)				AS FREE_TOTAL
							,		SUM(PD.FORWARD_AMOUNT)			AS FORWARD_AMOUNT
							,		SUM(PD.REALPAY_AMOUNT)			AS REALPAY_AMOUNT
							FROM	FAV5_PREMIUM_PERSON_TOTAL		PD
							WHERE	PD.ACCYYMM = @업적년월
							GROUP BY PD.NO_EMP
							)	MM
				ON	AA.사원코드 = MM.NO_EMP
			LEFT OUTER JOIN	(
							SELECT	WH.NO_EMP
							,		SUM(WH.FIX_AMOUNT)		AS FIX_AMOUNT
							FROM	IS_WITHHOLDINGFILE	WH

							WHERE	WH.ACCYYMM = @업적년월
							AND		ISNULL(WH.NO_EMP, '') <> ''
							AND		ISNULL(WH.NO_RES, '') <> ''
							GROUP BY WH.NO_EMP
							)	NN
				ON	AA.사원코드 = NN.NO_EMP
	WHERE	1=1
	AND		(ISNULL(MM.ASSESSMENT, 0) <> 0 OR ISNULL(NN.FIX_AMOUNT, 0) <> 0)
	
	ORDER BY AA.순서3, AA.사원명
	;

   
END

