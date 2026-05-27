




-- ==================================================
-- Author:      Y.H.Y
-- Create date: 2019-04-10
-- Description: MMC 상세조회 팝업

-- exec P_Promotion_MMC_상세조회 '000064','2019','201906'
-- ==================================================
CREATE PROCEDURE [dbo].[P_Promotion_MMC_상세조회]
@사원코드			AS VARCHAR(10)
,@기준년도			AS VARCHAR(4)
,@업적년월			AS VARCHAR(6)

AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

		BEGIN	
			SELECT
				M.업적년월			, HU.본부			, HU.본부명			, HU.지점				, HU.지점명		
				, M.사원코드		, HU.사원명			, HU.위촉일자		, M.모집MC_MET			, M.NMC_MET			
				, M.NMC_PB			, M.NMC_타생보		, M.환수예정MC_MET	, M.환수예정MC_타생보	, M.Point			
				, ROUND(ISNULL(통산유지율_정산마감,0),1,1) AS 통산유지율_정산마감		
				, ROUND(ISNULL(통산유지율_월마감,0),1,1) AS 통산유지율_월마감		
			FROM Promotion_MMC_Racing M
			LEFT OUTER JOIN 사원마스터v hu on M.사원코드 = hu.사원코드 
			
			WHERE M.사원코드	=  @사원코드 
			  AND 기준년도		=  @기준년도
			  AND 업적년월		<= @업적년월
			ORDER BY 업적년월
			
		END

	
    --MDRT 상세조회 ------------------------------//끝
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END


