








-- =============================================
-- Author:		Y.H.Y
-- Create date: 2019.06.07
-- Description: interface 인별 성적/수수료 내역 데이터 등록

-- MLK 측에서 PAY_003_월별 (ex. PAY_003_201903) 파일(확장자 없음) 보냄, 해당 파일 jsp로 읽어서 해당 프로시저에서 insert 처리한다. 
-- type		: 월batch
-- docu-id	: 수수료 - 003
-- 전문내역 : 인별 성적/수수료 내역
-- 특이사항 : 인별 성적/수수료 내역
-- =============================================
CREATE PROCEDURE [dbo].[P_INTERFACE_수수료003_인별성적수수료내역]
@파일명					AS VARCHAR(50)
, @처리여부				AS VARCHAR(1)--MET 실DB로 이관여부
, @마감년월				AS VARCHAR(6)
, @설계사코드			AS VARCHAR(8)
, @직책명				AS VARCHAR(100)
, @위촉일자				AS VARCHAR(8)
, @해촉일자				AS VARCHAR(8)
, @모집MC				AS NUMERIC(15, 0)
, @환수MC				AS NUMERIC(15, 0)
, @부활MC				AS NUMERIC(15, 0)
, @당월NMC				AS NUMERIC(15, 0)
, @확정유지율2_25회차	AS NUMERIC(8, 3)
, @지급금액				AS NUMERIC(15, 0)
, @환수금액				AS NUMERIC(15, 0)
, @등록일자				AS DATETIME


AS
BEGIN
	
	SET NOCOUNT OFF;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	BEGIN
		INSERT INTO INTERFACE_수수료003_인별성적수수료내역(
				파일명		, 처리여부				, 마감년월	, 설계사코드	, 직책명
				, 위촉일자	, 해촉일자				, 모집MC	, 환수MC		, 부활MC
				, 당월NMC	, 확정유지율2_25회차	, 지급금액	, 환수금액		, 등록일자
		) VALUES (
				@파일명		, @처리여부				, @마감년월	, @설계사코드	, @직책명
				, @위촉일자	, @해촉일자				, @모집MC	, @환수MC		, @부활MC
				, @당월NMC	, @확정유지율2_25회차	, @지급금액	, @환수금액		, GETDATE()
		)
	END

	SELECT @@ERROR -- 0 정상 결과값 출력
	SELECT @@ROWCOUNT-- 기대하는 값은 1 이지만 @@ERROR의 영향으로 0 출력

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END

