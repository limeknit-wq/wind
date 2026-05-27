











-- =============================================
-- Author:		Y.H.Y
-- Create date: 2019.06.07
-- Description: interface 계약상태변경 데이터 등록

-- MLK 측에서 PAY_007_월별 (ex. PAY_007_201903) 파일(확장자 없음) 보냄, 해당 파일 jsp로 읽어서 해당 프로시저에서 insert 처리한다. 
-- type		: 월batch
-- docu-id	: 수수료 - 007
-- 전문내역 : 계약상태변경
-- 특이사항 : 계약상태변경
-- =============================================
CREATE PROCEDURE [dbo].[P_INTERFACE_수수료007_계약상태변경]
@파일명						AS VARCHAR(50)
, @처리여부					AS VARCHAR(1)--MET 실DB로 이관여부
, @마감년월					AS VARCHAR(6)
, @증권번호					AS VARCHAR(10)
, @계약일자					AS VARCHAR(8)
, @보종코드					AS VARCHAR(5)
, @보종명					AS VARCHAR(100)
, @납입주기코드				AS VARCHAR(2)
, @납입주기명				AS VARCHAR(100)
, @납입상태코드				AS VARCHAR(2)
, @납입상태명				AS VARCHAR(100)
, @계약상태코드				AS VARCHAR(2)
, @계약상태					AS VARCHAR(100)
, @계약상세상태코드			AS VARCHAR(4)
, @계약상세상태명			AS VARCHAR(100)
, @설계사코드				AS VARCHAR(8)
, @수당분배율				AS NUMERIC(4, 3)
, @소멸일자					AS VARCHAR(8)
, @주보종소멸여부			AS VARCHAR(1)
, @주보종소멸여부명			AS VARCHAR(100)
, @실효일자					AS VARCHAR(8)
, @당월부활일자				AS VARCHAR(8)
, @당월MC금액				AS NUMERIC(15, 0)
, @전월MC금액				AS NUMERIC(15, 0)
, @합계보험료_변경전		AS NUMERIC(15, 0)
, @합계보험료_변경후		AS NUMERIC(15, 0)
, @변경여부					AS VARCHAR(1)
, @등록일자					AS DATETIME


AS
BEGIN
	
	SET NOCOUNT OFF;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	BEGIN
		INSERT INTO INTERFACE_수수료007_계약상태변경(
				파일명					, 처리여부		, 마감년월		, 증권번호			, 계약일자
				, 보종코드				, 보종명		, 납입주기코드	, 납입주기명		, 납입상태코드
				, 납입상태명			, 계약상태코드	, 계약상태		, 계약상세상태코드	, 계약상세상태명
				, 설계사코드			, 수당분배율	, 소멸일자		, 주보종소멸여부	, 주보종소멸여부명
				, 실효일자				, 당월부활일자	, 당월MC금액	, 전월MC금액		, 합계보험료_변경전
				, 합계보험료_변경후		, 변경여부		, 등록일자
		) VALUES (
				@파일명					, @처리여부		, @마감년월		, @증권번호			, @계약일자
				, @보종코드				, @보종명		, @납입주기코드	, @납입주기명		, @납입상태코드
				, @납입상태명			, @계약상태코드	, @계약상태		, @계약상세상태코드	, @계약상세상태명
				, @설계사코드			, @수당분배율	, @소멸일자		, @주보종소멸여부	, @주보종소멸여부명
				, @실효일자				, @당월부활일자	, @당월MC금액	, @전월MC금액		, @합계보험료_변경전
				, @합계보험료_변경후	, @변경여부		, GETDATE()
		)
	END

	SELECT @@ERROR -- 0 정상 결과값 출력
	SELECT @@ROWCOUNT-- 기대하는 값은 1 이지만 @@ERROR의 영향으로 0 출력

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END

