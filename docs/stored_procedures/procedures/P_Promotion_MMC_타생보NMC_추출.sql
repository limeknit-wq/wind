






-- ==================================================
-- Author:      Y.H.Y
-- Create date: 2019-08-06
-- Description: 해당 사번별 기준년도에 한하여 MMC 타생보NMC 추출. 

-- 해당 추출 된 데이터는 엑셀용이다.

-- ==================================================
CREATE PROCEDURE [dbo].[P_Promotion_MMC_타생보NMC_추출]

@업적년월			AS VARCHAR(6)
,@기준년도			AS VARCHAR(4)


AS

BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
		
		BEGIN	
				
			SELECT
				M.업적년월			, M.사원코드		, HU.사원명			, M.NMC_타생보 as 타생보NMC		
			FROM Promotion_MMC_Racing M
			INNER JOIN 사원마스터 hu on M.사원코드 = hu.사원코드 
			WHERE 기준년도		=  @기준년도
			  AND 업적년월		<= @업적년월
			ORDER BY M.사원코드,M.업적년월
			
		END

	
    --MDRT 상세조회 ------------------------------//끝
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END


