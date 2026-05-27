



-- ==================================================
-- Author:      Y.H.Y
-- Create date: 2019-04-05
-- Description: MDRT 관리 메인조회

-- ==================================================
CREATE PROCEDURE [dbo].[P_Promotion_MDRT_Management_조회]
@점포코드			AS VARCHAR(10)
,@조회년월시작		AS VARCHAR(4)
,@조회년월종료		AS VARCHAR(4)
,@사원코드			AS VARCHAR(10)
,@사원명			AS VARCHAR(40)
AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

		BEGIN	
			SELECT 
				M.달성년도				, hu.지점	, hu.지점명	, hu.사원코드	, hu.사원명		, hu.위촉일자	
				, b1.NM_CODE AS Grade	,NMC		, FYC		, FYP			, AGI			, 비고
			FROM Promotion_MDRT_관리 M
			INNER JOIN 사원마스터v hu				on M.사원코드 = hu.사원코드 
			INNER JOIN F_ORG_TopDown(@점포코드) org on hu.직상점포코드 = org.점포코드 
			LEFT OUTER JOIN SY_HRCODE b1			on M.Grade = b1.cd_code and b1.cl_code = 'IS187' --MDRT Grade 공통코드
			WHERE 달성년도 BETWEEN @조회년월시작 AND @조회년월종료
			AND M.사원코드 LIKE ISNULL(@사원코드,'') + '%'
			ORDER BY NMC DESC, ISNULL(B1.STR_RELATION1, 0) DESC	-- ISNULL(B1.STR_RELATION1, 0) MDRT Grade 정렬순서

			
		END

	
    --MDRT 관리 메인조회 ------------------------------//끝
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END


