-- =============================================
-- Author:		오종민
-- Create date: 2016.10.10
-- Description:	신계약 접수정산(총괄) - 최종 작업일자 조회

-- exec P_NewReceiptionCalc_신계약접수정산총괄_최종작업일자_조회 '장기', '20160901', '20160930', ''
-- exec P_NewReceiptionCalc_신계약접수정산총괄_최종작업일자_조회 '자동차', '20160901', '20160930', '', '201609'
-- exec P_NewReceiptionCalc_신계약접수정산총괄_최종작업일자_조회 '일반', '20160901', '20160930'
-- =============================================
CREATE PROCEDURE [dbo].[P_NewReceiptionCalc_신계약접수정산총괄_최종작업일자_조회_BAK](
	@조회구분		varchar(10)	= ''
	, @계약시작일자	varchar(8)	= ''
	, @계약종료일자	varchar(8)	= ''
	, @접수상태		varchar(10)	= ''
	, @업적년월		varchar(6)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	if @조회구분 = '장기'
	begin
		-- 전체 마지막 작업일자
		SELECT	'ISRALL'																		AS 보험사코드
				, '총계'																		AS 보험사명
				, '(' + CONVERT(NVARCHAR(22), DATEADD(d, 0, MAX(A.등록일자)), 120) + ' 현재)'	AS 최종작업일자
				, 0																				AS 순서
		FROM	계약_장기신계약업로드 as A (nolock)
		WHERE	A.계약일자 BETWEEN @계약시작일자 AND @계약종료일자
		AND		접수상태 like @접수상태 + '%'

		UNION ALL

		-- 원수사별 마지막 작업일자
		SELECT	A.CD_CODE						AS 보험사코드
				, A.NM_CODE						AS 보험사명
				, ISNULL(B.최종작업일자, '')	AS 최종작업일자
				, A.NO_SORT						AS 순서
		FROM	SY_HRCODE as A
				LEFT OUTER JOIN	(
					-- 건별
					SELECT	A.보험사코드
							, '(' + CONVERT(NVARCHAR(22), DATEADD(d, 0, MAX(A.등록일자)), 120) + ' 현재)' AS 최종작업일자
					FROM	계약_장기신계약업로드 as A (nolock)
					WHERE	A.계약일자 BETWEEN @계약시작일자 AND @계약종료일자
					AND		접수상태 like @접수상태 + '%'
					GROUP BY A.보험사코드
				) as B
				ON	A.CD_CODE = B.보험사코드
		WHERE	A.CL_CODE = 'IS01'
		AND		A.CD_CODE <> '*'
		AND		A.YN_USE = 'T'
		order by 보험사코드
	end

	if @조회구분 = '자동차'
	begin
		--전체 최종마지막 작업일자
		SELECT	'ISRALL'																					AS 보험사코드
				, '총계'																					AS 보험사명
				, ISNULL('(' + CONVERT(NVARCHAR(22), DATEADD(d, 0, MAX(A.등록일자)), 120) + ' 현재)', '')	AS 최종작업일자
				, 0																							AS 순서
		FROM	계약_자동차신계약업로드 as A (nolock)
		WHERE	A.업적년월 = @업적년월
		AND		A.영수일자 BETWEEN @계약시작일자 AND @계약종료일자

		UNION ALL

		-- 원수사별 마지막 작업일자
		SELECT	B.보험사코드					AS 보험사코드
				, B.보험사명					AS 보험사명
				, ISNULL(A.최종작업일자, '')	AS 최종작업일자
				, B.순서						AS 순서
		FROM	(
					SELECT	A.보험사코드
							, '(' + CONVERT(NVARCHAR(22), DATEADD(d, 0, MAX(A.등록일자)), 120) + ' 현재)' AS 최종작업일자
					FROM	계약_자동차신계약업로드 as A (nolock)
					WHERE	A.업적년월 = @업적년월
					AND		A.영수일자 BETWEEN @계약시작일자 AND @계약종료일자
					GROUP BY A.보험사코드
				) as A
				FULL OUTER JOIN	(
					SELECT	CD_CODE		as 보험사코드
							, NM_CODE	as 보험사명
							, NO_SORT	as 순서
					FROM	SY_HRCODE (nolock)
					WHERE	CL_CODE = 'IS01'
					AND		LEFT(CD_CODE, 4) = 'ISR2'
					AND		YN_USE = 'T'
				) as B
				ON	A.보험사코드 = B.보험사코드
		order by 보험사코드
	end

	if @조회구분 = '일반'
	begin
		--전체 최종마지막 작업일자
		SELECT	'ISRALL'																					AS 보험사코드
				, '총계'																					AS 보험사명
				, ISNULL('(' + CONVERT(NVARCHAR(22), DATEADD(d, 0, MAX(A.등록일자)), 120) + ' 현재)', '')	AS 최종작업일자
				, 0																							AS 순서
		FROM	계약_일반계약업로드 as A (nolock)
		WHERE	A.영수일자 BETWEEN @계약시작일자 AND @계약종료일자
		AND		LEFT(A.보험사코드, 4) = 'ISR2'

		UNION ALL

		-- 원수사별 마지막 작업일자
		SELECT	B.보험사코드					AS 보험사코드
				, B.보험사명					AS 보험사명
				, ISNULL(A.최종작업일자, '')	AS 최종작업일자
				, B.순서						AS 순서
		FROM	(
					SELECT	A.보험사코드
							, '(' + CONVERT(NVARCHAR(22), DATEADD(d, 0, MAX(A.등록일자)), 120) + ' 현재)' AS 최종작업일자
					FROM	계약_일반계약업로드 as A (nolock)
					WHERE	A.영수일자 BETWEEN @계약시작일자 AND @계약종료일자
					AND		LEFT(A.보험사코드, 4) = 'ISR2'
					GROUP BY A.보험사코드
				) as A
				FULL OUTER JOIN	(
					SELECT	CD_CODE		as 보험사코드
							, NM_CODE	as 보험사명
							, NO_SORT	as 순서
					FROM	SY_HRCODE (nolock)
					WHERE	CL_CODE = 'IS01'
					AND		LEFT(CD_CODE, 4) = 'ISR2'
					AND		YN_USE = 'T'
				) as B
				ON A.보험사코드 = B.보험사코드
		order by 보험사코드
	end
END

