-- =============================================
-- Author:		S.H.J
-- Create date: 2016.08.11
-- Description:FP원천징수용 신고자료 등록 - 보고용

-- EXEC [P_FPWithHoldingReportFix_FP원천징수신고확정_보고용] '201303','201303',''

-- =============================================
CREATE PROCEDURE [dbo].[P_FPWithHoldingReportFix_FP원천징수신고확정_보고용]
 @시작년월		AS NVARCHAR(6)
, @종료년월		AS NVARCHAR(6)
, @사원명		AS NVARCHAR(30)
AS
BEGIN
	
	SET NOCOUNT ON;

	--신고자료
	SELECT	WH.SEQNO
	,		WH.ACCYYMM
	,		WH.CD_BRANCH	-- 원소속코드
	,		WH.NM_BRANCH	-- 원소속명
	,		WH.NM_REGISTER	-- 신고점포명
	,		WH.CD_COMPANY	-- 소속사코드
	,		CM.본부명		-- 소속사명
	,		CM.지점명
	

	,		WH.NO_EMP
	,		WH.NM_EMP
	,		WH.NO_RES
	,		ISNULL(HD.퇴직여부, 'F')	AS YN_RETIRE
	,		ISNULL(HD.퇴직일자, '')	AS DT_RETIRE
	
	,		HU.CD_JOBRES
	,		CASE WHEN SR.사원코드 IS NOT NULL THEN 'O' ELSE 'X' END AS YN_REGIST
	,		CASE WHEN SS.사원코드 IS NOT NULL THEN 'O' ELSE 'X' END AS YN_ATLEAST

	,		WH.ADDRESS

	,		ISNULL(WH.TOTALAMT, 0)		AS TOTALAMT
	,		ISNULL(WH.FIX_AMOUNT, 0)	AS FIX_AMOUNT
	
	,		WH.ETC_MEMO
	
	,		ISNULL(DC.DZ_CODE, '')		AS 더존코드

	,		1							AS 인원

	--신고 소속과 원 소속이 상이여부
	,		CASE WHEN CM.점포코드 = WH.CD_BRANCH THEN 'T' ELSE 'F' END	AS 상이여부

	,		ISNULL(CS.YN_CLOSE, 'F')	AS 마감여부
	
	FROM	IS_WITHHOLDINGFILE					WH	WITH(INDEX(IX_IS_WITHHOLDINGFILE))
			LEFT OUTER JOIN 점포마스터V			CM  ON	WH.CD_COMPANY = CM.점포코드
			LEFT OUTER JOIN	IS_DZEMPCODE		DC	ON	WH.NO_RES = DC.NO_RES

			LEFT OUTER JOIN (
								--
								SELECT	DISTINCT 주민번호	AS NO_RES
								,		MAX(사원코드)												AS NO_EMP
								,		MAX(직책코드)											AS CD_JOBRES
								FROM	사원마스터
								WHERE	1=1
								AND		주민번호 NOT IN ('','0000000000000')
								GROUP BY 주민번호
								HAVING COUNT(주민번호) = 1
								UNION ALL
								--주민번호 중복건은 재직만 조회
								SELECT	dbo.UFN_복호화함수(A.주민번호$$,2983601)			AS NO_RES   
								,		MAX(A.사원코드)											AS NO_EMP
								,		MAX(A.직책코드)										AS CD_JOBRES
								FROM	사원마스터$$		A
										INNER JOIN	(
													SELECT	주민번호	AS NO_RES
													FROM	사원마스터
													GROUP BY 주민번호
													HAVING COUNT(주민번호) > 1
													)	B	ON	 dbo.UFN_복호화함수(A.주민번호$$,2983601) = B.NO_RES  -- 복호화함수 사용...
								WHERE	1=1
								AND		ISNULL(A.퇴직여부, 'F') = 'F'
								AND		dbo.UFN_복호화함수(A.주민번호$$,2983601) NOT IN ('','0000000000000')
								GROUP BY dbo.UFN_복호화함수(A.주민번호$$,2983601)

								)	HU	 ON	WH.NO_RES = HU.NO_RES
			LEFT OUTER JOIN F_FP별협회최종등록말소조회('','','')	SR	ON	SR.살아있는생보 = '1' AND SR.살아있는손보 = '1' AND HU.NO_EMP = SR.사원코드
			--협회 최소 한번 등록된 사원
			LEFT OUTER JOIN	(
							SELECT	사원코드
							,		'T'						AS YN_REGISTER
							--FROM	HU_PERSOND1
							--2015.04.20
							FROM	사원_생손보협회등록말소이력
							GROUP BY 사원코드
							)								SS	ON	HU.NO_EMP = SS.사원코드
							
			LEFT OUTER JOIN 사원마스터V						HD	ON	HU.NO_EMP = HD.사원코드
			--마감정보
			LEFT OUTER JOIN FI_WITHHOLDING_CLOSE			CS	ON	WH.ACCYYMM = CS.ACCYYMM AND WH.CD_BRANCH = CS.CD_BRANCH
			
	WHERE	1=1
	AND		WH.ACCYYMM BETWEEN @시작년월 AND @종료년월
	AND		WH.NM_EMP	LIKE @사원명 +'%'
	AND		CM.점포코드 IN ( '0000000060','0000000078','0000000081','0000000128','0000000176','0000000197','0000000355','0000000409','0000000410','0000000573','0000000574','0000000575','0000000576','0000000652','0000000716','0000000728','0000000729','0000000780','0000000781','0000000782','0000000810')
	
	ORDER BY CM.순서3, WH.ACCYYMM, WH.NM_EMP
	;


END

