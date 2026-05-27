












-- =============================================
-- Author:		Y.H.Y
-- Create date: 2019.06.07
-- Description: interface 환수부활성적 데이터 등록

-- MLK 측에서 PAY_008_월별 (ex. PAY_008_201903) 파일(확장자 없음) 보냄, 해당 파일 jsp로 읽어서 해당 프로시저에서 insert 처리한다. 
-- type		: 월batch
-- docu-id	: 수수료 - 008
-- 전문내역 : 환수부활성적
-- 특이사항 : 환수부활성적
-- =============================================
CREATE PROCEDURE [dbo].[P_INTERFACE_수수료008_환수부활성적]
@파일명						AS VARCHAR(50)
, @처리여부					AS VARCHAR(1)--MET 실DB로 이관여부
, @마감년월					AS VARCHAR(6)
, @환수구분코드				AS VARCHAR(1)
, @환수구분					AS VARCHAR(100)
, @설계사코드				AS VARCHAR(8)
, @증권번호					AS VARCHAR(10)
, @계약일자					AS VARCHAR(8)
, @상품코드					AS VARCHAR(5)
, @상품명					AS VARCHAR(100)
, @계약자명					AS VARCHAR(100)
, @계약상세상태코드			AS VARCHAR(4)
, @계약상세상태명			AS VARCHAR(100)
, @최종납입년월				AS VARCHAR(6)
, @소멸일자					AS VARCHAR(8)
, @유지회차					AS NUMERIC(5, 0)
, @대체계약구분코드			AS VARCHAR(1)
, @대체계약구분				AS VARCHAR(100)
, @대체환수율				AS NUMERIC(6, 3)
, @익월환수금액				AS NUMERIC(15, 0)
, @당월환수금액				AS NUMERIC(15, 0)
, @부활금액					AS NUMERIC(15, 0)
, @등록일자					AS DATETIME


AS
BEGIN
	
	SET NOCOUNT OFF;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	BEGIN
		INSERT INTO INTERFACE_수수료008_환수부활성적(
				파일명			, 처리여부			, 마감년월			, 환수구분코드	, 환수구분
				, 설계사코드	, 증권번호			, 계약일자			, 상품코드		, 상품명
				, 계약자명		, 계약상세상태코드	, 계약상세상태명	, 최종납입년월	, 소멸일자
				, 유지회차		, 대체계약구분코드	, 대체계약구분		, 대체환수율	, 익월환수금액
				, 당월환수금액	, 부활금액			, 등록일자
		) VALUES (
				@파일명			, @처리여부			, @마감년월			, @환수구분코드	, @환수구분
				, @설계사코드	, @증권번호			, @계약일자			, @상품코드		, @상품명
				, @계약자명		, @계약상세상태코드	, @계약상세상태명	, @최종납입년월	, @소멸일자
				, @유지회차		, @대체계약구분코드	, @대체계약구분		, @대체환수율	, @익월환수금액
				, @당월환수금액	, @부활금액			, GETDATE()
		)
	END

	SELECT @@ERROR -- 0 정상 결과값 출력
	SELECT @@ROWCOUNT-- 기대하는 값은 1 이지만 @@ERROR의 영향으로 0 출력

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END

