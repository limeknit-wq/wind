

CREATE PROC [dbo].[P_FPInComeCalcDataPgm_엑셀업로드조회]
/*========================================================*/
-- 작성일	:	2016.10.04
-- 작성자	:	BSPARK
-- 설명		:	FP 정산자료 불러오기 - 사번,증권번호로 소속 및 계약정보 조회
-- 변경이력	:	
-- EXEC USP_FAPremiumLongShortInsDataV5_Sel02 '','',''
-- EXEC P_FPInComeCalcDataPgm_엑셀업로드조회 '203147','교보생명','320150140266','0'
/*========================================================*/
 @NO_EMP			AS	NVARCHAR(10)
,@ISRCORPNM			AS	NVARCHAR(10)
,@CONTACTNO			AS	NVARCHAR(20)
,@ADT_PREMIUM		AS  NUMERIC(18, 0)
AS

BEGIN
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;

DECLARE @ISRCORPCD			AS	NVARCHAR(10) = ''

	SELECT	@ISRCORPCD = CD_CODE
	FROM	SY_HRCODE
	WHERE	1=1
	AND		CD_CODE <> '*'
	AND		CL_CODE = 'IS01'
	AND		YN_USE = 'T'
	AND		NM_CODE = @ISRCORPNM

	--
	IF EXISTS	(
				SELECT	1
				FROM	계약마스터
				WHERE	보험사코드 = @ISRCORPCD
				AND		증권번호 = @CONTACTNO
				AND		관리사원코드 = @NO_EMP
				)
		SELECT	BR.점포코드			AS CD_DEPT
		,		BR.본부명			AS CD_REGION
		,		BR.지사명			AS CD_DIVISION
		,		BR.지점명			AS CD_BRANCH

		,		HU.사원명			AS NM_KORNAME
		
		,		OC.보험사코드		AS ISRCORPCD
		,		OC.계약일자			AS CONTACTDT
		,		OC.계약자명			AS CONTACTORNM
		,		OC.납입주기			AS PAIDMETHOD
		,		OC.상품명			AS INSURANCENM
		,		OC.보종코드			AS BOJONG_CODE
		,		OC.원보험료			AS INSURANCEFEE
		,       OC.총환산P			AS CONVERTFEE
		,		CASE WHEN OC.보종코드 = '일반' THEN 'S02' ELSE 'S01' END		AS LONGSHORT_GB
		,		ISNULL(PT.CD_PAYTYPE, '')										AS CD_PAYTYPE
		,		(CASE WHEN OC.보험사코드 = 'ISR114'  --ISR114	라이나생명
				THEN	FLOOR(
						CASE WHEN OC.납입주기 = '월납' THEN @ADT_PREMIUM ELSE 0 END
					/	12
					*	ISNULL(P.K_RATE, 0))
				ELSE
						FLOOR(
						CASE WHEN OC.납입주기 = '월납' THEN @ADT_PREMIUM ELSE 0 END
					*	ISNULL(P.K_RATE, 0))
				END) AS K_RATE
		FROM	계약마스터						OC  (NOLOCK)
				LEFT OUTER JOIN	사원마스터		HU  (NOLOCK)	ON	OC.관리사원코드 = HU.사원코드
				
				LEFT OUTER JOIN	점포마스터V		BR  (NOLOCK)	ON	HU.점포코드 = BR.점포코드
				--LEFT OUTER JOIN	OG_DEPT		DV	ON	BR.CD_DIVISION = DV.CD_DEPT
				--LEFT OUTER JOIN	OG_DEPT		RG	ON	DV.CD_DIVISION = RG.CD_DEPT
				LEFT OUTER JOIN FAV5_CONTRACT_PAYTYPE	PT  (NOLOCK)	ON	OC.보험사코드 = PT.ISRCORPCD AND OC.증권번호 = PT.CONTACTNO
				LEFT OUTER JOIN FAV5_ISRBOJONG_KRATE	P	(NOLOCK)	ON LEFT(OC.계약일자, 6) = P.DT_REORG AND OC.보험사코드 = P.ISRCORPCD AND OC.보종코드 = P.BOJONG_CODE
				
		WHERE	OC.보험사코드 = @ISRCORPCD
		AND		OC.증권번호 = @CONTACTNO
		AND		OC.관리사원코드 = @NO_EMP
		;
	ELSE
		SELECT	''	AS CD_DEPT
		,		''	AS CD_REGION
		,		''	AS CD_DIVISION
		,		''	AS CD_BRANCH

		,		''	AS NM_KORNAME

		,		''	AS ISRCORPCD
		,		''	AS CONTACTDT
		,		''	AS CONTACTORNM
		,		''	AS PAIDMETHOD
		,		''	AS INSURANCENM
		,		''	AS BOJONG_CODE
		,		0	AS INSURANCEFEE
		,       0	AS CONVERTFEE
		,		''	AS LONGSHORT_GB
		,		''	AS CD_PAYTYPE
		,		0	AS K_RATE
		;
	
END

