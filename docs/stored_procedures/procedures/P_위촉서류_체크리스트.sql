-- =============================================
-- Author:		김진영
-- Create date: 190429
-- Description:	<Description,,>
--SELECT * FROM 사원_위촉관련서류
--SELECT * FROM 사원_위촉서류
-- exec P_위촉서류_체크리스트 '002002'
-- =============================================
CREATE PROCEDURE [dbo].[P_위촉서류_체크리스트]
	@sawonCD	 VARCHAR(10)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

    -- Insert statements for procedure here
	--SELECT	M.사원코드
	--,		CD.CD_CODE
	--,		CD.NM_CODE
	--,		CD.STR_RELATION1 AS 구분
	--,		CD.STR_RELATION2 AS 대상자
	--,		CD.STR_RELATION3 AS 참고사항
	--,		ISNULL(A.제출여부,'0') AS 제출여부
	----,		case when isnull(B.파일건수,0) > 0 then 'Y' else 'N' end as 위촉서류제출여부
	--FROM 사원마스터V M
	--LEFT OUTER JOIN SY_HRCODE CD ON CD.CL_CODE = 'HU45'
	--LEFT OUTER JOIN 사원_위촉관련서류 A ON M.사원코드 = A.사원코드 AND A.위촉서류코드 = CD.CD_CODE
	--LEFT OUTER JOIN ( SELECT 사원코드, count(*) 파일건수 FROM 사원_파일업로드 WHERE 구분 = 'ENT' group by 사원코드 ) B ON M.사원코드 = B.사원코드
	--WHERE CD.CD_CODE <> '*'
	--AND		M.사원코드 = @sawonCD
	--GROUP BY M.사원코드
	--,		CD.CD_CODE
	--,		CD.NM_CODE
	--,		A.제출여부
	--,		CD.STR_RELATION1
	--,		CD.STR_RELATION2
	--,		CD.STR_RELATION3

	CREATE TABLE #tmp_제출여부
	(
		사원코드			VARCHAR(10)
		, 제출여부_01		VARCHAR(1)
		, 제출여부_02		VARCHAR(1)
		, 제출여부_03		VARCHAR(1)
		, 제출여부_04		VARCHAR(1)
		, 제출여부_05		VARCHAR(1)
		, 제출여부_06		VARCHAR(1)
		, 제출여부_07		VARCHAR(1)
		, 제출여부_08		VARCHAR(1)
		, 제출여부_09		VARCHAR(1)
		, 제출여부_10		VARCHAR(1)
		, 제출여부_11		VARCHAR(1)
		, 제출여부_12		VARCHAR(1)
		, 제출여부_13		VARCHAR(1)

		, 제출여부_14		VARCHAR(1)
		, 제출여부_15		VARCHAR(1)
		, 제출여부_16		VARCHAR(1)
		, 제출여부_17		VARCHAR(1)
		, 제출여부_18		VARCHAR(1)
	)
	INSERT INTO #tmp_제출여부
	SELECT	M.사원코드
	,		CASE WHEN A.위촉서류코드 = '101' THEN ISNULL(A.제출여부,'0') END AS 제출여부_01
	,		CASE WHEN A.위촉서류코드 = '102' THEN ISNULL(A.제출여부,'0') END AS 제출여부_02
	,		CASE WHEN A.위촉서류코드 = '103' THEN ISNULL(A.제출여부,'0') END AS 제출여부_03
	,		CASE WHEN A.위촉서류코드 = '104' THEN ISNULL(A.제출여부,'0') END AS 제출여부_04
	,		CASE WHEN A.위촉서류코드 = '105' THEN ISNULL(A.제출여부,'0') END AS 제출여부_05	
	,		CASE WHEN A.위촉서류코드 = '106' THEN ISNULL(A.제출여부,'0') END AS 제출여부_06	
	,		CASE WHEN A.위촉서류코드 = '107' THEN ISNULL(A.제출여부,'0') END AS 제출여부_07	
	,		CASE WHEN A.위촉서류코드 = '108' THEN ISNULL(A.제출여부,'0') END AS 제출여부_08	
	,		CASE WHEN A.위촉서류코드 = '109' THEN ISNULL(A.제출여부,'0') END AS 제출여부_09	
	,		CASE WHEN A.위촉서류코드 = '110' THEN ISNULL(A.제출여부,'0') END AS 제출여부_10	
	,		CASE WHEN A.위촉서류코드 = '111' THEN ISNULL(A.제출여부,'0') END AS 제출여부_11	
	,		CASE WHEN A.위촉서류코드 = '112' THEN ISNULL(A.제출여부,'0') END AS 제출여부_12	
	,		CASE WHEN A.위촉서류코드 = '113' THEN ISNULL(A.제출여부,'0') END AS 제출여부_13

	,		CASE WHEN A.위촉서류코드 = '201' THEN ISNULL(A.제출여부,'0') END AS 제출여부_14	
	,		CASE WHEN A.위촉서류코드 = '202' THEN ISNULL(A.제출여부,'0') END AS 제출여부_15	
	,		CASE WHEN A.위촉서류코드 = '203' THEN ISNULL(A.제출여부,'0') END AS 제출여부_16	
	,		CASE WHEN A.위촉서류코드 = '204' THEN ISNULL(A.제출여부,'0') END AS 제출여부_17	
	,		CASE WHEN A.위촉서류코드 = '205' THEN ISNULL(A.제출여부,'0') END AS 제출여부_18	

	FROM 사원마스터V M
	LEFT OUTER JOIN SY_HRCODE CD ON CD.CL_CODE = 'HU45'
	LEFT OUTER JOIN 사원_위촉관련서류 A ON M.사원코드 = A.사원코드 AND A.위촉서류코드 = CD.CD_CODE
	WHERE M.사원코드 = @sawonCD

	SELECT 사원코드	
		   , ISNULL(MAX(제출여부_01), 0)	AS 	제출여부_01	
		   , ISNULL(MAX(제출여부_02), 0)	AS 	제출여부_02	
		   , ISNULL(MAX(제출여부_03), 0)	AS 	제출여부_03	
		   , ISNULL(MAX(제출여부_04), 0)	AS 	제출여부_04	
		   , ISNULL(MAX(제출여부_05), 0)	AS 	제출여부_05	
		   , ISNULL(MAX(제출여부_06), 0)	AS 	제출여부_06	
		   , ISNULL(MAX(제출여부_07), 0)	AS 	제출여부_07	
		   , ISNULL(MAX(제출여부_08), 0)	AS 	제출여부_08	
		   , ISNULL(MAX(제출여부_09), 0)	AS 	제출여부_09	
		   , ISNULL(MAX(제출여부_10), 0)	AS 	제출여부_10	
		   , ISNULL(MAX(제출여부_11), 0)	AS 	제출여부_11	
		   , ISNULL(MAX(제출여부_12), 0)	AS 	제출여부_12	
		   , ISNULL(MAX(제출여부_13), 0)	AS 	제출여부_13

		   , ISNULL(MAX(제출여부_14), 0)	AS 	제출여부_14	
		   , ISNULL(MAX(제출여부_15), 0)	AS 	제출여부_15	
		   , ISNULL(MAX(제출여부_16), 0)	AS 	제출여부_16	
		   , ISNULL(MAX(제출여부_17), 0)	AS 	제출여부_17	
		   , ISNULL(MAX(제출여부_18), 0)	AS 	제출여부_18	
	
	FROM #tmp_제출여부
	GROUP BY 사원코드
END
