





-- =============================================
-- Author:		Y.H.Y
-- Create date: 2019.05.10
-- Description: interface 보유계약 데이터 등록

-- MLK 측에서 CON_002_주별 (ex. CON_002_20180508) 파일(확장자 없음) 보냄, 해당 파일 jsp로 읽어서 해당 프로시저에서 insert 처리한다. 
-- type		: 주batch (weekly)
-- docu-id	: 계약 - 002
-- 전문내역 : 보유계약
-- 특이사항 : 보유계약
-- =============================================
CREATE PROCEDURE [dbo].[P_INTERFACE_계약002_보유계약_등록]
@파일명						AS VARCHAR(50)
, @처리여부					AS VARCHAR(1)	--MET 실DB로 이관여부
, @증권번호					AS VARCHAR(10)
, @모집설계사코드			AS VARCHAR(8)
, @수금설계사코드			AS VARCHAR(8)
, @계약상태					AS VARCHAR(3)
, @계약일자					AS VARCHAR(8)
, @상품코드					AS VARCHAR(5)
, @상품명					AS VARCHAR(100)
, @납입주기					AS VARCHAR(2)
, @납입방법					AS VARCHAR(2)
, @납입기간					AS VARCHAR(4)
, @보험기간					AS VARCHAR(4)
, @계약자명					AS VARCHAR(50)
, @계약자주민번호			AS VARCHAR(13)
, @휴대폰지역번호			AS VARCHAR(4)
, @휴대폰국번호				AS VARCHAR(4)
, @휴대폰개별번호			AS VARCHAR(4)
, @우편번호1				AS VARCHAR(3)
, @우편번호2				AS VARCHAR(3)
, @우편번호주소				AS VARCHAR(250)
, @기타주소					AS VARCHAR(150)
, @피보험자성명				AS VARCHAR(50)
, @피보험자주민번호			AS VARCHAR(13)
, @피보험자우편번호1		AS VARCHAR(3)
, @피보험자우편번호2		AS VARCHAR(3)
, @피보험자우편번호주소		AS VARCHAR(250)
, @피보험자기타주소			AS VARCHAR(150)
, @계약자와관계				AS VARCHAR(2)
, @종피보험자1성명			AS VARCHAR(50)
, @종피보험자2성명			AS VARCHAR(50)
, @통화구분					AS VARCHAR(3)
, @총보험료					AS NUMERIC(15, 0)
, @원환산보험료				AS NUMERIC(15, 0)
, @월납초회보험료			AS NUMERIC(15, 0)
, @환산P1차					AS NUMERIC(15, 0)
, @가입금액					AS NUMERIC(15, 0)
, @이체희망일				AS VARCHAR(2)
, @갱신여부					AS VARCHAR(1)
, @등록일자					AS DATETIME	


AS
BEGIN
	
	SET NOCOUNT OFF;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	BEGIN
		

		INSERT INTO INTERFACE_계약002_보유계약(
				파일명				, 처리여부				, 증권번호			, 모집설계사코드	, 수금설계사코드
				, 계약상태			, 계약일자				, 상품코드			, 상품명			, 납입주기
				, 납입방법			, 납입기간				, 보험기간			, 계약자명			, 계약자주민번호
				, 휴대폰지역번호	, 휴대폰국번호			, 휴대폰개별번호	, 우편번호1			, 우편번호2
				, 우편번호주소		, 기타주소				, 피보험자성명		, 피보험자주민번호	, 피보험자우편번호1
				, 피보험자우편번호2	, 피보험자우편번호주소	, 피보험자기타주소	, 계약자와관계		, 종피보험자1성명
				, 종피보험자2성명	, 통화구분				, 총보험료			, 원환산보험료		, 월납초회보험료
				, 환산P1차			, 가입금액				, 이체희망일		, 갱신여부			, 등록일자
		) VALUES (
				@파일명				, @처리여부				, @증권번호			, @모집설계사코드	, @수금설계사코드
				, @계약상태			, @계약일자				, @상품코드			, @상품명			, @납입주기
				, @납입방법			, @납입기간				, @보험기간			, @계약자명			, @계약자주민번호
				, @휴대폰지역번호	, @휴대폰국번호			, @휴대폰개별번호	, @우편번호1		, @우편번호2
				, @우편번호주소		, @기타주소				, @피보험자성명		, @피보험자주민번호	, @피보험자우편번호1
				, @피보험자우편번호2, @피보험자우편번호주소	, @피보험자기타주소	, @계약자와관계		, @종피보험자1성명
				, @종피보험자2성명	, @통화구분				, @총보험료			, @원환산보험료		, @월납초회보험료
				, @환산P1차			, @가입금액				, @이체희망일		, @갱신여부			, GETDATE()
		)
		
	END

	SELECT @@ERROR -- 0 정상 결과값 출력
	SELECT @@ROWCOUNT-- 기대하는 값은 1 이지만 @@ERROR의 영향으로 0 출력

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END

