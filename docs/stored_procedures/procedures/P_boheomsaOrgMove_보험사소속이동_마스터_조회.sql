-- =============================================
-- Author:		김정기
-- Create date: 2019.12.13
-- Description:	보험사소속이동 마스터 조회

-- exec P_boheomsaOrgMove_보험사소속이동_마스터_조회 N'201912',N'201912',N'',N'',N'0000000000',N''
-- =============================================
CREATE PROCEDURE [dbo].[P_boheomsaOrgMove_보험사소속이동_마스터_조회](
	@시작년월		VARCHAR(6)		= ''
	, @종료년월		VARCHAR(6)		= ''
	, @보험사코드	VARCHAR(10)		= ''
	, @접수명		VARCHAR(200)	= ''
	, @점포코드		VARCHAR(10)		= ''
	, @사원코드		VARCHAR(10)		= ''
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SELECT @보험사코드	= ISNULL(@보험사코드, '')
	SELECT @접수명		= ISNULL(@접수명, '')

	-- 통계성 데이터 집계
	SELECT	신청일련번호
			, SUM(CASE WHEN 사업단_처리상태 = '01' THEN 1 ELSE 0 END) AS 신청수
			, SUM(CASE WHEN 사업단_처리상태 = '02' THEN 1 ELSE 0 END) AS 사업단_승인수
			, SUM(CASE WHEN 사업단_처리상태 = '03' THEN 1 ELSE 0 END) AS 사업단_반려수
			, COUNT(*) AS 총접수건
	INTO	#사원_보험시소속이동_신청
	FROM	사원_보험사소속이동상세 AS A
	INNER JOIN
			사원마스터v AS B
	ON		A.사원코드 = B.사원코드
	INNER JOIN
			F_ORG_TopDown(@점포코드) AS DT
	ON		B.직상점포코드 = DT.점포코드
	WHERE	A.사원코드 LIKE @사원코드 + '%'
	GROUP BY 신청일련번호
	

	SELECT	A.일정년월, A.보험사코드, A.차수, A.접수명, A.처리일자, A.신청시작일자, A.신청종료일자, A.비고
			, ISNULL(신청수, 0) AS 신청수
			, ISNULL(사업단_승인수, 0) AS 사업단_승인수
			, ISNULL(사업단_반려수, 0) AS 사업단_반려수
			, ISNULL(총접수건, 0) AS 총접수건
			, A.일련번호, B.NM_CODE AS 보험사명, A.일정구분
			, CASE B.STR_RELATION2 WHEN 'L' then '생보'  
								   WHEN 'N' then '손보' end AS 보험사구분
	FROM	사원_인사일정표 AS A (nolock)
	INNER JOIN 
			SY_HRCODE AS B (nolock)			
	ON		A.보험사코드 = B.CD_CODE
	AND		B.CL_CODE = 'IS01'
	LEFT OUTER JOIN
			#사원_보험시소속이동_신청 AS C (NOLOCK)
	ON		A.일련번호 = C.신청일련번호
	WHERE	A.일정구분 = 'C'
	AND		A.일정년월 BETWEEN @시작년월 AND @종료년월
	AND		A.보험사코드 LIKE '%' + @보험사코드 + '%'
	AND		A.접수명 LIKE '%' + @접수명 + '%'
	ORDER BY A.일정년월,a.차수,A.보험사코드

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

END
