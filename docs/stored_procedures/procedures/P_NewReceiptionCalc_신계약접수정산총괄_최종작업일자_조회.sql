-- =============================================
-- Author:		오종민
-- Create date: 2016.10.10
-- Description:	신계약 접수정산(총괄) - 최종 작업일자 조회

-- exec P_NewReceiptionCalc_신계약접수정산총괄_최종작업일자_조회 '장기', '20160901', '20160930', ''
-- exec P_NewReceiptionCalc_신계약접수정산총괄_최종작업일자_조회 '자동차', '20160901', '20160930', '', '201609'
-- exec P_NewReceiptionCalc_신계약접수정산총괄_최종작업일자_조회 '일반', '20160901', '20160930'
-- =============================================
CREATE PROCEDURE [dbo].[P_NewReceiptionCalc_신계약접수정산총괄_최종작업일자_조회](
	@계약시작일자	VARCHAR(8)	= ''
	,@계약종료일자	VARCHAR(8)	= ''
	,@접수상태		VARCHAR(10)	= ''
	,@보험사구분	VARCHAR(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	IF @보험사구분 = '장기'
	BEGIN
		-- 전체 마지막 작업일자
		SELECT	'ISRALL'																		AS 보험사코드
				,'총계'																			AS 보험사명
				,'(' + CONVERT(NVARCHAR(22), DATEADD(D, 0, MAX(A.등록일자)), 120) + ' 현재)'	AS 최종작업일자
				,0																				AS 순서
		FROM	신계약마스터 AS A
		WHERE	A.계약일자 BETWEEN @계약시작일자 AND @계약종료일자
		AND		접수상태 LIKE @접수상태 + '%'
		AND		LEFT(A.보험사코드, 4)
		=		(CASE WHEN @보험사구분 = 'L' THEN 'ISR1' ELSE 'ISR2' END)

		UNION ALL

		-- 원수사별 마지막 작업일자
		SELECT	A.CD_CODE					AS 보험사코드
				,A.NM_CODE					AS 보험사명
				,ISNULL(B.최종작업일자, '')	AS 최종작업일자
				,A.NO_SORT					AS 순서
		FROM	SY_HRCODE AS A
		LEFT OUTER JOIN
				(
					-- 건별
					SELECT	보험사코드
							,'(' + CONVERT(NVARCHAR(22), DATEADD(D, 0, MAX(등록일자)), 120) + ' 현재)' AS 최종작업일자
					FROM	신계약마스터
					WHERE	계약일자 BETWEEN @계약시작일자 AND @계약종료일자
					AND		접수상태 LIKE @접수상태 + '%'
					AND		LEFT(보험사코드, 4)
					=		(CASE WHEN @보험사구분 = 'L' THEN 'ISR1' ELSE 'ISR2' END)
					GROUP BY 보험사코드
				) AS B
		ON		A.CD_CODE = B.보험사코드
		WHERE	A.CL_CODE = 'IS01'
		AND		A.CD_CODE <> '*'
		AND		A.YN_USE = 'T'
		AND		LEFT(A.CD_CODE, 4)
		=		(CASE WHEN @보험사구분 = 'L' THEN 'ISR1' ELSE 'ISR2' END)
		ORDER BY 보험사코드
	END

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END