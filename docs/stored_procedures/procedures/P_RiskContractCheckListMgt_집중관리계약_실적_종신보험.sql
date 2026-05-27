-- =============================================
-- Author:		S.H.J
-- Create date: 2016.10.27
-- Description:	집중관리계약(실적기준) - 조회(종신보험 과다비율 점포 및 FP)

-- EXEC [P_RiskContractCheckListMgt_집중관리계약_실적_종신보험] '0000000001','','20161001','20161031',0,99,''

-- K-TAMS.. USP_RiskContractCheckListMgt_Sel02 '','','',''   ,'','20121101','20121130'   ,'0','99'   ,'9'
-- =============================================
CREATE PROCEDURE [dbo].[P_RiskContractCheckListMgt_집중관리계약_실적_종신보험]
 @점포코드				AS	NVARCHAR(10)

,@ISRCORPCD				AS	NVARCHAR(10)
,@CONTACTDT_S			AS	NVARCHAR(8)
,@CONTACTDT_E			AS	NVARCHAR(8)

,@S_DELAY				AS	NVARCHAR(3)		-- 연체시작
,@E_DELAY				AS  NVARCHAR(3)		-- 연체종료

,@RECEIVE_STS			AS	NVARCHAR(10)

AS
BEGIN
	 
	SET NOCOUNT ON;

	--점포별
	SELECT	MH.본부명							AS 모집_본부
	,		MH.지사명							AS 모집_지사 
	,		MH.지점명							AS 모집_지점
	
	,		''									AS 모집_사원코드
	,		''									AS 모집_사원명
	,		''									AS 모집_직책
	
	,		COUNT(NR.월납P)						AS 총건수
	,		SUM(NR.월납P)						AS 총월납P
	,		SUM(CASE WHEN OC.보종코드 = '생종'
				THEN 1
				ELSE 0
				END)								AS 종신건수
	,		SUM(CASE WHEN OC.보종코드 = '생종'
				THEN NR.월납P
				ELSE 0
				END)								AS 종신월납P

	,		CASE WHEN SUM(NR.월납P) = 0 THEN 0 ELSE SUM(CASE WHEN OC.보종코드 = '생종' THEN NR.월납P ELSE 0 END) / SUM(NR.월납P) * 100 END	AS JUM_PCT

				
	FROM	계약_장기신계약업로드				NR  WITH(NOLOCK)
			LEFT OUTER JOIN 계약마스터V			OC	WITH(NOLOCK) ON	NR.보험사코드 = OC.보험사코드 AND NR.증권번호 = OC.증권번호

			LEFT OUTER JOIN 사원마스터V			MH	WITH(NOLOCK) ON	NR.모집인사원코드 = MH.사원코드			--모집인
			INNER JOIN F_ORG_TopDown_현시점(@점포코드) CD ON MH.점포코드 = CD.점포코드
			 
	WHERE	1=1
	AND		NR.계약일자 BETWEEN @CONTACTDT_S AND @CONTACTDT_E
	--2015.07.27		박종규
	AND		(CASE WHEN @RECEIVE_STS = '' OR @RECEIVE_STS = '%' THEN '1' ELSE NR.접수상태 END)
		=	(CASE WHEN @RECEIVE_STS = '' OR @RECEIVE_STS = '%' THEN '1' ELSE @RECEIVE_STS END) 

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
			BETWEEN CONVERT(INT, @S_DELAY) AND CONVERT(INT, @E_DELAY)

	GROUP BY MH.본부명, MH.지사명, MH.지점명, CD.순서3
	HAVING CASE WHEN SUM(NR.월납P) = 0 THEN 0 ELSE SUM(CASE WHEN OC.보종코드 = '생종' THEN NR.월납P ELSE 0 END) / SUM(NR.월납P) * 100 END >= 30
	ORDER BY JUM_PCT DESC , CD.순서3

	 
	--FP별
	SELECT	MH.본부명							AS 모집_본부
	,		MH.지사명							AS 모집_지사 
	,		MH.지점명							AS 모집_지점
												   
	,		MH.사원코드							AS 모집_사원코드
	,		MH.사원명							AS 모집_사원명
	,		MH.직책								AS 모집_직책
	
	,		COUNT(NR.월납P)						AS 총건수
	,		SUM(NR.월납P)						AS 총월납P
	,		SUM(CASE WHEN OC.보종코드 = '생종'
				THEN 1
				ELSE 0
				END)								AS 종신건수
	,		SUM(CASE WHEN OC.보종코드 = '생종'
				THEN NR.월납P
				ELSE 0
				END)								AS 종신월납P
	,		CASE WHEN SUM(NR.월납P) = 0
			THEN 0
			ELSE SUM(CASE WHEN OC.보종코드 = '생종'
				THEN NR.월납P
				ELSE 0
				END) / SUM(NR.월납P) * 100
			END										AS JUM_PCT
				
	FROM	계약_장기신계약업로드				NR  WITH(NOLOCK)
			LEFT OUTER JOIN 계약마스터			OC	WITH(NOLOCK) ON	NR.보험사코드 = OC.보험사코드 AND NR.증권번호 = OC.증권번호
			LEFT OUTER JOIN 사원마스터V			MH	WITH(NOLOCK) ON	NR.모집인사원코드 = MH.사원코드			--모집인 소속
			INNER JOIN F_ORG_TopDown_현시점(@점포코드) CD ON MH.점포코드 = CD.점포코드
			 
	WHERE	1=1
	AND		NR.계약일자 BETWEEN @CONTACTDT_S AND @CONTACTDT_E
	 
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
	AND		CASE WHEN ISDATE(OC.최종납입월도) = 1
			THEN
					CASE WHEN DATEDIFF(MONTH, CONVERT(DATETIME, OC.최종납입월도+'01', 120), GETDATE()) < 0
					THEN 0
					ELSE DATEDIFF(MONTH, CONVERT(DATETIME, OC.최종납입월도+'01', 120), GETDATE())
					END
			ELSE
					DATEDIFF(MONTH, CONVERT(DATETIME, OC.계약일자, 120), GETDATE())
			END
			BETWEEN CONVERT(INT, @S_DELAY) AND CONVERT(INT, @E_DELAY)

	GROUP BY MH.본부명, MH.지사명, MH.지점명, MH.사원코드, MH.사원명, MH.직책, CD.순서3
	HAVING	CASE WHEN SUM(NR.월납P) = 0
			THEN 0
			ELSE	SUM(CASE WHEN OC.보종코드 = '생종'
					THEN NR.월납P
					ELSE 0
					END) / SUM(NR.월납P) * 100
			END >= 30
	ORDER BY JUM_PCT DESC, CD.순서3
	;

END

