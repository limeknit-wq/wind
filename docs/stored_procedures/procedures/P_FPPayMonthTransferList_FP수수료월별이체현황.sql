-- =============================================
-- Author:		S.H.J
-- Create date: 2016.07.18
-- Description:	FP수수료 월별 이체현황 

-- EXEC P_FPPayMonthTransferList_FP수수료월별이체현황 '0000000001','2015',''
-- =============================================
CREATE PROCEDURE [dbo].[P_FPPayMonthTransferList_FP수수료월별이체현황]
@점포코드		AS NVARCHAR(10)
,@업적년도		AS NVARCHAR(4)
,@사원코드		AS NVARCHAR(10)



AS
BEGIN
	
	SET NOCOUNT ON;

	--신고자료
	SELECT	CD.본부명
	,		CD.지사명
	,		CD.지점명
	
	,		TF.NO_EMP					AS 사원코드
	,		TF.NM_KORNAME				AS 사원명
	,		HU.직책코드				
	,		(CASE WHEN HD.특별위촉여부 = 'T' THEN '예' ELSE '아니오' END) AS 특별위촉여부

	,		SUM(CASE WHEN LEFT(TF.ACCYYMM, 6) = @업적년도 + '01' THEN TF.TRANSFER_AMT ELSE 0 END)	AS [1월]	
	,		SUM(CASE WHEN LEFT(TF.ACCYYMM, 6) = @업적년도 + '02' THEN TF.TRANSFER_AMT ELSE 0 END)	AS [2월]
	,		SUM(CASE WHEN LEFT(TF.ACCYYMM, 6) = @업적년도 + '03' THEN TF.TRANSFER_AMT ELSE 0 END)	AS [3월]
	,		SUM(CASE WHEN LEFT(TF.ACCYYMM, 6) = @업적년도 + '04' THEN TF.TRANSFER_AMT ELSE 0 END)	AS [4월]
	,		SUM(CASE WHEN LEFT(TF.ACCYYMM, 6) = @업적년도 + '05' THEN TF.TRANSFER_AMT ELSE 0 END)	AS [5월]
	,		SUM(CASE WHEN LEFT(TF.ACCYYMM, 6) = @업적년도 + '06' THEN TF.TRANSFER_AMT ELSE 0 END)	AS [6월]
	,		SUM(CASE WHEN LEFT(TF.ACCYYMM, 6) = @업적년도 + '07' THEN TF.TRANSFER_AMT ELSE 0 END)	AS [7월]
	,		SUM(CASE WHEN LEFT(TF.ACCYYMM, 6) = @업적년도 + '08' THEN TF.TRANSFER_AMT ELSE 0 END)	AS [8월]
	,		SUM(CASE WHEN LEFT(TF.ACCYYMM, 6) = @업적년도 + '09' THEN TF.TRANSFER_AMT ELSE 0 END)	AS [9월]
	,		SUM(CASE WHEN LEFT(TF.ACCYYMM, 6) = @업적년도 + '10' THEN TF.TRANSFER_AMT ELSE 0 END)	AS [10월]
	,		SUM(CASE WHEN LEFT(TF.ACCYYMM, 6) = @업적년도 + '11' THEN TF.TRANSFER_AMT ELSE 0 END)	AS [11월]
	,		SUM(CASE WHEN LEFT(TF.ACCYYMM, 6) = @업적년도 + '12' THEN TF.TRANSFER_AMT ELSE 0 END)	AS [12월]
	
	FROM	FI_FPPREMIUM_TRANSFER					TF
			INNER JOIN F_ORG_TopDown(@점포코드)		CD ON TF.CD_DEPT = CD.점포코드
			LEFT OUTER JOIN	사원마스터				HU ON TF.NO_EMP = HU.사원코드
			LEFT OUTER JOIN 사원_상세1				HD ON TF.NO_EMP = HD.사원코드

			----마감정보
			--LEFT OUTER JOIN FI_TRANSFER_CLOSE		CS	ON	TF.ACCYYMM = CS.ACCYYMM AND TF.CD_DEPT = CS.CD_BRANCH
			
	WHERE	1=1
	AND		LEFT(TF.ACCYYMM, 4) = @업적년도
	AND		HU.사원코드 LIKE @사원코드 + '%'

	GROUP BY CD.본부명, CD.지사명, CD.지점명, TF.NO_EMP, TF.NM_KORNAME, HU.직책코드, HD.특별위촉여부, CD.순서3
	ORDER BY CD.순서3, TF.NM_KORNAME
	;

END

