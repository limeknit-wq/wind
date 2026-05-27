







-- =============================================
-- Author:		Y.H.Y
-- Create date: 2019.05.11
-- Description: interface 실효 및 연체정보 등록

-- MLK 측에서 CON_004_월별 (ex. CON_004_201803) 파일(확장자 없음) 보냄, 해당 파일 jsp로 읽어서 해당 프로시저에서 insert 처리한다. 
-- type		: 월batch
-- docu-id	: 계약 - 004
-- 전문내역 : 실효 및 연체 정보
-- 특이사항 : 당월 실효 및 연체정보
-- =============================================
CREATE PROCEDURE [dbo].[P_INTERFACE_계약004_실효및연체정보_등록]
@파일명					AS VARCHAR(50)
, @처리여부				AS VARCHAR(1)	--MET 실DB로 이관여부
, @마감년월				AS VARCHAR(6)
, @구분					AS VARCHAR(1)
, @증권번호				AS VARCHAR(10)
, @계약일자				AS VARCHAR(8)
, @영수일자				AS VARCHAR(8)
, @최종납월				AS VARCHAR(6)
, @최종납회				AS NUMERIC(3, 0)
, @모집지점코드			AS VARCHAR(6)
, @모집자코드			AS VARCHAR(8)
, @계약자명				AS VARCHAR(50)
, @계약자주민번호		AS VARCHAR(13)
, @보험종류명			AS VARCHAR(100)
, @합계보험료			AS NUMERIC(15, 0)
, @이체희망일			AS VARCHAR(2)
, @이체은행코드			AS VARCHAR(3)
, @예금주명				AS VARCHAR(50)
, @미이체사유			AS VARCHAR(100)
, @자택전화지역번호		AS VARCHAR(4)
, @자택전화국번호		AS VARCHAR(4)
, @자택전화개별번호		AS VARCHAR(4)
, @직장전화지역번호		AS VARCHAR(4)
, @직장전화국번호		AS VARCHAR(4)
, @직장전화개별번호		AS VARCHAR(4)
, @휴대폰통신사번호		AS VARCHAR(4)
, @휴대폰국번호			AS VARCHAR(4)
, @휴대폰개별번호		AS VARCHAR(4)
, @등록일자				AS DATETIME


AS
BEGIN
	
	SET NOCOUNT OFF;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;	

	BEGIN
		

		INSERT INTO INTERFACE_계약004_실효및연체정보(
				파일명				, 처리여부			, 마감년월			, 구분				, 증권번호
				, 계약일자			, 영수일자			, 최종납월			, 최종납회			, 모집지점코드
				, 모집자코드		, 계약자명			, 계약자주민번호	, 보험종류명		, 합계보험료
				, 이체희망일		, 이체은행코드		, 예금주명			, 미이체사유		, 자택전화지역번호
				, 자택전화국번호	, 자택전화개별번호	, 직장전화지역번호	, 직장전화국번호	, 직장전화개별번호
				, 휴대폰통신사번호	, 휴대폰국번호		, 휴대폰개별번호	, 등록일자
		) VALUES (
				@파일명				, @처리여부			, @마감년월			, @구분				, @증권번호
				, @계약일자			, @영수일자			, @최종납월			, @최종납회			, @모집지점코드
				, @모집자코드		, @계약자명			, @계약자주민번호	, @보험종류명		, @합계보험료
				, @이체희망일		, @이체은행코드		, @예금주명			, @미이체사유		, @자택전화지역번호
				, @자택전화국번호	, @자택전화개별번호	, @직장전화지역번호	, @직장전화국번호	, @직장전화개별번호
				, @휴대폰통신사번호	, @휴대폰국번호		, @휴대폰개별번호	, GETDATE()
		)
		
	END

	SELECT @@ERROR -- 0 정상 결과값 출력
	SELECT @@ROWCOUNT-- 기대하는 값은 1 이지만 @@ERROR의 영향으로 0 출력

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END

