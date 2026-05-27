-- =============================================
-- Author:		S.H.J
-- Create date: 2016.12.23
-- Description:	상품판매포트폴리오 판매순위 조회

-- exec P_InsuranceSalesPortfolio_상품판매포트폴리오_판매순위 '0000000001','','','20170101','20170219'
-- =============================================
CREATE PROCEDURE [dbo].[P_InsuranceSalesPortfolio_상품판매포트폴리오_판매순위]
@점포코드		AS VARCHAR(10)
, @실적기준		AS VARCHAR(10)
, @사원코드		AS VARCHAR(10)
, @시작일자		AS VARCHAR(8)
, @종료일자		AS VARCHAR(8)
AS
BEGIN

	SET NOCOUNT ON;

	--원수사별(생손보 전체)
	SELECT	OC.상품명
	,		SY.NM_CODE			AS 보험사명
	,		COUNT(OC.상품명)	AS 판매건수
	,		SUM(NR.원보험료)		AS 원보험료
	,		SUM(NR.월납P)			AS 월납P

	,		OC.보종코드			

	FROM	계약_장기신계약업로드												NR WITH(NOLOCK)
			LEFT OUTER JOIN 계약마스터									OC WITH(NOLOCK) ON NR.보험사코드 = OC.보험사코드 AND NR.증권번호 = OC.증권번호
			INNER JOIN 사원마스터v											HM WITH(NOLOCK) ON OC.모집사원코드 = HM.사원코드
			INNER JOIN SY_HRCODE											SY WITH(NOLOCK)  ON  SY.CL_CODE = 'IS01' AND OC.보험사코드 = SY.CD_CODE 
			INNER JOIN F_ORG_TopDown_현시점(@점포코드)		BR	ON HM.직상점포코드 = BR.점포코드
			-- select * FROM  F_ORG_TopDown_현시점('0000000001')	
	WHERE	NR.계약일자 BETWEEN @시작일자 AND @종료일자
	AND		NR.접수상태 LIKE @실적기준 +'%'
	AND		ISNULL(OC.상품명, '') <> ''


	GROUP BY OC.상품명,SY.NM_CODE, OC.보종코드
	ORDER BY 3 DESC
	;
	 

	--원수사별(생보사)
	SELECT	OC.상품명
	,		SY.NM_CODE			AS 보험사명
	,		COUNT(OC.상품명)	AS 판매건수
	,		SUM(NR.원보험료)		AS 원보험료
	,		SUM(NR.월납P)			AS 월납P

	,		OC.보종코드			

	FROM	계약_장기신계약업로드											NR WITH(NOLOCK)
			LEFT OUTER JOIN 계약마스터									    OC WITH(NOLOCK) ON NR.보험사코드 = OC.보험사코드 AND NR.증권번호 = OC.증권번호
			INNER JOIN 사원마스터v											HM WITH(NOLOCK) ON OC.모집사원코드 = HM.사원코드
			INNER JOIN SY_HRCODE											SY WITH(NOLOCK)  ON  SY.CL_CODE = 'IS01' AND OC.보험사코드 = SY.CD_CODE 
			INNER JOIN F_ORG_TopDown_현시점(@점포코드)		BR	ON HM.직상점포코드 = BR.점포코드
			-- select * FROM  F_ORG_TopDown_현시점('0000000001')	
	WHERE	LEFT(OC.보험사코드, 4) = 'ISR1'
	AND		NR.계약일자 BETWEEN @시작일자 AND @종료일자
	AND		NR.접수상태 LIKE @실적기준 +'%'
	AND		ISNULL(OC.상품명, '') <> ''

	GROUP BY OC.상품명,SY.NM_CODE, OC.보종코드
	ORDER BY 3 DESC
	;

	--원수사별(손보사)
	SELECT	OC.상품명
	,		SY.NM_CODE			AS 보험사명
	,		COUNT(OC.상품명)	AS 판매건수
	,		SUM(NR.원보험료)		AS 원보험료
	,		SUM(NR.월납P)			AS 월납P

	,		OC.보종코드			

	FROM	계약_장기신계약업로드												NR WITH(NOLOCK)
			LEFT OUTER JOIN 계약마스터									OC WITH(NOLOCK) ON NR.보험사코드 = OC.보험사코드 AND NR.증권번호 = OC.증권번호
			INNER JOIN 사원마스터v											HM WITH(NOLOCK) ON OC.모집사원코드 = HM.사원코드
			INNER JOIN SY_HRCODE											SY WITH(NOLOCK)  ON  SY.CL_CODE = 'IS01' AND OC.보험사코드 = SY.CD_CODE 
			INNER JOIN F_ORG_TopDown_현시점(@점포코드)		BR	ON HM.직상점포코드 = BR.점포코드
			-- select * FROM  F_ORG_TopDown_현시점('0000000001')	
	WHERE	LEFT(OC.보험사코드, 4) = 'ISR2'
	AND		NR.계약일자 BETWEEN @시작일자 AND @종료일자
	AND		NR.접수상태 LIKE @실적기준 +'%'
	AND		ISNULL(OC.상품명, '') <> ''

	GROUP BY OC.상품명,SY.NM_CODE, OC.보종코드
	ORDER BY 3 DESC
	;

END

