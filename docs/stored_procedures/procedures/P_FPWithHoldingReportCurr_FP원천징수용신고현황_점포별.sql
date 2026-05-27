-- =============================================
-- Author:		S.H.J
-- Create date: 2016.08.11
-- Description:	FP원천징수용 신고 현황 _점포별 조회

-- EXEC P_FPWithHoldingReportCurr_FP원천징수용신고현황_점포별 '0000000001','201701','201701' 
-- =============================================
CREATE PROCEDURE [dbo].[P_FPWithHoldingReportCurr_FP원천징수용신고현황_점포별]
@점포코드		AS NVARCHAR(10)
, @시작년월		AS NVARCHAR(6)
, @종료년월		AS NVARCHAR(6)


AS
BEGIN
	
	SET NOCOUNT ON;

	CREATE TABLE #TEMP_자료(
	CD_DEPT			NVARCHAR(10) NULL,
	
	TOTAL_CNT		NUMERIC(18,0) DEFAULT 0,
	MNG_CNT			NUMERIC(18,0) DEFAULT 0,
	J_CNT		NUMERIC(18,0) DEFAULT 0,
	M_CNT			NUMERIC(18,0) DEFAULT 0,

	SS_CD_DEPT		NVARCHAR(10) NULL,
	SS_TOTAL_CNT	NUMERIC(18,0) DEFAULT 0,
	SS_MNG_CNT		NUMERIC(18,0) DEFAULT 0,
	SS_J_CNT	NUMERIC(18,0) DEFAULT 0,
	SS_M_CNT		NUMERIC(18,0) DEFAULT 0,
	SS_ETC_CNT		NUMERIC(18,0) DEFAULT 0,
	SS_MNG_AMT		NUMERIC(18,0) DEFAULT 0,
	SS_J_AMT		NUMERIC(18,0) DEFAULT 0,
	SS_M_AMT		NUMERIC(18,0) DEFAULT 0,
	SS_ETC_AMT		NUMERIC(18,0) DEFAULT 0,
	SS_NOTI_AMT		NUMERIC(18,0) DEFAULT 0,

	EE_CD_DEPT		NVARCHAR(10) NULL,
	EE_ETC_CNT		NUMERIC(18,0) DEFAULT 0,
	EE_ETC_AMT		NUMERIC(18,0) DEFAULT 0,

	PP_CD_DEPT		NVARCHAR(10) NULL,
	PP_PAYTOTAL		NUMERIC(18,0) DEFAULT 0,

	)


	insert into #TEMP_자료
	select * FROM	(
			--재적인원
			SELECT	HU.지점											AS CD_DEPT
			--,		BR.점포명										AS NM_DEPT
			,		COUNT(DISTINCT HU.사원코드)						AS TOTAL_CNT
			,		SUM(
						CASE
						WHEN HU.직책코드 IN ('B00','B01','C00','C01','C02','E00','E01','E02')
						THEN 1
						ELSE 0
						END)								AS MNG_CNT
			,		SUM(
						CASE
						WHEN SR.사원코드 IS NOT NULL AND HU.직책코드 NOT IN ('B00','B01','C00','C01','C02','E00','E01','E02')
						THEN 1
						ELSE 0
						END)								AS J_CNT
			,		SUM(
						CASE
						WHEN SR.사원코드 IS NULL AND HU.직책코드 NOT IN ('B00','B01','C00','C01','C02','E00','E01','E02')
						THEN 1
						ELSE 0
						END)								AS M_CNT
			FROM	사원마스터	HU
					LEFT OUTER JOIN F_FP별협회최종등록말소조회('','','')	SR	ON	SR.살아있는생보 = '1' AND SR.살아있는손보 = '1' AND HU.사원코드 = SR.사원코드
					LEFT OUTER JOIN	점포마스터								BR	ON	HU.점포코드 = BR.점포코드
			WHERE	ISNULL(HU.퇴직여부, 'F') = 'F'
			AND		BR.사용여부 = 'T'
			AND		LEFT(BR.과거조직코드, 3) NOT IN ('A00','A90') -- SELECT * FROM 점포마스터 WHERE LEFT(과거조직코드, 3) NOT IN ('A00','A90')	같게 수정 하기
			GROUP BY HU.지점, BR.점포명
			)	JJ


			LEFT OUTER JOIN (--신고인원
							SELECT	WH.CD_COMPANY		AS CD_DEPT
							--,		''		AS NM_DEPT
							,		COUNT(DISTINCT WH.NO_RES)						AS TOTAL_CNT
							,		SUM(
										CASE
										WHEN HU.CD_JOBRES IN ('B00','B01','C00','C01','C02','E00','E01','E02')
										THEN 1
										ELSE 0
										END)								AS MNG_CNT
							,		SUM(
										CASE
										WHEN SR.사원코드 IS NOT NULL AND HU.CD_JOBRES NOT IN ('B00','B01','C00','C01','C02','E00','E01','E02')
										THEN 1
										ELSE 0
										END)								AS J_CNT
							,		SUM(
										CASE
										WHEN SR.사원코드 IS NULL AND HU.CD_JOBRES NOT IN ('B00','B01','C00','C01','C02','E00','E01','E02')
										THEN 1
										ELSE 0
										END)								AS M_CNT
							,		SUM(
										CASE
										WHEN SR.사원코드 IS NULL AND HU.CD_JOBRES IS NULL
										THEN 1
										ELSE 0
										END)								AS ETC_CNT
							
							,		SUM(
										CASE
										WHEN HU.CD_JOBRES IN ('B00','B01','C00','C01','C02','E00','E01','E02')
										THEN WH.TOTALAMT
										ELSE 0
										END)								AS MNG_AMT
							,		SUM(
										CASE WHEN SR.사원코드 IS NOT NULL AND HU.CD_JOBRES NOT IN ('B00','B01','C00','C01','C02','E00','E01','E02')
										THEN WH.TOTALAMT
										ELSE 0
										END)								AS J_AMT
							,		SUM(
										CASE
										WHEN SR.사원코드 IS NULL AND HU.CD_JOBRES NOT IN ('B00','B01','C00','C01','C02','E00','E01','E02')
										THEN WH.TOTALAMT
										ELSE 0
										END)								AS M_AMT
							,		SUM(
										CASE
										WHEN SR.사원코드 IS NULL AND HU.CD_JOBRES IS NULL
										THEN WH.TOTALAMT
										ELSE 0
										END)								AS ETC_AMT
										
							,		SUM(WH.TOTALAMT)						AS NOTI_AMT
						FROM	IS_WITHHOLDINGFILE	WH	--WITH(INDEX(idx_is_withholdingfile_accyymm_no_res))
									LEFT OUTER JOIN (
													
													SELECT  주민번호 AS NO_RES	--dbo.UFN_복호화함수(주민번호$$,2983601)		AS NO_RES
													,		MAX(사원코드)	AS NO_EMP
													,		MAX(직책코드)	AS CD_JOBRES
													FROM	사원마스터
													WHERE	isnull(주민번호,'')  NOT IN ('','0000000000000')
													AND		ISNULL(퇴직여부, 'F') = 'F'
													 --AND		dbo.UFN_복호화함수(주민번호$$,2983601) NOT IN ('','0000000000000')
													GROUP BY 주민번호 --dbo.UFN_복호화함수(주민번호$$,2983601)
													)								HU	ON	WH.NO_RES = HU.NO_RES
									LEFT OUTER JOIN F_FP별협회최종등록말소조회('','','')	SR	ON	SR.살아있는생보 = '1' AND SR.살아있는손보 = '1' AND HU.NO_EMP = SR.사원코드
									--LEFT OUTER JOIN 점포마스터						AC	ON	WH.CD_COMPANY = AC.점포코드
									
							WHERE	WH.ACCYYMM BETWEEN @시작년월 AND @종료년월
							--  and   HU.NO_RES IS NOT NULL
							GROUP BY WH.CD_COMPANY
							)	SS
				ON	JJ.CD_DEPT = SS.CD_DEPT


			LEFT OUTER JOIN (--신고인원(기타만) 소속이 없는 신고자
							SELECT	WH.CD_COMPANY	AS CD_DEPT
							,		SUM(
										CASE
										WHEN SR.사원코드 IS NULL AND HU.CD_JOBRES IS NULL
										THEN 1
										ELSE 0
										END)								AS ETC_CNT
							,		SUM(
										CASE
										WHEN SR.사원코드 IS NULL AND HU.CD_JOBRES IS NULL
										THEN WH.TOTALAMT
										ELSE 0
										END)								AS ETC_AMT
							FROM	IS_WITHHOLDINGFILE	WH	--WITH(INDEX(idx_is_withholdingfile_accyymm_no_res))
									LEFT OUTER JOIN (
													SELECT  주민번호 AS NO_RES	--dbo.UFN_복호화함수(주민번호$$,2983601)		AS NO_RES
													,		MAX(사원코드)	AS NO_EMP
													,		MAX(직책코드)	AS CD_JOBRES
													FROM	사원마스터
													WHERE	isnull(주민번호,'')  NOT IN ('','0000000000000')
													AND		ISNULL(퇴직여부, 'F') = 'F'
													 --AND		dbo.UFN_복호화함수(주민번호$$,2983601) NOT IN ('','0000000000000')
													GROUP BY 주민번호 --dbo.UFN_복호화함수(주민번호$$,2983601)
													)								HU	ON	WH.NO_RES = HU.NO_RES
									LEFT OUTER JOIN F_FP별협회최종등록말소조회('','','')	SR	ON	SR.살아있는생보 = '1' AND SR.살아있는손보 = '1' AND HU.NO_EMP = SR.사원코드
									
									--LEFT OUTER JOIN 점포마스터						AC	ON	WH.CD_COMPANY = AC.점포코드
								
							WHERE	WH.ACCYYMM BETWEEN @시작년월 AND @종료년월
							GROUP BY WH.CD_COMPANY
							)	EE
				ON	JJ.CD_DEPT = EE.CD_DEPT
			LEFT OUTER JOIN (
							SELECT	WH.CD_COMPANY AS CD_DEPT
							,		SUM(PAYTOTAL)	AS PAYTOTAL
							FROM	IS_INCOMETOTAL					WH (NOLOCK)
									--LEFT OUTER JOIN 점포마스터	AC	(NOLOCK) ON	WH.CD_COMPANY = AC.점포코드
								
							WHERE	WH.CD_COMPANY <> '0000000001'
							AND		WH.ACCYYMM BETWEEN @시작년월 AND @종료년월
							GROUP BY WH.CD_COMPANY
							) PP
				ON	JJ.CD_DEPT = PP.CD_DEPT


   

	-- 임시인덱스생성...
	CREATE NONCLUSTERED INDEX idx_tmp_01 on #TEMP_자료(CD_DEPT)  


		--신고자료
	SELECT	A.CD_DEPT
	,		CD.본부
	,		CD.본부명
	,		CD.지사					
	,		CD.지사명		
	,		CD.지점			
	,		CD.지점명					

	,		ISNULL(A.TOTAL_CNT, 0)		AS J_TCNT
	,		ISNULL(A.MNG_CNT, 0)		AS J_GCNT
	,		ISNULL(A.J_CNT, 0)			AS J_JCNT
	,		ISNULL(A.M_CNT, 0)			AS J_MCNT

	,		ISNULL(A.PP_PAYTOTAL, 0)	AS PAYT_AMT
	,		ISNULL(A.SS_NOTI_AMT, 0)	AS NOTI_AMT
	

	,		ISNULL(A.SS_MNG_CNT, 0)
		+	ISNULL(A.SS_J_CNT, 0)
		+	ISNULL(A.SS_M_CNT, 0)
		+	ISNULL(A.EE_ETC_CNT, 0)		AS S_TCNT
	,		ISNULL(A.SS_MNG_CNT, 0)		AS S_GCNT
	,		ISNULL(A.SS_J_CNT, 0)		AS S_JCNT
	,		ISNULL(A.SS_M_CNT, 0)		AS S_MCNT
	,		ISNULL(A.EE_ETC_CNT, 0)		AS S_ECNT
	

	,		ISNULL(A.SS_MNG_AMT, 0)
		+	ISNULL(A.SS_J_AMT, 0)
		+	ISNULL(A.SS_M_AMT, 0)
		+	ISNULL(A.EE_ETC_AMT, 0)		AS S_TAMT
	,		ISNULL(A.SS_MNG_AMT, 0)		AS S_GAMT
	,		ISNULL(A.SS_J_AMT, 0)		AS S_JAMT
	,		ISNULL(A.SS_M_AMT, 0)		AS S_MAMT
	,		ISNULL(A.EE_ETC_AMT, 0)		AS S_EAMT
	
	,		''							AS BIGO

	FROM	#TEMP_자료 A
			INNER JOIN F_ORG_TopDown_현시점(@점포코드) CD ON A.CD_DEPT = CD.점포코드
	
	-- ORDER BY CD.순서3

END

