






-- =============================================
-- Author:		Y.H.Y
-- Create date: 2019.05.01
-- Description:	경리회계 미환수관리 상세내역 저장


-- =============================================
CREATE PROCEDURE [dbo].[P_경리회계_미환수관리상세_저장]
@MOD					AS VARCHAR(1)
, @일련번호				AS NUMERIC(18, 0)
, @지급년월				AS VARCHAR(6)
, @발생년월				AS VARCHAR(6)
, @사원코드				AS VARCHAR(10)
, @미환수구분코드		AS VARCHAR(10)		--SY61(미환수발생환수구분) : 00000(자동생성),00001(본인입금),00002(보증보험)
, @상환금액				AS NUMERIC(18, 0)
, @환수금액				AS NUMERIC(18, 0)
, @수수료코드			AS VARCHAR(10)
, @보험사코드			AS VARCHAR(10)
, @증권번호				AS VARCHAR(50)
, @발생일자				AS VARCHAR(8)
, @작업구분				AS VARCHAR(10)		--미환수구분코드가 자동(00000) 이면 작업구분은 자동, 자동(00000) 이외이면 작업구분은 수기, 해당 SP는 '자동생성' 구분값이 올 수 없어서 수기로 진행.
, @비고					AS VARCHAR(255)
, @수정자				AS VARCHAR(15)
, @수정일자				AS DATETIME
, @등록자				AS VARCHAR(15)
, @등록일자				AS DATETIME

AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;	

	IF @MOD = 'I'
	BEGIN
		BEGIN
			INSERT INTO 
				Pay_미환수상세 
			( 
				지급년월	, 발생년월		, 사원코드		, 미환수구분코드	, 상환금액		
				, 환수금액	, 발생일자		, 작업구분		, 비고				, 등록자		
				, 등록일자
			) VALUES (
				@지급년월	, LEFT(@발생일자,6)		, @사원코드		, @미환수구분코드	, @상환금액
				, @환수금액	, @발생일자				, '수기'		, @비고				, @등록자		
				, GETDATE()

			)
		END
	END--END IF @MOD = 'I'

	IF @MOD = 'U'
	BEGIN
		UPDATE 
			Pay_미환수상세
		SET 
			발생년월			= LEFT(@발생일자,6)
			, 미환수구분코드	= @미환수구분코드
			, 상환금액			= @상환금액
			, 환수금액			= @환수금액
			, 발생일자			= @발생일자
			, 작업구분			= '수기'	--미환수구분코드 자동(00000) 이면 작업구분은 자동, 자동(00000) 이외이면 작업구분은 수기, 해당 SP는 '자동생성' 구분값이 올 수 없어서 수기로 진행.
			, 비고				= @비고
			, 수정자			= @수정자
			, 수정일자			= GETDATE()
		WHERE 일련번호 = @일련번호

	END--END IF @MOD = 'U'

	IF @MOD = 'D'
	BEGIN

		DELETE 
			Pay_미환수상세 
		WHERE 일련번호 = @일련번호

		
	END--END IF @MOD = 'D'
   
   SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END

