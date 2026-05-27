-- =============================================
-- Author:		S.H.J
-- Create date: 2016.11.08
-- Description:	FP수수료산출/지급/원천징수 - 조회

-- EXEC P_FPPayCalcSendWithHoldingTaxReport_FP수수료산출지급원천징수 '0000000001','201609',''
-- =============================================
CREATE PROCEDURE [dbo].[P_FPPayCalcSendWithHoldingTaxReport_FP수수료산출지급원천징수]
@점포코드		AS NVARCHAR(10)
, @업적년월		AS NVARCHAR(6)
, @사원코드		AS NVARCHAR(10)
AS
BEGIN
	 
	SET NOCOUNT ON;

	SELECT	AA.ACCYYMM					AS 업적년월
	,		CD.단축본부명				AS 본부
	,		CD.지사명					AS 지사
	,		CD.지점명					AS 지점
	,		CD.순서3					AS 순서

	,		HU.사원코드					AS 사원코드
	,		MAX(HU.사원명)				AS 사원명
	,		MAX(AA.NO_RES)				AS 주민번호
	,		MAX(HU.입사일자)			AS 입사일자
	,		MAX(S1.NM_CODE)				AS 직책

	,		MAX(AA.DIVTARGETYN)			AS 분급여부

	--생보
	,		SUM(AA.LIF_CNT)				AS 생보_신계약_건수
	,		SUM(AA.LIF_MON_PREMIUM)		AS 생보_신계약_월납P
	,		SUM(AA.LIF_K_PREMIUM)		AS 생보_신계약_K성적
	--,		SUM(AA.LIF_PAY_RATE)		AS 생보_신계약_지급율
	--손보
	,		SUM(AA.FIR_CNT)				AS 손보_신계약_건수
	,		SUM(AA.FIR_MON_PREMIUM)		AS 손보_신계약_월납P
	,		SUM(AA.FIR_K_PREMIUM)		AS 손보_신계약_K성적
	--,		SUM(AA.FIR_PAY_RATE)		AS 손보_신계약_지급율
	--건수합계
	,		SUM(AA.LF_CNT)				AS 생손보_계약관리_건수
	--화재/일반/자동차 건수
	,		SUM(AA.GNR_CNT)				AS 일반_건수
	,		SUM(AA.CAR_CNT)				AS 자동차_건수
	--성과수수료
	--,		SUM(AA.LIF_OVERRIDE)		AS 생보성과
	--,		SUM(AA.FIR_OVERRIDE)		AS 손보성과
	--,		SUM(AA.ADD_OVERRIDE)		AS 추가성과수수료
	
	,		SUM(AA.PAY_F0203)			AS 분기환산우수
	,		SUM(AA.PAY_F0204)			AS 생손보성과
	--,		SUM(AA.PAY_F0205)			AS 팀장OVERRIDE				--(생손보)팀장 + (생보)팀장 + (손보)팀장 OVERRIDE
	,		SUM(AA.PAY_F0208)			AS 표준FP수수료
	,		SUM(AA.PAY_F4001)			AS 신인정착지원수수료
	,		SUM(AA.PAY_F4002)			AS 도입수수료
	--모집/계약관리/성과(건별)/선지급/화재/일반/자동차 비례/자동차 성과
	,		SUM(AA.PAY_F0101)			AS 모집_신계약
	,		SUM(AA.PAY_F0102)			AS 계약관리
	,		SUM(AA.PAY_F0104)			AS 성과_건별
	,		SUM(AA.PAY_F0105)			AS 선지급
	,		SUM(AA.PAY_F0301)			AS 수수료_화재_일반
	--,		SUM(AA.PAY_F0401)			AS 
	--,		SUM(AA.PAY_F0402)			AS  
	,		SUM(AA.PAY_F0403)			AS 자동차
	--모집/(생)성과/(손)성과/화재/일반 환수/
	--,		SUM(AA.RETURN_F3001)
	--,		SUM(AA.RETURN_F3003)
	--,		SUM(AA.RETURN_F3004)
	,		SUM(AA.RETURN_F3005)		AS 환수_화재_일반	
	--,		SUM(AA.RETURN_F3006)
	--,		SUM(AA.RETURN_F3007)
	--성과환수/선지급환수
	--,		SUM(AA.RETURN_F3008)
	--,		SUM(AA.RETURN_F3009)
	--팀장OR환수
	--,		SUM(AA.RETURN_F3010)
	--,		SUM(AA.RETURN_F3011)
	--,		SUM(AA.RETURN_F3012)
	--자동차 환수(비례, 성과)
	--,		SUM(AA.RETURN_F3013)
	--,		SUM(AA.RETURN_F3014)
	--표준FP환수, 자동차환수
	,		SUM(AA.RETURN_F3015)		AS 표준FP환수
	,		SUM(AA.RETURN_F3016)		AS 자동차환수
	
	,		SUM(AA.RETURN_SUM)			AS 환수계
	--추가수수료 과세/비과세	
	,		SUM(AA.ADD_TAX_AMT)			AS 추가수수료_과세
	,		SUM(AA.ADD_NAX_AMT)			AS 추가수수료_비과세
	--공제 과세/비과세
	,		SUM(AA.MIS_TAX_AMT)			AS 공제_과세
	,		SUM(AA.MIS_NAX_AMT)			AS 공제_비과세
	--총계
	,		SUM(AA.PAY_TOTAL)			AS 산출수수료
	,		SUM(AA.ADD_TOTAL)			AS 수수료가감_세전
	,		SUM(AA.ASSESSMENT)			AS 과세표준
	,		SUM(AA.TAX_AMOUNT)			AS 총계_원천징수
	,		SUM(AA.FREE_TOTAL)			AS 기타가감_세후
	,		SUM(AA.FORWARD_AMOUNT)		AS 전월부치
	,		SUM(AA.REALPAY_AMOUNT)		AS 실지급액
	--입금계좌
	,		MAX(AA.ACCOUNTNUM)			AS 계좌번호
	,		MAX(AA.BANKNM)				AS 은행명
	,		MAX(AA.DEPOSITOR)			AS 예금주

	--,		MAX(AA.YN_APPROVE)

	,		MAX(AA.YN_IPBO)				AS 입보여부
	,		SUM(AA.ADMISSION_FEE)		AS 입보액
			
	--,		MAX(AA.YN_CLOSE)
	,		MAX(AA.YN_HOLD)				AS 지급보류

	--,		MAX(AA.YN_SENDCLOSE)	

	--원천징수신고
	,		SUM(AA.ACC_AMOUNT)			AS 원천징수_정산금액_과세표준
	,		SUM(AA.ACC_TAX)				AS 원천징수_원천징수
	,		SUM(AA.ADD_NOTAX)			AS 원천징수_세후가감
	,		SUM(AA.SND_AMOUNT)			AS 원천징수_1차송금액

	,		SUM(AA.ADD_AMOUNT)			AS 추가분_추가수수료
	,		SUM(AA.ADD_TAX)				AS 추가분_원천징수

	,		SUM(AA.SND_TOTAL)			AS 총지급수수료

	,		''							AS 비고

	FROM	(--인별 수수료 총액
			SELECT	@업적년월						AS ACCYYMM
			,		AA.NO_EMP
			,		AA.NM_KORNAME
			,		AA.NO_RES
			,		CASE WHEN AA.DIVTARGETYN = 'T'
					THEN '예'
					ELSE '아니오'
					END								AS DIVTARGETYN
			--생보
			,		ISNULL(BB.LIF_CNT, 0)			AS LIF_CNT
			,		ISNULL(BB.MON_PREMIUM, 0)		AS LIF_MON_PREMIUM
			,		ISNULL(BB.K_PREMIUM, 0)			AS LIF_K_PREMIUM
			,		ISNULL(CC.PAY_RATE, 0) * 100	AS LIF_PAY_RATE
			--손보
			,		ISNULL(DD.FIR_CNT, 0)			AS FIR_CNT
			,		ISNULL(DD.MON_PREMIUM, 0)		AS FIR_MON_PREMIUM
			,		ISNULL(DD.K_PREMIUM, 0)			AS FIR_K_PREMIUM
			,		ISNULL(EE.PAY_RATE, 0) * 100	AS FIR_PAY_RATE
			--건수합계
			,		ISNULL(PP.LF_CNT, 0)			AS LF_CNT
			--화재/일반/자동차 건수
			,		ISNULL(FF.GNR_CNT, 0)			AS GNR_CNT
			,		ISNULL(GG.CAR_CNT, 0)
				+	ISNULL(G3.CAR_CNT, 0)			AS CAR_CNT
			--성과수수료
			,		ISNULL(CC.PAY_AMOUNT, 0)		AS LIF_OVERRIDE		--생보성과
			,		ISNULL(EE.PAY_AMOUNT, 0)		AS FIR_OVERRIDE		--손보성과
			,		0								AS ADD_OVERRIDE		--추가성과수수료	ISNULL(VV.ADD_AMOUNT, 0)
	
			,		ISNULL(QQ.PAY_AMOUNT, 0)		AS PAY_F0203		--분기환산우수
			,		ISNULL(RR.PAY_AMOUNT, 0)		AS PAY_F0204		--생손보성과
			,		ISNULL(SS.PAY_AMOUNT, 0)		
				+	ISNULL(S2.PAY_AMOUNT, 0)
				+	ISNULL(S3.PAY_AMOUNT, 0)		AS PAY_F0205		--(생손보)팀장 + (생보)팀장 + (손보)팀장 OVERRIDE
			,		ISNULL(S4.PAY_AMOUNT, 0)		AS PAY_F0208		--표준FP수수료
			,		ISNULL(TT.PAY_AMOUNT, 0)		AS PAY_F4001		--신인정착지원수수료
			,		ISNULL(UU.PAY_AMOUNT, 0)		AS PAY_F4002		--도입수수료
			--모집/계약관리/성과(건별)/선지급/화재/일반/자동차 비례/자동차 성과
			,		ISNULL(HH.PAY_AMOUNT, 0)		AS PAY_F0101
			,		ISNULL(II.PAY_AMOUNT, 0)		AS PAY_F0102
			,		ISNULL(H1.PAY_AMOUNT, 0)		AS PAY_F0104
			,		ISNULL(H2.PAY_AMOUNT, 0)		AS PAY_F0105
			,		ISNULL(FF.PAY_CHARGE, 0)		AS PAY_F0301
			,		ISNULL(GG.PAY_CHARGE, 0)		AS PAY_F0401
			,		ISNULL(G2.PAY_CHARGE, 0)		AS PAY_F0402
			,		ISNULL(G3.PAY_CHARGE, 0)		AS PAY_F0403
			--모집/(생)성과/(손)성과/화재/일반 환수/
			,		ISNULL(JJ.F3001_AMT, 0)			AS RETURN_F3001
			,		ISNULL(JJ.F3003_AMT, 0)			AS RETURN_F3003
			,		ISNULL(JJ.F3004_AMT, 0)			AS RETURN_F3004
			,		ISNULL(JJ.F3005_AMT, 0)			AS RETURN_F3005
			,		ISNULL(JJ.F3006_AMT, 0)			AS RETURN_F3006
			,		ISNULL(JJ.F3007_AMT, 0)			AS RETURN_F3007
			--성과환수/선지급환수
			,		ISNULL(JJ.F3008_AMT, 0)			AS RETURN_F3008
			,		ISNULL(JJ.F3009_AMT, 0)			AS RETURN_F3009
			--팀장OR환수
			,		ISNULL(JJ.F3010_AMT, 0)			AS RETURN_F3010
			,		ISNULL(JJ.F3011_AMT, 0)			AS RETURN_F3011
			,		ISNULL(JJ.F3012_AMT, 0)			AS RETURN_F3012
			--자동차 환수(비례, 성과)
			,		ISNULL(JJ.F3013_AMT, 0)			AS RETURN_F3013
			,		ISNULL(JJ.F3014_AMT, 0)			AS RETURN_F3014
			--표준FP환수, 자동차환수
			,		ISNULL(JJ.F3015_AMT, 0)			AS RETURN_F3015
			,		ISNULL(JJ.F3016_AMT, 0)			AS RETURN_F3016
	
			,		ISNULL(JJ.F3001_AMT, 0)
				+	ISNULL(JJ.F3003_AMT, 0)
				+	ISNULL(JJ.F3004_AMT, 0)
				+	ISNULL(JJ.F3005_AMT, 0)
				+	ISNULL(JJ.F3008_AMT, 0)
				+	ISNULL(JJ.F3009_AMT, 0)
				+	ISNULL(JJ.F3013_AMT, 0)
				+	ISNULL(JJ.F3014_AMT, 0)
				+	ISNULL(JJ.F3015_AMT, 0)
				+	ISNULL(JJ.F3016_AMT, 0)			AS RETURN_SUM
		
			--추가수수료 과세/비과세
			,		ISNULL(KK.TAX_AMT, 0)			AS ADD_TAX_AMT
			,		ISNULL(KK.NAX_AMT, 0)			AS ADD_NAX_AMT
			--공제 과세/비과세
			,		ISNULL(LL.TAX_AMT, 0)			AS MIS_TAX_AMT
			,		ISNULL(LL.NAX_AMT, 0)			AS MIS_NAX_AMT
			--총계
			,		ISNULL(MM.PAY_TOTAL, 0)			AS PAY_TOTAL
			,		ISNULL(MM.ADD_TOTAL, 0)			AS ADD_TOTAL
			,		ISNULL(MM.ASSESSMENT, 0)		AS ASSESSMENT
			,		ISNULL(MM.TAX_AMOUNT, 0)		AS TAX_AMOUNT
			,		ISNULL(MM.FREE_TOTAL, 0)		AS FREE_TOTAL
			,		ISNULL(MM.FORWARD_AMOUNT, 0)	AS FORWARD_AMOUNT
			,		ISNULL(MM.REALPAY_AMOUNT, 0)	AS REALPAY_AMOUNT
			--입금계좌
			,		AA.ACCOUNTNUM
			,		AA.BANKNM
			,		AA.DEPOSITOR

			,		ISNULL(NN.YN_APPROVE, 'F')		AS YN_APPROVE

			,		CASE WHEN IB.NO_EMP IS NULL
					THEN 'F'
					ELSE 'T'
					END								AS YN_IPBO
			,		CASE WHEN IB.NO_EMP IS NULL
					THEN 0
					ELSE IB.ADMISSION_FEE
					END					AS ADMISSION_FEE
			
			,		AA.YN_CLOSE
			,		CASE WHEN HD.NO_EMP IS NULL
					THEN 'F' ELSE 'T' END			AS YN_HOLD

			,		AA.YN_SENDCLOSE
			---------------------------------------------------
			,		0								AS ACC_AMOUNT
			,		0								AS ACC_TAX
			,		0								AS ADD_NOTAX
			,		0								AS SND_AMOUNT

			,		0								AS ADD_AMOUNT
			,		0								AS ADD_TAX

			,		0								AS SND_TOTAL

			FROM	(
					SELECT	HU.사원코드								AS NO_EMP
					,		HU.사원명								AS NM_KORNAME
					,		HU.주민번호								AS NO_RES

					,		HU.계좌번호								AS ACCOUNTNUM
					,		ISNULL(HU.분급대상여부, 'F')			AS DIVTARGETYN
					,		S1.NM_CODE								AS BANKNM
					,		HU.예금주								AS DEPOSITOR

					,		ISNULL(CS.YN_CLOSE, 'F')				AS YN_CLOSE
					,		ISNULL(TC.YN_CLOSE, 'F')				AS YN_SENDCLOSE

					FROM	사원마스터								HU
							LEFT OUTER JOIN OG_DEPT					BR	ON	HU.점포코드 = BR.CD_DEPT

							LEFT OUTER JOIN	FAV5_ACCOUNT_CLOSE		CS	ON	CS.ACCYYMM = @업적년월 AND BR.CD_DEPT = CS.CD_BRANCH
							LEFT OUTER JOIN	FI_TRANSFER_CLOSE		TC	ON	TC.ACCYYMM = @업적년월 AND BR.CD_DEPT = TC.CD_BRANCH
							LEFT OUTER JOIN SY_HRCODE				S1	ON	S1.CL_CODE = 'IS46' AND HU.은행 = S1.CD_CODE

					WHERE	HU.정산대상 = 'T'
					--AND		ISNULL(BB.YN_CLOSE, 'F') = 'T'
					) AA
					LEFT OUTER JOIN	(--생보 건수/월P/K성적
									SELECT	PD.NO_EMP
									,		COUNT(PD.NO_EMP)				AS LIF_CNT
									,		ISNULL(SUM(PD.MON_PREMIUM), 0)	AS MON_PREMIUM
									,		ISNULL(SUM(PD.K_PREMIUM), 0)	AS K_PREMIUM
									FROM	FAV5_PREMIUM_EACHDATA_RESULT	PD
									WHERE	PD.ACCYYMM = @업적년월
									AND		PD.ACCITEMCODE = 'F0101'
									AND		PD.YN_TARGET = 'T'
									AND		LEFT(PD.ISRCORPCD, 4) = 'ISR1'
									GROUP BY PD.NO_EMP
									)	BB
						ON	AA.NO_EMP = BB.NO_EMP
					LEFT OUTER JOIN	(--생보 성과지급율, 성과수수료
									SELECT	PD.NO_EMP
									,		ISNULL(MAX(PD.PAY_RATE), 0)		AS PAY_RATE
									,		ISNULL(SUM(PD.PAY_AMOUNT), 0)	AS PAY_AMOUNT
									FROM	FAV5_PREMIUM_ACCITEM_RESULT		PD
									WHERE	PD.ACCYYMM = @업적년월
									AND		PD.ACCITEMCODE = 'F0201'
									AND		PD.USE_YN = 'T'
									GROUP BY PD.NO_EMP
									)	CC
						ON	AA.NO_EMP = CC.NO_EMP
					LEFT OUTER JOIN	(--손보 건수/월P/K성적
									SELECT	PD.NO_EMP
									,		COUNT(PD.NO_EMP)				AS FIR_CNT
									,		ISNULL(SUM(PD.MON_PREMIUM), 0)	AS MON_PREMIUM
									,		ISNULL(SUM(PD.K_PREMIUM), 0)	AS K_PREMIUM
									FROM	FAV5_PREMIUM_EACHDATA_RESULT	PD
									WHERE	PD.ACCYYMM = @업적년월
									AND		PD.ACCITEMCODE = 'F0101'
									AND		PD.YN_TARGET = 'T'
									AND		LEFT(PD.ISRCORPCD, 4) = 'ISR2'
									GROUP BY PD.NO_EMP
									)	DD
						ON	AA.NO_EMP = DD.NO_EMP
					LEFT OUTER JOIN	(--손보 성과지급율, 성과수수료
									SELECT	PD.NO_EMP
									,		ISNULL(MAX(PD.PAY_RATE), 0)		AS PAY_RATE
									,		ISNULL(SUM(PD.PAY_AMOUNT), 0)	AS PAY_AMOUNT
									FROM	FAV5_PREMIUM_ACCITEM_RESULT		PD
									WHERE	PD.ACCYYMM = @업적년월
									AND		PD.ACCITEMCODE = 'F0202'
									AND		PD.USE_YN = 'T'
									GROUP BY PD.NO_EMP
									)	EE
						ON	AA.NO_EMP = EE.NO_EMP
					LEFT OUTER JOIN	(--화재/일반 건수/수수료
									SELECT	PD.NO_EMP
									,		COUNT(PD.NO_EMP)					AS GNR_CNT
									,		ISNULL(SUM(PD.PAY_CHARGE), 0)		AS PAY_CHARGE
									FROM	FAV5_PREMIUM_EACHDATA_RESULT	PD
									WHERE	PD.ACCYYMM = @업적년월
									AND		PD.ACCITEMCODE = 'F0301'
									AND		PD.YN_TARGET = 'T'
									GROUP BY PD.NO_EMP
									)	FF
						ON	AA.NO_EMP = FF.NO_EMP
					LEFT OUTER JOIN	(--자동차 건수/비례수수료
									SELECT	PD.NO_EMP
									,		COUNT(PD.NO_EMP)				AS CAR_CNT
									,		ISNULL(SUM(PD.PAY_CHARGE), 0)	AS PAY_CHARGE
									FROM	FAV5_PREMIUM_EACHDATA_RESULT		PD
									WHERE	PD.ACCYYMM = @업적년월
									AND		PD.ACCITEMCODE = 'F0401'
									AND		PD.YN_TARGET = 'T'
									GROUP BY PD.NO_EMP
									)	GG
						ON	AA.NO_EMP = GG.NO_EMP
					LEFT OUTER JOIN	(--자동차 건수/성과수수료
									SELECT	PD.NO_EMP
									,		COUNT(PD.NO_EMP)				AS CAR_CNT
									,		ISNULL(SUM(PD.PAY_CHARGE), 0)	AS PAY_CHARGE
									FROM	FAV5_PREMIUM_EACHDATA_RESULT		PD
									WHERE	PD.ACCYYMM = @업적년월
									AND		PD.ACCITEMCODE = 'F0402'
									AND		PD.YN_TARGET = 'T'
									GROUP BY PD.NO_EMP
									)	G2
						ON	AA.NO_EMP = G2.NO_EMP
					LEFT OUTER JOIN	(--자동차 건수/수수료
									SELECT	PD.NO_EMP
									,		COUNT(DISTINCT PD.CONTACTNO)	AS CAR_CNT
									,		ISNULL(SUM(PD.PAY_CHARGE), 0)	AS PAY_CHARGE
									FROM	FAV5_PREMIUM_EACHDATA_RESULT		PD
									WHERE	PD.ACCYYMM = @업적년월
									AND		PD.ACCITEMCODE = 'F0403'
									AND		PD.YN_TARGET = 'T'
									GROUP BY PD.NO_EMP
									)	G3
						ON	AA.NO_EMP = G3.NO_EMP
					LEFT OUTER JOIN	(--모집수수료
									SELECT	PD.NO_EMP
									,		ISNULL(SUM(PD.PAY_AMOUNT), 0)	AS PAY_AMOUNT
									FROM	FAV5_PREMIUM_ACCITEM_RESULT		PD
									WHERE	PD.ACCYYMM = @업적년월
									AND		PD.ACCITEMCODE = 'F0101'
									AND		PD.USE_YN = 'T'
									GROUP BY PD.NO_EMP
									)	HH
						ON	AA.NO_EMP = HH.NO_EMP
					LEFT OUTER JOIN	(--성과수수료(건별)
									SELECT	PD.NO_EMP
									,		ISNULL(SUM(PD.PAY_AMOUNT), 0)	AS PAY_AMOUNT
									FROM	FAV5_PREMIUM_ACCITEM_RESULT		PD
									WHERE	PD.ACCYYMM = @업적년월
									AND		PD.ACCITEMCODE = 'F0104'
									AND		PD.USE_YN = 'T'
									GROUP BY PD.NO_EMP
									)	H1
						ON	AA.NO_EMP = H1.NO_EMP
					LEFT OUTER JOIN	(--선지급수수료(건별)
									SELECT	PD.NO_EMP
									,		ISNULL(SUM(PD.PAY_AMOUNT), 0)	AS PAY_AMOUNT
									FROM	FAV5_PREMIUM_ACCITEM_RESULT		PD
									WHERE	PD.ACCYYMM = @업적년월
									AND		PD.ACCITEMCODE = 'F0105'
									AND		PD.USE_YN = 'T'
									GROUP BY PD.NO_EMP
									)	H2
						ON	AA.NO_EMP = H2.NO_EMP
					LEFT OUTER JOIN	(--계약관리수수료
									SELECT	PD.NO_EMP
									,		ISNULL(SUM(PD.PAY_AMOUNT), 0)	AS PAY_AMOUNT
									FROM	FAV5_PREMIUM_ACCITEM_RESULT		PD
									WHERE	PD.ACCYYMM = @업적년월
									AND		PD.ACCITEMCODE IN ('F0102','F0103')
									AND		PD.USE_YN = 'T'
									GROUP BY PD.NO_EMP
									)	II
						ON	AA.NO_EMP = II.NO_EMP
					LEFT OUTER JOIN	(--환수 모집계약관리/생보성과/손보성과/화재/일반
									SELECT	PD.NO_EMP
									,		SUM(CASE PD.ACCITEMCODE WHEN 'F3001' THEN PD.PAY_AMOUNT	ELSE 0 END) AS F3001_AMT
									,		SUM(CASE PD.ACCITEMCODE WHEN 'F3003' THEN PD.PAY_AMOUNT	ELSE 0 END) AS F3003_AMT
									,		SUM(CASE PD.ACCITEMCODE WHEN 'F3004' THEN PD.PAY_AMOUNT	ELSE 0 END) AS F3004_AMT
									,		SUM(CASE PD.ACCITEMCODE WHEN 'F3005' THEN PD.PAY_AMOUNT	ELSE 0 END) AS F3005_AMT
									,		SUM(CASE PD.ACCITEMCODE WHEN 'F3006' THEN PD.PAY_AMOUNT	ELSE 0 END) AS F3006_AMT
									,		SUM(CASE PD.ACCITEMCODE WHEN 'F3007' THEN PD.PAY_AMOUNT	ELSE 0 END) AS F3007_AMT
							
									,		SUM(CASE PD.ACCITEMCODE WHEN 'F3008' THEN PD.PAY_AMOUNT	ELSE 0 END) AS F3008_AMT
									,		SUM(CASE PD.ACCITEMCODE WHEN 'F3009' THEN PD.PAY_AMOUNT	ELSE 0 END) AS F3009_AMT
							
									,		SUM(CASE PD.ACCITEMCODE WHEN 'F3010' THEN PD.PAY_AMOUNT	ELSE 0 END) AS F3010_AMT
									,		SUM(CASE PD.ACCITEMCODE WHEN 'F3011' THEN PD.PAY_AMOUNT	ELSE 0 END) AS F3011_AMT
									,		SUM(CASE PD.ACCITEMCODE WHEN 'F3012' THEN PD.PAY_AMOUNT	ELSE 0 END) AS F3012_AMT
							
									,		SUM(CASE PD.ACCITEMCODE WHEN 'F3013' THEN PD.PAY_AMOUNT	ELSE 0 END) AS F3013_AMT
									,		SUM(CASE PD.ACCITEMCODE WHEN 'F3014' THEN PD.PAY_AMOUNT	ELSE 0 END) AS F3014_AMT
							
									,		SUM(CASE PD.ACCITEMCODE WHEN 'F3015' THEN PD.PAY_AMOUNT	ELSE 0 END) AS F3015_AMT
									,		SUM(CASE PD.ACCITEMCODE WHEN 'F3016' THEN PD.PAY_AMOUNT	ELSE 0 END) AS F3016_AMT
							
									FROM	FAV5_PREMIUM_ACCITEM_RESULT		PD
									WHERE	PD.ACCYYMM = @업적년월
									AND		PD.ACCITEMCODE IN ('F3001','F3002','F3003','F3004','F3005','F3006','F3007','F3008','F3009','F3010','F3011','F3012','F3013','F3014','F3015','F3016')
									AND		PD.USE_YN = 'T'
									GROUP BY PD.NO_EMP
									)	JJ
						ON	AA.NO_EMP = JJ.NO_EMP
					LEFT OUTER JOIN	(--추가 사용자정의 수수료
									SELECT	PD.NO_EMP
									,		SUM(CASE PD.TAX_YN WHEN 'T' THEN PD.PAY_AMOUNT	ELSE 0 END) AS TAX_AMT
									,		SUM(CASE PD.TAX_YN WHEN 'F' THEN PD.PAY_AMOUNT	ELSE 0 END) AS NAX_AMT
									FROM	FAV5_PREMIUM_ACCITEM_RESULT		PD
									WHERE	PD.ACCYYMM = @업적년월
									AND		LEFT(ACCITEMCODE, 3) IN ('F98','F99')
									AND		DDT_YN = 'F'
									GROUP BY PD.NO_EMP
									)	KK
						ON	AA.NO_EMP = KK.NO_EMP
					LEFT OUTER JOIN	(--공제
									SELECT	PD.NO_EMP
									,		SUM(CASE PD.TAX_YN WHEN 'T' THEN PD.PAY_AMOUNT	ELSE 0 END) AS TAX_AMT
									,		SUM(CASE PD.TAX_YN WHEN 'F' THEN PD.PAY_AMOUNT	ELSE 0 END) AS NAX_AMT
									FROM	FAV5_PREMIUM_ACCITEM_RESULT		PD
									WHERE	PD.ACCYYMM = @업적년월
									AND		LEFT(ACCITEMCODE, 3) = 'F99'
									AND		DDT_YN = 'T'
									GROUP BY PD.NO_EMP
									)	LL
						ON	AA.NO_EMP = LL.NO_EMP
					--INNER JOIN		(--총액
					--2014.01.10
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
						ON	AA.NO_EMP = MM.NO_EMP
					LEFT OUTER JOIN	(
									SELECT	PD.NO_EMP
									,		MAX(PD.YN_APPROVE)			AS YN_APPROVE
									FROM	FAV5_ACCOUNT_APPROVE		PD
									WHERE	PD.ACCYYMM = @업적년월
									GROUP BY PD.NO_EMP
									)	NN
						ON	AA.NO_EMP = NN.NO_EMP
					LEFT OUTER JOIN	(--생손보 계약관리건수
									SELECT	PD.NO_EMP
									,		COUNT(PD.NO_EMP)				AS LF_CNT
									FROM	FAV5_PREMIUM_EACHDATA_RESULT	PD
									WHERE	PD.ACCYYMM = @업적년월
									AND		PD.ACCITEMCODE IN ('F0102','F0103')
									AND		PD.YN_TARGET = 'T'
									GROUP BY PD.NO_EMP
									)	PP
						ON	AA.NO_EMP = PP.NO_EMP
					LEFT OUTER JOIN	(--분기환산우수 수수료
									SELECT	PD.NO_EMP
									,		ISNULL(MAX(PD.PAY_RATE), 0)		AS PAY_RATE
									,		ISNULL(SUM(PD.PAY_AMOUNT), 0)	AS PAY_AMOUNT
									FROM	FAV5_PREMIUM_ACCITEM_RESULT		PD
									WHERE	PD.ACCYYMM = @업적년월
									AND		PD.ACCITEMCODE = 'F0203'
									AND		PD.USE_YN = 'T'
									GROUP BY PD.NO_EMP
									)	QQ
						ON	AA.NO_EMP = QQ.NO_EMP
					LEFT OUTER JOIN	(--(생손보)성과수수료
									SELECT	PD.NO_EMP
									,		ISNULL(MAX(PD.PAY_RATE), 0)		AS PAY_RATE
									,		ISNULL(SUM(PD.PAY_AMOUNT), 0)	AS PAY_AMOUNT
									FROM	FAV5_PREMIUM_ACCITEM_RESULT		PD
									WHERE	PD.ACCYYMM = @업적년월
									AND		PD.ACCITEMCODE = 'F0204'
									AND		PD.USE_YN = 'T'
									GROUP BY PD.NO_EMP
									)	RR
						ON	AA.NO_EMP = RR.NO_EMP
					LEFT OUTER JOIN	(--(생손보)팀장 OVER RIDE 지급율, 수수료
									SELECT	PD.NO_EMP
									,		ISNULL(MAX(PD.PAY_RATE), 0)		AS PAY_RATE
									,		ISNULL(SUM(PD.PAY_AMOUNT), 0)	AS PAY_AMOUNT
									FROM	FAV5_PREMIUM_ACCITEM_RESULT		PD
									WHERE	PD.ACCYYMM = @업적년월
									AND		PD.ACCITEMCODE = 'F0205'
									AND		PD.USE_YN = 'T'
									GROUP BY PD.NO_EMP
									)	SS
						ON	AA.NO_EMP = SS.NO_EMP
					LEFT OUTER JOIN	(--(생보)팀장 OVER RIDE 지급율, 수수료
									SELECT	PD.NO_EMP
									,		ISNULL(MAX(PD.PAY_RATE), 0)		AS PAY_RATE
									,		ISNULL(SUM(PD.PAY_AMOUNT), 0)	AS PAY_AMOUNT
									FROM	FAV5_PREMIUM_ACCITEM_RESULT		PD
									WHERE	PD.ACCYYMM = @업적년월
									AND		PD.ACCITEMCODE = 'F0206'
									AND		PD.USE_YN = 'T'
									GROUP BY PD.NO_EMP
									)	S2
						ON	AA.NO_EMP = S2.NO_EMP
					LEFT OUTER JOIN	(--(손보)팀장 OVER RIDE 지급율, 수수료
									SELECT	PD.NO_EMP
									,		ISNULL(MAX(PD.PAY_RATE), 0)		AS PAY_RATE
									,		ISNULL(SUM(PD.PAY_AMOUNT), 0)	AS PAY_AMOUNT
									FROM	FAV5_PREMIUM_ACCITEM_RESULT		PD
									WHERE	PD.ACCYYMM = @업적년월
									AND		PD.ACCITEMCODE = 'F0207'
									AND		PD.USE_YN = 'T'
									GROUP BY PD.NO_EMP
									)	S3
						ON	AA.NO_EMP = S3.NO_EMP
					LEFT OUTER JOIN	(--표준FP수수료
									SELECT	PD.NO_EMP
									,		ISNULL(MAX(PD.PAY_RATE), 0)		AS PAY_RATE
									,		ISNULL(SUM(PD.PAY_AMOUNT), 0)	AS PAY_AMOUNT
									FROM	FAV5_PREMIUM_ACCITEM_RESULT		PD
									WHERE	PD.ACCYYMM = @업적년월
									AND		PD.ACCITEMCODE = 'F0208'
									AND		PD.USE_YN = 'T'
									GROUP BY PD.NO_EMP
									)	S4
						ON	AA.NO_EMP = S4.NO_EMP
					LEFT OUTER JOIN	(--신인정착지원 지급율, 수수료
									SELECT	PD.NO_EMP
									,		ISNULL(MAX(PD.PAY_RATE), 0)		AS PAY_RATE
									,		ISNULL(SUM(PD.PAY_AMOUNT), 0)	AS PAY_AMOUNT
									FROM	FAV5_PREMIUM_ACCITEM_RESULT		PD
									WHERE	PD.ACCYYMM = @업적년월
									AND		PD.ACCITEMCODE = 'F4001'
									AND		PD.USE_YN = 'T'
									GROUP BY PD.NO_EMP
									)	TT
						ON	AA.NO_EMP = TT.NO_EMP
					LEFT OUTER JOIN	(--도입 지급율, 수수료
									SELECT	PD.NO_EMP
									,		ISNULL(MAX(PD.PAY_RATE), 0)		AS PAY_RATE
									,		ISNULL(SUM(PD.PAY_AMOUNT), 0)	AS PAY_AMOUNT
									FROM	FAV5_PREMIUM_ACCITEM_RESULT		PD
									WHERE	PD.ACCYYMM = @업적년월
									AND		PD.ACCITEMCODE = 'F4002'
									AND		PD.USE_YN = 'T'
									GROUP BY PD.NO_EMP
									)	UU
						ON	AA.NO_EMP = UU.NO_EMP
					LEFT OUTER JOIN	(--입보
									SELECT	사원코드						AS NO_EMP
									,		SUM(가입금액)					AS ADMISSION_FEE
									FROM	사원_FP입보관리
									WHERE	심사상태 = 'S02'
									AND		ISNULL(보험종료일, '') <> ''
									--AND		LEFT(INSUR_END, 6) >= @업적년월
									AND		@업적년월 BETWEEN LEFT(보험시작일, 6) AND LEFT(보험종료일, 6)
									GROUP BY 사원코드
									)	IB
						ON	AA.NO_EMP = IB.NO_EMP
					LEFT OUTER JOIN (
									SELECT	NO_EMP
									FROM	FAV5_ACCOUNT_HOLDING
									WHERE	ACCYYMM = @업적년월
									AND		CD_APPROVE = 'T'
									)	HD
						ON	AA.NO_EMP = HD.NO_EMP

			UNION ALL

			--FP수수료 송금액 및 원천세 신고/ 입보 인별 리스트
			SELECT  SP.ACCYYMM
			,		SP.NO_EMP
			,		SP.NM_KORNAME
			,		SP.NO_RES
			---------------------------------------------------
			,		''					AS DIVTARGETYN
			--생보
			,		0					AS LIF_CNT
			,		0					AS LIF_MON_PREMIUM
			,		0					AS LIF_K_PREMIUM
			,		0					AS LIF_PAY_RATE
			--손보
			,		0					AS FIR_CNT
			,		0					AS FIR_MON_PREMIUM
			,		0					AS FIR_K_PREMIUM
			,		0					AS FIR_PAY_RATE
			--건수합계
			,		0					AS LF_CNT
			--화재/일반/자동차 건수
			,		0					AS GNR_CNT
			,		0					AS CAR_CNT
			--성과수수료
			,		0					AS LIF_OVERRIDE		--생보성과
			,		0					AS FIR_OVERRIDE		--손보성과
			,		0					AS ADD_OVERRIDE		--추가성과수수료	ISNULL(VV.ADD_AMOUNT, 0)
	
			,		0					AS PAY_F0203		--분기환산우수
			,		0					AS PAY_F0204		--생손보성과
			,		0					AS PAY_F0205		--(생손보)팀장 + (생보)팀장 + (손보)팀장 OVERRIDE
			,		0					AS PAY_F0208		--표준FP수수료
			,		0					AS PAY_F4001		--신인정착지원수수료
			,		0					AS PAY_F4002		--도입수수료

			,		0					AS PAY_F0101
			,		0					AS PAY_F0102
			,		0					AS PAY_F0104
			,		0					AS PAY_F0105
			,		0					AS PAY_F0301
			,		0					AS PAY_F0401
			,		0					AS PAY_F0402
			,		0					AS PAY_F0403
			--모집/(생)성과/(손)성과/화재/일반 환수/
			,		0					AS RETURN_F3001
			,		0					AS RETURN_F3003
			,		0					AS RETURN_F3004
			,		0					AS RETURN_F3005
			,		0					AS RETURN_F3006
			,		0					AS RETURN_F3007
			--성과환수/선지급환수
			,		0					AS RETURN_F3008
			,		0					AS RETURN_F3009
			--팀장OR환수
			,		0					AS RETURN_F3010
			,		0					AS RETURN_F3011
			,		0					AS RETURN_F3012
			--자동차 환수(비례, 성과)
			,		0					AS RETURN_F3013
			,		0					AS RETURN_F3014
			--표준FP환수, 자동차환수
			,		0					AS RETURN_F3015
			,		0					AS RETURN_F3016
	
			,		0					AS RETURN_SUM
		
			--추가수수료 과세/비과세
			,		0					AS ADD_TAX_AMT
			,		0					AS ADD_NAX_AMT
			--공제 과세/비과세
			,		0					AS MIS_TAX_AMT
			,		0					AS MIS_NAX_AMT
			--총계
			,		0					AS PAY_TOTAL
			,		0					AS ADD_TOTAL
			,		0					AS ASSESSMENT
			,		0					AS TAX_AMOUNT
			,		0					AS FREE_TOTAL
			,		0					AS FORWARD_AMOUNT
			,		0					AS REALPAY_AMOUNT
			--입금계좌
			,		''					AS ACCOUNTNUM
			,		''					AS BANKNM
			,		''					AS DEPOSITOR

			,		''					AS YN_APPROVE

			,		''					AS YN_IPBO
			,		0					AS ADMISSION_FEE
			
			,		''					AS YN_CLOSE
			,		''					AS YN_HOLD

			,		''					AS YN_SENDCLOSE

			,		SP.ACC_AMOUNT
			,		SP.ACC_TAX
			,		SP.ADD_NOTAX
			,		SP.SND_AMOUNT

			--,		SP.ADD_AMOUNT
			--,		SP.ADD_TAX
			--2015.07.28 이승열
			,		SP.ADD_AMOUNT
				+	SP.GOD_AMOUNT
				+	SP.BRGOD_AMOUNT		AS ADD_AMOUNT
			,		SP.ADD_TAX
				+	SP.GOD_TAX
				+	SP.BRGOD_TAX		AS ADD_TAX


			,		SP.ACC_AMOUNT
				+	SP.ADD_AMOUNT		AS SND_TOTAL

			FROM	FAV5_PREMIUM_SECOND_PAY			SP

			WHERE	SP.ACCYYMM = @업적년월
			)	AA

			LEFT OUTER JOIN 사원마스터		HU	ON	AA.NO_EMP = HU.사원코드
			INNER JOIN	F_ORG_TopDown_현시점(@점포코드)	CD	ON	HU.점포코드 = CD.점포코드
			LEFT OUTER JOIN SY_HRCODE		S1	ON	S1.CL_CODE = 'IS10' AND HU.직책코드 = S1.CD_CODE

	WHERE	 HU.사원코드 LIKE @사원코드 +'%'
	
	GROUP BY AA.ACCYYMM, CD.단축본부명, CD.지사명, CD.지점명, HU.사원코드, CD.순서3
	
	ORDER BY CD.순서3

END

