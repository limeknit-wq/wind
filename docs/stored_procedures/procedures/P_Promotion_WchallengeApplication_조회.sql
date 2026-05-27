




-- ==================================================
-- Author:      Y.H.Y
-- Create date: 2019-04-09
-- Description: WChallenge 신청현황 조회

-- 해당 프로시저는 w-challenge 신청 화면에 사용하지만 내부회의로 보류.(미사용)
-- ==================================================
CREATE PROCEDURE [dbo].[P_Promotion_WchallengeApplication_조회]
@점포코드			AS VARCHAR(10)
,@신청일자시작		AS VARCHAR(8)
,@신청일자종료		AS VARCHAR(8)
,@도전부문			AS VARCHAR(2)
,@신청상태			AS VARCHAR(4)
AS
BEGIN
	
	SET NOCOUNT ON;

		BEGIN	
			SELECT
				W.신청일자					, HU.본부						, HU.본부명				, HU.지점			
				, HU.지점명					, HU4.사원코드 MP사번			, HU4.사원명 MP명		, W.사원코드 도전Mentee		
				, HU.사원명 도전Mentee명	, HU.위촉일자					, W.도전부분			, W.도전일자		
				, HU2.사원코드 신청사원코드	, HU2.사원명 신청사원명			, W.신청상태			, W.승인사원코드		
				, HU3.사원명 승인사원명		, W.승인일자
			FROM Promotion_w_신청관리 W
			INNER JOIN 사원마스터v HU on W.사원코드 = HU.사원코드
			INNER JOIN F_ORG_TopDown(@점포코드) ORG on HU.직상점포코드 = ORG.점포코드 
			INNER JOIN 사원마스터v HU2 on W.등록사원코드 = HU2.사원코드
			LEFT OUTER JOIN 사원마스터v HU3 on W.승인사원코드 = HU3.사원코드
			LEFT OUTER JOIN 사원마스터v hu4 on HU.MP사번 = hu4.사원코드
			WHERE 
				W.신청일자 BETWEEN @신청일자시작 AND @신청일자종료
				AND (
					CASE 
					WHEN ISNULL(@도전부문,'') <> '' THEN W.도전부분 ELSE '1'
					END
				) = 
				CASE 
					WHEN ISNULL(@도전부문,'') <> '' THEN @도전부문 ELSE '1'
				END
				AND (
					CASE 
					WHEN ISNULL(@신청상태,'') <> '' THEN W.신청상태 ELSE '1'
					END
				) = 
				CASE 
					WHEN ISNULL(@신청상태,'') <> '' THEN @신청상태 ELSE '1'
				END
			ORDER BY W.신청일자, 본부, 지점, MP사번, 도전Mentee

			
		END
	
    --WChallenge 신청현황 조회 ------------------------------//끝
END


