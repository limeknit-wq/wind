







-- ==================================================
-- Author:      Y.H.Y
-- Create date: 2019-04-23
-- Description: 채권압류 내역 상세조회

-- 
-- ==================================================
CREATE PROCEDURE [dbo].[P_AccBondMag_채권압류상세_조회]
@압류일련번호		AS INT



AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

		BEGIN	
			SELECT 
				압류일련번호		, HU.본부		, HU.본부명		, HU.지점			, HU.지점명			
				, S.사원코드		, HU.사원명		, 압류년월		, 압류구분			, 수수료발생액
				, 당월청구금액		, 당월압류금액	, 처리일자		, S.등록사원코드	, S.등록일자
				, S.수정사원코드	, S.수정일자
				,S.작업구분
			FROM	경리_외부채권압류관리_상세(nolock) S
			INNER JOIN 사원마스터V HU				ON S.사원코드 = HU.사원코드
			WHERE	압류일련번호 = @압류일련번호
			ORDER BY 압류년월
		END
	
    --채권압류 내역 상세조회 ------------------------------//끝
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END


