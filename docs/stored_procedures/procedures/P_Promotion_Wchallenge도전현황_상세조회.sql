





-- ==================================================
-- Author:      Y.H.Y
-- Create date: 2019-04-10
-- Description: W-Challenge 도전현황 상세조회

-- ==================================================
CREATE PROCEDURE [dbo].[P_Promotion_Wchallenge도전현황_상세조회]
@점포코드		AS VARCHAR(10)
,@조회년월		AS VARCHAR(6)
,@멘토사번		AS VARCHAR(10)
,@멘토명		AS VARCHAR(40)
,@멘티사번		AS VARCHAR(10)
,@멘티명		AS VARCHAR(40)
,@도전일자		AS VARCHAR(8)

AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

		BEGIN	
			SELECT
				모집사원코드 AS 사원코드	, HU.사원명		, 시작일자
				, 종료일자					, 도전주차		, 수기_인정계약건수 AS 계약건수
			FROM Promotion_w_계약집계 W
			INNER JOIN 사원마스터V HU  ON W.모집사원코드 = HU.사원코드
			WHERE 
				모집사원코드 = @멘티사번
			ORDER BY 도전주차, 계약건수
			
		END
	
    --W-Challenge 도전현황 상세조회 ------------------------------//끝
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END


