



-- ==================================================
-- Author:      Y.H.Y
-- Create date: 2019-05-27
-- Description: 인사관리 Promotion Tab MDRT 연도별 조회

-- M(MDRT),C(COT),T(TOT) 달성한 등급 및 연도를 조회한다.
-- exec P_SawonRegPgm_Promotion_MDRT_조회 '000064'
-- ==================================================
CREATE PROCEDURE [dbo].[P_SawonRegPgm_Promotion_MDRT_조회]
@사원코드			AS VARCHAR(10)

AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;	

		BEGIN	
			SELECT
				달성년도, 사원코드, Grade, SUM(NMC) AS NMC
			FROM
			(
				SELECT 
					기준년도 as 달성년도, 사원코드, B1.NM_CODE AS Grade, MMC_TOTAL as NMC
				FROM
				(
					SELECT  
						기준년도, 사원코드, MMC_TOTAL, FYC_TOTAL, FYP_TOTAL, AGI_TOTAL, MAX(STR_RELATION1) STR_RELATION1
					FROM
					(
						SELECT A.기준년도, 사원코드, MMC_TOTAL, FYC_TOTAL, FYP_TOTAL, AGI_TOTAL, STR_RELATION1
						, CASE 
							WHEN MMC_TOTAL >= FYC AND 구분 = 'T'
							  OR FYC_TOTAL >= FYC AND 구분 = 'T'
							  OR FYP_TOTAL >= FYC AND 구분 = 'T'
							  OR AGI_TOTAL >= FYC AND 구분 = 'T'
							THEN 'T'	--TOT
							WHEN MMC_TOTAL >= FYC AND 구분 = 'C'
							  OR FYC_TOTAL >= FYC AND 구분 = 'C'
							  OR FYP_TOTAL >= FYC AND 구분 = 'C'
							  OR AGI_TOTAL >= FYC AND 구분 = 'C'
							THEN 'C'	--TOT
							WHEN MMC_TOTAL >= FYC AND 구분 = 'M'
							  OR FYC_TOTAL >= FYC AND 구분 = 'M'
							  OR FYP_TOTAL >= FYC AND 구분 = 'M'
							  OR AGI_TOTAL >= FYC AND 구분 = 'M'
							THEN 'M'	--TOT
						  END AS Grade
						FROM 
						(
							SELECT
							기준년도, 사원코드
							, SUM(MMC_TOTAL) MMC_TOTAL
							, SUM(FYC_TOTAL) FYC_TOTAL
							, SUM(FYP_TOTAL) FYP_TOTAL
							, SUM(AGI_TOTAL) AGI_TOTAL
		
							FROM
							Promotion_MDRT_Racing 
							WHERE 사원코드 = @사원코드	--조회사원의 MDRT 달성조회
							GROUP BY 기준년도, 사원코드
						)A
						LEFT OUTER JOIN Promotion_mdrt_성적기준 B ON A.기준년도 = B.기준년도
						LEFT OUTER JOIN SY_HRCODE b1 on B.구분 = b1.cd_code and b1.cl_code = 'IS187'	--MDRT Grade(M:MDRT,C:COT,T:TOT)
	
					)TMP
					WHERE ISNULL(TMP.Grade, '') != ''
					GROUP BY TMP.기준년도, 사원코드, MMC_TOTAL, FYC_TOTAL, FYP_TOTAL, AGI_TOTAL
				)TMP2
				LEFT OUTER JOIN SY_HRCODE b1 on TMP2.STR_RELATION1 = b1.STR_RELATION1 and b1.cl_code = 'IS187'	--MDRT Grade(M:MDRT,C:COT,T:TOT)
			
				UNION ALL
			
				SELECT 
					달성년도, 사원코드, B1.NM_CODE AS Grade, NMC
				FROM Promotion_MDRT_관리 M
				LEFT OUTER JOIN SY_HRCODE b1 on M.Grade = b1.CD_CODE and b1.cl_code = 'IS187'	--MDRT Grade(M:MDRT,C:COT,T:TOT)
				WHERE 사원코드 = @사원코드
				
			)R
			GROUP BY 달성년도, 사원코드, Grade
			ORDER BY 달성년도
			
		END

	
    --P_SawonRegPgm_Promotion_MDRT_조회 ------------------------------//끝
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END


