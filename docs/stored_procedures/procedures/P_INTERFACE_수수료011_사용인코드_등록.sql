






-- =============================================
-- Author:		Y.H.Y
-- Create date: 2019.05.24
-- Description: interface 사용인 코드 데이터 등록

-- MLK 측에서 PAY_011_일별 (ex. PAY_011_20190519) 파일(확장자 없음) 보냄, 해당 파일 jsp로 읽어서 해당 프로시저에서 insert 처리한다. 
-- type		: 일batch
-- docu-id	: 수수료 - 011
-- 전문내역 : 사용인 코드
-- 특이사항 : 
-- =============================================
CREATE PROCEDURE [dbo].[P_INTERFACE_수수료011_사용인코드_등록]
@파일명				AS VARCHAR(50)
, @처리여부			AS VARCHAR(1)--MET 실DB로 이관여부
, @성명				AS VARCHAR(100)
, @주민번호			AS VARCHAR(100)
, @사용인코드		AS VARCHAR(100)
, @위촉일자			AS VARCHAR(100)
, @해촉일자			AS VARCHAR(100)
, @지사코드			AS VARCHAR(100)
, @비고				AS VARCHAR(100)
, @등록일자			AS DATETIME


AS
BEGIN
	
	SET NOCOUNT OFF;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	BEGIN
		

		INSERT INTO INTERFACE_수수료011_사용인코드(
				파일명		, 처리여부	, 성명		, 주민번호	, 사용인코드
				, 위촉일자	, 해촉일자	, 지사코드	, 비고		, 등록일자
		) VALUES (
				@파일명		, @처리여부	, @성명		, @주민번호	, @사용인코드
				, @위촉일자	, @해촉일자	, @지사코드	, @비고		, GETDATE()
		)
		
	END

	SELECT @@ERROR -- 0 정상 결과값 출력
	SELECT @@ROWCOUNT-- 기대하는 값은 1 이지만 @@ERROR의 영향으로 0 출력

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END

