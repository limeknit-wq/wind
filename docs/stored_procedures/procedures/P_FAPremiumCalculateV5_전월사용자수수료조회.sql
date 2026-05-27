

CREATE PROC [dbo].[P_FAPremiumCalculateV5_전월사용자수수료조회]
/*========================================================*/
-- 작성일	:	2016.9.26
-- 작성자	:	BSPARK
-- 설명		:	FP수수료 정산 V5 - 전월 사용자정의 수수료 조회
-- 변경이력	:	
/*========================================================*/
 @업적년월			AS	NVARCHAR(6)
,@사원코드			AS	NVARCHAR(10)
AS

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

	--이전월
	SET @업적년월 =  LEFT(CONVERT(NVARCHAR(20), DATEADD(mm, -1, CAST(@업적년월 + '01' AS DATETIME)), 112), 6);

	--1 수수료항목별 총액(수수료 정산처리)
	SELECT  A.ACCYYMM
	,		A.CD_BRANCH
	,		A.NO_EMP
	,		A.ACCITEMCODE
	,		A.ACCITEMNAME
	,		A.NM_KORNAME
	
	,		A.REC_COUNT
	,		A.CVT_AMOUNT
	,		A.K_PREMIUM
	,		A.CAL_AMOUNT
	,		A.ADD_AMOUNT
	,		A.PAY_AMOUNT

	,		CASE WHEN A.TAX_YN = 'T' THEN 1 ELSE 0 END AS TAX_YN
	,		CASE WHEN A.DDT_YN = 'T' THEN 1 ELSE 0 END AS DDT_YN
	,		A.CONTRACT_LIST
	,		A.USE_YN

	,		B.STR_RELATION2			AS EDIT_YN1
	,		B.STR_RELATION3			AS EDIT_YN2
	,		'T'						AS EDIT_YN3

	FROM	FAV5_PREMIUM_ACCITEM_RESULT A	WITH(NOLOCK)
			LEFT OUTER JOIN SY_HRCODE	B	ON	A.ACCITEMCODE = B.CD_CODE AND B.CL_CODE = 'IS71'
	WHERE	A.ACCYYMM = @업적년월
	AND		A.NO_EMP = @사원코드
	AND		LEFT(A.ACCITEMCODE, 3) = 'F99'
	ORDER BY B.NO_SORT
	;

END

