






-- ==================================================
-- Author:      Y.H.Y
-- Create date: 2019-04-10
-- Description: W-Challenge 계약개별현황 조회
-- EXEC P_Promotion_Wchallenge계약개별현황_조회 '000966','20190401','20190415'
-- ==================================================
CREATE PROCEDURE [dbo].[P_Promotion_Wchallenge계약개별현황_조회]
@모집사원코드		AS VARCHAR(10)
,@시작일자			AS VARCHAR(8)
,@종료일자			AS VARCHAR(8)

AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

		BEGIN	
			SELECT
				W.모집사원코드 사원코드	, HU.사원명		, W.계약일자		, 보험사	, C.보험사명
				, W.증권번호			, W.계약상태	, C.계약상태명		, W.월납P
			FROM Promotion_w_Daily_인정계약 W
			INNER JOIN 사원마스터V HU			ON W.모집사원코드 = HU.사원코드
			LEFT OUTER JOIN 계약마스터V C		ON W.보험사 = C.보험사코드 AND W.증권번호 = C.증권번호
			WHERE W.모집사원코드 = @모집사원코드
			  AND W.계약일자 BETWEEN @시작일자 AND @종료일자
			
		END
	
    --W-Challenge 계약개별현황 조회 ------------------------------//끝
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END


