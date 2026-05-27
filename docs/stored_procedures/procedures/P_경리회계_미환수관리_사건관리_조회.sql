








-- ==================================================
-- Author:      Y.H.Y
-- Create date: 2019-05-02
-- Description: 경리회계 미환수관리 사건관리 조회

-- 사건구분 : 공통코드(IS1426, 미환수 사건구분) - 01:피소, 02:민사, 03:강제집행, 04:형사, 05:파산, 06:회생
-- ==================================================
CREATE PROCEDURE [dbo].[P_경리회계_미환수관리_사건관리_조회]
@사원코드			AS VARCHAR(10)



AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

		BEGIN	
			SELECT
				사원코드		, 일련번호	, 사건구분	, 의뢰일		, 법원접수일
				, 회차			, 심급		, 관할법원	, 사건번호		, 사건명
				, 청구금액		, 피고		, 판결결과	, 조정결과		, 확정일
				, 시효마감일	, 소취하일	, 취하이유	, 등록사원코드	, 등록일자
				, 수정사원코드	, 수정일자
			FROM Pay_미환수_사건관리
			WHERE 사원코드	= @사원코드
		END
	
    --P_경리회계_미환수관리_사건관리_조회 ------------------------------//끝
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END


