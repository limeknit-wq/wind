









-- =============================================
-- Author:		Y.H.Y
-- Create date: 2019.06.07
-- Description: interface 인별유지율 데이터 등록

-- MLK 측에서 PAY_004_월별 (ex. PAY_004_201903) 파일(확장자 없음) 보냄, 해당 파일 jsp로 읽어서 해당 프로시저에서 insert 처리한다. 
-- type		: 월batch
-- docu-id	: 수수료 - 004
-- 전문내역 : 인별유지율
-- 특이사항 : 인별유지율
-- =============================================
CREATE PROCEDURE [dbo].[P_INTERFACE_수수료004_인별유지율]
@파일명						AS VARCHAR(50)
, @처리여부					AS VARCHAR(1)--MET 실DB로 이관여부
, @마감년월					AS VARCHAR(6)
, @설계사코드				AS VARCHAR(8)
, @설계사명					AS VARCHAR(100)
, @모집2_25회_확정			AS NUMERIC(15, 0)
, @유지2_25회_확정			AS NUMERIC(15, 0)
, @유지율2_25회_확정		AS NUMERIC(8, 3)
, @모집2_6회_응당			AS NUMERIC(15, 0)
, @유지2_6회_응당			AS NUMERIC(15, 0)
, @유지율2_6회_응당			AS NUMERIC(8, 3)
, @등록일자					AS DATETIME


AS
BEGIN
	
	SET NOCOUNT OFF;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	BEGIN
		INSERT INTO INTERFACE_수수료004_인별유지율(
				파일명				, 처리여부			, 마감년월				, 설계사코드		, 설계사명
				, 모집2_25회_확정	, 유지2_25회_확정	, 유지율2_25회_확정		, 모집2_6회_응당	, 유지2_6회_응당
				, 유지율2_6회_응당	, 등록일자
		) VALUES (
				@파일명				, @처리여부			, @마감년월				, @설계사코드		, @설계사명
				, @모집2_25회_확정	, @유지2_25회_확정	, @유지율2_25회_확정	, @모집2_6회_응당	, @유지2_6회_응당
				, @유지율2_6회_응당	, GETDATE()
		)
	END

	SELECT @@ERROR -- 0 정상 결과값 출력
	SELECT @@ROWCOUNT-- 기대하는 값은 1 이지만 @@ERROR의 영향으로 0 출력

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END

