







-- ==================================================
-- Author:      Y.H.Y
-- Create date: 2019-04-12
-- Description: w-challenge 평가현황 유예기간 조회(전체,개별)

-- ==================================================
CREATE PROCEDURE [dbo].[P_Promotion_Wchallenge유예기간_조회]
@적용년도			AS VARCHAR(4)
, @구분				AS VARCHAR(2)	--전체(01:회사), 개별(02:개인)
, @사원코드			AS VARCHAR(10)



AS
BEGIN
	
	SET NOCOUNT ON;

		BEGIN	
			SELECT
				적용년도
				, 사원코드	
				, CASE
					WHEN 구분 = '01' THEN '회사'
					WHEN 구분 = '02' THEN '개인'
				END
				AS 구분	
				, 예외시작일자	, 예외종료일자 , 비고
			FROM Promotion_w_예외사항(nolock)
			WHERE 적용년도	= @적용년도
			  AND 구분		= @구분 --구분 (01:회사, 02:개인)
			  AND 사원코드	= @사원코드
		END
	
    --w-challenge 평가현황 유예기간 조회(전체,개별) ------------------------------//끝
END


