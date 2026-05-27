








-- =============================================
-- Author:		Y.H.Y
-- Create date: 2019.05.02
-- Description:	경리회계 미환수관리 사건관리 저장


-- =============================================
CREATE PROCEDURE [dbo].[P_경리회계_미환수관리_사건관리_저장]
@MOD					AS VARCHAR(1)
, @사원코드				AS VARCHAR(10)
, @일련번호				AS BIGINT
, @사건구분				AS VARCHAR(3)	--공통코드(IS1426, 미환수 사건구분) - 01:피소, 02:민사, 03:강제집행, 04:형사, 05:파산, 06:회생
, @의뢰일				AS VARCHAR(8)
, @법원접수일			AS VARCHAR(8)
, @회차					AS VARCHAR(3)
, @심급					AS VARCHAR(15)
, @관할법원				AS VARCHAR(80)
, @사건번호				AS VARCHAR(100)
, @사건명				AS VARCHAR(100)
, @청구금액				AS NUMERIC(18, 0)
, @피고					AS VARCHAR(50)
, @판결결과				AS VARCHAR(50)
, @조정결과				AS VARCHAR(50)
, @확정일				AS VARCHAR(8)
, @시효마감일			AS VARCHAR(8)
, @소취하일				AS VARCHAR(8)
, @취하이유				AS VARCHAR(500)
, @등록사원코드			AS VARCHAR(10)
, @등록일자				AS DATETIME
, @수정사원코드			AS VARCHAR(10)
, @수정일자				AS DATETIME

AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	IF @MOD = 'I'
	BEGIN
		INSERT INTO 
			Pay_미환수_사건관리 
		( 
			사원코드	, 사건구분	, 의뢰일	, 법원접수일	, 회차		, 심급			, 관할법원
			, 사건번호	, 사건명	, 청구금액	, 피고			, 판결결과	, 조정결과		, 확정일
			, 시효마감일, 소취하일	, 취하이유	, 등록사원코드	, 등록일자	
		) VALUES (
			@사원코드		, @사건구분	, @의뢰일	, @법원접수일	, @회차		, @심급		, @관할법원
			, @사건번호		, @사건명	, @청구금액	, @피고			, @판결결과	, @조정결과	, @확정일
			, @시효마감일	, @소취하일	, @취하이유	, @등록사원코드	, GETDATE()
		)

	END--END IF @MOD = 'I'

	IF @MOD = 'U'
	BEGIN
		UPDATE 
			Pay_미환수_사건관리
		SET 
			사건구분			= @사건구분
			, 의뢰일			= @의뢰일
			, 법원접수일		= @법원접수일
			, 회차				= @회차
			, 심급				= @심급
			, 관할법원			= @관할법원
			, 사건번호			= @사건번호
			, 사건명			= @사건명
			, 청구금액			= @청구금액
			, 피고				= @피고
			, 판결결과			= @판결결과
			, 조정결과			= @조정결과
			, 확정일			= @확정일
			, 시효마감일		= @시효마감일
			, 소취하일			= @소취하일
			, 취하이유			= @취하이유
			, 수정사원코드		= @수정사원코드
			, 수정일자			= GETDATE()
		WHERE 일련번호 = @일련번호

	END--END IF @MOD = 'U'

	IF @MOD = 'D'
	BEGIN

		DELETE 
			Pay_미환수_사건관리 
		WHERE 일련번호 = @일련번호

		
	END--END IF @MOD = 'D'
   
   SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END

