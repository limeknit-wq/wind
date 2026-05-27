-- =============================================
-- Author:		S.H.J
-- Create date: 2016.10.27
-- Description:	집중관리계약(실적기준) - 동일모집인다건계약 : 모집인코드 기준으로 생손보 관계없이 15건 이상건

-- K-TAMS.. EXEC USP_RiskContractCheckListMgt_Sel04 '','','',''   ,'','20140401','20140430'   ,'0','99'
-- =============================================
CREATE PROCEDURE [dbo].[P_RiskContractCheckListMgt_집중관리계약_실적_동일다건]
@점포코드				AS NVARCHAR(10)

,@ISRCORPCD				AS	NVARCHAR(10)
,@CONTACTDT_S			AS	NVARCHAR(8)
,@CONTACTDT_E			AS	NVARCHAR(8)

,@S_DELAY				AS  SMALLINT		-- 연체시작
,@E_DELAY				AS  SMALLINT		-- 연체종료

,@RECEIVE_STS			AS	NVARCHAR(10)

AS
BEGIN
	 
	SET NOCOUNT ON;
	
	--신계약 접수/정산
	SELECT	MH.본부명			AS 모집_본부명
	,		MH.지사명			AS 모집_지사명
	,		MH.지점명			AS 모집_지점명

	,		NR.모집인사원코드	AS 모집_사원코드
	,		NR.모집인사원명	  	AS 모집_사원명
	,		MH.직책				AS 모집_직책
	
	,		SH.지점명			AS 수금_지점명
	,		SH.사원코드			AS 수금_사원코드
	,		SH.사원명			AS 수금_사원명 
	,		SH.직책				AS 수금_직책
	
	,		OH.지점명			AS 관리자_지점명
	,		OH.사원코드			AS 관리자_사원코드
	,		OH.사원명			AS 관리자_사원명 
	,		OH.직책				AS 관리자_직책
	
	,		HD.특별위촉여부
	
	,		S1.NM_CODE			AS 보험사명
	,		NR.증권번호
	,		NR.계약자명
	,		NR.계약일자
	,		OC.최종납입월도
	,		OC.최종납입회차
	,		OC.도래회차
	,		OC.납입주기
	,		OC.수금방법
	,       OC.계약상태
	
	,		NR.원보험료
	,		NR.월납P --MONNAPAMT
	,		NR.환산P_1차년도 --CONVERTP
	
	,		NR.주피보험자 --INSURANTNM
	,		NR.상품명
	,		S2.NM_CODE			AS 보종명
	,		S3.NM_CODE			AS 접수상태

	,		1					AS DATACOUNT
	,		S1.NO_SORT			AS SORT_ISR

	FROM	계약_장기신계약업로드				NR	WITH(NOLOCK)--IS_NEWRECEIPTION_DATA				NR	WITH(INDEX=IX_IS_NEWRECEIPTION_DATA2)
			--LEFT OUTER JOIN IS_ACCCOMPANY		AC	ON	NR.CD_COMPANY = AC.CD_COMPANY
			LEFT OUTER JOIN 계약마스터			OC	WITH(NOLOCK) ON	NR.보험사코드 = OC.보험사코드 AND NR.증권번호 = OC.증권번호
			
			LEFT OUTER JOIN 사원마스터V			MH	WITH(NOLOCK) ON NR.모집인사원코드 = MH.사원코드			--모집인 소속
			LEFT OUTER JOIN 사원_상세1			HD	ON	NR.모집인사원코드 = HD.사원코드			--모집인 소속
			--LEFT OUTER JOIN OG_DEPT				MO	ON	NR.CD_BRANCH_M = MO.CD_DEPT		--모집인 소속지점
			--LEFT OUTER JOIN OG_DEPT				MD	ON	MO.CD_DIVISION = MD.CD_DEPT		--모집인 소속지사
			--LEFT OUTER JOIN OG_DEPT				MG	ON	MD.CD_DIVISION = MG.CD_DEPT		--모집인 소속본부
			INNER JOIN F_ORG_TopDown_현시점(@점포코드) CD ON MH.점포코드 = CD.점포코드
			
			LEFT OUTER JOIN 사원마스터V			SH	WITH(NOLOCK) ON	OC.수금사원코드 = SH.사원코드			--수금인 소속
			--LEFT OUTER JOIN OG_DEPT				SO	ON	SH.CD_DEPT = SO.CD_DEPT
			
			LEFT OUTER JOIN 사원마스터V			OH	WITH(NOLOCK) ON	OC.관리사원코드 = OH.사원코드		--계약관리자 소속
			--LEFT OUTER JOIN OG_DEPT				OO	ON	OH.CD_DEPT = OO.CD_DEPT
			
			LEFT OUTER JOIN SY_HRCODE			S1	ON	S1.CL_CODE = 'IS01' AND NR.보험사코드 = S1.CD_CODE
			LEFT OUTER JOIN SY_HRCODE			S2	ON	S2.CL_CODE = 'IS22' AND OC.보종코드 = S2.CD_CODE
			LEFT OUTER JOIN	SY_HRCODE			S3	ON	S3.CL_CODE = 'IS88' AND	OC.접수상태 = S3.CD_CODE
			INNER JOIN (
							SELECT	모집인사원코드
							,		COUNT(DISTINCT 증권번호)	AS CONTRACT_CNT
							FROM	계약_장기신계약업로드
							WHERE	1=1
							--AND		RECEIVE_STS = 'S'
							AND		계약일자 BETWEEN @CONTACTDT_S AND @CONTACTDT_E
							GROUP BY 모집인사원코드
							HAVING COUNT(DISTINCT 증권번호) >= 15
							)	MC	ON NR.모집인사원코드 = MC.모집인사원코드
	WHERE	1=1
	AND		NR.계약일자 BETWEEN @CONTACTDT_S AND @CONTACTDT_E
	--AND		AC.YN_USE = 'T'
	----영업중인 점포만 보이게 2012.11.14	박종규 차장님
	--AND		AC.YN_LEASEDISPLAY = 'T'
	--AND		AC.CD_COMPANY NOT IN ('AAAA','AAKG','AAKH','ECTA','ECTB','ECTC','ECTD','ECTE')

	--AND		ISNULL(OC.BOJONG_CODE, '없음') IN ('없음','생종','생보','생연','생저','생단','손보','손연','손저','일시','기타')
	--2015.07.27		박종규
	AND		(CASE WHEN @RECEIVE_STS = '' OR @RECEIVE_STS = '%' THEN '1' ELSE NR.접수상태 END)
		=	(CASE WHEN @RECEIVE_STS = '' OR @RECEIVE_STS = '%' THEN '1' ELSE @RECEIVE_STS END) 

	AND		OC.납입주기 = '월납'
	 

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
	--10. 다건
	AND		ISNULL(MC.CONTRACT_CNT, 0) >= 15

	ORDER BY CD.순서3, NR.모집인사원코드, S1.NO_SORT
	;


END

