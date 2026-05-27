




-- ==================================================
-- Author:      Y.H.Y
-- Create date: 2019-05-27
-- Description: 인사관리 Promotion Tab MMC 조회

-- MMC Grade, M:MMC,MS:MMCS,DM:DMMC,C:COT,T:TOT,235M:235MDRT 달성한 등급 및 연도를 조회한다.
-- exec P_SawonRegPgm_Promotion_MMC_조회 '000079'
-- ==================================================
CREATE PROCEDURE [dbo].[P_SawonRegPgm_Promotion_MMC_조회]
@사원코드			AS VARCHAR(10) 

AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;	
			SELECT
				달성년도, 사원코드, 위촉일자, Point, MMC_Point, 통산유지율_정산마감, 통산유지율_월마감 , 영업개시월시작, 영업개시월종료, Grade
			INTO #결과취합
			FROM
			(
				SELECT
					달성년도, 사원코드, 위촉일자, Point, MMC_Point, 통산유지율_정산마감	, 통산유지율_월마감, 영업개시월시작, 영업개시월종료, Grade
				FROM
				(
					SELECT 
						기준년도 as 달성년도, 사원코드				, 위촉일자			, Point	
						, MMC_Point			, 통산유지율_정산마감	, 통산유지율_월마감	, 영업개시월시작	, 영업개시월종료
						, CASE 
								WHEN Point >= MMC_Point * (SELECT STR_RELATION1 FROM SY_HRCODE WHERE CL_CODE = 'IS188' AND CD_CODE = 'T') 
								THEN (SELECT NM_CODE FROM SY_HRCODE WHERE CL_CODE = 'IS188' AND CD_CODE = 'T') 
								WHEN Point >= MMC_Point * (SELECT STR_RELATION1 FROM SY_HRCODE WHERE CL_CODE = 'IS188' AND CD_CODE = 'C') 
								THEN (SELECT NM_CODE FROM SY_HRCODE WHERE CL_CODE = 'IS188' AND CD_CODE = 'C') 
								WHEN Point >= MMC_Point * (SELECT STR_RELATION1 FROM SY_HRCODE WHERE CL_CODE = 'IS188' AND CD_CODE = 'DM') 
								THEN (SELECT NM_CODE FROM SY_HRCODE WHERE CL_CODE = 'IS188' AND CD_CODE = 'DM') 
								WHEN Point >= MMC_Point * (SELECT STR_RELATION1 FROM SY_HRCODE WHERE CL_CODE = 'IS188' AND CD_CODE = 'M') 
								THEN (SELECT NM_CODE FROM SY_HRCODE WHERE CL_CODE = 'IS188' AND CD_CODE = 'M') ELSE ''
						  END AS Grade
					FROM
					(
						SELECT
							M.기준년도					, M.사원코드						,HU.위촉일자, SUM(Point) Point
							, ROUND(AVG(통산유지율_정산마감)		,1,1) 통산유지율_정산마감
							, ROUND(AVG(통산유지율_월마감)		,1,1) 통산유지율_월마감
						FROM Promotion_MMC_Racing M
						INNER JOIN 사원마스터v HU				on M.사원코드		= hu.사원코드 
						WHERE M.사원코드 = @사원코드
						GROUP BY 기준년도, M.사원코드,HU.위촉일자
					)TMP
					LEFT OUTER JOIN Promotion_MMC_Point기준 M ON TMP.기준년도 = LEFT(M.영업개시월시작,4)	--평가기간 xxxx-1.12.01~xxxx.11.30 까지이여서 전년도 12월인 경우는 기준년도가 xxxx로 측정됨
					WHERE LEFT(TMP.위촉일자,6) BETWEEN 영업개시월시작 AND 영업개시월종료
				)TMP1
				WHERE ISNULL(Grade,'') != ''	--달성한 년도정보만 보이기 
			
				UNION ALL		--New FP Challenge(xxxx+1년 1월 위촉자 이후) + MDRT Challenge(xxxx년 12월 위촉자 이전) 데이터 UNION ALL
			
				SELECT
					달성년도, 사원코드, 위촉일자, Point, MMC_Point, 통산유지율_정산마감	, 통산유지율_월마감, 영업개시월시작, 영업개시월종료, Grade
				FROM
				(
					SELECT 
						기준년도 as 달성년도, 사원코드				,위촉일자			, Point	
						, MMC_Point			, 통산유지율_정산마감	, 통산유지율_월마감	, 영업개시월시작	, 영업개시월종료
						, CASE 
								WHEN Point >= MMC_Point * (SELECT STR_RELATION1 FROM SY_HRCODE WHERE CL_CODE = 'IS188' AND CD_CODE = 'T') 
								THEN (SELECT NM_CODE FROM SY_HRCODE WHERE CL_CODE = 'IS188' AND CD_CODE = 'T') 
								WHEN Point >= MMC_Point * (SELECT STR_RELATION1 FROM SY_HRCODE WHERE CL_CODE = 'IS188' AND CD_CODE = 'C') 
								THEN (SELECT NM_CODE FROM SY_HRCODE WHERE CL_CODE = 'IS188' AND CD_CODE = 'C') 
								WHEN Point >= MMC_Point * (SELECT STR_RELATION1 FROM SY_HRCODE WHERE CL_CODE = 'IS188' AND CD_CODE = 'DM') 
								THEN (SELECT NM_CODE FROM SY_HRCODE WHERE CL_CODE = 'IS188' AND CD_CODE = 'DM') 
								WHEN Point >= MMC_Point * (SELECT STR_RELATION1 FROM SY_HRCODE WHERE CL_CODE = 'IS188' AND CD_CODE = 'M') 
								THEN (SELECT NM_CODE FROM SY_HRCODE WHERE CL_CODE = 'IS188' AND CD_CODE = 'M') ELSE ''
						  END AS Grade
					FROM
					(
						SELECT
							기준년도			, M.사원코드		, HU.위촉일자	, SUM(Point) Point
							, ROUND(AVG(통산유지율_정산마감)		,1,1) 통산유지율_정산마감
							, ROUND(AVG(통산유지율_월마감)		,1,1) 통산유지율_월마감
						FROM Promotion_MMC_Racing M
						INNER JOIN 사원마스터v HU				on M.사원코드		= hu.사원코드 
						WHERE M.사원코드 = @사원코드
						GROUP BY 기준년도, M.사원코드, HU.위촉일자
					)TMP
					LEFT OUTER JOIN Promotion_MMC_Point기준 M ON TMP.기준년도 = LEFT(M.영업개시월시작,4)--평가기간 xxxx-1.12.01~xxxx.11.30 까지이여서 전년도 12월인 경우는 기준년도가 xxxx로 측정됨
			
					WHERE 
						기준년도 > LEFT(위촉일자,4)
						AND 기준년도 = 영업개시월시작 AND 기준년도 = 영업개시월종료	--MMC Point 기준 등록시 영업개시월시작,종료 등록할때 년월이 아닌 년도로 등록은 xxxx년 12월 위촉자 이전을 의미, 년월로 등록은 xxxx+1년 1월 위촉자 이후를 의미
				)TMP2
				WHERE ISNULL(Grade,'') != ''	--달성한 년도정보만 보이기

				UNION ALL
				
				--MMC관리 과거데이터 , (과거데이터의 Point값, 유지율을 고객사에서 알수 없다고 함.)
				SELECT 
					달성년도, M.사원코드, 위촉일자, Point, 0 AS MMC_Point, 0 AS 통산유지율_정산마감, 0 AS 통산유지율_월마감, '' AS 영업개시월시작, '' AS 영업개시월종료, b1.NM_CODE as Grade
				FROM Promotion_MMC_관리 M
				INNER JOIN 사원마스터v HU				on M.사원코드		= hu.사원코드 
				LEFT OUTER JOIN SY_HRCODE b1 on m.Grade = b1.cd_code and b1.cl_code = 'IS188'
				WHERE M.사원코드 = @사원코드
			)R
			
			ORDER BY 달성년도	--순위는 Point가 높은 순으로 진행.

			--MMC관리 과거데이터 취합하여 추출. 단, 관리에서 엑셀업로드시 Point 값을 0 으로 해야한다.(과거데이터의 Point값을 고객사에서 알수 없다고 함.)
			SELECT 
				달성년도, 사원코드, 위촉일자, SUM(Point) Point, Grade 
			FROM #결과취합
			GROUP BY 달성년도, 사원코드, 위촉일자, Grade
			ORDER BY 달성년도

    --P_SawonRegPgm_Promotion_MMC_조회 ------------------------------//끝
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END


