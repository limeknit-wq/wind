-- =============================================
-- Author:		김정기
-- Create date: 2019-04-17
-- Description:	증명서발급및신청

-- =============================================
CREATE PROCEDURE [dbo].[P_CertificateIssuePgm_NEW_증명서발급및신청_조회]
	@점포코드			VARCHAR(10)	= ''	
	,@발급대상사번		VARCHAR(10)	= ''
	,@시작일자			VARCHAR(8)  = ''
	,@종료일자			VARCHAR(8) = ''
	,@증명서종류		VARCHAR(4) = ''
	,@신청및승인상태	VARCHAR(2) = ''
	,@발행여부			VARCHAR(1) = ''
AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SELECT	A.일련번호
			, A.증명서종류
			, SY1.NM_CODE AS 증명서명
			, A.문서번호
			, A.신청일자
			, A.신청자사번
			, EM1.사원명 AS 신청자사원명
			, B.소속조직명	AS 발급대상자소속
			, A.발급대상사번
			, A.발급대상성명
			, A.발급대상주민번호
			, A.발급대상직책
			, A.발급대상입사일자
			, A.발급대상주소
			, A.발급대상퇴사일자
			, A.발급용도
			, A.발급수신처
			, A.신청및승인상태
            , CASE A.신청및승인상태
                    WHEN '04' THEN '승인'
                    WHEN '05' THEN '반려'
                    ELSE '신청'
              END AS 신청및승인상태명
			, A.승인_담당사번
			, EM2.사원명 AS 승인_담당사원명
			, A.승인일자
			, A.발행여부
			, A.발행일자
			, A.비고
			, A.삭제여부
			, A.삭제자사번
			, EM3.사원명 AS 삭제자사원명
			, B.사원구분 AS 발급대상자사원구분
			, A.귀속시작년월
			, A.귀속종료년월
			, A.원천징수소득여부
	FROM	사원_증명서발급신청 AS A (NOLOCK)
	INNER JOIN 
			사원마스터v AS B (NOLOCK) 
	ON		A.발급대상사번 = B.사원코드 
	INNER JOIN 
			F_ORG_TopDown(@점포코드) AS DT
	ON		B.직상점포코드 = DT.점포코드
	LEFT OUTER JOIN	사원마스터	AS EM1	ON A.신청자사번 = EM1.사원코드
	LEFT OUTER JOIN	사원마스터	AS EM2	ON A.승인_담당사번 = EM2.사원코드
	LEFT OUTER JOIN	사원마스터	AS EM3	ON A.삭제자사번 = EM3.사원코드
	LEFT OUTER JOIN	SY_HRCODE	AS SY1	ON A.증명서종류 = SY1.CD_CODE AND CL_CODE = 'SY06'
	WHERE	A.발급대상사번		LIKE @발급대상사번 + '%'
	AND		A.신청일자			BETWEEN @시작일자 AND @종료일자
	AND		A.증명서종류		LIKE @증명서종류 + '%'
	AND		A.신청및승인상태	LIKE @신청및승인상태 + '%'
	AND		A.발행여부			LIKE @발행여부 + '%'
	AND		A.삭제여부			= 'F'
	ORDER BY 신청일자 DESC, DT.순서3

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
