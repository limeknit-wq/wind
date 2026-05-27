


-- ==================================================
-- Author:      Y.H.Y
-- Create date: 2019-04-02
-- Description: MDRT 메인조회

-- exec P_Promotion_MDRT_조회 '0000000001','','','2018'
-- ==================================================
CREATE PROCEDURE [dbo].[P_Promotion_MDRT_조회]
@점포코드			AS VARCHAR(10)
,@사원코드			AS VARCHAR(10)
,@사원명			AS VARCHAR(40)
,@기준년도			AS VARCHAR(4)		--기준년도 2018년 의미 : 평가기간(2017.12.01~2018.11.30) 중 FP,MP,CM 로 위촉 중인자의 성적 추출하기 위해 필요.
AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;	

		BEGIN	
			SELECT
				기준년도		, 본부			, 본부명				, 지점			, 지점명		, 사원코드		, 사원명			
				, 직책			, 위촉일자		, B1.NM_CODE AS Grade	, MMC AS NMC	, FYC			, FYP			, AGI
			FROM
			(
				SELECT  기준년도, hu.본부 본부, hu.본부명 본부명, hu.지점 지점, hu.지점명 지점명,  M.사원코드 사원코드, hu.사원명 사원명, hu.직책 as 직책, hu.위촉일자 위촉일자
					   --구분(C:COT,M:MDRT,T:TOT) , 등급 순위 MDRT < COT < TOT
					   --FYC(초년도 수수료 기준,commission), FYP(초년도 보험료 기준, premium), AGI(연간 총 수입 기준, Annual Gross Income)
					   --FYC(FYC_TOTAL), FYP(FYP_TOTAL), AGI(M.AGI) 각각 SUM한 값 중 하나라도 성적기준 테이블에서의 MDRT Grade 기준치 이상이면 MDRT Grade 획득
					   ,CASE 
					    WHEN	SUM(MMC_TOTAL)	>= (SELECT FYC FROM Promotion_mdrt_성적기준 WHERE 기준년도 = @기준년도 AND 구분 = 'T')	--NMC(=MMC) 는 FYC와 동일 배율로 계산.
							OR	SUM(FYC_TOTAL)	>= (SELECT FYC FROM Promotion_mdrt_성적기준 WHERE 기준년도 = @기준년도 AND 구분 = 'T')
							OR  SUM(FYP_TOTAL)	>= (SELECT FYP FROM Promotion_mdrt_성적기준 WHERE 기준년도 = @기준년도 AND 구분 = 'T') 
							OR  SUM(AGI_TOTAL)	>= (SELECT AGI FROM Promotion_mdrt_성적기준 WHERE 기준년도 = @기준년도 AND 구분 = 'T')
							THEN 'T'	--TOT
						WHEN	SUM(MMC_TOTAL)	>= (SELECT FYC FROM Promotion_mdrt_성적기준 WHERE 기준년도 = @기준년도 AND 구분 = 'C')	--NMC(=MMC) 는 FYC와 동일 배율로 계산.
							OR	SUM(FYC_TOTAL)	>= (SELECT FYC FROM Promotion_mdrt_성적기준 WHERE 기준년도 = @기준년도 AND 구분 = 'C')
							OR  SUM(FYP_TOTAL)	>= (SELECT FYP FROM Promotion_mdrt_성적기준 WHERE 기준년도 = @기준년도 AND 구분 = 'C') 
							OR  SUM(AGI_TOTAL)	>= (SELECT AGI FROM Promotion_mdrt_성적기준 WHERE 기준년도 = @기준년도 AND 구분 = 'C')
							THEN 'C'	--COT
						WHEN	SUM(MMC_TOTAL)	>= (SELECT FYC FROM Promotion_mdrt_성적기준 WHERE 기준년도 = @기준년도 AND 구분 = 'M')	--NMC(=MMC) 는 FYC와 동일 배율로 계산.
							OR	SUM(FYC_TOTAL)	>= (SELECT FYC FROM Promotion_mdrt_성적기준 WHERE 기준년도 = @기준년도 AND 구분 = 'M')
							OR  SUM(FYP_TOTAL)	>= (SELECT FYP FROM Promotion_mdrt_성적기준 WHERE 기준년도 = @기준년도 AND 구분 = 'M') 
							OR  SUM(AGI_TOTAL)	>= (SELECT AGI FROM Promotion_mdrt_성적기준 WHERE 기준년도 = @기준년도 AND 구분 = 'M')
							THEN 'M'	--MDRT
						
						END AS Grade, 
				   SUM(MMC_TOTAL)    MMC, 
				   SUM(FYC_TOTAL)    FYC, 
				   SUM(FYP_TOTAL)    FYP,
				   SUM(AGI_TOTAL)	 AGI
				 FROM Promotion_MDRT_Racing M
				 INNER JOIN 사원마스터v hu on M.사원코드 = hu.사원코드 
				 INNER JOIN F_ORG_TopDown(@점포코드) org on hu.직상점포코드 = org.점포코드	--조직별
	 
				WHERE M.기준년도 = @기준년도--M.업적년월 BETWEEN @조회년월시작 AND @조회년월종료
				  AND hu.사원구분 = '001'
				  AND hu.재직구분 = '001'
				  AND HU.직책 IN ('FP','MP','CM')		--평가대상은 FP,MP,CM 로 위촉 중인 자
				  AND hu.본부 NOT IN ('0000000180')						--본부 미포함
				GROUP BY 기준년도, hu.본부, hu.본부명, hu.지점, hu.지점명,  M.사원코드, hu.사원명, hu.직책,hu.위촉일자 
				HAVING SUM(MMC_TOTAL) + SUM(FYC_TOTAL) + SUM(FYP_TOTAL) + SUM(AGI_TOTAL) > 0
			)TMP
			LEFT OUTER JOIN SY_HRCODE b1 on TMP.Grade = b1.cd_code and b1.cl_code = 'IS187'	--MDRT Grade(M:MDRT,C:COT,T:TOT)
			WHERE 사원코드 LIKE ISNULL(@사원코드,'') + '%'
			ORDER BY ISNULL(B1.STR_RELATION1, 0) DESC, MMC DESC	--순위 : ISNULL(B1.STR_RELATION1, 0) , 순위가 같으면 MMC 로 진행.

			
		END

	
    --MDRT 메인조회 ------------------------------//끝
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END


