






-- ==================================================
-- Author:      Y.H.Y
-- Create date: 2019-04-12
-- Description: W-Challenge 평가현황 상세조회

-- ==================================================
CREATE PROCEDURE [dbo].[P_Promotion_Wchallenge평가상세현황_조회]
@사원코드		AS VARCHAR(10)

AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

		BEGIN	
			SELECT
				업적년월	, 모집사원코드 AS 사원코드	, HU.사원명		,도전주차	, 자동_인정계약건수	, 수기_인정계약건수
			FROM Promotion_w_계약집계 W
			INNER JOIN 사원마스터V HU  ON W.모집사원코드 = HU.사원코드
			WHERE 모집사원코드	=  @사원코드

			 
			ORDER BY 도전주차

			
		END
	
    --W-Challenge 도전현황 상세조회 ------------------------------//끝
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END


