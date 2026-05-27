










-- =============================================
-- Author:		Y.H.Y
-- Create date: 2019.06.07
-- Description: interface 대체계약(기계약) 데이터 등록

-- MLK 측에서 PAY_006_월별 (ex. PAY_006_201903) 파일(확장자 없음) 보냄, 해당 파일 jsp로 읽어서 해당 프로시저에서 insert 처리한다. 
-- type		: 월batch
-- docu-id	: 수수료 - 006
-- 전문내역 : 대체계약(기계약)
-- 특이사항 : 대체계약(기계약)
-- =============================================
CREATE PROCEDURE [dbo].[P_INTERFACE_수수료006_대체계약_기계약]
@파일명							AS VARCHAR(50)
, @처리여부						AS VARCHAR(1)--MET 실DB로 이관여부
, @마감년월						AS VARCHAR(6)
, @설계사코드					AS VARCHAR(8)
, @대체계약구분코드				AS VARCHAR(1)
, @대체계약구분					AS VARCHAR(15)
, @증권번호						AS VARCHAR(10)
, @상품코드						AS VARCHAR(5)
, @상품명						AS VARCHAR(100)
, @계약일자						AS VARCHAR(8)
, @계약자명						AS VARCHAR(100)
, @주피보험자명					AS VARCHAR(100)
, @MC							AS NUMERIC(15, 0)
, @기계약대체환수금액			AS NUMERIC(15, 0)
, @승환환수율					AS NUMERIC(6, 3)
, @환수금액						AS NUMERIC(15, 0)
, @부활금액						AS NUMERIC(15, 0)
, @기계약증권번호				AS VARCHAR(10)
, @기계약일자					AS VARCHAR(8)
, @기계약상품코드				AS VARCHAR(5)
, @기계약상품명					AS VARCHAR(100)
, @기계약계약자명				AS VARCHAR(100)
, @기계약피보험자명				AS VARCHAR(100)
, @기계약계약상세상태코드		AS VARCHAR(4)
, @기계약계약상세상태명			AS VARCHAR(100)
, @기계약유지회차				AS NUMERIC(4, 0)
, @최종납입년월					AS VARCHAR(6)
, @기계약소멸일자				AS VARCHAR(8)
, @실효일자						AS VARCHAR(8)
, @등록일자						AS DATETIME


AS
BEGIN
	
	SET NOCOUNT OFF;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	BEGIN
		INSERT INTO INTERFACE_수수료006_대체계약_기계약(
				파일명				, 처리여부			, 마감년월			, 설계사코드				, 대체계약구분코드
				, 대체계약구분		, 증권번호			, 상품코드			, 상품명					, 계약일자
				, 계약자명			, 주피보험자명		, MC				, 기계약대체환수금액		, 승환환수율
				, 환수금액			, 부활금액			, 기계약증권번호	, 기계약일자				, 기계약상품코드
				, 기계약상품명		, 기계약계약자명	, 기계약피보험자명	, 기계약계약상세상태코드	, 기계약계약상세상태명
				, 기계약유지회차	, 최종납입년월		, 기계약소멸일자	, 실효일자					, 등록일자
		) VALUES (
				@파일명				, @처리여부			, @마감년월			, @설계사코드				, @대체계약구분코드
				, @대체계약구분		, @증권번호			, @상품코드			, @상품명					, @계약일자
				, @계약자명			, @주피보험자명		, @MC				, @기계약대체환수금액		, @승환환수율
				, @환수금액			, @부활금액			, @기계약증권번호	, @기계약일자				, @기계약상품코드
				, @기계약상품명		, @기계약계약자명	, @기계약피보험자명	, @기계약계약상세상태코드	, @기계약계약상세상태명
				, @기계약유지회차	, @최종납입년월		, @기계약소멸일자	, @실효일자					, GETDATE()
		)
	END

	SELECT @@ERROR -- 0 정상 결과값 출력
	SELECT @@ROWCOUNT-- 기대하는 값은 1 이지만 @@ERROR의 영향으로 0 출력

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END

