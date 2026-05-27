



-- ==================================================
-- Author:      Y.H.Y
-- Create date: 2019-04-03
-- Description: MDRT 상세조회 팝업

-- exec P_Promotion_MDRT_상세조회 '001274', '2018'
-- ==================================================
CREATE PROCEDURE [dbo].[P_Promotion_MDRT_상세조회]
@사원코드			AS VARCHAR(10)
,@기준년도			AS VARCHAR(4)

AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

		BEGIN	
			SELECT
				M.업적년월		, HU.본부	, HU.본부명		, HU.지점		, HU.지점명		, M.사원코드	, HU.사원명	
				, M.MMC_MET		, M.MMC_PB	, M.MMC_타생보	, M.MMC_TOTAL	, M.FYC_MET		, M.FYC_타생보	, M.FYC_타손보
				, M.FYC_TOTAL	, M.FYP_MET	, M.FYP_타생보	, M.FYP_타손보	, M.FYP_TOTAL	, M.AGI_TOTAL
			FROM Promotion_MDRT_Racing M
			INNER JOIN 사원마스터v hu on M.사원코드 = hu.사원코드 
			
			WHERE M.사원코드 = @사원코드 
			  AND 기준년도   = @기준년도
			  AND 업적년월   <= CONVERT(VARCHAR(6),GETDATE(),112)
			ORDER BY 업적년월
			
		END

	
    --MDRT 상세조회 ------------------------------//끝
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END


