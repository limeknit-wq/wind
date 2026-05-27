-- =============================================
-- Author:		S.H.J
-- Create date: 2016.10.26
-- Description:	다건(자동차,장기)
-- 자동차 추가작업 필요..
-- EXEC P_LongShortManySalesReport_다건_자동차장기 '0000000001','20161001','20161031'
-- =============================================
/*****************************************************************************************

-- KTAMS..EXEC USP_LongShortManySalesReport_Sel01 '','',''   ,'20140701','20140725'

*  2012.12.03	OH.J.S
*
*  점포별 위험계약현황(접수기준) 
*   01. 고액계약						: 생명보험 : 연금저축성 50만원이상/종신보장성 30만원이상
										: 손해보험 : 보장성 20만원이상
*	10. 동일모집인다건계약				: 모집인코드 기준으로 생손보 관계없이 15건 이상건
*****************************************************************************************/
CREATE PROCEDURE [dbo].[P_LongShortManySalesReport_다건_자동차장기_back]
@점포코드		AS NVARCHAR(10)
, @시작일자		AS NVARCHAR(8)
, @종료일자		AS NVARCHAR(8)

	
AS
BEGIN
	 
	SET NOCOUNT ON;

	/***********************************************************************************************************************************************************************************
	 1. 신계약 접수/정산 기본자료
	***********************************************************************************************************************************************************************************/
	
	SELECT	OC.모집사원코드
	,		NR.보험사코드
	,		NR.증권번호

	,		NR.원보험료
	,		NR.월납P
	,		NR.환산P_1차년도 --CONVERTP
	
	INTO	#TEMP_장기

	FROM	계약_장기신계약업로드 NR--IS_NEWRECEIPTION_DATA				NR	--WITH(INDEX=IX_IS_NEWRECEIPTION_DATA2)
			LEFT OUTER JOIN 계약마스터	OC	ON	NR.보험사코드 = OC.보험사코드 AND NR.증권번호 = OC.증권번호

			--INNER JOIN		(--다건
			--				SELECT	OC.ORIGINEMPNO
			--				,		COUNT(DISTINCT NR.CONTACTNO)	AS CONTRACT_CNT
			--				,		SUM(NR.MONNAPAMT)				AS MONNAPAMT
			--				FROM	IS_NEWRECEIPTION_DATA				NR
			--						LEFT OUTER JOIN IS_ORIGINCONTACT	OC	ON	NR.ISRCORPCD = OC.ISRCORPCD AND NR.CONTACTNO = OC.CONTACTNO
			--				WHERE	1=1
			--				AND		OC.PAIDMETHOD = '월납'
			--				AND		OC.CONTACTDT BETWEEN @CONTACTDT_S AND @CONTACTDT_E
			--				GROUP BY OC.ORIGINEMPNO
			--				HAVING	COUNT(DISTINCT NR.CONTACTNO) >= 10
			--				OR		SUM(NR.MONNAPAMT) >= 3000000
			--				)	MC	ON OC.ORIGINEMPNO = MC.ORIGINEMPNO
			--2014.10.06	서기열 차장
			--모집인 기준
			INNER JOIN		(--다건
							SELECT	OC.모집사원코드
							,		COUNT(DISTINCT NR.증권번호)	AS CONTRACT_CNT
							,		SUM(NR.월납P)				AS MONNAPAMT
							FROM	계약_장기신계약업로드				NR
									LEFT OUTER JOIN 계약마스터	OC	ON	NR.보험사코드 = OC.보험사코드 AND NR.증권번호 = OC.증권번호
							WHERE	OC.납입주기 = '월납'
							AND		OC.계약일자 BETWEEN @시작일자 AND @종료일자
							AND		NR.접수상태 = '접수'
							GROUP BY OC.모집사원코드
							HAVING	COUNT(DISTINCT NR.증권번호) >= 10
							OR		SUM(NR.월납P) >= 3000000
							)	MC	ON OC.모집사원코드 = MC.모집사원코드

	WHERE	NR.계약일자 BETWEEN @시작일자 AND @종료일자
	AND		NR.접수상태 = '접수'
	
	/***********************************************************************************************************************************************************************************
	 2. 자동차 기본자료 -- 자동차 추가작업 필요..
	***********************************************************************************************************************************************************************************/
	/*
	--신계약 접수/정산
	SELECT	CR.NO_EMP			
	,		CR.CAR_NO			
								
	,		CR.INSURANCEFEE		

	INTO #TEMP_자동차

	FROM	(
			SELECT	HU.NO_EMP
			,		MB.TAMS_CODE
			,		GY.MEBR_CODE
			,		GY.CAR_NO
			,		REPLACE(GY.START_DAY, '-', '')	AS START_DAY
			,		REPLACE(GY.END_DAY, '-', '')	AS END_DAY
			,		REPLACE(GY.GEYAK_DATE, '-', '')	AS GEYAK_DATE
			,		KP.[MONEY]						AS INSURANCEFEE
			,		KP.[MONEY]						AS CONVERTP
			,		GY.INSCOMPANY
			,		S1.NM_CODE						AS ISRCORPCD
														
			FROM	KCAR.DBO.KCAR_PAY					KP
					LEFT OUTER JOIN KCAR.DBO.KCAR_GEYAK	GY	ON	KP.GUID = GY.UID
					LEFT OUTER JOIN KCAR.DBO.KCAR_MB		MB	ON	GY.MEBR_CODE = MB.MEBR_CODE
					LEFT OUTER JOIN SY_SYSUSER					SU	ON	MB.TAMS_CODE = SU.ID_USER
					LEFT OUTER JOIN HU_PERSON					HU	ON	SU.NO_EMP = HU.NO_EMP
					LEFT OUTER JOIN SY_HRCODE					S1	ON	S1.CL_CODE = 'IS90' AND GY.INSCOMPANY = S1.CD_CODE
											
			WHERE	1=1
			AND		KP.DEL_YN	= 'N'
			AND		GY.GEYAK_DATE BETWEEN @CONTACTDT_S AND @CONTACTDT_E
			AND		ISNULL(MB.TAMS_CODE, '') <> ''
			--2014.07.07
			AND		KP.GUBUN = '신규'

			GROUP BY	GY.MEBR_CODE
			--,			GY.P_JUMIN
			,			GY.CAR_NO
			,			REPLACE(GY.START_DAY, '-', '')
			,			REPLACE(GY.END_DAY, '-', '')
			,			REPLACE(GY.GEYAK_DATE, '-', '')
			,			KP.MONEY
			,			GY.INSCOMPANY
			,			MB.TAMS_CODE
			,			HU.CD_DEPT
			,			HU.BR_TEAMCODE
			,			HU.NO_EMP
			,			S1.NM_CODE
			)	CR
			INNER JOIN	(
						SELECT	HU.NO_EMP
						FROM	KCAR.DBO.KCAR_PAY					KP
								LEFT OUTER JOIN KCAR.DBO.KCAR_GEYAK	GY	ON	KP.GUID = GY.UID
								LEFT OUTER JOIN KCAR.DBO.KCAR_MB		MB	ON	GY.MEBR_CODE = MB.MEBR_CODE
								LEFT OUTER JOIN SY_SYSUSER					SU	ON	MB.TAMS_CODE = SU.ID_USER
								LEFT OUTER JOIN HU_PERSON					HU	ON	SU.NO_EMP = HU.NO_EMP
						WHERE	1=1
						AND		KP.DEL_YN	= 'N'
						AND		REPLACE(GY.GEYAK_DATE, '-', '') BETWEEN @CONTACTDT_S AND @CONTACTDT_E
						AND		ISNULL(MB.TAMS_CODE, '') <> ''
						--2014.07.07
						AND		KP.GUBUN = '신규'

						GROUP BY	HU.NO_EMP
						HAVING COUNT(DISTINCT GY.CAR_NO) >= 30
						OR		SUM(KP.[MONEY]) >= 30000000
						)	MC	ON CR.NO_EMP = MC.NO_EMP
	WHERE	1=1
	*/

	/***********************************************************************************************************************************************************************************
	 3. 최종결과
	***********************************************************************************************************************************************************************************/

	SELECT	본부				=	CD.본부명
	,		지사				=	CD.지사명
	,		지점				=	CD.지점명
	,		사원코드			=	RD.NO_EMP
	,		사원명				=	HU.사원명
	,		직책				=	S1.NM_CODE
	,		특별위촉여부		=	CASE WHEN MAX(ISNULL(HD.특별위촉여부, 'F')) = 'T' THEN '예' ELSE '아니오' END

	,		자동차_건수			=	SUM(RD.LF_CAR_CNT)
	,		자동차_보험료		=	SUM(RD.LF_CAR_FEE)

	,		생손_건수			=	SUM(RD.LF_ISR_CNT)
	,		생손_보험료			=	SUM(RD.LF_ISR_FEE)
	,		생손_월납P			=	SUM(RD.LF_ISR_MON)
	,		생손_환산성적		=	SUM(RD.LF_ISR_CVT)

	,		생보_건수			=	SUM(RD.LI_ISR_CNT)
	,		생보_보험료			=	SUM(RD.LI_ISR_FEE)
	,		생보_월납P			=	SUM(RD.LI_ISR_MON)
	,		생보_환산성적		=	SUM(RD.LI_ISR_CVT)

	,		손보_건수			=	SUM(RD.FI_ISR_CNT)
	,		손보_보험료			=	SUM(RD.FI_ISR_FEE)
	,		손보_월납P			=	SUM(RD.FI_ISR_MON)
	,		손보_환산성적		=	SUM(RD.FI_ISR_CVT)

	FROM	(
			SELECT	NO_EMP			=	LR.모집사원코드			 
																	 
			,		LF_CAR_CNT		=	0							 
			,		LF_CAR_FEE		=	0
																	
			,		LF_ISR_CNT		=	COUNT(LR.증권번호)			
			,		LF_ISR_FEE		=	SUM(LR.원보험료)				 --CONVERTP
			,		LF_ISR_MON		=	SUM(LR.월납P)
			,		LF_ISR_CVT		=	SUM(LR.환산P_1차년도)

			,		LI_ISR_CNT		=	SUM(CASE WHEN LEFT(LR.보험사코드, 4) = 'ISR1' THEN 1 ELSE 0 END)
			,		LI_ISR_FEE		=	SUM(CASE WHEN LEFT(LR.보험사코드, 4) = 'ISR1' THEN 원보험료 ELSE 0 END)
			,		LI_ISR_MON		=	SUM(CASE WHEN LEFT(LR.보험사코드, 4) = 'ISR1' THEN 월납P ELSE 0 END)
			,		LI_ISR_CVT		=	SUM(CASE WHEN LEFT(LR.보험사코드, 4) = 'ISR1' THEN 환산P_1차년도 ELSE 0 END)

			,		FI_ISR_CNT		=	SUM(CASE WHEN LEFT(LR.보험사코드, 4) = 'ISR2' THEN 1 ELSE 0 END)
			,		FI_ISR_FEE		=	SUM(CASE WHEN LEFT(LR.보험사코드, 4) = 'ISR2' THEN 원보험료 ELSE 0 END)
			,		FI_ISR_MON		=	SUM(CASE WHEN LEFT(LR.보험사코드, 4) = 'ISR2' THEN 월납P ELSE 0 END)
			,		FI_ISR_CVT		=	SUM(CASE WHEN LEFT(LR.보험사코드, 4) = 'ISR2' THEN 환산P_1차년도 ELSE 0 END)

			FROM	#TEMP_장기	LR
			GROUP BY LR.모집사원코드

			-- 자동차 추가작업 필요..
			/*UNION ALL		 		
			SELECT	NO_EMP			=	CR.NO_EMP

			,		LF_CAR_CNT		=	COUNT(CR.CAR_NO)
			,		LF_CAR_FEE		=	SUM(CR.CAR_FEE)

			,		LF_ISR_CNT		=	0
			,		LF_ISR_FEE		=	0
			,		LF_ISR_MON		=	0
			,		LF_ISR_CVT		=	0

			,		LI_ISR_CNT		=	0
			,		LI_ISR_FEE		=	0
			,		LI_ISR_MON		=	0
			,		LI_ISR_CVT		=	0

			,		FI_ISR_CNT		=	0
			,		FI_ISR_FEE		=	0
			,		FI_ISR_MON		=	0
			,		FI_ISR_CVT		=	0

			FROM	#TEMP_자동차	CR
			GROUP BY CR.NO_EMP*/
			)							RD

			LEFT OUTER JOIN 사원마스터	HU	ON	RD.NO_EMP = HU.사원코드
			LEFT OUTER JOIN 사원_상세1	HD	ON	HU.사원코드 = HD.사원코드
			INNER JOIN F_ORG_TopDown_현시점(@점포코드) CD ON HU.지점 = CD.점포코드

			LEFT OUTER JOIN SY_HRCODE	S1	ON	S1.CL_CODE = 'IS10' AND HU.직책코드 = S1.CD_CODE
			
	GROUP BY CD.본부명, CD.지점명, CD.지사명, RD.NO_EMP, HU.사원명, S1.NM_CODE,CD.순서3

	ORDER BY CD.순서3
	;

END

