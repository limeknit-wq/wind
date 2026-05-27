-- =============================================
-- Author:		S.H.J
-- Create date: 2016.10.27
-- Description:	집중관리계약(실적기준) - 조회(특정설계사 집중 점포 FP리스트)

-- EXEC [P_RiskContractCheckListMgt_집중관리계약_실적_특정설계사] '0000000001','','20161001','20161031','0','99',''

-- K-TAMS .. EXEC USP_RiskContractCheckListMgt_Sel03 '','','',''   ,'','20121201','20121213'   ,0,99
-- =============================================
CREATE PROCEDURE [dbo].[P_RiskContractCheckListMgt_집중관리계약_실적_특정설계사]
 @점포코드				AS	NVARCHAR(10)

,@ISRCORPCD				AS	NVARCHAR(10)
,@CONTACTDT_S			AS	NVARCHAR(8)
,@CONTACTDT_E			AS	NVARCHAR(8)

,@S_DELAY				AS  SMALLINT		-- 연체시작
,@E_DELAY				AS  SMALLINT		-- 연체종료

,@RECEIVE_STS			AS	NVARCHAR(10)
AS
BEGIN
	 
	SET NOCOUNT ON;
	
	--특정설계사 집중 점포 FP리스트
	SELECT	MH.본부명								AS 모집_본부
	,		MH.지사명								AS 모집_지사 
	,		MH.지점명								AS 모집_지점
	
	,		MH.사원코드								AS 모집_사원코드
	,		MH.사원명								AS 모집_사원명
	,		MH.직책									AS 모집_직책

	,		SUM(ST.TOT_CNT)							AS 지점계_건수
	,		COUNT(NR.증권번호)						AS FP_건수
	,		SUM(ST.MONP_TOT)						AS 지점계_월납P
	,		SUM(NR.월납P)							AS FP_월납P
	,		CASE WHEN ISNULL(SUM(ST.MONP_TOT), 0) = 0
			THEN 0
			ELSE SUM(NR.월납P) / SUM(ST.MONP_TOT) * 100
			END											AS JUM_PCT
				
	FROM	계약_장기신계약업로드						NR	WITH(NOLOCK)
			LEFT OUTER JOIN 계약마스터					OC	WITH(NOLOCK)	ON	NR.보험사코드 = OC.보험사코드 AND NR.증권번호 = OC.증권번호
			LEFT OUTER JOIN 사원마스터V					MH	WITH(NOLOCK)	ON	NR.모집인사원코드 = MH.사원코드			--모집인
			INNER JOIN F_ORG_TopDown_현시점(@점포코드)	CD	ON MH.점포코드 = CD.점포코드 


			LEFT OUTER JOIN (
							SELECT	HM.지점
							,		COUNT(증권번호)		AS TOT_CNT
							,		SUM(월납P)			AS MONP_TOT			
							FROM	계약_장기신계약업로드	NR WITH(NOLOCK)
									LEFT OUTER JOIN 사원마스터	HM ON NR.모집인사원코드 = HM.지점
							WHERE	NR.계약일자 BETWEEN @CONTACTDT_S AND @CONTACTDT_E
							GROUP BY HM.지점
							)					ST	ON	MH.지점 = ST.지점
			
			 

	WHERE	NR.계약일자 BETWEEN @CONTACTDT_S AND @CONTACTDT_E
	--2015.07.27		박종규
	AND		(CASE WHEN @RECEIVE_STS = '' OR @RECEIVE_STS = '%' THEN '1' ELSE NR.접수상태 END)
		=	(CASE WHEN @RECEIVE_STS = '' OR @RECEIVE_STS = '%' THEN '1' ELSE @RECEIVE_STS END) 
 
	AND		(
			CASE WHEN @ISRCORPCD = '' OR @ISRCORPCD = '%'
			THEN '1'
			ELSE 
					CASE WHEN @ISRCORPCD = 'ISR100' OR @ISRCORPCD = 'ISR200'
					THEN LEFT(NR.보험사코드, 4)
					ELSE NR.보험사코드
					END
			END
			)
		=	(
			CASE WHEN @ISRCORPCD = '' OR @ISRCORPCD = '%'
			THEN '1'
			ELSE 
					CASE WHEN @ISRCORPCD = 'ISR100' OR @ISRCORPCD = 'ISR200'
					THEN LEFT(@ISRCORPCD, 4)
					ELSE @ISRCORPCD
					END
			END
			)
	-- 연체
	AND		CASE WHEN ISDATE(OC.최종납입월도+'01') = 1
			THEN
					CASE WHEN DATEDIFF(MONTH, CONVERT(DATETIME, OC.최종납입월도+'01', 120), GETDATE()) < 0
					THEN 0
					ELSE DATEDIFF(MONTH, CONVERT(DATETIME, OC.최종납입월도+'01', 120), GETDATE())
					END
			ELSE
					DATEDIFF(MONTH, CONVERT(DATETIME, OC.계약일자, 120), GETDATE())
			END
			BETWEEN @S_DELAY AND @E_DELAY

	GROUP BY MH.본부명, MH.지사명, MH.지점명, MH.사원코드, MH.사원명, MH.직책, CD.순서3
	HAVING SUM(NR.월납P) / SUM(ST.MONP_TOT) * 100 >= 30
	ORDER BY JUM_PCT DESC, CD.순서3

END

