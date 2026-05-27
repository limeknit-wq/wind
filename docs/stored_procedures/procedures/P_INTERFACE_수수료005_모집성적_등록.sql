





-- =============================================
-- Author:		Y.H.Y
-- Create date: 2019.05.24
-- Description: interface 모집성적 데이터 등록

-- MLK 측에서 PAY_005_월별 (ex. PAY_005_201903) 파일(확장자 없음) 보냄, 해당 파일 jsp로 읽어서 해당 프로시저에서 insert 처리한다. 
-- type		: 월batch
-- docu-id	: 수수료 - 005
-- 전문내역 : 모집성적
-- 특이사항 : 
-- =============================================
CREATE PROCEDURE [dbo].[P_INTERFACE_수수료005_모집성적_등록]
@파일명					AS VARCHAR(50)
, @처리여부				AS VARCHAR(1)--MET 실DB로 이관여부
, @마감년월				AS VARCHAR(6)
, @설계사코드			AS VARCHAR(8)
, @증권번호				AS VARCHAR(10)
, @계약일자				AS VARCHAR(8)
, @CS배분율				AS NUMERIC(4,2)
, @보종코드				AS VARCHAR(5)
, @보종명				AS VARCHAR(255)
, @납입주기코드			AS VARCHAR(2)
, @납입주기명			AS VARCHAR(10)
, @계약자명				AS VARCHAR(100)
, @합계보험료			AS NUMERIC(15, 0)
, @모집MC				AS NUMERIC(15, 0)
, @최종납입횟수			AS NUMERIC(5, 0)
, @대체계약구분코드		AS VARCHAR(1)
, @대체계약구분			AS VARCHAR(15)
, @대체환수율			AS NUMERIC(6, 3)
, @본인계약여부			AS VARCHAR(1)
, @고액계약여부			AS VARCHAR(1)
, @등록일자				AS DATETIME	


AS
BEGIN
	
	SET NOCOUNT OFF;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	BEGIN
		INSERT INTO INTERFACE_수수료005_모집성적(
				파일명				, 처리여부		, 마감년월		, 설계사코드		, 증권번호
				, 계약일자			, CS배분율		, 보종코드		, 보종명			, 납입주기코드
				, 납입주기명		, 계약자명		, 합계보험료	, 모집MC			, 최종납입횟수
				, 대체계약구분코드	, 대체계약구분	, 대체환수율	, 본인계약여부		, 고액계약여부
				, 등록일자
		) VALUES (
				@파일명				, @처리여부		, @마감년월		, @설계사코드		, @증권번호
				, @계약일자			, @CS배분율		, @보종코드		, @보종명			, @납입주기코드
				, @납입주기명		, @계약자명		, @합계보험료	, @모집MC			, @최종납입횟수
				, @대체계약구분코드	, @대체계약구분	, @대체환수율	, @본인계약여부		, @고액계약여부
				, GETDATE()
		)
	END

	SELECT @@ERROR -- 0 정상 결과값 출력
	SELECT @@ROWCOUNT-- 기대하는 값은 1 이지만 @@ERROR의 영향으로 0 출력

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END

