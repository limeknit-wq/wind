-- =============================================
-- Author:		S.H.J
-- Create date: 2016.08.23
-- Description:	FP원천징수신고자료

-- EXEC P_FPWithHoldingReportList_FP원천징수신고자료_조회 '201507'
-- =============================================
CREATE PROCEDURE [dbo].[P_FPWithHoldingReportList_FP원천징수신고자료_조회]
@업적년월	AS NVARCHAR(6)

AS
BEGIN
	 
	SET NOCOUNT ON;
	
	SELECT	B.지사명				AS 지사
	,		SUM(A.CNT_1)			AS 등록인원
	,		SUM(A.TOTALAMT_1)		AS 등록자신고액
	,		SUM(A.CNT_2)			AS 미등록인원
	,		SUM(A.TOTALAMT_2)		AS 미등록자신고액

	,		SUM(A.RETIRE_CNT)		AS 퇴사자인원
	,		SUM(A.RETIRE_AMT)		AS 퇴사자신고액
	,		SUM(A.MNG_CNT)			AS 임원및관리자인원
	,		SUM(A.MNG_AMT)			AS 임원및관리자신고액
	FROM	(
			--신고자료
			SELECT	WH.ACCYYMM
			,		AC.지사				AS CD_DIVISION
	 	
			,		WH.NM_EMP
			,		WH.NO_RES
			
			,		SUM(
						CASE WHEN HU.직책코드 IN ('A00','A01','A02','A03','A04','A05','B00','B01','B02','C00','C01','C02','E00','E01','E02')
						THEN 1
						ELSE 0
						END
					   )						AS MNG_CNT
			,		SUM(
						CASE WHEN HU.직책코드 IN ('A00','A01','A02','A03','A04','A05','B00','B01','B02','C00','C01','C02','E00','E01','E02')
						THEN ISNULL(WH.TOTALAMT, 0)
						ELSE 0
						END
					   )						AS MNG_AMT
			,		SUM(
						CASE WHEN ISNULL(HD.퇴직여부, 'Z') = 'T'
						THEN 1
						ELSE 0
						END
					   )						AS RETIRE_CNT
			,		SUM(
						CASE WHEN ISNULL(HD.퇴직여부, 'Z') = 'T'
						THEN ISNULL(WH.TOTALAMT, 0)
						ELSE 0
						END
					   )						AS RETIRE_AMT
			,		SUM(
						CASE WHEN SR.사원코드 IS NOT NULL 
						THEN 1
						ELSE 0
						END
					   )						AS CNT_1
			,		SUM(
						CASE WHEN SR.사원코드 IS NOT NULL 
						THEN 0
						ELSE 1
						END
					   )						AS CNT_2
			
			
			,		SUM(
						CASE WHEN SR.사원코드 IS NOT NULL 
						THEN ISNULL(WH.TOTALAMT, 0)
						ELSE 0
						END
					   )						AS TOTALAMT_1

			,		SUM(
						CASE WHEN SR.사원코드 IS NOT NULL 
						THEN 0
						ELSE ISNULL(WH.TOTALAMT, 0)
						END
					   )						AS TOTALAMT_2

			FROM	IS_WITHHOLDINGFILE				WH	 
					LEFT OUTER JOIN 점포마스터V		AC	ON	WH.CD_COMPANY = AC.점포코드
					 
					LEFT OUTER JOIN	IS_DZEMPCODE	DC	ON	WH.NO_RES = DC.NO_RES
					
					LEFT OUTER JOIN (
									--2016.08.09
								SELECT	주민번호
								,		사원코드
								,		MAX(직책코드)									AS 직책코드
								FROM	사원마스터
								GROUP BY 주민번호, 사원코드
								HAVING COUNT(주민번호) = 1
								)								HU	ON	WH.NO_RES = HU.주민번호 AND WH.NO_EMP = HU.사원코드
					LEFT OUTER JOIN F_FP별협회최종등록말소조회('','','')	SR	ON	SR.살아있는생보 = '1' AND SR.살아있는손보 = '1' AND WH.NO_EMP = SR.사원코드 
				-- 협회 최소 한번 등록된 사원
				LEFT OUTER JOIN	(
								SELECT	사원코드
								,		'T'						AS 등록여부
								FROM	사원_상세1
								GROUP BY 사원코드
								)								SS	ON	WH.NO_EMP = SS.사원코드
					 
				LEFT OUTER JOIN 사원마스터						HD	ON	HU.사원코드 = HD.사원코드
					
			WHERE	WH.ACCYYMM = @업적년월
		 
			GROUP BY WH.ACCYYMM, AC.지사, WH.NM_EMP, WH.NO_RES  
			) A
			LEFT OUTER JOIN 점포마스터V	B	ON	A.CD_DIVISION = B.점포코드
	GROUP BY B.지사명, B.순서3
	ORDER BY B.순서3
	;
	 
END

