






-- =============================================
-- Author:		Y.H.Y
-- Create date: 2019.06.07
-- Description: interface 증권번호별 수수료내역 데이터 등록

-- MLK 측에서 PAY_001_월별 (ex. PAY_001_201903) 파일(확장자 없음) 보냄, 해당 파일 jsp로 읽어서 해당 프로시저에서 insert 처리한다. 
-- type		: 월batch
-- docu-id	: 수수료 - 001
-- 전문내역 : 증권번호별 수수료내역
-- 특이사항 : 증권번호별 수수료내역
-- =============================================
CREATE PROCEDURE [dbo].[P_INTERFACE_수수료001_증권번호별수수료내역]
@파일명						AS VARCHAR(50)
, @처리여부					AS VARCHAR(1)--MET 실DB로 이관여부
, @마감년월					AS VARCHAR(6)
, @증권번호					AS VARCHAR(10)
, @모집설계사코드			AS VARCHAR(8)
, @모집설계사명				AS VARCHAR(100)
, @계약년월					AS VARCHAR(6)
, @계약커미션구분코드		AS VARCHAR(1)
, @계약커미션구분명			AS VARCHAR(100)
, @수금설계사코드			AS VARCHAR(8)
, @수금설계사명				AS VARCHAR(100)
, @지급환수구분코드			AS VARCHAR(1)
, @지급환수구분명			AS VARCHAR(100)
, @환수구분코드				AS VARCHAR(1)
, @환수구분명				AS VARCHAR(100)
, @계약상태코드				AS VARCHAR(2)
, @계약상태명				AS VARCHAR(100)
, @계약상세상태코드			AS VARCHAR(4)
, @계약상세상태명			AS VARCHAR(100)
, @승환계약구분코드			AS VARCHAR(1)
, @승환계약구분명			AS VARCHAR(100)
, @신계약시점SC금액			AS NUMERIC(15, 0)
, @SC금액					AS NUMERIC(15, 0)
, @CS모집설계사구분코드		AS VARCHAR(1)
, @CS모집설계사구분명		AS VARCHAR(100)
, @수당분배율				AS NUMERIC(8, 3)
, @지급설계사코드			AS VARCHAR(8)
, @지급설계사명				AS VARCHAR(100)
, @FSR산출커미션			AS NUMERIC(15, 0)
, @FSR지급커미션			AS NUMERIC(15, 0)
, @FSR커미션지급율			AS NUMERIC(6, 3)
, @FSR부활커미션			AS NUMERIC(15, 0)
, @FSR환수커미션			AS NUMERIC(15, 0)
, @최종납입횟수				AS NUMERIC(5, 0)
, @당월납입횟수				AS NUMERIC(5, 0)
, @FSR커미션누적지급율		AS NUMERIC(6, 3)
, @유지회차					AS NUMERIC(5, 0)
, @예상환수SC금액			AS NUMERIC(15, 0)
, @수당분배율_1				AS NUMERIC(8, 3)
, @상품코드					AS VARCHAR(5)
, @승환환수율				AS NUMERIC(6, 3)
, @등록일자					AS DATETIME


AS
BEGIN
	
	SET NOCOUNT OFF;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	BEGIN
		INSERT INTO INTERFACE_수수료001_증권번호별수수료내역(
				파일명					, 처리여부				, 마감년월				, 증권번호				, 모집설계사코드
				, 모집설계사명			, 계약년월				, 계약커미션구분코드	, 계약커미션구분명		, 수금설계사코드
				, 수금설계사명			, 지급환수구분코드		, 지급환수구분명		, 환수구분코드			, 환수구분명
				, 계약상태코드			, 계약상태명			, 계약상세상태코드		, 계약상세상태명		, 승환계약구분코드
				, 승환계약구분명		, 신계약시점SC금액		, SC금액				, CS모집설계사구분코드	, CS모집설계사구분명
				, 수당분배율			, 지급설계사코드		, 지급설계사명			, FSR산출커미션			, FSR지급커미션
				, FSR커미션지급율		, FSR부활커미션			, FSR환수커미션			, 최종납입횟수			, 당월납입횟수
				, FSR커미션누적지급율	, 유지회차				, 예상환수SC금액		, 수당분배율_1			, 상품코드
				, 승환환수율			, 등록일자
		) VALUES (
				@파일명					, @처리여부				, @마감년월				, @증권번호				, @모집설계사코드
				, @모집설계사명			, @계약년월				, @계약커미션구분코드	, @계약커미션구분명		, @수금설계사코드
				, @수금설계사명			, @지급환수구분코드		, @지급환수구분명		, @환수구분코드			, @환수구분명
				, @계약상태코드			, @계약상태명			, @계약상세상태코드		, @계약상세상태명		, @승환계약구분코드
				, @승환계약구분명		, @신계약시점SC금액		, @SC금액				, @CS모집설계사구분코드	, @CS모집설계사구분명
				, @수당분배율			, @지급설계사코드		, @지급설계사명			, @FSR산출커미션		, @FSR지급커미션
				, @FSR커미션지급율		, @FSR부활커미션		, @FSR환수커미션		, @최종납입횟수			, @당월납입횟수
				, @FSR커미션누적지급율	, @유지회차				, @예상환수SC금액		, @수당분배율_1			, @상품코드
				, @승환환수율			, GETDATE()
		)
	END

	SELECT @@ERROR -- 0 정상 결과값 출력
	SELECT @@ROWCOUNT-- 기대하는 값은 1 이지만 @@ERROR의 영향으로 0 출력

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END

