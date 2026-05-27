





-- ==================================================
-- Author:      Y.H.Y
-- Create date: 2019-05-27
-- Description: 인사관리 Promotion Tab W-challenge 연도별 조회
-- 
-- ==================================================
CREATE PROCEDURE [dbo].[P_SawonRegPgm_Promotion_Wchallenge_조회]
@사원코드				AS VARCHAR(10)


AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

		BEGIN	

			BEGIN
				SELECT
					HU.본부						, HU.본부명			, HU.지점				, HU.지점명			
					, W.모집사원코드 사원코드	, HU.사원명			, 도전일자				, W.도전부문		
					, W.누적성공주차			, W3.구분			, W.청약철회반송		, W.유지율2_6응당		
					, W.유지율2_7확정			, W.유지율2_13확정	, W.최종평가			, W.수정사원코드	
					, W.수정일자
				FROM Promotion_w_평가현황 W
				LEFT OUTER JOIN Promotion_w_예외사항 W3			ON W.모집사원코드	= W3.사원코드
				LEFT OUTER JOIN 사원마스터V HU					ON W.모집사원코드	= HU.사원코드
				WHERE	
					W.모집사원코드	= @사원코드	--MENTEE
					AND W.최종평가 = 'Y'		--wchallenge 평가현황에서 최종평가 된 경우

				
			END
			
			
		END
	
    --P_SawonRegPgm_Promotion_Wchallenge_조회 ------------------------------//끝
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END


