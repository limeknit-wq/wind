






-- =============================================
-- Author:		Y.H.Y
-- Create date: 2019.05.11
-- Description: interface 입금리스트(수금) 등록

-- MLK 측에서 CON_003_일별 (ex. CON_003_20180301) 파일(확장자 없음) 보냄, 해당 파일 jsp로 읽어서 해당 프로시저에서 insert 처리한다. 
-- type		: 일batch
-- docu-id	: 계약 - 003
-- 전문내역 : 입금리스트(수금)
-- 특이사항 : 입금(수금) 리스트
-- =============================================
CREATE PROCEDURE [dbo].[P_INTERFACE_계약003_입금리스트수금_등록]
@파일명				AS VARCHAR(50)
, @처리여부			AS VARCHAR(1)	--MET 실DB로 이관여부
, @증권번호			AS VARCHAR(10)
, @최종납입회차		AS NUMERIC(3, 0)
, @최종납입월도		AS VARCHAR(6)
, @납입일자			AS VARCHAR(8)
, @통화구분			AS VARCHAR(3)
, @입금보험료		AS NUMERIC(15, 0)
, @원환산보험료		AS NUMERIC(15, 0)
, @납입경로코드		AS VARCHAR(2)
, @납입방법			AS VARCHAR(2)
, @이체일자			AS VARCHAR(2)
, @수금설계사코드	AS VARCHAR(8)
, @취소일자			AS VARCHAR(8)
, @등록일자			AS DATETIME


AS
BEGIN
	
	SET NOCOUNT OFF;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	BEGIN
		

		INSERT INTO INTERFACE_계약003_입금리스트_수금(
				파일명		, 처리여부		, 증권번호			, 최종납입회차	, 최종납입월도
				, 납입일자	, 통화구분		, 입금보험료		, 원환산보험료	, 납입경로코드
				, 납입방법	, 이체일자		, 수금설계사코드	, 취소일자		, 등록일자
		) VALUES (
				@파일명		, @처리여부		, @증권번호			, @최종납입회차	, @최종납입월도
				, @납입일자	, @통화구분		, @입금보험료		, @원환산보험료	, @납입경로코드
				, @납입방법	, @이체일자		, @수금설계사코드	, @취소일자		, GETDATE()
		)
		
	END

	SELECT @@ERROR -- 0 정상 결과값 출력
	SELECT @@ROWCOUNT-- 기대하는 값은 1 이지만 @@ERROR의 영향으로 0 출력

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END

