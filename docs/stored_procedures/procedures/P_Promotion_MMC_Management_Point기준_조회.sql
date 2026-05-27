






-- ==================================================
-- Author:      Y.H.Y
-- Create date: 2019-04-12
-- Description: W-Challenge MMC point기준 등록팝업창 조회

-- 참고사항 : 시상기준 대상에 따라 영업개시월별 MMC Point 기준이 달라져 관리해야 함. 
--			  *시상기준 대상(MDRT Challenge(xxxx년 12월 위촉자 이전), New FP Challenge(xxxx년 1월 위촉자 이후)
-- ==================================================
CREATE PROCEDURE [dbo].[P_Promotion_MMC_Management_Point기준_조회]
@조회년도		AS VARCHAR(4)


AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

		BEGIN	
			SELECT
				영업개시월시작
				, 영업개시월종료
				, MMC_Point

			FROM Promotion_MMC_Point기준
			WHERE LEFT(영업개시월시작,4) = @조회년도
			  AND LEFT(영업개시월종료,4) = @조회년도
			
		END
	
    --P_Promotion_MMC_Management_Point기준_조회 ------------------------------//끝
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END


