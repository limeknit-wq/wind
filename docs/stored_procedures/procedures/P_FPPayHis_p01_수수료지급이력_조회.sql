-- =============================================
-- Author:		S.H.J
-- Create date: 2016.04.15
-- Description:	FP수수료 산출(본사) - 수수료 지급 이력
-- (KTAMS) USP_FAPremiumCalculateV5_RTNDataPayHisPopup_Sel01
-- =============================================
CREATE PROCEDURE [dbo].[P_FPPayHis_p01_수수료지급이력_조회]
@NO_EMP				AS	NVARCHAR(10)        --사원번호
,@ISRCORPCD			AS	NVARCHAR(10)        --원수사
,@CONTACTNO			AS	NVARCHAR(20)        --증권번호

AS
BEGIN
	
	SET NOCOUNT ON;


	--수수료 지급 이력(증권번호별)
		SELECT	PD.ACCYYMM
		,		PD.ACCITEMCODE
		,		PD.ACCITEMNAME
		,		PD.PAIDTIMES

		,		PD.CVT_AMOUNT							--환산수정P
		,		PD.K_PREMIUM							--K성적
		,		PD.PAY_RATE								--지급율
		,		PD.CAL_AMOUNT							--산출수수료
		,		PD.ADD_AMOUNT							--수수료가감
		,		PD.PAY_AMOUNT							--정산수수료
		FROM	(
				--성과성 수수료만
				SELECT	PD.ACCYYMM
				,		PD.ACCITEMCODE
				,		PD.ACCITEMNAME
				,		0					AS PAIDTIMES

				,		PD.CVT_AMOUNT							--환산수정P
				,		PD.K_PREMIUM							--K성적
				,		PD.PAY_RATE * 100	AS PAY_RATE			--지급율
				,		PD.CAL_AMOUNT							--산출수수료
				,		PD.ADD_AMOUNT							--수수료가감
				,		PD.PAY_AMOUNT							--정산수수료

				FROM	FAV5_PREMIUM_ACCITEM_RESULT		PD	WITH(NOLOCK)
						--LEFT OUTER JOIN OG_DEPT			BR	WITH(NOLOCK)	ON	PD.CD_BRANCH = BR.CD_DEPT

				WHERE	PD.NO_EMP = @NO_EMP
				--2014.01.27		성과성 수수료만
				AND		PD.ACCITEMCODE IN ('F0201','F0202','F0203','F0204','F0205','F0206','F0207','F0208','F3003','F3004','F3007','F3010','F3011','F3012','F3015','F4001','F4002')
				AND		PD.ACCYYMM IN 	
										(
										--과거 지급 업적년월
										SELECT	ACCYYMM
										FROM	FAV5_PREMIUM_EACHDATA_RESULT	WITH(NOLOCK)
										WHERE	NO_EMP = @NO_EMP
										AND		ISRCORPCD = @ISRCORPCD
										AND		CONTACTNO = @CONTACTNO
										--AND		PAIDTIMES = 1
										GROUP BY ACCYYMM
										)
				UNION ALL
				--건별 정산 수수료만
				SELECT	PD.ACCYYMM
				,		PD.ACCITEMCODE
				,		S1.NM_CODE			AS ACCITEMNAME
				,		PD.PAIDTIMES

				,		PD.ADT_PREMIUM		AS CVT_AMOUNT		--환산수정P
				,		PD.K_PREMIUM		AS K_PREMIUM		--K성적
				,		PD.PAY_RATE * 100	AS PAY_RATE			--지급율
				,		PD.PAY_CHARGE		AS CAL_AMOUNT		--산출수수료
				,		0					AS ADD_AMOUNT		--수수료가감
				,		PD.PAY_CHARGE		AS PAY_AMOUNT		--정산수수료

				FROM	FAV5_PREMIUM_EACHDATA_RESULT	PD	WITH(NOLOCK)
						LEFT OUTER JOIN SY_HRCODE		S1	WITH(NOLOCK)	ON	S1.CL_CODE = 'IS71' AND PD.ACCITEMCODE = S1.CD_CODE

				WHERE	NO_EMP = @NO_EMP
				AND		ISRCORPCD = @ISRCORPCD
				AND		CONTACTNO = @CONTACTNO
				AND		PD.ACCITEMCODE IN ('F0101','F0102','F0103','F0104','F0105','F0301','F0401','F0402','F0403','F2001','F2002','F3001','F3002','F3005','F3008','F3009','F3013','F3014','F3016')
				)	PD
		WHERE	1=1

		ORDER BY PD.ACCYYMM, PD.ACCITEMCODE, PD.PAIDTIMES
   

END

