








-- =============================================
-- Author:		Y.H.Y
-- Create date: 2019.05.11
-- Description: interface 태아등재건 등록

-- MLK 측에서 CON_005_일별 (ex. CON_005_20180301) 파일(확장자 없음) 보냄, 해당 파일 jsp로 읽어서 해당 프로시저에서 insert 처리한다. 
-- type		: 일batch
-- docu-id	: 계약 - 005
-- 전문내역 : 태아등재건
-- 특이사항 : 태아등재로 인한 계약일자, 보험료 변경 반영건
-- =============================================
CREATE PROCEDURE [dbo].[P_INTERFACE_계약005_태아등재건_등록]
@파일명					AS VARCHAR(50)
, @처리여부				AS VARCHAR(1)	--MET 실DB로 이관여부
, @증권번호				AS VARCHAR(10)
, @모집자코드			AS VARCHAR(8)
, @모집자지점코드		AS VARCHAR(6)
, @변경신청일자			AS VARCHAR(8)
, @변경승인일자			AS VARCHAR(8)
, @계약변경코드			AS VARCHAR(4)
, @변경코드명			AS VARCHAR(100)
, @보종코드				AS VARCHAR(5)
, @변경전_합계보험료	AS NUMERIC(15, 0)
, @변경후_합계보험료	AS NUMERIC(15, 0)
, @변경전_MC			AS NUMERIC(15, 0)
, @변경후_MC			AS NUMERIC(15, 0)
, @변경전_계약일자		AS VARCHAR(8)
, @변경후_계약일자		AS VARCHAR(8)
, @등록일자				AS DATETIME


AS
BEGIN
	
	SET NOCOUNT OFF;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	BEGIN
		

		INSERT INTO INTERFACE_계약005_태아등재건(
				파일명					, 처리여부				, 증권번호		, 모집자코드	, 모집자지점코드
				, 변경신청일자			, 변경승인일자			, 계약변경코드	, 변경코드명	, 보종코드
				, 변경전_합계보험료		, 변경후_합계보험료		, 변경전_MC		, 변경후_MC		, 변경전_계약일자
				, 변경후_계약일자		, 등록일자
		) VALUES (
				@파일명					, @처리여부				, @증권번호		, @모집자코드	, @모집자지점코드
				, @변경신청일자			, @변경승인일자			, @계약변경코드	, @변경코드명	, @보종코드
				, @변경전_합계보험료	, @변경후_합계보험료	, @변경전_MC	, @변경후_MC	, @변경전_계약일자
				, @변경후_계약일자		, GETDATE()
		)
		
	END

	SELECT @@ERROR -- 0 정상 결과값 출력
	SELECT @@ROWCOUNT-- 기대하는 값은 1 이지만 @@ERROR의 영향으로 0 출력

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END

