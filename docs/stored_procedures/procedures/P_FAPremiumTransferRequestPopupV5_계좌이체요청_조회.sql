

CREATE PROC [dbo].[P_FAPremiumTransferRequestPopupV5_계좌이체요청_조회]
/*========================================================*/
-- 작성일	:	2016.09.20
-- 작성자	:	BSPARK
-- 설명		:	FP수수료 계좌이체 요청 - 조회
-- 변경이력	:	
-- EXEC [P_FAPremiumTransferRequestPopupV5_계좌이체요청_조회] '201605', '0000000283'
-- SELECT * FROM OG_DEPT WHERE CD_DEPT = 'A202000'
-- EXEC [USP_FAPremiumTransferRequestPopupV5_Sel01] '201512', 'A200000', 'A202000', 'A202001'
/*========================================================*/
 @업적년월			AS	NVARCHAR(6)			--업적년월
,@점포코드			AS	NVARCHAR(10)
--,@CD_REGION			AS	NVARCHAR(10)		--지역본부코드
--,@CD_DIVISION		AS	NVARCHAR(10)		--관리지사
--,@CD_BRANCH			AS	NVARCHAR(10)		--관리지점
AS

BEGIN
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED 
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

	--인별 수수료 총액
	SELECT	@업적년월						AS ACCYYMM
	,		BR.본부							AS CD_REGION
	,		BR.지사							AS CD_DIVISION
	,		BR.지점							AS CD_BRANCH

	,		AA.NO_EMP
	,		AA.NM_KORNAME

	,		AA.ACCOUNTNUM
	,		S1.NM_CODE						AS BANKNAME
	,		AA.DEPOSITOR
	,		ISNULL(MM.REALPAY_AMOUNT, 0)	AS TRANSFER_AMT

	,		AA.NM_KORNAME
		+	'수수료'
		+	LEFT(BR.지사명, 2)				AS SENDER_MEMO
	,		'수수료'
		+	LEFT(BR.지사명, 2)				AS RECEIVE_MEMO

	,		AA.퇴직여부						AS YN_RETIRE
	,		'1'								AS YN_SEND	

	FROM	(
			SELECT	BR.점포코드			AS CD_DEPT
			,		HU.사원코드			AS NO_EMP
			,		HU.사원명			AS NM_KORNAME
			,		HU1.계좌번호		AS ACCOUNTNUM
			,		HU1.은행코드		AS BANKNM
			,		HU1.예금주			AS DEPOSITOR
			,		HU.퇴직여부

			,		BR.순서1
			FROM	사원마스터						HU		--	FI_FP_ACCOUNT
					LEFT OUTER JOIN 사원_계좌정보			HU1 ON HU.사원코드 = HU1.사원코드
					--※선택한 조직으로 조회
					INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) BR ON HU.점포코드 = BR.점포코드 --AND (@업적년월 BETWEEN LEFT(BR.시작일,6) AND LEFT(BR.종료일,6)) 

					LEFT OUTER JOIN	FI_TRANSFER_CLOSE	TC	ON	TC.ACCYYMM = @업적년월 AND BR.점포코드 = TC.CD_BRANCH
					LEFT OUTER JOIN FI_FPPREMIUM_TRANSFER	TS	ON	TS.ACCYYMM = @업적년월 AND BR.점포코드 = TS.CD_DEPT AND HU.사원코드 = TS.NO_EMP
			
					LEFT OUTER JOIN (
									SELECT	NO_EMP
									FROM	FAV5_ACCOUNT_HOLDING
									WHERE	ACCYYMM = @업적년월
									AND		CD_APPROVE = 'T'		--지급보류신청 승인건
									)					AH	ON	HU1.사원코드 = AH.NO_EMP
			WHERE	HU.정산대상 = 'T'		--ACCTARGETYN
			AND		ISNULL(TC.YN_CLOSE, 'F') = 'F'
			AND		ISNULL(TS.YN_SEND, 'F') = 'F'
			AND		AH.NO_EMP IS NULL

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
									LEFT OUTER JOIN 사원마스터		HU	ON	PD.NO_EMP = HU.사원코드
									INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) BR ON HU.점포코드 = BR.점포코드 AND (@업적년월 BETWEEN LEFT(BR.시작일,6) AND LEFT(BR.종료일,6)) 
									--LEFT OUTER JOIN OG_DEPT			BR	ON	HU.CD_DEPT = BR.CD_DEPT
									--LEFT OUTER JOIN OG_DEPT			DV	ON	BR.CD_DIVISION = DV.CD_DEPT
									--LEFT OUTER JOIN OG_DEPT			RG	ON	DV.CD_DIVISION = RG.CD_DEPT
							WHERE	PD.ACCYYMM = @업적년월

							GROUP BY PD.NO_EMP
								)	MM
				ON	AA.NO_EMP = MM.NO_EMP

			INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) BR ON AA.CD_DEPT = BR.점포코드 --AND (@업적년월 BETWEEN LEFT(BR.시작일,6) AND LEFT(BR.종료일,6)) 
			--LEFT OUTER JOIN OG_DEPT		BR	ON	AA.CD_DEPT = BR.CD_DEPT
			--LEFT OUTER JOIN OG_DEPT		DV	ON	BR.CD_DIVISION = DV.CD_DEPT
			--LEFT OUTER JOIN OG_DEPT		RG	ON	DV.CD_DIVISION = RG.CD_DEPT
			
			LEFT OUTER JOIN SY_HRCODE	S1	ON	S1.CL_CODE = 'IS46' AND AA.BANKNM = S1.CD_CODE
	WHERE	1=1
	AND		ISNULL(MM.REALPAY_AMOUNT, 0) > 0

	ORDER BY AA.순서1, AA.NM_KORNAME
	;
	
END

