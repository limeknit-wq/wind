-- =============================================
-- Author		:	S.H.J
-- Create date	:	2016.08.11
-- MODIFY DATE	:	2017.03.06	OH.J.S
--
-- Description: FP원천징수신고확정 - 조회
-- SELECT * FROM 점포마스터 WHERE 점포명 LIKE '%플러스%'
-- EXEC [P_FPWithHoldingReportFix_FP원천징수신고확정_조회] 'S','0000000449','201512','201611',''
-- =============================================
CREATE PROCEDURE [dbo].[P_FPWithHoldingReportFix_FP원천징수신고확정_조회]
 @MOD				AS NVARCHAR(1)
,@점포코드			AS NVARCHAR(10)
,@시작년월			AS NVARCHAR(6)
,@종료년월			AS NVARCHAR(6)

,@사원명			AS NVARCHAR(30)
AS
BEGIN
SET NOCOUNT ON;

	IF @MOD = 'S' -- 리스트 조회
	BEGIN
		--신고자료
		SELECT	CD.본부
		,		CD.본부명
		,		CD.지사					
		,		CD.지사명				
		,		CD.지점명

		,	 	WH.SEQNO
		,		WH.ACCYYMM

		,		WH.CD_COMPANY	-- 소속사코드
 
		,		WH.CD_BRANCH	-- 원소속코드
		,		WH.NM_BRANCH	-- 원소속명
		,		WH.NM_REGISTER	-- 신고점포명

		,		WH.NO_EMP
		,		WH.NM_EMP
		,		WH.NO_RES
		
		,		HD.직책코드
		,		CASE WHEN SR.사원코드 IS NOT NULL THEN 'O' ELSE 'X' END AS 등록여부
		,		CASE WHEN SS.사원코드 IS NOT NULL THEN 'O' ELSE 'X' END AS 협회최소한번등록여부

		,		WH.ADDRESS

		,		ISNULL(WH.TOTALAMT, 0)		AS TOTALAMT
		,		ISNULL(WH.FIX_AMOUNT, 0)	AS FIX_AMOUNT
		
		,		WH.ETC_MEMO
		
		,		ISNULL(DC.DZ_CODE, '')		AS 더존코드

		,		1							AS 인원

		,		ISNULL(CS.YN_CLOSE, 'F')	AS 마감여부
		--신고 소속과 원 소속이 상이여부
		,		CASE WHEN CD.점포코드 = WH.CD_BRANCH THEN 'T' ELSE 'F' END	AS 상이여부
		
		FROM	IS_WITHHOLDINGFILE												WH	 
				--INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@종료년월)	CD  ON	WH.CD_COMPANY = CD.점포코드
				INNER JOIN F_ORG_TopDown(@점포코드)	CD  ON	WH.CD_COMPANY = CD.점포코드
				 
				LEFT OUTER JOIN	IS_DZEMPCODE		DC	ON	WH.NO_RES = DC.NO_RES

				LEFT OUTER JOIN (--2016.08.09
								SELECT	주민번호
								,		사원코드
								,		MAX(직책코드)									AS 직책코드
								FROM	사원마스터 WITH(NOLOCK)
								GROUP BY 주민번호, 사원코드
								HAVING COUNT(주민번호) = 1
								)								HU	ON	WH.NO_RES = HU.주민번호 AND WH.NO_EMP = HU.사원코드
				LEFT OUTER JOIN F_FP별협회최종등록말소조회('','','')	SR	ON	SR.살아있는생보 = '1' AND SR.살아있는손보 = '1' AND HU.주민번호 = SR.사원코드
				--협회 최소 한번 등록된 사원
				LEFT OUTER JOIN	(
								SELECT	사원코드
								,		'T'						AS YN_REGISTER
								--2015.04.20
								FROM	사원_상세1
								GROUP BY 사원코드
								)								SS	ON	HU.주민번호 = SS.사원코드
								
				LEFT OUTER JOIN 사원마스터						HD  WITH(NOLOCK)	ON	HU.사원코드 = HD.사원코드
				--마감정보
				LEFT OUTER JOIN FI_WITHHOLDING_CLOSE			CS	ON	WH.ACCYYMM = CS.ACCYYMM AND WH.CD_BRANCH = CS.CD_BRANCH
				
		WHERE	WH.ACCYYMM BETWEEN @시작년월 AND @종료년월
		AND		WH.NM_EMP	LIKE @사원명 +'%'
		
		ORDER BY CD.순서3, WH.ACCYYMM, WH.NM_EMP

	END

	ELSE IF @MOD = 'T'
	BEGIN
		--최종마지막 작업일자
		SELECT	CONVERT(NVARCHAR(22), MAX(A.DT_MODIFY), 120) AS 최종작업일자
		FROM	IS_WITHHOLDINGFILE					A	 
				--INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@종료년월) CD ON A.CD_COMPANY = CD.점포코드
				INNER JOIN F_ORG_TopDown(@점포코드) CD ON A.CD_COMPANY = CD.점포코드

		WHERE	A.ACCYYMM	BETWEEN @시작년월 AND @종료년월
		AND		A.NM_EMP	LIKE @사원명 +'%'
		;
	END

END
